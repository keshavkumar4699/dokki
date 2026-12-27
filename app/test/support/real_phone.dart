/// A phone for end-to-end backup tests. Everything on it is the app's own —
/// the database, the encryption, the files, the use cases, the sync — and
/// only two things around it are simulated: Google Drive ([MemoryDrive]) and
/// the picture editing (an edit appends its name to the bytes).
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_crypto/vault_crypto.dart';
import 'package:vault_domain/vault_domain.dart';
import 'package:vault_persistence/vault_persistence.dart';
import 'package:vault_storage/vault_storage.dart';
import 'package:vault_sync/vault_sync.dart';

import 'fakes.dart' show FixedClock;

/// The value of [result]; a failure fails the test with its cause.
T must<T>(Result<T, VaultFailure> result) => result.fold(
  (value) => value,
  (failure) => throw StateError('${failure.code}: ${failure.cause}'),
);

/// One account's hidden app folder: objects by id, `put` idempotent by name.
final class MemoryDrive implements CloudProvider {
  final Map<String, ({String name, List<int> bytes})> _objects = {};
  int _created = 0;

  /// How many deletions still fail before one goes through.
  int failingDeletes = 0;

  /// The vault's files in Drive, by name: pictures only, no log, no keyring.
  Set<String> get files => {
    for (final object in _objects.values)
      if (object.name.startsWith('b_')) object.name,
  };

  RemoteObject? _named(String name) {
    for (final MapEntry(key: id, value: object) in _objects.entries) {
      if (object.name == name) {
        return RemoteObject(
          remoteId: id,
          name: name,
          sizeBytes: object.bytes.length,
        );
      }
    }
    return null;
  }

  RemoteObject _store(String id, String name, List<int> bytes) {
    _objects[id] = (name: name, bytes: bytes);
    return RemoteObject(remoteId: id, name: name, sizeBytes: bytes.length);
  }

  @override
  String get providerId => 'memory';

  @override
  Future<Result<CloudAuthState, VaultFailure>> authState() async =>
      const Ok(CloudAuthState.signedIn);

  @override
  Future<Result<void, VaultFailure>> ensureAuthorized() async => const Ok(null);

  @override
  Future<Result<RemoteObject, VaultFailure>> put(
    String opaqueName,
    Stream<List<int>> ciphertext, {
    required int totalBytes,
    Map<String, String> routingProps = const {},
    String? resumeToken,
    ProgressSink? progress,
    CancellationToken? cancel,
  }) async {
    final bytes = <int>[];
    await ciphertext.forEach(bytes.addAll);
    if (bytes.length != totalBytes) {
      return const Err(SyncTransportFailure(httpStatus: 400));
    }
    return Ok(
      _named(opaqueName) ?? _store('id-${++_created}', opaqueName, bytes),
    );
  }

  @override
  Future<Result<RemoteObject, VaultFailure>> replace(
    String opaqueName,
    List<int> bytes,
  ) async => Ok(
    _store(
      _named(opaqueName)?.remoteId ?? 'id-${++_created}',
      opaqueName,
      bytes,
    ),
  );

  @override
  Future<Result<Stream<List<int>>, VaultFailure>> get(
    String remoteId, {
    ByteRange? range,
  }) async => switch (_objects[remoteId]) {
    final object? => Ok(Stream.value(object.bytes)),
    null => Err(RemoteObjectMissing(remoteId)),
  };

  @override
  Future<Result<List<RemoteObject>, VaultFailure>> list({
    String? namePrefix,
  }) async => Ok([
    for (final MapEntry(key: id, value: object) in _objects.entries)
      if (object.name.startsWith(namePrefix ?? ''))
        RemoteObject(
          remoteId: id,
          name: object.name,
          sizeBytes: object.bytes.length,
        ),
  ]);

  @override
  Future<Result<void, VaultFailure>> delete(String remoteId) async {
    if (failingDeletes > 0) {
      failingDeletes--;
      return const Err(SyncTransportFailure(httpStatus: 500));
    }
    return _objects.remove(remoteId) == null
        ? Err(RemoteObjectMissing(remoteId))
        : const Ok(null);
  }

