/// Removals that wait out their Undo (2026-12-02).
///
/// Deleting an item, removing a page, deleting a person: the thing
/// disappears at once everywhere it is listed, a snackbar offers Undo, and
/// the removal itself happens only when that snackbar goes (timed out,
/// swiped, replaced by the next one) or when the app leaves the
/// foreground. Undo is therefore exact and local — nothing was written, so
/// nothing has to be put back, and no peer ever sees a delete that was
/// taken back (the sync log has no "undelete": an upsert never resurrects
/// a tombstoned row, §9.5).
///
/// If the vault locks inside the window, the held removals are dropped:
/// the item is still there after unlock. That is the safe direction for a
/// vault — a delete the user has to repeat, never a delete they did not
/// get to take back.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_domain/vault_domain.dart';

/// What a held removal does when its window closes.
typedef RemovalCommit = Future<Result<void, VaultFailure>> Function();

final class PendingRemovals extends StateNotifier<Set<String>> {
  PendingRemovals() : super(const {});

  final Map<String, RemovalCommit> _commits = {};

  /// Hides [id] (an entry, page or person) at once; [commit] removes it
  /// for real once the Undo window closes.
  void hold(String id, RemovalCommit commit) {
    _commits[id] = commit;
    state = {...state, id};
  }

  /// Undo: [id] is back as if nothing happened.
  void restore(String id) {
    _commits.remove(id);
    if (state.contains(id)) {
      state = {...state}..remove(id);
    }
  }

  /// The window closed: the removal happens now. On failure [id] shows
  /// again (it was never removed) and the failure is the caller's to say.
  /// On success it stays hidden — the lists catch up from the database a
  /// moment later, and dropping it first would flash it back meanwhile.
  Future<Result<void, VaultFailure>> commit(String id) async {
    final commit = _commits.remove(id);
    if (commit == null) {
      return const Ok(null);
    }
    final done = await commit();
    if (done.isErr && mounted) {
      state = {...state}..remove(id);
    }
    return done;
  }

  /// The app is leaving the foreground: every held removal happens now,
  /// while the vault is certainly still open.
  Future<void> commitAll() async {
    for (final id in _commits.keys.toList(growable: false)) {
      await commit(id);
    }
  }

  /// The vault locked: whatever was held is dropped (it stays in the
  /// vault), and the hidden set starts clean for the next unlock.
  void dropAll() {
    _commits.clear();
    state = const {};
  }
}
