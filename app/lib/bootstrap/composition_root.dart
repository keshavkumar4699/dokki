/// The ONE place everything meets (§3.1).
///
/// This is the only file in `app/` allowed to import concrete
/// infrastructure packages. It constructs the object graph in two stages:
///
/// 1. [composeBoot] — before unlock. Reads the keyring file (§7.1), picks
///    the key backend, restores lock state. No database yet: the database
///    is SQLCipher-encrypted under `K_db`, which needs the master key.
/// 2. `AppBoot.openVault` — after unlock. Derives `K_db`, opens the
///    database (migrating a Phase-1 plaintext file in place, once), mirrors
///    the keyring into `key_epochs`, and wires the repositories, blob
///    store, image pipeline and use cases.
///
/// Real time, real ids and real randomness are also created only here
/// (§13.2); everything else receives the injected `Clock`, `IdGenerator`
/// and `RandomSource`.
library;

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart' show kDebugMode, kReleaseMode;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:platform_android/platform_android.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
import 'package:sqlite3/open.dart';
import 'package:uuid/uuid.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_crypto/vault_crypto.dart';
import 'package:vault_domain/vault_domain.dart';
import 'package:vault_drive/vault_drive.dart';
import 'package:vault_export/vault_export.dart';
import 'package:vault_imaging/vault_imaging.dart';
import 'package:vault_pdf/vault_pdf.dart';
import 'package:vault_persistence/vault_persistence.dart';
import 'package:vault_storage/vault_storage.dart';
import 'package:vault_sync/vault_sync.dart';

import '../core_ui/clipboard.dart';
import 'app_boot.dart';
import 'app_graph.dart';
import 'boot_failure.dart';
import 'error_boundary.dart';
import 'intake.dart';
import 'mark_painter.dart';
import 'scanner.dart';
import 'share_names.dart';
import 'sounds.dart';

export 'app_boot.dart';
export 'app_graph.dart';
export 'boot_failure.dart';

final class _SystemClock implements Clock {
  const _SystemClock();

  @override
  DateTime now() => DateTime.now().toUtc();
}

final class _UuidIds implements IdGenerator {
  const _UuidIds();

  static const _uuid = Uuid();

  @override
  String newEntityId() => _uuid.v7();

  @override
  String newBlobId() => _uuid.v4();
}

final class _SecureRandom implements RandomSource {
  _SecureRandom() : _random = Random.secure();

  final Random _random;

  @override
  void fillBytes(List<int> out) {
    for (var i = 0; i < out.length; i++) {
      out[i] = _random.nextInt(256);
    }
  }

  @override
  int nextInt(int max) => _random.nextInt(max);
}

/// Adapts the file store's decrypted stream to the imaging package's seam.
final class _PlaintextAdapter implements BlobPlaintextSource {
  const _PlaintextAdapter(this._store);

  final FileBlobStore _store;

  @override
  Stream<List<int>> openPlaintext(BlobHandle handle) =>
      _store.openPlaintext(handle);
}

/// Adapts the file store's layout to the native pipeline's seam: Kotlin
/// reads sealed files by path and writes sealed `.part` files that are
/// committed here with the same atomic rename the Dart write path uses.
final class _SealedFilesAdapter implements SealedBlobFiles {
  const _SealedFilesAdapter(this._store);

  final FileBlobStore _store;

  @override
  Future<SealedInput> resolve(BlobHandle handle) async {
    if (handle is! FileBlobHandle) {
      throw ArgumentError('Not a FileBlobHandle');
    }
    return SealedInput(
      path: _store.paths.absolute(handle.relPath),
      purpose: BlobPaths.purposeFor(handle.storageClass).byte,
    );
  }

  @override
  Future<PendingSealedBlob> allocate(StorageClass storageClass) async {
    final id = _store.ids.newBlobId();
    final relPath = BlobPaths.relPathFor(storageClass, id);
    return PendingSealedBlob(
      id: id,
      storageClass: storageClass,
      relPath: relPath,
      partPath: _store.paths.partFile(relPath),
      purpose: BlobPaths.purposeFor(storageClass).byte,
      keyEpoch: _store.activeKeyEpoch(),
    );
  }

  @override
  Future<BlobRef> commit(PendingSealedBlob pending, SealedFileInfo info) async {
    await File(pending.partPath).rename(_store.paths.absolute(pending.relPath));
    return BlobRef(
      id: pending.id,
      storageClass: pending.storageClass,
      relPath: pending.relPath,
      keyEpoch: info.keyEpoch,
      wrappedDek: info.wrappedDek,
      plaintextSize: info.plaintextSize,
      ciphertextSize: info.ciphertextSize,
      ciphertextSha256: info.ciphertextSha256,
      plaintextSha256: info.plaintextSha256,
    );
  }

  @override
  Future<void> abandon(PendingSealedBlob pending) async {
    final part = File(pending.partPath);
    if (part.existsSync()) {
      await part.delete();
    }
  }
}

/// How long a shared plaintext file outlives the app's return to the
/// foreground: the receiver has had its turn by then, but a background
/// transfer (Bluetooth, Nearby) may still be reading.
const _shareGrace = Duration(minutes: 2);