  @override
  Future<Result<CloudQuota, VaultFailure>> quota() async =>
      const Ok(CloudQuota());
}

final class RealPhone {
  RealPhone._(this.name, this.drive, this.clock)
    : _ids = _Ids(name),
      _random = _Random(name.hashCode),
      _root = Directory.systemTemp.createTempSync('dokki-phone');

  /// A phone with a new, empty vault.
  static Future<RealPhone> fresh(
    String name, {
    required MemoryDrive drive,
    required FixedClock clock,
  }) async {
    final phone = RealPhone._(name, drive, clock);
    final secret = newRecoverySecret(phone._random);
    await phone.keys.restoreState();
    must(await phone.keys.createVault(recoveryPassphrase: secret));
    await phone._open(secret);
    return phone;
  }

  /// A new phone signed in to the same account: it takes over the vault it
  /// finds there. The first [sync] brings what is in it.
  static Future<RealPhone> restored(
    String name, {
    required MemoryDrive drive,
    required FixedClock clock,
  }) async {
    final phone = RealPhone._(name, drive, clock);
    await phone.keys.restoreState();
    await phone._open(must(await phone._setup.restoreKeyring())!);
    return phone;
  }

  final String name;
  final MemoryDrive drive;
  final FixedClock clock;
  final _Ids _ids;
  final _Random _random;
  final Directory _root;

  // ── The app's own parts, wired as the composition root does ────────────

  late final _keyring = KeyringFile(rootDir: _root.path);
  final _primitive = DartEnvelopePrimitive();
  late final keys = DartKeyManager(
    epochs: _keyring,
    primitive: _primitive,
    clock: clock,
    random: _random,
    costs: const DevKdfCosts(recoveryMemoryKiB: 64, recoveryIterations: 1),
  );
  int _epoch() => keys.activeKeyEpoch ?? 1;
  late final _crypto = CryptoEngineImpl(
    cipher: EnvelopeCipher(primitive: _primitive, random: _random),
    activeKeyEpoch: _epoch,
  );
  late final blobs = FileBlobStore(
    rootDir: _root.path,
    crypto: _crypto,
    ids: _ids,
    activeKeyEpoch: _epoch,
  );
  final db = AppDatabase.inMemory();
  late final state = SyncStateRepositoryImpl(db);
  late final entries = EntryRepositoryImpl(
    db,
    activeKeyEpoch: _epoch,
    crypto: _crypto,
  );
  late final _secrets = RecoverySecretStoreImpl(db);
  late final _setup = SyncSetup(
    keyManager: keys,
    cloud: drive,
    activeKeyEpoch: _epoch,
    random: _random,
    syncState: state,
    secrets: _secrets,
  );
  late final DeviceId id = '$name-0000-0000';
  late final context = VaultContext(
    deviceId: id,
    clock: clock,
    ids: _ids,
    random: _random,
  );
  late final _engine = SyncEngine(
    deviceId: id,
    syncState: state,
    apply: SyncApplyRepositoryImpl(db),
    blobStore: blobs,
    cloud: drive,
    crypto: _crypto,
    ids: _ids,
    clock: clock,
    random: _random,
    nextHlc: context.nextHlc,
  );
  late final controller = SyncController(
    runner: SyncEngineRunner(_engine),
    syncState: state,
    context: context,
    // Cycles run when a test says so.
    debounce: const Duration(days: 1),
    beforeCycle: () => _setup.ensureKeyringPublished(deviceId: id),
  )..enabled = true;
  late final others = BackupPhones(
    context: context,
    syncState: state,
    queue: controller,
  );
  late final _images = _AppendingImages(blobs);
  late final _importer = AssetImporter(
    context: context,
    blobStore: blobs,
    images: _images,
  );
  late final _versions = VersionServices(
    context: context,
    entries: entries,
    blobStore: blobs,
    images: _images,
    thumbnails: _NoThumbnails(),
  );
  late final folders = FolderUseCases(
    context: context,
    folders: FolderRepositoryImpl(db, crypto: _crypto, activeKeyEpoch: _epoch),
    importer: _importer,
    blobStore: blobs,
    images: _images,
  );

