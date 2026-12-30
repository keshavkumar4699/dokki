/// Riverpod providers over the wired graph. Features read use cases and
/// ports from here; they never see a concrete infrastructure type.
library;

import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'app_boot.dart';
import 'app_graph.dart';
import 'pending_removals.dart';

/// Overridden in `main()` with the pre-unlock boot.
final appBootProvider = Provider<AppBoot>(
  (_) => throw UnimplementedError('appBootProvider must be overridden'),
);

final sessionProvider = Provider<UnlockSession>(
  (ref) => ref.watch(appBootProvider).session,
);

/// Advisory root/emulator/test-key signals (§8.7 T4, Phase 9).
final securitySignalsProvider = FutureProvider<List<String>>(
  (ref) => ref.watch(appBootProvider).securitySignals,
);

/// The opened vault, set by the opening screen after unlock and cleared by
/// `AppLifecycle` on lock. `null` = locked or still opening.
final openVaultProvider = StateProvider<AppGraph?>((_) => null);

/// Whether the vault is open right now. Screens kept under the lock
/// (`LockGate`) watch this to let go of decrypted pixels while it is not.
final vaultOpenProvider = Provider<bool>(
  (ref) => ref.watch(openVaultProvider) != null,
);

/// The post-unlock graph.
///
/// While the vault is locked the screens stay mounted under the lock
/// (2026-12-22, `LockGate`) and keep seeing the graph they were built
/// with — the same object, so nothing that depends on it rebuilds and
/// nothing reads its (closed) database. The next open swaps in a fresh
/// graph and everything that depends on it reloads. Only a process that
/// never opened a vault has none; no screen reading it is built before
/// then.
final appGraphProvider = NotifierProvider<_VaultGraph, AppGraph>(
  _VaultGraph.new,
);

final class _VaultGraph extends Notifier<AppGraph> {
  /// The last vault opened in this process; it outlives a lock.
  AppGraph? _last;

  @override
  AppGraph build() {
    final open = ref.watch(openVaultProvider);
    if (open != null) {
      _last = open;
    }
    return _last ??
        (throw StateError('vault graph read before the vault opened'));
  }
}

/// The lock state as a stream, seeded with the current value so the router
/// redirect and the UI never see a stale "loading" state.
final lockStateProvider = StreamProvider<LockState>((ref) async* {
  final session = ref.watch(sessionProvider);
  yield session.state;
  yield* session.states;
});

/// Reactive views of the session flags for widgets that `watch`. The
/// router's redirect reads the session directly instead (see there).
final isUnlockedProvider = Provider<bool>((ref) {
  ref.watch(lockStateProvider);
  return ref.watch(sessionProvider).isUnlocked;
});

final hasVaultProvider = Provider<bool>((ref) {
  ref.watch(lockStateProvider);
  return ref.watch(sessionProvider).hasVault;
});

final queriesProvider = Provider<VaultQueries>(
  (ref) => ref.watch(appGraphProvider).queries,
);

// ── Read models ────────────────────────────────────────────────────────────

/// While the vault reopens under a kept screen, its lists reload against
/// the new graph: keep showing what they showed instead of a spinner, so
/// nothing jumps and no scroll position is lost.
extension SteadyAsync<T> on AsyncValue<T> {
  AsyncValue<T> get steady =>
      isLoading && hasValue && !hasError ? AsyncData<T>(requireValue) : this;
}

/// Removals waiting out their Undo (entries, pages, people): hidden from
/// every list below until they happen or are taken back.
final pendingRemovalsProvider =
    StateNotifierProvider<PendingRemovals, Set<String>>(
      (_) => PendingRemovals(),
    );

/// The vault grid as the database has it. Read [entriesProvider]; this one
/// is what to invalidate.
final entriesStreamProvider =
    StreamProvider.family<List<VaultEntrySummary>, EntryType?>((ref, type) {
      final queries = ref.watch(queriesProvider);
      return queries
          .watchEntries(type: type)
          .map(
            (result) => result.fold(
              (entries) => entries,
              (failure) => throw VaultFailureException(failure),
            ),
          );
    });

