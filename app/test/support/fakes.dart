/// In-memory test doubles for the ports (§13.6). Deterministic, no I/O.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dokki/bootstrap/app_graph.dart';
import 'package:dokki/bootstrap/intake.dart';
import 'package:dokki/bootstrap/scanner.dart';
import 'package:dokki/bootstrap/sounds.dart';
import 'package:dokki/core_ui/clipboard.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

const testDevice = 'device-test0001';

final class FixedClock implements Clock {
  FixedClock([DateTime? start]) : _now = start ?? DateTime.utc(2026);

  DateTime _now;

  @override
  DateTime now() => _now;

  void advance(Duration by) => _now = _now.add(by);
}

final class SequenceIds implements IdGenerator {
  int _n = 0;

  @override
  String newEntityId() => 'e${(++_n).toString().padLeft(3, '0')}';

  @override
  String newBlobId() => 'b${(++_n).toString().padLeft(3, '0')}';
}

final class SeededRandom implements RandomSource {
  int _seed = 1;

  @override
  void fillBytes(List<int> out) {
    for (var i = 0; i < out.length; i++) {
      out[i] = nextInt(256);
    }
  }

  @override
  int nextInt(int max) =>
      (_seed = (_seed * 1103515245 + 12345) & 0x7FFFFFFF) % max;
}

VaultContext testContext({FixedClock? clock, SequenceIds? ids}) => VaultContext(
  deviceId: testDevice,
  clock: clock ?? FixedClock(),
  ids: ids ?? SequenceIds(),
  random: SeededRandom(),
);

// ── BlobStore ───────────────────────────────────────────────────────────

final class MemoryHandle implements BlobHandle {
  const MemoryHandle(this.token, this.plaintextSize);

  @override
  final String token;

  @override
  final int? plaintextSize;
}

/// Stores plaintext bytes keyed by blob id; "sealing" is a no-op so tests
/// can assert on content. Digest = a stable fake hash of the bytes.
final class InMemoryBlobStore implements BlobStore {
  InMemoryBlobStore({this.ids});

  final IdGenerator? ids;
  final Map<BlobId, List<int>> blobs = {};
  final List<BlobId> purged = [];
  bool failWrites = false;
  int _n = 0;

  static String fakeSha(List<int> bytes) {
    var h = 0x811c9dc5;
    for (final b in bytes) {
      h = ((h ^ b) * 0x01000193) & 0xFFFFFFFF;
    }
    return h.toRadixString(16).padLeft(8, '0') * 8;
  }

  @override
  Future<Result<BlobRef, VaultFailure>> write(
    Stream<List<int>> source, {
    required StorageClass storageClass,
    required int expectedSize,
    ProgressSink? progress,
    CancellationToken? cancel,
  }) async {
    if (failWrites) {
      return const Err(StorageIoFailure('write'));
    }
    final bytes = <int>[];
    await for (final chunk in source) {
      cancel?.throwIfCancelled();
      bytes.addAll(chunk);
      progress?.call(bytes.length, expectedSize);
    }
    final id = ids?.newBlobId() ?? 'blob${++_n}';
    blobs[id] = bytes;
    return Ok(
      BlobRef(
        id: id,
        storageClass: storageClass,
        relPath: 'blobs/${id.substring(0, 2)}/$id',
        keyEpoch: 1,
        wrappedDek: const [1, 2, 3],
        plaintextSize: bytes.length,
        ciphertextSize: bytes.length + 64,
        ciphertextSha256: fakeSha([...bytes, 1]),
        plaintextSha256: fakeSha(bytes),
      ),
    );
  }

  @override
  Future<Result<BlobHandle, VaultFailure>> openRead(BlobId id) async {
    final bytes = blobs[id];
    if (bytes == null) {
      return Err(CorruptFile(id));
    }
    return Ok(MemoryHandle(id, bytes.length));
  }

  @override
  Future<Result<List<int>, VaultFailure>> readSmall(
    BlobId id, {
    int maxBytes = 256 * 1024,
  }) async {
    final bytes = blobs[id];
    if (bytes == null) {
      return Err(CorruptFile(id));
    }
    return Ok(bytes);
  }

  @override
  Future<Result<void, VaultFailure>> verify(BlobId id) async =>
      blobs.containsKey(id) ? const Ok(null) : Err(CorruptFile(id));