/// Stage 1. Called once from `main()`.
Future<AppBoot> composeBoot() async {
  const clock = _SystemClock();
  const ids = _UuidIds();
  final random = _SecureRandom();

  // ── Storage roots (§7.1): app-private only, never external storage. ──
  final support = await getApplicationSupportDirectory();
  final filesRoot = p.join(support.path, 'vault');
  await Directory(filesRoot).create(recursive: true);
  final dbPath = p.join(support.path, 'vault.db');
  open.overrideFor(OperatingSystem.android, openCipherOnAndroid);
  // The one directory that may hold plaintext, only while a share sheet
  // is up (§7.1). Swept now, on every lock, a little after every return
  // to the foreground, and before every share. The native FileProvider
  // serves exactly this directory (`dokki_share_paths.xml`), so no
  // second copy exists anywhere.
  final shareCache = ShareCache(
    p.join((await getTemporaryDirectory()).path, 'export_tmp'),
  );
  // The files a share sheet is showing right now: every sweep spares them.
  var shareInFlight = const <String>{};
  Future<void> sweepShareCache() async {
    await shareCache.sweep(keep: shareInFlight);
  }

  await sweepShareCache();
  // Builds before the plugin's own FileProvider shared through share_plus,
  // which left a second plaintext copy in its cache: remove that folder
  // once, on the first launch after the upgrade.
  final legacyShareCache = Directory(
    p.join((await getTemporaryDirectory()).path, 'share_plus'),
  );
  if (legacyShareCache.existsSync()) {
    await legacyShareCache.delete(recursive: true);
  }

  // ── Keyring: the pre-unlock source of truth for key epochs. ─────────
  final keyring = KeyringFile(rootDir: filesRoot);
  if (!keyring.exists && isPlaintextSqlite(dbPath)) {
    await _migrateLegacyKeyring(dbPath, keyring);
  }

  // ── Key backend. An existing vault dictates it (its wrap algorithm);
  //    a fresh install prefers the Keystore path whenever Kotlin answers.
  final existing = (await keyring.loadEpochs()).getOrElse((_) => const []);
  const nativeBridge = NativeKeyManagerBridge();
  final nativeAvailable = await nativeBridge.isAvailable();
  final wantsNative = existing.isEmpty
      ? nativeAvailable
      : existing.any(
          (e) =>
              e.wrapAlgorithm == KeyManagerImpl.wrapAlgorithm ||
              KeyManagerImpl.legacyWrapAlgorithms.contains(e.wrapAlgorithm),
        );
  // The software key manager exists for tests and desktop hosts. A
  // shipped build must never fall back to it: it would create (or open) a
  // vault whose master key is not bound to the Keystore, and the user
  // would have no way to tell. Fail closed and say why instead.
  if (kReleaseMode && Platform.isAndroid && !(wantsNative && nativeAvailable)) {
    throw BootFailure(
      nativeAvailable
          ? BootFailureReason.developmentVault
          : BootFailureReason.keystoreUnavailable,
    );
  }

  final KeyManager keyManager;
  final EnvelopePrimitive primitive;
  final CryptoBackend backend;
  // The native image pipeline needs the native key session (it decrypts
  // sealed files itself), so it follows the key backend.
  const imagingBridge = NativeImagingBridge();
  final nativeImaging =
      wantsNative && nativeAvailable && await imagingBridge.isAvailable();
  if (wantsNative && nativeAvailable) {
    final native = KeyManagerImpl(
      bridge: nativeBridge,
      epochs: keyring,
      clock: clock,
    );
    await native.restoreState();
    keyManager = native;
    primitive = const NativeEnvelopePrimitive(NativeCryptoBridge());
    backend = CryptoBackend.native;
  } else {
    final devPrimitive = DartEnvelopePrimitive();
    final dev = DartKeyManager(
      epochs: keyring,
      primitive: devPrimitive,
      clock: clock,
      random: random,
    );
    await dev.restoreState();
    keyManager = dev;
    primitive = devPrimitive;
    backend = CryptoBackend.softwareDev;
  }
  final session = UnlockSession(keyManager: keyManager);
  int activeEpoch() => keyManager.activeKeyEpoch ?? 1;
  final crypto = CryptoEngineImpl(
    cipher: EnvelopeCipher(primitive: primitive, random: random),
    activeKeyEpoch: activeEpoch,
  );

  // ── Sync (§9): the cloud provider and Drive auth exist from boot; the
  //    engine is wired per unlocked vault. Nothing here ever sends
  //    plaintext — the provider's `put` only sees sealed bytes (§9.1).
  final driveAuth = GoogleDriveAuth(clock: clock);
  final cloud = GoogleDriveCloudProvider(apiFactory: driveAuth.api);

  final log = VaultLog(
    sink: kDebugMode ? const ConsoleLogSink() : const DeveloperLogSink(),
    debugEnabled: kDebugMode,
  );
  AppDatabase? db;
  KeyRotationDriver? rotation;

  // The vault's own recovery secret between the moment a create, restore
  // or recovery used it and the moment the database that keeps it is open.
  // Lost with the process, it costs nothing: the next backup makes one.
  String? secretToKeep;

  Future<void> closeVault() async {
    await db?.close();
    db = null;
    rotation?.dispose();
    rotation = null;
    await sweepShareCache();
  }

  /// `K_db` candidates newest first: the active epoch's key is the one
  /// expected to open the file; a retired epoch's does only when a crash
  /// landed between `rotate()` and the rekey (§8.6 step 5).
  Future<Result<List<VaultKeyCandidate>, VaultFailure>> dbKeyCandidates() =>
      keyring.loadEpochs().asyncFlatMap((epochs) async {
        final ordered = [...epochs]..sort((a, b) => b.epoch.compareTo(a.epoch));
        final candidates = <VaultKeyCandidate>[];
        for (final epoch in ordered) {
          final key = await keyManager.deriveDbKey(epoch: epoch.epoch);
          if (key.isErr) {
            return Err(key.errOrNull!);
          }
          candidates.add((epoch: epoch.epoch, key: key.okOrNull!));
        }
        return Ok(candidates);
      });

  Future<Result<AppGraph, VaultFailure>> openVaultUnlogged() async {
    final candidates = await dbKeyCandidates();
    return candidates.asyncFlatMap((keys) async {
      if (keys.isEmpty) {
        return const Err(KeyUnavailable(KeyUnavailableReason.vaultLocked));
      }
      final activeKey = keys.first.key;
      if (isPlaintextSqlite(dbPath)) {
        // One-time §6.6 data migration of a Phase-1 vault.
        encryptPlaintextDatabase(dbPath, activeKey);
      }
      final picked = selectVaultKey(dbPath, keys);
      if (picked == null) {
        return const Err(DatabaseFailure('open: no key epoch opens the vault'));
      }
      final database = AppDatabase(
        openVaultConnection(dbPath, key: picked.key),
      );
      db = database;
      if (picked.epoch != keys.first.epoch) {
        // An interrupted rotation: finish its step 5 now, before any row
        // is written under the assumption that the file follows the
        // active epoch.
        await rekeyVault(database, activeKey);
        log.w(
          'database rekeyed to the active epoch after an interrupted '
          'rotation',
        );
      }
      final mirrored = await _mirrorKeyring(
        keyring,
        KeyEpochRepositoryImpl(database),
      );
      if (mirrored.isErr) {
        await closeVault();
        return Err(mirrored.errOrNull!);
      }
      final secrets = RecoverySecretStoreImpl(database);
      if (secretToKeep case final secret?) {
        final kept = await secrets.save(RecoverySecret(secret, applied: true));
        kept.fold((_) => secretToKeep = null, (failure) {
          log.w('recovery secret not kept [${failure.code}]');
        });
      }
      final syncState = SyncStateRepositoryImpl(database);
      final device = await _ensureDeviceId(syncState, ids, clock);
      if (device.isErr) {
        await closeVault();
        return Err(device.errOrNull!);
      }
      final deviceId = device.okOrNull!;
      final context = VaultContext(
        deviceId: deviceId,
        clock: clock,
        ids: ids,
        random: random,
      );

      final blobStore = FileBlobStore(
        rootDir: filesRoot,
        crypto: crypto,
        ids: ids,
        activeKeyEpoch: activeEpoch,
        headerRewriter: EnvelopeHeaderRewriter(primitive),
      );
      await blobStore.sweepPartialWrites();

      // ── Sync engine + controller (§9): kicks land here after every
      //    commit; cycles run debounced, on app open, and on demand.
      final engine = SyncEngine(
        deviceId: deviceId,
        syncState: syncState,
        apply: SyncApplyRepositoryImpl(database),
        blobStore: blobStore,
        cloud: cloud,
        crypto: crypto,
        ids: ids,
        clock: clock,
        random: random,
      );

      // §8.6 step 4 runs in the background and resumes across opens: the
      // epoch-scoped query is the checkpoint. A lock mid-way just stops
      // it; the next open picks it up.
      final rotationDriver = KeyRotationDriver();
      rotation = rotationDriver;
      final rewrapJob = KeyRotationJob(
        keyManager: keyManager,
        epochBlobs: BlobEpochRepositoryImpl(database),
        blobStore: blobStore,
        activeKeyEpoch: activeEpoch,
      );
      const analytics = NoopAnalytics();
      Future<void> continueRewrap() async {
        final drained = await rotationDriver.drain(rewrapJob);
        drained.fold((_) => analytics.report(VaultEvent.keyRotationCompleted), (
          failure,
        ) {
          log
            ..w('key rotation rewrap paused [${failure.code}]')
            // Debug builds only: the cause names the epoch and the reason.
            ..d(
              'rewrap stopped at epoch '
              '${failure is KeyRotationFailed ? failure.fromEpoch : '?'}: '
              '${failure.cause}',
            );
        });
      }

      /// The keyring gained epochs (rotated here, or taken in from another
      /// phone): the database follows. `blobs.key_epoch` references
      /// `key_epochs`, so the table must carry the new epoch before the
      /// first row moves to it; a new active epoch also rekeys the file at
      /// once — no crash from here on can strand it, and the open path
      /// copes anyway — and starts the rewrap of every blob header.
      Future<Result<void, VaultFailure>> followKeyring(int previous) =>
          _mirrorKeyring(
            keyring,
            KeyEpochRepositoryImpl(database),
          ).asyncFlatMap((_) async {
            if (activeEpoch() == previous) {
              return const Ok(null);
            }
            final newKey = await keyManager.deriveDbKey();
            if (newKey case Err(:final error)) {
              return Err(error);
            }
            await rekeyVault(database, newKey.okOrNull!);
            unawaited(continueRewrap());
            return const Ok(null);
          });

      final syncSetup = SyncSetup(
        keyManager: keyManager,
        cloud: cloud,
        activeKeyEpoch: activeEpoch,
        random: random,
        syncState: syncState,
        secrets: secrets,
        onEpochsAdded: followKeyring,
      );
      // Kicks only matter once an account is connected (§9.7 auth class):
      // the controller learns the state now and again on connect/disconnect.
      final signedIn =
          (await driveAuth.currentAccount()).getOrElse((_) => null) != null;
      final controller = SyncController(
        runner: SyncEngineRunner(engine),
        syncState: syncState,
        context: context,
        // A rotation or a new recovery secret makes the cloud keyring
        // stale; nothing else goes up before it is current (§9.9 step 2).
        beforeCycle: () => syncSetup.ensureKeyringPublished(deviceId: deviceId),
        // Keys rotated on another phone: its keyring is in the same Drive.
        repair: (failure) async {
          if (failure is! KeyEpochUnknown) {
            return false;
          }
          final added = await syncSetup.mergeKeyringFromCloud(
            deviceId: deviceId,
          );
          return added.getOrElse((_) => 0) > 0;
        },
      )..enabled = signedIn;

      final entries = EntryRepositoryImpl(
        database,
        activeKeyEpoch: activeEpoch,
        crypto: crypto,
        queuePort: controller,
      );
      final plaintext = _PlaintextAdapter(blobStore);
      final sealedFiles = _SealedFilesAdapter(blobStore);
      final images = nativeImaging
          ? NativeImageProcessor(bridge: imagingBridge, files: sealedFiles)
          : DartImageProcessor(source: plaintext, blobStore: blobStore);
      // Phase 8: the detector lives only behind the native pipeline; with
      // the Dart fallback there is no CV, and the UI hides the action.
      final edgeDetector = nativeImaging
          ? EdgeDetectorImpl(bridge: imagingBridge, files: sealedFiles)
          : null;
      final textReader = nativeImaging
          ? TextReaderImpl(bridge: imagingBridge, files: sealedFiles)
          : null;
      final rasterEngine = nativeImaging
          ? NativeRasterEngine(bridge: imagingBridge, files: sealedFiles)
          : DartRasterEngine(source: plaintext);
      final thumbnails = ThumbnailCache(
        index: ThumbnailIndexImpl(database),
        entries: entries,
        blobStore: blobStore,
        images: images,
        clock: clock,
        ids: ids,
      );
      // §7.6: storage accounting. The import path refuses before writing
      // when the floor is crossed; pressure also trims the thumbnail LRU
      // (fully regenerable) on this open.
      final budget = StorageBudgetImpl(
        paths: blobStore.paths,
        freeSpace: () async {
          final bytes = await const NativeSecurity().freeDiskSpace();
          return bytes < 0 ? null : bytes;
        },
      );
      final importer = AssetImporter(
        context: context,
        blobStore: blobStore,
        images: images,
        budget: budget,
      );
      final versionServices = VersionServices(
        context: context,
        entries: entries,
        blobStore: blobStore,
        images: images,
        thumbnails: thumbnails,
      );
      final sources = ExportSourceResolverImpl(
        entries: entries,
        rematerialize: RematerializeVersionUseCase(versionServices),
      );
      final signatureInk = SignatureInk(
        resolver: sources,
        blobStore: blobStore,
        images: images,
      );
      final exports = ExportUseCases(
        context: context,
        engine: ExportEngineImpl(
          entries: entries,
          blobStore: blobStore,
          raster: rasterEngine,
          resolver: sources,
          clock: clock,
          ids: ids,
          deviceId: deviceId,
          pdf: const PdfComposerImpl(),
          painter: CopyMarkPainter(ink: signatureInk.of),
        ),
        entries: entries,
        blobStore: blobStore,
        presets: builtInExportPresets(),
      );
      // Artifact GC (§11.7): whatever was not retained, or expired, goes
      // with this open. Non-fatal — the history rows survive either way.
      final released = await exports.releaseArtifacts();
      released.fold((_) {}, (failure) {
        log.w('export artifact GC skipped [${failure.code}]');
      });
      // Stage-two deletion (§6.5): tombstones past their 180 days become
      // hard deletes and reclaimed files.
      final purged = await TombstoneGc(
        context: context,
        syncState: syncState,
        blobStore: blobStore,
      ).sweep();
      purged.fold((_) {}, (failure) {
        log.w('tombstone GC skipped [${failure.code}]');
      });
      // §7.6 pressure: below the floor, thumbnails (fully regenerable)
      // shrink to a small cache before anything else happens.
      final pressure = await budget.check();
      pressure.fold((report) {
        if (report.underPressure) {
          unawaited(thumbnails.trimToBudget(32 * 1024 * 1024));
        }
      }, (_) {});

      Future<Result<ShareHandle, VaultFailure>> prepareShare(
        List<ExportId> exportIds, {
        String? title,
        Map<ExportId, String>? titles,
      }) async {
        // Whatever an earlier share left behind goes before this one is
        // written: at most one share's plaintext at a time.
        await sweepShareCache();
        final paths = <String>[];
        final names = <String>[];
        final mimes = <String>[];
        final stems = fileStems([
          for (final id in exportIds) titles?[id] ?? title,
        ], fallback: 'dokki-${exportIds.first.substring(0, 8)}');
        Future<void> discardWritten() async {
          for (final path in paths) {
            await shareCache.discard(path);
          }
        }

        for (final (index, exportId) in exportIds.indexed) {
          final copied = await exports.record(exportId).asyncFlatMap<void>((
            record,
          ) async {
            final artifact = record?.artifactBlobId;
            if (record == null || artifact == null) {
              return const Err<void, VaultFailure>(
                StorageIoFailure('export artifact is no longer available'),
              );
            }
            final format = OutputFormat.fromDbValue(record.format);
            final extension = switch (format) {
              OutputFormat.png => 'png',
              OutputFormat.pdf => 'pdf',
              OutputFormat.webp => 'webp',
              OutputFormat.jpeg || null => 'jpg',
            };
            final fileName = '${stems[index]}.$extension';
            final path = shareCache.pathFor(fileName);
            return blobStore.copyPlaintextTo(artifact, path).map((_) {
              paths.add(path);
              names.add(fileName);
              mimes.add(switch (format) {
                OutputFormat.png => 'image/png',
                OutputFormat.pdf => 'application/pdf',
                OutputFormat.webp => 'image/webp',
                OutputFormat.jpeg || null => 'image/jpeg',
              });
            });
          });
          if (copied case Err(:final error)) {
            await discardWritten();
            return Err(error);
          }
        }
        final mime = mimes.toSet().length == 1 ? mimes.first : '*/*';
        return Ok(
          ShareHandle(
            paths: List.unmodifiable(paths),
            mimeType: mime,
            fileNames: List.unmodifiable(names),
            present: ({text}) async {
              shareInFlight = paths.toSet();
              try {
                final outcome = await guardShare(
                  () => const NativeShare().shareFiles(
                    paths: paths,
                    mimeType: mime,
                    text: text,
                    subject: title,
                  ),
                );
                return outcome.map((o) => o.delivered);
              } finally {
                shareInFlight = const {};
              }
            },
            saveToDownloads: nativeAvailable
                ? () => guardShare(() async {
                    final saved = <String>[];
                    for (var i = 0; i < paths.length; i++) {
                      saved.add(
                        await const NativeShare().saveToDownloads(
                          path: paths[i],
                          displayName: names[i],
                          mimeType: mimes[i],
                        ),
                      );
                    }
                    return saved;
                  })
                : null,
            discard: discardWritten,
          ),
        );
      }

      final pendingRewrap = await BlobEpochRepositoryImpl(
        database,
      ).countBelowEpoch(activeEpoch());
      if (pendingRewrap.getOrElse((_) => 0) > 0) {
        unawaited(continueRewrap());
      }

      /// §8.6 key rotation: new master key under the vault's own recovery
      /// secret → the database follows ([followKeyring]) → republish the
      /// keyring when connected (a wiped device must be able to restore
      /// the new epoch). Old epochs stay readable throughout.
      Future<Result<void, VaultFailure>> rotateKeys() async {
        final secret = await syncSetup.ensureRecoverySecret();
        if (secret case Err(:final error)) {
          return Err(error);
        }
        final previous = activeEpoch();
        final rotated = await keyManager.rotate(
          recoveryPassphrase: secret.okOrNull!,
        );
        if (rotated.isErr) {
          return rotated;
        }
        final followed = await followKeyring(previous);
        if (followed.isErr) {
          return followed;
        }
        if (controller.enabled) {
          final published = await syncSetup.ensureKeyringPublished(
            deviceId: deviceId,
          );
          published.fold((_) {}, (failure) {
            // The next cycle retries; nothing is lost, only delayed.
            log.w('keyring republish deferred [${failure.code}]');
          });
        }
        return const Ok(null);
      }

      /// Keys rotated on a phone whose dokki still uses a PIN or words:
      /// bring in the epochs this device lacks, then let sync continue.
      Future<Result<int, VaultFailure>> mergeCloudKeyring({
        required String recoveryPassphrase,
      }) async {
        final merged = await syncSetup.mergeKeyringFromCloud(
          deviceId: deviceId,
          recoveryPassphrase: recoveryPassphrase,
        );
        if (merged.getOrElse((_) => 0) > 0) {
          unawaited(controller.syncNow());
        }
        return merged;
      }

      return Ok(
        AppGraph(
          context: context,
          queries: VaultQueries(entries: entries),
          createEntry: CreateEntryUseCase(
            context: context,
            entries: entries,
            importer: importer,
          ),
          addAsset: AddAssetUseCase(
            context: context,
            entries: entries,
            importer: importer,
          ),
          reorderPages: ReorderPagesUseCase(context: context, entries: entries),
          deleteAsset: DeleteAssetUseCase(context: context, entries: entries),
          updateEntryDetails: UpdateEntryDetailsUseCase(
            context: context,
            entries: entries,
          ),
          deleteEntry: DeleteEntryUseCase(context: context, entries: entries),
          commitEdit: CommitEditUseCase(versionServices),
          startEdit: StartEditSessionUseCase(
            services: versionServices,
            detector: edgeDetector,
          ),
          switchVersion: SwitchCurrentVersionUseCase(versionServices),
          thumbnails: thumbnails,
          blobStore: blobStore,
          exports: exports,
          prepareShare: prepareShare,
          sync: controller,
          syncSetup: syncSetup,
          syncLink: _DriveSyncLink(
            driveAuth,
            syncSetup,
            controller,
            context,
            syncState,
            deviceLabel: Platform.localHostname,
          ),
          rotateKeys: rotateKeys,
          rotation: rotationDriver,
          mergeCloudKeyring: mergeCloudKeyring,
          storage: budget,
          analytics: analytics,
          sealCapture: importer.seal,
          saveEditor: SaveEditorUseCase(
            context: context,
            entries: entries,
            importer: importer,
            blobStore: blobStore,
            images: images,
          ),
          recents: RecentsUseCases(
            context: context,
            recents: RecentsRepositoryImpl(database),
          ),
          kitSizes: KitSizes(choices: DeviceChoicesRepositoryImpl(database)),
          kitPlaces: KitPlaces(context: context, entries: entries),
          signatureInk: signatureInk,
          copyMemory: CopyMemory(
            choices: DeviceChoicesRepositoryImpl(database),
          ),
          readPaper: ReadPaperUseCase(
            reader: textReader,
            blobStore: blobStore,
            resolver: sources,
          ),
          folders: FolderUseCases(
            context: context,
            folders: FolderRepositoryImpl(
              database,
              activeKeyEpoch: activeEpoch,
              crypto: crypto,
              queuePort: controller,
            ),
            importer: importer,
            blobStore: blobStore,
            images: images,
          ),
        ),
      );
    });
  }

  /// The keyring's round trip while no database is open: restore, and
  /// opening again after the phone's lock changed.
  final cloudSetup = SyncSetup(
    keyManager: keyManager,
    cloud: cloud,
    activeKeyEpoch: activeEpoch,
    random: random,
  );

  /// The account in use, or the chooser when there is none (the sign-in
  /// was revoked, or this is a phone that never had one).
  Future<Result<void, VaultFailure>> ensureSignedIn() async {
    final current = (await driveAuth.currentAccount()).getOrElse((_) => null);
    return current == null ? driveAuth.signIn() : const Ok(null);
  }

  return AppBoot(
    session: session,
    keyManager: keyManager,
    scanner: nativeAvailable
        ? const _NativeDocumentScanner()
        : const _NoScanner(),
    intake: nativeAvailable ? _NativeFileIntake() : const NoIntake(),
    clipboard: ClipboardFuse(
      nativeAvailable
          ? const _NativeClipboard(NativeSecurity())
          : const FlutterClipboard(),
    ),
    cryptoBackend: backend,
    log: log,
    openSystemSettings: (page) => nativeAvailable
        ? const NativeSecurity().openSystemSettings(page.name)
        : Future.value(false),
    shareText: (text) async {
      final shown = await guardShare(() => const NativeShare().shareText(text));
      return shown.map((outcome) => outcome.delivered);
    },
    sounds: nativeAvailable ? const _NativeSounds() : const SilentSounds(),
    securitySignals: const NativeSecurity().rootSignals().catchError(
      (_) => const <String>[],
    ),
    openVault: () async {
      final opened = await openVaultUnlogged();
      opened.fold((graph) => graph.analytics.report(VaultEvent.vaultOpened), (
        failure,
      ) {
        log
          ..e('openVault failed', failureCode: failure.code)
          // Debug builds only: the cause can name a path (§12.4).
          ..d('openVault cause: ${failure.cause}');
      });
      return opened;
    },
    closeVault: closeVault,
    sweepShareCacheSoon: () async {
      await Future<void>.delayed(_shareGrace);
      await sweepShareCache();
    },
    createVault: () async {
      final secret = newRecoverySecret(random);
      // Set before the keys open: the opening screen follows at once.
      secretToKeep = secret;
      final created = await session.createVault(recoveryPassphrase: secret);
      if (created.isErr) {
        secretToKeep = null;
      }
      return created;
    },
    restoreFromDrive: ({recoveryPassphrase}) async {
      final signedIn = await ensureSignedIn();
      if (signedIn.isErr) {
        return signedIn;
      }
      final restored = await cloudSetup.restoreKeyring(
        recoveryPassphrase: recoveryPassphrase,
      );
      // The vault is now unlocked with the restored MK; opening it is the
      // caller's next step, followed by a sync cycle that replays the log.
      return restored.map((secret) => secretToKeep = secret);
    },
    recoverWithAccount: () async {
      final signedIn = await ensureSignedIn();
      if (signedIn.isErr) {
        return signedIn;
      }
      return cloudSetup.fetchCloudKeyring().asyncFlatMap((there) async {
        final secret = there.recoverySecret;
        if (secret == null) {
          return const Err(AuthenticationFailed(-1));
        }
        secretToKeep = secret;
        var opened = await session.recover(secret);
        if (opened.errOrNull is AuthenticationFailed) {
          // Another phone published last: this phone's own keyring opens
          // with an older secret, the copy in Drive with this one.
          opened = await session.recover(secret, keyring: there);
        }
        if (opened.isErr) {
          secretToKeep = null;
        }
        return opened;
      });
    },
    // Android signs in with Google; Apple joins this list in the iOS build.
    accountKinds: const [AccountKind.google],
    signIn: (kind, {another = false}) async {
      if (kind != AccountKind.google) {
        return const Err(
          SyncAuthRequired(cause: 'no Apple sign-in on this platform'),
        );
      }
      if (another) {
        await driveAuth.signOut();
      }
      return driveAuth.signIn();
    },
    devLocalOnly: _devLocalOnly,
    phoneLocked: nativeAvailable
        ? const NativeSecurity().phoneLockedEvents
        : const Stream<void>.empty(),
    setAuthPromptText: ({required title, subtitle}) =>
        NativeKeyManagerBridge.authPrompt = (title: title, subtitle: subtitle),
    findCloudBackup: () async {
      // Silent only: a fresh install must not pop a sign-in over the
      // welcome screen. A reinstall keeps its grant, so this finds it.
      final account = await driveAuth.currentAccount();
      if (account.isErr) {
        return Err(account.errOrNull!);
      }
      final signedIn = account.okOrNull;
      if (signedIn == null) {
        return const Ok(null);
      }
      return switch (await cloudSetup.fetchCloudKeyring()) {
        Ok(:final value) => Ok(
          CloudBackup(
            account: signedIn.email,
            createdAt: value.createdAt,
            epochs: value.epochs.length,
            needsPassphrase: value.recoverySecret == null,
          ),
        ),
        Err(error: RemoteObjectMissing()) => const Ok(null),
        Err(:final error) => Err(error),
      };
    },
  );
}