/// The vault grid: live, filtered by type, without anything held for
/// removal. An item filed under a person who is being removed reads as in
/// no folder, as it will once the removal happens.
final entriesProvider =
    Provider.family<AsyncValue<List<VaultEntrySummary>>, EntryType?>((
      ref,
      type,
    ) {
      final hidden = ref.watch(pendingRemovalsProvider);
      final entries = ref.watch(entriesStreamProvider(type)).steady;
      if (hidden.isEmpty) {
        return entries;
      }
      return entries.whenData(
        (list) => [
          for (final e in list)
            if (!hidden.contains(e.id))
              if (hidden.contains(e.folderId)) _unfiled(e) else e,
        ],
      );
    });

VaultEntrySummary _unfiled(VaultEntrySummary e) => VaultEntrySummary(
  id: e.id,
  type: e.type,
  title: e.title,
  tags: e.tags,
  createdAt: e.createdAt,
  updatedAt: e.updatedAt,
  assetCount: e.assetCount,
  hasOpenConflict: e.hasOpenConflict,
  coverVersionId: e.coverVersionId,
);

/// People's folders as the database has them; read [foldersProvider].
final foldersStreamProvider = StreamProvider<List<Folder>>((ref) {
  final folders = ref.watch(appGraphProvider).folders;
  return folders.watch().map(
    (result) => result.fold(
      (list) => list,
      (failure) => throw VaultFailureException(failure),
    ),
  );
});

/// People's folders, live, by name, without anyone held for removal.
final foldersProvider = Provider<AsyncValue<List<Folder>>>((ref) {
  final hidden = ref.watch(pendingRemovalsProvider);
  final folders = ref.watch(foldersStreamProvider).steady;
  if (hidden.isEmpty) {
    return folders;
  }
  return folders.whenData(
    (list) => [
      for (final f in list)
        if (!hidden.contains(f.id)) f,
    ],
  );
});

/// What this phone opened lately, newest first (device-local).
final recentsProvider = StreamProvider<List<RecentVisit>>((ref) {
  final recents = ref.watch(appGraphProvider).recents;
  return recents.watch().map(
    (result) => result.fold(
      (list) => list,
      (failure) => throw VaultFailureException(failure),
    ),
  );
});

/// One entry as the database has it; read [entryProvider].
final entryStreamProvider = StreamProvider.family<VaultEntry?, EntryId>((
  ref,
  id,
) {
  final queries = ref.watch(queriesProvider);
  return queries
      .watchEntry(id)
      .map(
        (result) => result.fold(
          (entry) => entry,
          (failure) => throw VaultFailureException(failure),
        ),
      );
});

/// One entry, live, without pages held for removal. Emits `null` once it
/// is deleted. (The entry itself is not hidden while held: its screen has
/// already closed, and hiding it would flash "deleted" on the way out.)
final entryProvider = Provider.family<AsyncValue<VaultEntry?>, EntryId>((
  ref,
  id,
) {
  final hidden = ref.watch(pendingRemovalsProvider);
  final entry = ref.watch(entryStreamProvider(id)).steady;
  if (hidden.isEmpty) {
    return entry;
  }
  return entry.whenData(
    (e) => e?.copyWith(
      assets: [
        for (final a in e.assets)
          if (!hidden.contains(a.id)) a,
      ],
    ),
  );
});

/// An entry's export history, newest first. Refreshed by the export
/// sheet after each run (`ref.invalidate`), disposed with the screen.
final exportHistoryProvider = FutureProvider.autoDispose
    .family<List<ExportRecordSummary>, EntryId>((ref, entryId) async {
      final result = await ref.watch(appGraphProvider).exports.history(entryId);
      return result.fold(
        (records) => records,
        (failure) => throw VaultFailureException(failure),
      );
    });

// ── Sync ───────────────────────────────────────────────────────────────────

/// Drive auth state (signed in / out), refreshed by the sync section.
final syncAuthStateProvider = FutureProvider<CloudAuthState>(
  (ref) => ref.watch(appGraphProvider).syncLink.authState(),
);