  @override
  Stream<List<int>>? ciphertextStream(BlobHandle handle) {
    final bytes = blobs[handle.token];
    return bytes == null ? null : Stream.value(bytes);
  }

  @override
  Future<Result<({int ciphertextSize, String ciphertextSha256}), VaultFailure>>
  writeSealed(
    BlobId id,
    Stream<List<int>> ciphertext, {
    StorageClass storageClass = StorageClass.asset,
    required String expectedCiphertextSha256,
    CancellationToken? cancel,
  }) async {
    final bytes = <int>[];
    await for (final chunk in ciphertext) {
      cancel?.throwIfCancelled();
      bytes.addAll(chunk);
    }
    final digest = fakeSha(bytes);
    if (expectedCiphertextSha256.isNotEmpty &&
        digest != expectedCiphertextSha256) {
      return Err(RemoteObjectTampered(id));
    }
    blobs[id] = bytes;
    return Ok((ciphertextSize: bytes.length, ciphertextSha256: digest));
  }

  @override
  Future<Result<void, VaultFailure>> evict(BlobId id) => purge(id);

  @override
  Future<Result<void, VaultFailure>> purge(BlobId id) async {
    blobs.remove(id);
    purged.add(id);
    return const Ok(null);
  }

  @override
  Future<Result<bool, VaultFailure>> exists(BlobId id) async =>
      Ok(blobs.containsKey(id));
}

// ── ImageProcessor ──────────────────────────────────────────────────────

/// Treats blob bytes as UTF-8 text `"<w>x<h>"` plus a trailing op log, so
/// every op is a deterministic string transform the tests can inspect.
final class FakeImageProcessor implements ImageProcessor {
  FakeImageProcessor(this.store);

  final InMemoryBlobStore store;
  final List<List<ImageOp>> applied = [];

  /// For each of [applied], how small it was asked for.
  final List<DecodeSpec?> decodes = [];

  /// What its results look like, for the tests that show them: a picture
  /// goes in front of the text.
  Future<List<int>> Function(List<ImageOp> ops)? picture;

  /// What a recipe fails with, or `null` where it does not.
  VaultFailure? Function(List<ImageOp> ops)? refuses;

  static List<int> encode(int w, int h, [String ops = '']) =>
      utf8.encode('${w}x$h|$ops');

  /// Two by two grey pixels (BMP).
  static final List<int> grey = [
    ...[0x42, 0x4D, 70, 0, 0, 0, 0, 0, 0, 0, 54, 0, 0, 0],
    ...[40, 0, 0, 0, 2, 0, 0, 0, 2, 0, 0, 0, 1, 0, 24, 0],
    ...List.filled(24, 0),
    for (var row = 0; row < 2; row++) ...[...List.filled(6, 128), 0, 0],
  ];

  static const _textFollows = [0, 0x7C, 0, 0x7C, 0];

  static (int, int, String) decode(List<int> bytes) {
    final last = bytes.lastIndexOf(0);
    final text = utf8.decode(last < 0 ? bytes : bytes.sublist(last + 1));
    final bar = text.indexOf('|');
    final dims = text.substring(0, bar).split('x');
    return (int.parse(dims[0]), int.parse(dims[1]), text.substring(bar + 1));
  }

  @override
  Future<Result<ImageInfo, VaultFailure>> inspect(BlobHandle source) async {
    final bytes = store.blobs[source.token];
    if (bytes == null) {
      return Err(CorruptFile(source.token));
    }
    final (w, h, _) = decode(bytes);
    return Ok(ImageInfo(width: w, height: h, mime: 'image/jpeg'));
  }

  @override
  Future<Result<ProcessedImage, VaultFailure>> apply(
    BlobHandle source, {
    required List<ImageOp> ops,
    DecodeSpec? decode,
    ProgressSink? progress,
    CancellationToken? cancel,
  }) => applyChain(
    source,
    chain: [ops],
    decode: decode,
    progress: progress,
    cancel: cancel,
  );