/// The app's sounds through the plugin. A sound that cannot play is no
/// failure anyone needs to hear about.
final class _NativeSounds implements SoundPlayer {
  const _NativeSounds();

  @override
  void prepare() =>
      unawaited(const NativeSounds().prepare().catchError((_) {}));

  @override
  void play(DokkiSound sound) =>
      unawaited(const NativeSounds().play(sound.name).catchError((_) => false));
}

/// §8.5 clipboard through the plugin: the sensitive flag on the way in,
/// compare-and-clear on the way out.
final class _NativeClipboard implements SensitiveClipboard {
  const _NativeClipboard(this._security);

  final NativeSecurity _security;

  @override
  Future<void> copy(String text) => _security.copySensitive(text);

  @override
  Future<bool> clearIfStill(String text) =>
      _security.clearClipboardIfMatches(text);
}

/// The composition root's [SyncLink] over the Drive auth (§9.9).
final class _DriveSyncLink implements SyncLink {
  const _DriveSyncLink(
    this._auth,
    this._setup,
    this._controller,
    this._context,
    this._syncState, {
    required this.deviceLabel,
  });

  final AccountAuth _auth;
  final SyncSetup _setup;
  final SyncController _controller;
  final VaultContext _context;
  final SyncStateRepositoryImpl _syncState;
  final String deviceLabel;

