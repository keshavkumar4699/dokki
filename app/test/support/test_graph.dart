/// Builds an `AppGraph` over the in-memory fakes for widget tests.
library;

import 'dart:async';

import 'package:dokki/bootstrap/app_boot.dart';
import 'package:dokki/bootstrap/app_graph.dart';
import 'package:dokki/core_ui/clipboard.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'fakes.dart';
import 'in_memory_entry_repository.dart';

final class TestGraph {
  TestGraph({
    bool hasVault = true,
    bool unlocked = false,
    bool signedIn = false,
  }) : keys = FakeKeyManager(hasVault: hasVault) {
    if (unlocked) {
      keys.unlock();
    }
    final ids = SequenceIds();
    syncLink = FakeSyncLink(
      signedIn: signedIn,
      email: signedIn ? 'me@example.com' : null,
    );
    repo = InMemoryEntryRepository();
    store = InMemoryBlobStore(ids: ids);
    images = FakeImageProcessor(store);
    exportEngine = FakeExportEngine();
    final context = testContext(clock: clock, ids: ids);
    final importer = AssetImporter(
      context: context,
      blobStore: store,
      images: images,
    );
    final services = VersionServices(
      context: context,
      entries: repo,
      blobStore: store,
      images: images,
      thumbnails: FakeThumbnailProvider(),
    );
    session = UnlockSession(keyManager: keys);
    boot = AppBoot(
      session: session,
      keyManager: keys,
      random: SeededRandom(),
      cryptoBackend: CryptoBackend.softwareDev,
      // Like the real one, opening needs the keys: a locked session must
      // never be able to "open" the vault by accident.
      openVault: () async => session.isUnlocked
          ? Ok(graph)
          : const Err(KeyUnavailable(KeyUnavailableReason.vaultLocked)),
      closeVault: () async => closeCount++,
      sweepShareCacheSoon: () async {},
      securitySignals: Future.value(const <String>[]),
      // The fake "Drive" holds one vault whose recovery words are these
      // six; the right words install the keyring on this phone and open
      // it (as the real import does), after the phone's prompt.
      restoreFromDrive: ({required recoveryPassphrase}) async {
        restoreCalls++;
        if (recoveryPassphrase != cloudSecret) {
          return const Err(AuthenticationFailed(-1));
        }
        keys
          ..hasVault = true
          ..passphrase = recoveryPassphrase;
        return keys.unlock();
      },
      // What a fresh install finds in the account's Drive; tests set it.
      findCloudBackup: () async => Ok(cloudBackup),
      accountKinds: const [AccountKind.google],
      signIn: (kind) async {
        signInCalls++;
        final account = signInAs;
        if (account == null) {
          return const Err(OperationCancelled());
        }
        // A grant this device did not have before: whatever that account
        // holds is only visible from here on.
        cloudBackup ??= backupAfterSignIn;
        return Ok(account);
      },
      clipboard: ClipboardFuse(fakeClipboard),
      log: VaultLog(sink: const _SilentSink(), debugEnabled: false),
      phoneLocked: phoneLocked.stream,
      setAuthPromptText: ({required title, subtitle}) => promptTitle = title,
      scanner: scanner,
    );
    graph = AppGraph(
      context: context,
      queries: VaultQueries(entries: repo),
      createEntry: CreateEntryUseCase(
        context: context,
        entries: repo,
        importer: importer,
      ),
      addAsset: AddAssetUseCase(
        context: context,
        entries: repo,
        importer: importer,
      ),
      reorderPages: ReorderPagesUseCase(context: context, entries: repo),
      deleteAsset: DeleteAssetUseCase(context: context, entries: repo),
      updateEntryDetails: UpdateEntryDetailsUseCase(
        context: context,
        entries: repo,
      ),
      deleteEntry: DeleteEntryUseCase(context: context, entries: repo),
      commitEdit: CommitEditUseCase(services),
      // No native CV in widget tests: sessions open, but cannot detect.
      startEdit: StartEditSessionUseCase(services: services),
      switchVersion: SwitchCurrentVersionUseCase(services),
      thumbnails: FakeThumbnailProvider(),
      blobStore: store,
      exports: ExportUseCases(
        context: context,
        engine: exportEngine,
        entries: repo,
        blobStore: store,
        presets: builtInExportPresets(),
      ),
      prepareShare: (exportIds, {title}) async => Ok(
        ShareHandle(
          paths: [for (final id in exportIds) 'share/$id.bin'],
          mimeType: 'application/octet-stream',
          fileNames: [for (final id in exportIds) 'dokki-$id.bin'],
          present: () async {
            shared.addAll(exportIds);
            return const Ok(true);
          },
          saveToDownloads: () async {
            await downloadsGate?.future;
            if (downloadsFailure case final failure?) {
              return Err(failure);
            }
            savedToDownloads.addAll(exportIds);
            return Ok([for (final id in exportIds) 'dokki-$id.bin']);
          },
          discard: () async {},
        ),
      ),
      sync: SyncController(
        runner: runner,
        syncState: FakeSyncStateRepository(),
        context: context,
        analytics: analytics,
      ),
      syncSetup: SyncSetup(
        keyManager: keys,
        cloud: FakeCloudProvider(),
        activeKeyEpoch: () => 1,
      ),
      syncLink: syncLink,
      rotateKeys: ({required recoveryPassphrase}) async => const Ok(null),
      rotation: KeyRotationDriver(),
      mergeCloudKeyring: ({required recoveryPassphrase}) async {
        mergeCalls++;
        if (recoveryPassphrase != keys.passphrase) {
          return const Err(AuthenticationFailed(-1));
        }
        // Like the composition root: a merge that added epochs kicks sync.
        unawaited(graph.sync.syncNow());
        return const Ok(1);
      },
      storage: const FakeStorageBudget(),
      analytics: analytics,
      sealCapture: importer.seal,
      saveEditor: SaveEditorUseCase(
        context: context,
        entries: repo,
        importer: importer,
        blobStore: store,
        images: images,
      ),
      recents: RecentsUseCases(context: context, recents: recents),
      folders: FolderUseCases(
        context: context,
        folders: repo,
        importer: importer,
        blobStore: store,
        images: images,
      ),
    );
  }