  @override
  Future<Result<ProcessedImage, VaultFailure>> applyChain(
    BlobHandle original, {
    required List<List<ImageOp>> chain,
    DecodeSpec? decode,
    ProgressSink? progress,
    CancellationToken? cancel,
  }) async {
    final bytes = store.blobs[original.token];
    if (bytes == null) {
      return Err(CorruptFile(original.token));
    }
    var (w, h, log) = FakeImageProcessor.decode(bytes);
    for (final ops in chain) {
      applied.add(ops);
      decodes.add(decode);
      if (refuses?.call(ops) case final failure?) {
        return Err(failure);
      }
      for (final op in ops) {
        cancel?.throwIfCancelled();
        if (op is RotateOp && op.quarterTurns.isOdd) {
          (w, h) = (h, w);
        }
        if (op is CropOp) {
          (w, h) = ((w * op.rect.width).round(), (h * op.rect.height).round());
        }
        if (op case PerspectiveOp(:final quad, :final aspect)) {
          // As wide as the outline, in the shape the recipe gives it.
          final width =
              (quad.topRight.x + quad.bottomRight.x) / 2 -
              (quad.topLeft.x + quad.bottomLeft.x) / 2;
          final height =
              (quad.bottomLeft.y + quad.bottomRight.y) / 2 -
              (quad.topLeft.y + quad.topRight.y) / 2;
          (w, h) = (
            (w * width).round(),
            aspect == null
                ? (h * height).round()
                : (w * width / aspect).round(),
          );
        }
        log = '$log${op.opType};';
      }
    }
    final looks = await picture?.call(chain.expand((ops) => ops).toList());
    final written = await store.write(
      Stream.value([
        if (looks != null) ...[...looks, ..._textFollows],
        ...encode(w, h, log),
      ]),
      storageClass: StorageClass.asset,
      expectedSize: 0,
    );
    return written.map(
      (blob) => ProcessedImage(
        blobRef: blob,
        meta: ImageMeta(
          width: w,
          height: h,
          mime: 'image/jpeg',
          plaintextSha256: blob.plaintextSha256,
          byteSize: blob.plaintextSize,
        ),
      ),
    );
  }

  @override
  Future<Result<ProcessedImage, VaultFailure>> preview(
    BlobHandle source, {
    int maxEdge = 1024,
    String preferredMime = 'image/jpeg',
    int quality = 85,
    StorageClass storageClass = StorageClass.thumbnail,
  }) => applyChain(source, chain: const []);
}

// ── ThumbnailProvider ───────────────────────────────────────────────────

final class FakeThumbnailProvider implements ThumbnailProvider {
  final List<AssetId> invalidated = [];

  @override
  Stream<ThumbnailState> request(
    VersionId versionId,
    ThumbnailSizeClass size,
  ) => const Stream.empty();

  @override
  Future<Result<void, VaultFailure>> invalidate(AssetId assetId) async {
    invalidated.add(assetId);
    return const Ok(null);
  }

  @override
  Future<Result<int, VaultFailure>> trimToBudget(int maxBytes) async =>
      const Ok(0);
}

// ── ExportEngine ────────────────────────────────────────────────────────

/// Records requests and answers a tiny deterministic result; [failWith]
/// forces the failure path. The real pipeline lives in `vault_export` and
/// has its own tests — widget tests only need the port's shape.
final class FakeExportEngine implements ExportEngine {
  final List<ExportRequest> requests = [];
  VaultFailure? failWith;
  int _n = 0;

  @override
  Future<Result<ExportResult, VaultFailure>> run(
    ExportRequest request, {
    ProgressSink? progress,
    CancellationToken? cancel,
    bool retainArtifact = false,
  }) async {
    requests.add(request);
    progress?.call(1, 1);
    final failure = failWith;
    if (failure != null) {
      return Err(failure);
    }
    final id = 'x${(++_n).toString().padLeft(3, '0')}';
    return Ok(
      ExportResult(
        id: id,
        artifactBlobId: 'artifact-$id',
        format: request.format,
        actualBytes: 1024,
        outWidth: 100,
        outHeight: 80,
        pageCount: 1,
        appliedQuality: request.quality.quality ?? 85,
        warnings: const [],
        duration: Duration.zero,
      ),
    );
  }
}

// ── Sync ────────────────────────────────────────────────────────────────

/// A `SyncRunner` that records calls and never touches a cloud.
final class FakeSyncRunner implements SyncRunner {
  int calls = 0;
  SyncCycleOutcome outcome = SyncCycleOutcome.done;

  /// When set, every cycle fails with it (e.g. `KeyEpochUnknown`).
  VaultFailure? failWith;

  @override
  Future<Result<SyncCycleOutcome, VaultFailure>> syncNow({
    CancellationToken? cancel,
    bool sealNow = false,
  }) async {
    calls++;
    final failure = failWith;
    return failure == null ? Ok(outcome) : Err(failure);
  }
}