  Future<void> _open(String secret) async {
    for (final epoch in must(await _keyring.loadEpochs())) {
      must(await KeyEpochRepositoryImpl(db).insertEpoch(epoch));
    }
    must(await _secrets.save(RecoverySecret(secret, applied: true)));
    must(await state.ensureSelfDevice(id: id, label: name, now: clock.now()));
  }

  Future<void> dispose() async {
    await controller.dispose();
    await db.close();
    _root.deleteSync(recursive: true);
  }

  // ── What a person does ─────────────────────────────────────────────────

  /// Opening the app: what has waited long enough goes from this phone.
  /// Answers how many items went.
  Future<int> openApp() async => must(
    await TombstoneGc(
      context: context,
      syncState: state,
      blobStore: blobs,
    ).sweep(),
  );

  /// "Back up now", until nothing more is waiting for its turn.
  Future<void> sync() async {
    while (true) {
      // Two phones never do something in the same instant.
      clock.advance(const Duration(minutes: 1));
      if (must(await controller.syncNow(sealNow: true)) !=
          SyncCycleOutcome.more) {
        return;
      }
    }
  }

  Future<EntryId> add(
    String title, {
    List<String> pages = const ['page 1'],
    String? note,
    List<String> tags = const [],
  }) async {
    clock.advance(const Duration(minutes: 1));
    final created =
        await CreateEntryUseCase(
          context: context,
          entries: entries,
          importer: _importer,
        ).execute(
          CreateEntryCommand(
            type: EntryType.document,
            title: title,
            note: note,
            tags: tags,
            source: _picture('$title, ${pages.first}'),
            extraPages: [
              for (final page in pages.skip(1)) _picture('$title, $page'),
            ],
          ),
        );
    return must(created).id;
  }

  Future<void> addPage(EntryId entry, String picture) async {
    clock.advance(const Duration(minutes: 1));
    must(
      await AddAssetUseCase(
        context: context,
        entries: entries,
        importer: _importer,
      ).execute(entry, role: AssetRole.page, source: _picture(picture)),
    );
  }

  Future<void> deletePage(EntryId entry, int page) async {
    clock.advance(const Duration(minutes: 1));
    must(
      await DeleteAssetUseCase(
        context: context,
        entries: entries,
      ).execute((await _pages(entry))[page].id),
    );
  }

  /// [order] names the pages by the place they have now.
  Future<void> reorder(EntryId entry, List<int> order) async {
    clock.advance(const Duration(minutes: 1));
    final pages = await _pages(entry);
    must(
      await ReorderPagesUseCase(
        context: context,
        entries: entries,
      ).execute(entry, [for (final place in order) pages[place].id]),
    );
  }

  Future<void> rename(EntryId entry, String title) async {
    clock.advance(const Duration(minutes: 1));
    must(
      await UpdateEntryDetailsUseCase(
        context: context,
        entries: entries,
      ).execute(entry, title: title),
    );
  }

  /// Turns one page; a new version of it is the current one from then on.
  Future<void> turn(EntryId entry, int page) async {
    clock.advance(const Duration(minutes: 1));
    must(
      await CommitEditUseCase(_versions).execute(
        (await _pages(entry))[page].id,
        const EditRecipe([RotateOp(1)]),
      ),
    );
  }

  /// Back to the picture as it was taken.
  Future<void> revert(EntryId entry, int page) async {
    clock.advance(const Duration(minutes: 1));
    final asset = (await _pages(entry))[page];
    must(
      await SwitchCurrentVersionUseCase(
        _versions,
      ).execute(asset.id, asset.versions.firstWhere((v) => !v.isDerived).id),
    );
  }

  Future<void> delete(EntryId entry) async {
    clock.advance(const Duration(minutes: 1));
    must(
      await DeleteEntryUseCase(
        context: context,
        entries: entries,
      ).execute(entry),
    );
  }

  // ── What a person sees ─────────────────────────────────────────────────

