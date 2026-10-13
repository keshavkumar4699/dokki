/// `TombstoneGc` — stage two of two-stage deletion (§6.5, §9.8).
///
/// A delete is a tombstone first (immediate, reversible, synced). Only
/// after `purge_after` (180 days: long enough for any device that will
/// ever come back) are the rows hard-deleted and the files reclaimed.
/// Runs on every vault open; each expired tombstone is one transaction,
/// so a kill mid-sweep just continues next time.
///
/// Nothing remote is deleted here. §9.8 allows a Drive blob to go only
/// when every device's cursor has passed the tombstone, and v1 does not
/// publish cursors — so the bytes stay on Drive (sealed, opaque) and the
/// device merely forgets them. Space on Drive over an unrecoverable
/// deletion, every time.
library;

import 'package:vault_domain/vault_domain.dart';

import '../context/vault_context.dart';

final class TombstoneGc {
  const TombstoneGc({
    required this.context,
    required this.syncState,
    required this.blobStore,
  });

  final VaultContext context;
  final SyncStateRepository syncState;
  final BlobStore blobStore;

  /// Purges every tombstone whose `purge_after` has passed. Returns how
  /// many entities went.
  Future<Result<int, VaultFailure>> sweep() =>
      syncState.expiredTombstones(context.now()).asyncMap((expired) async {
        var purged = 0;
        for (final tombstone in expired) {
          final released = await syncState.purgeTombstonedEntity(
            tombstone.entityKind,
            tombstone.entityId,
          );
          if (released.isErr) {
            continue; // next open retries this one; the rest proceed
          }
          for (final blobId in released.okOrNull!) {
            await blobStore.purge(blobId);
          }
          purged++;
        }
        return purged;
      });
}