  @override
  Future<CloudAuthState> authState() async {
    final account = await _auth.currentAccount();
    final signedIn = account.getOrElse((_) => null) != null;
    _controller.enabled = signedIn;
    return signedIn ? CloudAuthState.signedIn : CloudAuthState.signedOut;
  }

  @override
  Future<String?> accountEmail() async {
    final account = await _auth.currentAccount();
    return account.getOrElse((_) => null)?.email;
  }

  @override
  Future<Result<void, VaultFailure>> connect({
    required DeviceId deviceId,
  }) async {
    // Onboarding signed in already; the chooser opens only if that grant
    // is gone (revoked, or a "sign in again" from Settings).
    final current = (await _auth.currentAccount()).getOrElse((_) => null);
    if (current == null) {
      final signedIn = await _auth.signIn();
      if (signedIn.isErr) {
        return Err(signedIn.errOrNull!);
      }
    }
    // §9.9 step 2: the keyring is what makes a wiped device recoverable.
    final uploaded = await _setup.ensureKeyringPublished(deviceId: deviceId);
    if (uploaded.isErr) {
      return uploaded;
    }
    // §9.9 step 5: tell the peers this device exists.
    final announced = await _setup.announceDevice(
      deviceId: deviceId,
      label: deviceLabel,
      hlc: _context.nextHlc(),
      now: _context.now(),
    );
    if (announced.isErr) {
      return announced;
    }
    _controller.enabled = true;
    return const Ok(null);
  }