/// Only the status and the list of phones are real; everything else throws
/// if reached.
final class FakeSyncStateRepository implements SyncStateRepository {
  /// The phones of this backup, this one left out.
  List<DeviceRecord> phones = [];

  /// What removing a phone fails with (`null`: it works).
  VaultFailure? forgetFailure;

  @override
  Future<Result<List<DeviceRecord>, VaultFailure>> listDevices() async =>
      Ok([...phones]);

  @override
  Future<Result<void, VaultFailure>> forgetDevice(
    DeviceId id, {
    required DateTime now,
  }) async {
    if (forgetFailure case final failure?) {
      return Err(failure);
    }
    phones.removeWhere((phone) => phone.id == id);
    return const Ok(null);
  }

  @override
  Future<Result<List<SyncQueueItem>, VaultFailure>> pendingOps() async =>
      const Ok([]);

  @override
  Future<Result<List<Conflict>, VaultFailure>> openConflicts() async =>
      const Ok([]);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

final class FakeCloudProvider implements CloudProvider {
  @override
  String get providerId => 'fake';

  @override
  Future<Result<CloudAuthState, VaultFailure>> authState() async =>
      const Ok(CloudAuthState.signedOut);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

final class FakeCryptoEngine implements CryptoEngine {
  @override
  Future<Result<List<int>, VaultFailure>> sealSmall(
    List<int> plaintext, {
    required int keyEpoch,
    required EnvelopePurpose purpose,
  }) async => Ok(plaintext);

  @override
  Future<Result<List<int>, VaultFailure>> openSmall(
    List<int> ciphertext, {
    required EnvelopePurpose expectedPurpose,
  }) async => Ok(ciphertext);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

/// A `StorageBudget` that always reports plenty of room.
final class FakeStorageBudget implements StorageBudget {
  const FakeStorageBudget();

  @override
  Future<Result<StorageBudgetReport, VaultFailure>> check() async => const Ok(
    StorageBudgetReport(
      assetBytes: 1024,
      thumbnailBytes: 512,
      exportBytes: 0,
      logBytes: 0,
      freeBytes: 10 * 1024 * 1024 * 1024,
      floorBytes: 300 * 1024 * 1024,
    ),
  );
}

/// A `SyncLink` for widget tests: signed out unless told otherwise.
final class FakeSyncLink implements SyncLink {
  FakeSyncLink({this.signedIn = false, this.email});

  final bool signedIn;
  final String? email;

  /// Devices this link was asked to connect — the onboarding hand-off
  /// is only honest if exactly one connect happens.
  final List<DeviceId> connected = [];

  @override
  Future<CloudAuthState> authState() async =>
      signedIn ? CloudAuthState.signedIn : CloudAuthState.signedOut;

  @override
  Future<String?> accountEmail() async => signedIn ? email : null;

  @override
  Future<Result<void, VaultFailure>> connect({
    required DeviceId deviceId,
  }) async {
    connected.add(deviceId);
    return const Ok(null);
  }

  @override
  Future<Result<void, VaultFailure>> disconnect() async => const Ok(null);

  /// What the next [switchAccount] answers; an account email by default.
  Result<String, VaultFailure> switchResult = const Ok('new@example.com');
  int switches = 0;

  @override
  Future<Result<String, VaultFailure>> switchAccount({
    required DeviceId deviceId,
  }) async {
    switches++;
    return switchResult;
  }
}

// ── KeyManager ──────────────────────────────────────────────────────────

final class FakeKeyManager implements KeyManager {
  FakeKeyManager({this.passphrase = '482915', this.hasVault = true});

  /// The recovery passphrase this vault answers to. Mutable: a restore
  /// rewraps the keyring under whatever words were typed.
  String passphrase;
  bool hasVault;
  bool _unlocked = false;
  int lockCalls = 0;
  int unlockCalls = 0;

  /// What the phone's authentication prompt answers: `false` is the user
  /// dismissing it.
  bool promptAnswer = true;

  /// The phone threw its key for dokki away (screen lock changed).
  bool invalidated = false;

  @override
  bool get isUnlocked => _unlocked;

  @override
  LockState get lockState => _unlocked ? LockState.unlocked : LockState.locked;

  @override
  int? get activeKeyEpoch => hasVault ? 1 : null;

