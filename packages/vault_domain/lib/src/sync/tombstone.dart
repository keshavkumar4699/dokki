/// Tombstones: stage one of two-stage deletion (§6.5, M14).
library;

import '../ids.dart';
import 'hlc.dart';

enum TombstoneEntityKind {
  entry('ENTRY'),
  asset('ASSET'),
  version('VERSION'),
  export('EXPORT');

  const TombstoneEntityKind(this.dbValue);

  final String dbValue;

  static TombstoneEntityKind fromDbValue(String value) =>
      TombstoneEntityKind.values.firstWhere(
        (TombstoneEntityKind kind) => kind.dbValue == value,
        orElse: () => TombstoneEntityKind.entry,
      );
}

/// How long a tombstone waits before the purge job may hard-delete: 30
/// days, the owner's choice of 2026-12-30 (ADR 0012). A phone that is
/// offline for longer is safe all the same: no copy goes from the cloud
/// before that phone has confirmed the deletion (§9.8).
const Duration tombstoneTtl = Duration(days: 30);

/// Something a phone deleted, named the way every phone names it.
typedef DeletedEntity = ({TombstoneEntityKind kind, String id});

final class Tombstone {
  const Tombstone({
    required this.entityKind,
    required this.entityId,
    required this.deletedHlc,
    required this.originDevice,
    required this.purgeAfter,
  });

  /// Convenience constructor: purge after [deletedAt] + [tombstoneTtl].
  factory Tombstone.of({
    required TombstoneEntityKind entityKind,
    required String entityId,
    required Hlc deletedHlc,
    required DeviceId originDevice,
    required DateTime deletedAt,
  }) => Tombstone(
    entityKind: entityKind,
    entityId: entityId,
    deletedHlc: deletedHlc,
    originDevice: originDevice,
    purgeAfter: deletedAt.add(tombstoneTtl),
  );

  final TombstoneEntityKind entityKind;
  final String entityId;
  final Hlc deletedHlc;
  final DeviceId originDevice;

  /// `deletedAt + TOMBSTONE_TTL`.
  final DateTime purgeAfter;

  DeletedEntity get entity => (kind: entityKind, id: entityId);
}