  @override
  Future<Result<void, VaultFailure>> disconnect() async {
    _controller.enabled = false;
    return _auth.signOut();
  }

  @override
  Future<Result<String, VaultFailure>> switchAccount({
    required DeviceId deviceId,
  }) async {
    // Everything must be on this phone first: a file only the old
    // account holds could never reach the new one.
    final remoteOnly = await _syncState.remoteOnlyBlobCount();
    if (remoteOnly case Err(:final error)) {
      return Err(error);
    }
    if (remoteOnly.okOrNull! > 0) {
      return const Err(
        AccountSwitchRefused(AccountSwitchBlock.filesOnlyInCloud),
      );
    }
    final previous = (await _auth.currentAccount()).getOrElse((_) => null);
    // No cycle may land on the old account once its pointers go.
    await _controller.stopAndSettle();
    // Signed out, google_sign_in shows the chooser instead of handing
    // back the same account.
    await _auth.signOut();
    final picked = await _auth.signIn();
    if (picked case Err(:final error)) {
      return Err(error);
    }
    final account = picked.okOrNull!;
    if (previous == null || account.email != previous.email) {
      final other = await _setup.cloudHoldsOtherVault(deviceId: deviceId);
      if (other case Err(:final error)) {
        return Err(error);
      }
      if (other.okOrNull!) {
        // Never mix two vaults in one Drive: back out of that account.
        await _auth.signOut();
        return const Err(AccountSwitchRefused(AccountSwitchBlock.otherVault));
      }
      final rebound = await _syncState.rebindToNewRemote(now: _context.now());
      if (rebound case Err(:final error)) {
        return Err(error);
      }
    }
    final connected = await connect(deviceId: deviceId);
    if (connected case Err(:final error)) {
      return Err(error);
    }
    return Ok(account.email);
  }
}

