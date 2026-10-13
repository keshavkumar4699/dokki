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
    final context = testContext(ids: ids);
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
        if (recoveryPassphrase != 'apple river stone cloud maple ember') {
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
      screenOff: screenOff.stream,
      setAuthPromptText: ({required title, subtitle}) => promptTitle = title,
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
      prepareShare: (exportId) async => Ok(
        ShareHandle(
          path: 'share/$exportId.bin',
          mimeType: 'application/octet-stream',
          fileName: 'dokki-$exportId.bin',
          present: () async => const Ok(true),
          saveToDownloads: () async {
            savedToDownloads.add(exportId);
            return Ok('dokki-$exportId.bin');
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
    );
  }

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
  final StreamController<void> screenOff = StreamController<void>.broadcast();

  /// The prompt title the app last handed to the platform.
  String? promptTitle;

  /// The backup a fresh install finds in the account's Drive (`null`:
  /// no account or no vault there).
  CloudBackup? cloudBackup;

  /// Exports copied into the phone's Downloads.
  final List<ExportId> savedToDownloads = [];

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