  @override
  Future<Result<void, VaultFailure>> createVault({
    required String recoveryPassphrase,
  }) async {
    if (!promptAnswer) {
      return const Err(OperationCancelled());
    }
    passphrase = recoveryPassphrase;
    hasVault = true;
    _unlocked = true;
    return const Ok(null);
  }

  @override
  Future<Result<void, VaultFailure>> unlock() async {
    unlockCalls++;
    if (invalidated) {
      return const Err(
        KeyUnavailable(KeyUnavailableReason.keystoreInvalidated),
      );
    }
    if (!promptAnswer) {
      return const Err(OperationCancelled());
    }
    _unlocked = true;
    return const Ok(null);
  }

  @override
  Future<Result<void, VaultFailure>> recoverOnThisDevice({
    required String recoveryPassphrase,
    RecoveryKeyringBlob? keyring,
  }) async {
    if (recoveryPassphrase !=
        (keyring == null ? passphrase : keyring.recoverySecret)) {
      return const Err(AuthenticationFailed(-1));
    }
    passphrase = recoveryPassphrase;
    invalidated = false;
    _unlocked = true;
    return const Ok(null);
  }

  @override
  Future<Result<void, VaultFailure>> lock() async {
    _unlocked = false;
    lockCalls++;
    return const Ok(null);
  }

  @override
  Future<Result<bool, VaultFailure>> verifyRecoveryPassphrase(
    String passphrase,
  ) async => Ok(passphrase == this.passphrase);

  @override
  Future<Result<void, VaultFailure>> changeRecoveryPassphrase(
    String newPassphrase,
  ) async {
    passphrase = newPassphrase;
    return const Ok(null);
  }

  @override
  Future<Result<void, VaultFailure>> rotate({
    required String recoveryPassphrase,
  }) async => const Ok(null);

  @override
  Future<Result<List<int>, VaultFailure>> rewrapDek({
    required List<int> wrappedDek,
    required int fromEpoch,
    required int toEpoch,
    required int purpose,
  }) async => Ok(wrappedDek);

  @override
  Future<Result<RecoveryKeyringBlob, VaultFailure>> exportKeyring({
    required DeviceId deviceId,
  }) async => Ok(
    RecoveryKeyringBlob(
      formatVersion: 1,
      deviceId: deviceId,
      createdAt: DateTime.utc(2026),
      epochs: const [],
    ),
  );

  @override
  Future<Result<void, VaultFailure>> importKeyring({
    required RecoveryKeyringBlob keyring,
    required String recoveryPassphrase,
  }) async => const Ok(null);

  /// Epochs a merge would add; tests set it to script the peer-rotation
  /// path.
  int mergeAdds = 0;
  int mergeCalls = 0;

  @override
  Future<Result<int, VaultFailure>> mergeKeyring({
    required RecoveryKeyringBlob keyring,
    required String recoveryPassphrase,
  }) async {
    mergeCalls++;
    if (recoveryPassphrase != passphrase) {
      return const Err(AuthenticationFailed(-1));
    }
    return Ok(mergeAdds);
  }

  @override
  Future<Result<List<int>, VaultFailure>> deriveDbKey({int? epoch}) async =>
      _unlocked
      ? Ok(List<int>.filled(32, 7 + (epoch ?? 0)))
      : const Err(KeyUnavailable(KeyUnavailableReason.vaultLocked));
}

// ── Helpers ─────────────────────────────────────────────────────────────

/// A picture of one white pixel that the engine can decode.
final Uint8List onePixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8/5+hHgAHggJ/'
  'PchI7wAAAABJRU5ErkJggg==',
);

ImportSource sourceOf(int w, int h) {
  final bytes = FakeImageProcessor.encode(w, h);
  return ImportSource(
    open: () => Stream.value(bytes),
    byteSize: bytes.length,
    mimeHint: 'image/jpeg',
  );
}

T unwrap<T>(Result<T, VaultFailure> result) => result.fold(
  (value) => value,
  (failure) => throw StateError('expected Ok, got $failure'),
);

VaultFailure unwrapErr<T>(Result<T, VaultFailure> result) => result.fold(
  (value) => throw StateError('expected Err, got Ok($value)'),
  (failure) => failure,
);

/// A clipboard in memory: what was copied, what is there now.
final class FakeClipboard implements SensitiveClipboard {
  String? current;
  final List<String> copied = [];
  int clears = 0;