/// Debug and profile builds only: `--dart-define=DOKKI_DEV_LOCAL=true`
/// lets onboarding create a vault with no account, for emulators that
/// have no Google account. A release build ignores it — sign-in is
/// mandatory there.
bool get _devLocalOnly =>
    !kReleaseMode &&
    // The one build-time switch, and only for dev builds.
    // ignore: do_not_use_environment
    const bool.fromEnvironment('DOKKI_DEV_LOCAL');

/// A vault created before the keyring file existed kept its epochs in the
/// (then plaintext) `key_epochs` table. Copy them out once; the database
/// is encrypted right after, on the first unlock.
Future<void> _migrateLegacyKeyring(String dbPath, KeyringFile keyring) async {
  final legacy = AppDatabase(openVaultConnection(dbPath));
  try {
    final rows = await KeyEpochRepositoryImpl(legacy).loadEpochs();
    for (final epoch in rows.getOrElse((_) => const [])) {
      await keyring.insertEpoch(epoch);
    }
  } finally {
    await legacy.close();
  }
}

/// `blobs.key_epoch` references `key_epochs`, so the table must carry
/// every epoch the keyring knows. The file stays the source of truth.
Future<Result<void, VaultFailure>> _mirrorKeyring(
  KeyringFile keyring,
  KeyEpochRepositoryImpl table,
) => keyring.loadEpochs().asyncFlatMap((rows) async {
  for (final epoch in rows) {
    final stored = await table.insertEpoch(epoch);
    if (stored.isErr) {
      return stored;
    }
  }
  return const Ok(null);
});