/// The signed-in account's email — the Drive the backup goes to — or
/// null when signed out. Refreshed with [syncAuthStateProvider].
final syncAccountProvider = FutureProvider<String?>(
  (ref) => ref.watch(appGraphProvider).syncLink.accountEmail(),
);

/// Live sync status: running, pending ops, open conflicts, last cycle.
/// Blobs still on retired key epochs while a rotation's background
/// rewrap runs (§8.6 step 4); `null` until the first count.
final rotationRemainingProvider = StreamProvider<int>((ref) {
  final graph = ref.watch(appGraphProvider);
  return graph.rotation.remaining;
});

final syncStatusProvider = StreamProvider<SyncStatus>(
  (ref) => ref.watch(appGraphProvider).sync.watchStatus(),
);

/// The other phones in this backup (§9.8), looked up again whenever a
/// backup has finished: that is when dokki hears from them.
final backupPhonesProvider = FutureProvider.autoDispose<List<DeviceRecord>>((
  ref,
) async {
  ref.watch(syncStatusProvider.select((s) => s.valueOrNull?.lastCycleAt));
  final result = await ref.watch(appGraphProvider).backupPhones.others();
  return result.fold(
    (phones) => phones,
    (failure) => throw VaultFailureException(failure),
  );
});

/// §7.6 storage accounting for the settings card.
final storageBudgetProvider = FutureProvider<StorageBudgetReport>((ref) async {
  final result = await ref.watch(appGraphProvider).storage.check();
  return result.fold(
    (report) => report,
    (failure) => throw VaultFailureException(failure),
  );
});

// ── Thumbnails ─────────────────────────────────────────────────────────────

typedef ThumbnailKey = ({VersionId versionId, ThumbnailSizeClass size});

/// Decrypted preview bytes for one version at one size.
///
/// This is the one bounded plaintext the Dart heap holds (§8.4): previews
/// are ≤1024 px JPEGs. Each is kept for the session while the vault is
/// open; the lock lets go of the keep-alive, and since no screen under
/// the lock watches a preview (`ThumbnailImage` shows a blank tile while
/// the vault is shut) every one is disposed, so nothing outlives the key
/// material.
final thumbnailBytesProvider = FutureProvider.autoDispose
    .family<Uint8List, ThumbnailKey>((ref, key) async {
      final graph = ref.watch(appGraphProvider);
      final keep = ref.keepAlive();
      ref.listen<bool>(vaultOpenProvider, (_, open) {
        if (!open) {
          keep.close();
        }
      });
      final state = await graph.thumbnails
          .request(key.versionId, key.size)
          .firstWhere((s) => s is! ThumbnailLoading);
      switch (state) {
        case ThumbnailReady(:final blobId):
          final bytes = await graph.blobStore.readSmall(
            blobId,
            maxBytes: 4 * 1024 * 1024,
          );
          return bytes.fold(Uint8List.fromList, (failure) {
            _logThumbnailFailure(ref, 'thumbnail read', failure);
            throw VaultFailureException(failure);
          });
        case ThumbnailFailed(:final failure):
          _logThumbnailFailure(ref, 'thumbnail build', failure);
          throw VaultFailureException(failure);
        case ThumbnailLoading():
          throw StateError('unreachable');
      }
    });

/// The grid shows a quiet broken-image tile; the log keeps the code (and,
/// in debug builds, the cause) so a silent failure is not silent.
void _logThumbnailFailure(Ref ref, String what, VaultFailure failure) {
  if (failure is BlobNotDownloaded) {
    return; // expected on a device that has not caught up yet
  }
  ref.read(appBootProvider).log
    ..e('$what failed', failureCode: failure.code)
    ..d('$what cause: ${failure.cause}');
}

/// Carries a domain failure through Riverpod's `AsyncError` so the UI can
/// switch on it exhaustively instead of parsing a message.
final class VaultFailureException implements Exception {
  const VaultFailureException(this.failure);

  final VaultFailure failure;

  @override
  String toString() => 'VaultFailureException(${failure.code})';
}