  /// Android shows no app the clipboard while it is in the background.
  bool hidden = false;

  @override
  Future<void> copy(String text) async {
    current = text;
    copied.add(text);
  }

  @override
  Future<bool> clearIfStill(String text) async {
    if (hidden || current != text) {
      return false;
    }
    current = null;
    clears++;
    return true;
  }
}

/// The allowlist as a list: what was reported, in order.
final class RecordingAnalytics implements AnalyticsPort {
  final List<VaultEvent> events = [];

  @override
  void report(VaultEvent event) => events.add(event);
}

/// The phone's remembered choices, in memory.
final class InMemoryChoices implements DeviceChoicesRepository {
  final Map<String, String> all = {};

  @override
  Future<Result<Map<String, String>, VaultFailure>> loadChoices() async =>
      Ok(Map.of(all));

  @override
  Future<Result<void, VaultFailure>> saveChoice(
    String key,
    String? value,
  ) async {
    value == null ? all.remove(key) : all[key] = value;
    return const Ok(null);
  }
}

/// Which sounds the app asked for.
final class RecordingSounds implements SoundPlayer {
  final List<DokkiSound> played = [];

  @override
  void prepare() {}

  @override
  void play(DokkiSound sound) => played.add(sound);
}

// ── Scanner ─────────────────────────────────────────────────────────────

/// What a paper says, for widget tests: [papers] by the picture's blob, or
/// [lines] for every other one.
final class FakeTextReader implements TextReader {
  List<PaperLine> lines = const [];
  final Map<String, List<PaperLine>> papers = {};

  /// What reading fails with (`null`: it works).
  VaultFailure? fails;

  /// Holds every reading until completed (`null`: at once).
  Completer<void>? gate;

  /// The pictures that were read, in order.
  final List<String> asked = [];

  /// A page with [text], one line under the other, each sign one fiftieth
  /// of it wide.
  static List<PaperLine> page(List<String> text) => [
    for (final (i, line) in text.indexed)
      if (line.isNotEmpty) at(0.1, 0.1 + i * 0.1, line),
  ];

  static PaperLine at(double x, double y, String text) {
    final right = (x + text.length / 50).clamp(0.0, 1.0);
    return PaperLine(
      text: text,
      sure: List.filled(text.length, 0.99),
      rivals: '~' * text.length,
      rivalSure: List.filled(text.length, 0),
      at: [for (var i = 0; i < text.length; i++) (i + 0.5) / text.length],
      place: Quad(
        PointN(x, y),
        PointN(right, y),
        PointN(right, y + 0.05),
        PointN(x, y + 0.05),
      ),
    );
  }

  @override
  Future<Result<List<PaperLine>, VaultFailure>> read(
    BlobHandle source, {
    CancellationToken? cancel,
  }) async {
    asked.add(source.token);
    await gate?.future;
    cancel?.throwIfCancelled();
    if (fails case final failure?) {
      return Err(failure);
    }
    return Ok(papers[source.token] ?? lines);
  }
}

/// The camera for widget tests: [start] answers [startResult]; each
/// [capture] hands out the next of [shots] (a `<w>x<h>` fake image).
final class FakeDocumentScanner implements DocumentScanner {
  Result<ScannerView, ScannerProblem> startResult = const Ok(
    ScannerView(
      textureId: 1,
      width: 1440,
      height: 1080,
      rotationDegrees: 90,
      handlesRotation: false,
      hasTorch: true,
    ),
  );

  /// Sizes of the shots the next captures return, in order.
  final List<(int, int)> shots = [];
  int starts = 0;
  int stops = 0;
  int discarded = 0;
  bool? torchOn;

  /// Whether the camera was last told to look for a page.
  bool? tracing;

  // Lives as long as the test graph; nothing to close in a test.
  // ignore: close_sinks
  final StreamController<ScanFrame> cornerEvents =
      StreamController<ScanFrame>.broadcast();

  @override
  Future<Result<ScannerView, ScannerProblem>> start({
    required bool traceDocuments,
  }) async {
    starts++;
    tracing = traceDocuments;
    return startResult;
  }

  @override
  Future<void> trace({required bool on}) async => tracing = on;

  @override
  Stream<ScanFrame> corners() => cornerEvents.stream;

  @override
  Future<Result<ScannedShot, ScannerProblem>> capture() async {
    if (shots.isEmpty) {
      return const Err(ScannerProblem.failed);
    }
    final (w, h) = shots.removeAt(0);
    return Ok(
      ScannedShot(source: sourceOf(w, h), discard: () async => discarded++),
    );
  }