/// Reads the self device id from `devices`, creating it on first launch.
Future<Result<DeviceId, VaultFailure>> _ensureDeviceId(
  SyncStateRepositoryImpl syncState,
  IdGenerator ids,
  Clock clock,
) => syncState.listDevices().asyncFlatMap((devices) async {
  final self = devices.where((d) => d.isSelf).firstOrNull;
  if (self != null) {
    return Ok(self.id);
  }
  final id = ids.newBlobId();
  final created = await syncState.ensureSelfDevice(
    id: id,
    label: Platform.localHostname,
    now: clock.now(),
  );
  return created.map((_) => id);
});

/// dokki's own camera over the plugin (§17 2026-10-15).
final class _NativeDocumentScanner implements DocumentScanner {
  const _NativeDocumentScanner();

  static const _native = NativeScanner();

  @override
  Future<Result<ScannerView, ScannerProblem>> start({
    required bool traceDocuments,
  }) => guardScanner(() async {
    final feed = await _native.start(detect: traceDocuments);
    return ScannerView(
      textureId: feed.textureId,
      width: feed.width,
      height: feed.height,
      rotationDegrees: feed.rotationDegrees,
      handlesRotation: feed.handlesRotation,
      hasTorch: feed.hasTorch,
    );
  });

  @override
  Future<void> trace({required bool on}) async {
    await guardScanner(() => _native.trace(on: on));
  }