  /// The phone's recent visits, in memory.
  final InMemoryRecents recents = InMemoryRecents();

  /// The vault's clock: still unless a test moves it on.
  final FixedClock clock = FixedClock();

  /// dokki's camera in tests: hands out the shots tests queue up.
  final FakeDocumentScanner scanner = FakeDocumentScanner();

  final FakeKeyManager keys;
  late final FakeSyncLink syncLink;
  final FakeSyncRunner runner = FakeSyncRunner();
  final FakeClipboard fakeClipboard = FakeClipboard();
  final RecordingAnalytics analytics = RecordingAnalytics();
  int restoreCalls = 0;
  int mergeCalls = 0;

  /// What the platform says when the phone's screen turns off. Lives as
  /// long as the graph; nothing to close in a test.
  // ignore: close_sinks
  final StreamController<void> phoneLocked = StreamController<void>.broadcast();

  /// The prompt title the app last handed to the platform.
  String? promptTitle;

  /// What opens the vault in the fake Drive: its vault PIN, or the six
  /// words of a vault made before PINs.
  String cloudSecret = '482915';

  /// The backup a fresh install finds in the account's Drive (`null`:
  /// no account or no vault there).
  CloudBackup? cloudBackup;

  /// Exports copied into the phone's Downloads.
  final List<ExportId> savedToDownloads = [];

  /// Holds the copy into Downloads until completed (`null`: at once).
  Completer<void>? downloadsGate;

  /// What the copy into Downloads fails with (`null`: it succeeds).
  VaultFailure? downloadsFailure;

  /// What reached the share sheet.
  final List<ExportId> shared = [];

  /// Who the sign-in step signs in as; `null` = the user backed out.
  CloudAccount? signInAs;
  int signInCalls = 0;

  /// What that account turns out to hold, once its grant exists — the
  /// reinstall a silent look-up could not see yet.
  CloudBackup? backupAfterSignIn;
  late final InMemoryEntryRepository repo;
  late final InMemoryBlobStore store;
  late final FakeImageProcessor images;
  late final FakeExportEngine exportEngine;
  late final UnlockSession session;
  late final AppGraph graph;
  late final AppBoot boot;

  /// How many times the app closed the vault (on lock).
  int closeCount = 0;
}

final class _SilentSink implements VaultLogSink {
  const _SilentSink();

  @override
  void write(VaultLogLevel level, String message) {}
}