  @override
  Future<void> torch({required bool on}) async => torchOn = on;

  @override
  Future<void> stop() async => stops++;
}

// ── Files from outside ──────────────────────────────────────────────────

/// A file from outside. As a PDF with these [pages], locked if it takes a
/// word to open it ([opensWith]); or, as [FakeIncoming.picture], a picture.
/// With a [problem] it does not open.
final class FakeIncoming implements IncomingFile {
  FakeIncoming.pdf(
    this.pages, {
    this.name = 'paper.pdf',
    this.opensWith,
    this.problem,
  }) : isPdf = true;

  FakeIncoming.picture(int width, int height, {this.name, this.problem})
    : pages = [(width, height)],
      opensWith = null,
      isPdf = false;

  @override
  final String? name;

  /// The pages' sizes.
  final List<(int, int)> pages;
  final bool isPdf;
  final String? opensWith;

  /// Why it does not open; a test that tries again takes it away.
  IntakeProblem? problem;

  final List<String?> tried = [];
  int drops = 0;

  /// Which pages were looked at in small.
  final List<int> glanced = [];

  @override
  Future<Result<OpenedFile, IntakeProblem>> open({String? password}) async {
    tried.add(password);
    if (problem case final problem?) {
      return Err(problem);
    }
    if (password != opensWith) {
      return Err(
        password == null ? IntakeProblem.locked : IntakeProblem.wrongPassword,
      );
    }
    final title = titleFromFileName(name);
    return Ok(
      OpenedFile(
        isPdf: isPdf,
        pages: [
          for (final (w, h) in pages)
            ImportSource(
              open: () => sourceOf(w, h).open(),
              byteSize: 1,
              displayName: title,
            ),
        ],
        glance: (index) async {
          glanced.add(index);
          return onePixel;
        },
      ),
    );
  }

  @override
  Future<void> drop() async => drops++;
}

/// Other apps and the phone's file picker, for widget tests.
final class FakeIntake implements FileIntake {
  /// What the next [pick]s answer, in order; nothing left: backed out.
  final List<List<IncomingFile>> picks = [];

  /// Whether several could be picked, each time.
  final List<bool> asked = [];
  IntakeProblem? pickProblem;

  final List<IncomingFile> _waiting = [];

  // Lives as long as the test graph; nothing to close in a test.
  // ignore: close_sinks
  final StreamController<void> _arrivals = StreamController<void>.broadcast();

  /// Another app shares [files].
  void share(List<IncomingFile> files) {
    _waiting.addAll(files);
    _arrivals.add(null);
  }

  /// Nothing has asked for what was shared.
  bool get isWaiting => _waiting.isNotEmpty;

  @override
  Stream<void> get arrivals => _arrivals.stream;

  @override
  Future<List<IncomingFile>> arrived() async {
    final files = [..._waiting];
    _waiting.clear();
    return files;
  }

  @override
  Future<Result<List<IncomingFile>, IntakeProblem>> pick({
    required bool several,
  }) async {
    asked.add(several);
    if (pickProblem case final problem?) {
      return Err(problem);
    }
    return Ok(picks.isEmpty ? const [] : picks.removeAt(0));
  }
}

// ── Recents ─────────────────────────────────────────────────────────────

/// The phone's recent visits, newest first, one per item.
final class InMemoryRecents implements RecentsRepository {
  final List<RecentVisit> visits = [];

  // Lives as long as the test graph; nothing to close in a test.
  // ignore: close_sinks
  final StreamController<List<RecentVisit>> _changes =
      StreamController<List<RecentVisit>>.broadcast();

  @override
  Stream<Result<List<RecentVisit>, VaultFailure>> watchRecents() async* {
    yield Ok(List.of(visits));
    yield* _changes.stream.map(Ok.new);
  }

  @override
  Future<Result<void, VaultFailure>> recordVisit(RecentVisit visit) async {
    visits
      ..removeWhere((v) => v.kind == visit.kind && v.id == visit.id)
      ..insert(0, visit);
    _changes.add(List.of(visits));
    return const Ok(null);
  }

  @override
  Future<Result<void, VaultFailure>> clearRecents() async {
    visits.clear();
    _changes.add(const []);
    return const Ok(null);
  }
}