  @override
  Stream<ScanFrame> corners() => _native.corners().map(
    (quad) => ScanFrame(quad.points, steady: quad.steady),
  );

  @override
  Future<Result<ScannedShot, ScannerProblem>> capture() =>
      guardScanner(() async {
        final file = File(await _native.capture());
        return ScannedShot(
          source: ImportSource(
            open: file.openRead,
            byteSize: await file.length(),
            mimeHint: 'image/jpeg',
          ),
          discard: () => deleteQuietly(file),
        );
      });

  @override
  Future<void> torch({required bool on}) async {
    await guardScanner(() => _native.torch(on: on));
  }

  @override
  Future<void> stop() async {
    await guardScanner(_native.stop);
  }
}

/// Files from other apps and from the phone's file picker over the plugin
/// (2026-12-28).
final class _NativeFileIntake implements FileIntake {
  final _native = NativeIntake();

  @override
  Stream<void> get arrivals => _native.arrivals;

  @override
  Future<List<IncomingFile>> arrived() async => (await guardIntake(
    () async => _files(await _native.waiting()),
  )).getOrElse((_) => const []);

  @override
  Future<Result<List<IncomingFile>, IntakeProblem>> pick({
    required bool several,
  }) => guardIntake(() async => _files(await _native.pick(several: several)));

  List<IncomingFile> _files(List<NativeIncoming> files) => [
    for (final file in files) _NativeIncomingFile(_native, file),
  ];
}

final class _NativeIncomingFile implements IncomingFile {
  const _NativeIncomingFile(this._native, this._file);

  final NativeIntake _native;
  final NativeIncoming _file;

  /// What a page of text comes to; only counted for how far it is.
  static const _aPage = 600 * 1024;

  /// The longer side of a small picture: sharp on a card.
  static const _small = 560;

  @override
  String? get name => _file.name;

  @override
  Future<Result<OpenedFile, IntakeProblem>> open({String? password}) =>
      guardIntake(() async {
        final opened = await _native.open(_file.id, password: password);
        final title = titleFromFileName(_file.name);
        return OpenedFile(
          isPdf: opened.pages != null,
          pages: switch (opened) {
            NativeOpened(:final pages?) => [
              for (var i = 0; i < pages; i++)
                ImportSource(
                  open: () => readDrawn(
                    () async => File(await _native.page(_file.id, i)),
                  ),
                  byteSize: _aPage,
                  mimeHint: 'image/jpeg',
                  displayName: title,
                ),
            ],
            NativeOpened(:final path, :final size) => [
              ImportSource(
                open: File(path!).openRead,
                byteSize: size,
                displayName: title,
              ),
            ],
          },
          glance: (index) async => (await guardIntake(
            () => _native.glance(_file.id, index, longest: _small),
          )).okOrNull,
        );
      });

  @override
  Future<void> drop() async {
    await guardIntake(() => _native.drop(_file.id));
  }
}

/// Hosts without the plugin (desktop runs, tests): no camera at all.
final class _NoScanner implements DocumentScanner {
  const _NoScanner();

  @override
  Future<Result<ScannerView, ScannerProblem>> start({
    required bool traceDocuments,
  }) async => const Err(ScannerProblem.noCamera);

  @override
  Future<void> trace({required bool on}) async {}

  @override
  Stream<ScanFrame> corners() => const Stream.empty();

  @override
  Future<Result<ScannedShot, ScannerProblem>> capture() async =>
      const Err(ScannerProblem.noCamera);

  @override
  Future<void> torch({required bool on}) async {}

  @override
  Future<void> stop() async {}
}