  /// Every item by title, as it is on the screen: note, tags, folder, and
  /// its pages in order. A page whose file is not here is `null`.
  Future<Map<String, Object?>> vault() async {
    final folderNames = {
      for (final folder in must(await folders.watch().first))
        folder.id: folder.name,
    };
    final vault = <String, Object?>{};
    for (final summary in must(await entries.listEntries())) {
      final entry = must(await entries.findEntry(summary.id));
      vault[entry.title!] = {
        'note': entry.note,
        'tags': entry.tags,
        'folder': folderNames[entry.folderId],
        'pages': await pictures(entry.id),
      };
    }
    return vault;
  }

  Future<List<String?>> pictures(EntryId entry) async => [
    for (final page in await _pages(entry)) await _picturesOf(page),
  ];

  Future<String?> _picturesOf(Asset page) async {
    final version = page.currentVersion;
    if (version == null || version.awaitingDownload) {
      return null;
    }
    return utf8.decode(
      must(await blobs.readSmall(version.blobId!, maxBytes: 1024)),
    );
  }

  Future<List<Asset>> _pages(EntryId entry) async =>
      must(await entries.findEntry(entry)).liveAssets.toList()
        ..sort((a, b) => a.ordinal.compareTo(b.ordinal));

  /// What the backup says about itself in Settings and on Home.
  Future<({int waiting, int conflicts, String? error})> backup() async {
    final status = await controller.watchStatus().first;
    return (
      waiting: status.pendingOps,
      conflicts: status.openConflicts,
      error: status.lastError?.code,
    );
  }
}

/// All is well: nothing waits, nothing conflicts, nothing failed.
const upToDate = (waiting: 0, conflicts: 0, error: null);

ImportSource _picture(String content) {
  final bytes = utf8.encode(content);
  return ImportSource(open: () => Stream.value(bytes), byteSize: bytes.length);
}

final class _Ids implements IdGenerator {
  _Ids(this._phone);

  final String _phone;
  int _made = 0;

  @override
  String newEntityId() => '$_phone-e${++_made}';

  @override
  String newBlobId() => '$_phone-b${++_made}';
}

final class _Random implements RandomSource {
  _Random(int seed) : _numbers = Random(seed);

  final Random _numbers;

  @override
  void fillBytes(List<int> out) {
    for (var i = 0; i < out.length; i++) {
      out[i] = nextInt(256);
    }
  }

  @override
  int nextInt(int max) => _numbers.nextInt(max);
}

/// "Pictures" are lines of text; every operation adds its name.
final class _AppendingImages implements ImageProcessor {
  _AppendingImages(this._blobs);

  final BlobStore _blobs;

  @override
  Future<Result<ImageInfo, VaultFailure>> inspect(BlobHandle source) async =>
      const Ok(ImageInfo(width: 100, height: 100, mime: 'image/jpeg'));

  @override
  Future<Result<ProcessedImage, VaultFailure>> apply(
    BlobHandle source, {
    required List<ImageOp> ops,
    DecodeSpec? decode,
    ProgressSink? progress,
    CancellationToken? cancel,
  }) => applyChain(source, chain: [ops]);

  @override
  Future<Result<ProcessedImage, VaultFailure>> applyChain(
    BlobHandle original, {
    required List<List<ImageOp>> chain,
    DecodeSpec? decode,
    ProgressSink? progress,
    CancellationToken? cancel,
  }) => _blobs
      .readSmall(original.token, maxBytes: 1024)
      .asyncFlatMap((bytes) {
        final result = [
          ...bytes,
          for (final op in chain.expand((ops) => ops))
            ...utf8.encode(' + ${op.opType}'),
        ];
        return _blobs.write(
          Stream.value(result),
          storageClass: StorageClass.asset,
          expectedSize: result.length,
        );
      })
      .map(
        (blob) => ProcessedImage(
          blobRef: blob,
          meta: ImageMeta(
            width: 100,
            height: 100,
            mime: 'image/jpeg',
            plaintextSha256: blob.plaintextSha256,
            byteSize: blob.plaintextSize,
          ),
        ),
      );

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

final class _NoThumbnails implements ThumbnailProvider {
  @override
  Future<Result<void, VaultFailure>> invalidate(AssetId assetId) async =>
      const Ok(null);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}
