/// When the cloud's copy of a deleted file may go (§9.8, M14).
///
/// Deleting a file that another phone still needs cannot be undone, and
/// waiting costs nothing but space. So a file goes only when every phone
/// has said in its own log that the item is deleted there too, and only
/// when this phone is sure that it has read all of those logs. Every
/// unclear case keeps the file.
library;

import '../ids.dart';
import '../ports/sync_state_repository.dart';
import 'tombstone.dart';

/// A file of an item this phone has purged, which the cloud may still hold.
final class RemoteGarbage {
  const RemoteGarbage({
    required this.blobId,
    required this.assetId,
    required this.entryId,
    required this.confirmedBy,
    this.remoteId,
  });

  final BlobId blobId;

  /// The page the file belonged to, and the document of that page, if this
  /// phone ever knew it.
  final AssetId assetId;
  final EntryId? entryId;

  /// The file's id in the cloud, if this phone ever learned it.
  final String? remoteId;

  /// The phones whose logs say that the page, or the whole document, is
  /// deleted there too: because they deleted it, or because they
  /// acknowledged that another phone did.
  final Set<DeviceId> confirmedBy;
}

/// What this phone knows about the other phones at the end of a cycle that
/// ran through without a failure.
final class SharedLogView {
  SharedLogView({
    required this.self,
    required this.devices,
    required this.segments,
    required this.listedSegmentNames,
    this.unsentDeletions = const {},
  });

  final DeviceId self;

  /// Every phone this one has ever heard of.
  final List<DeviceRecord> devices;

  /// Every sealed log segment this phone holds, its own and the others'.
  final List<LogSegmentRecord> segments;

  /// The names of all log segments the cloud listed in this very cycle.
  final Set<String> listedSegmentNames;

  /// Deletions made here that are not in the cloud's log yet. Their files
  /// stay: a phone restored from that log would still show the item.
  final Set<DeletedEntity> unsentDeletions;

  /// The phones that have a say. One that is gone for good is left out
  /// only after the user removed it from the backup.
  late final Set<DeviceId> others = {
    for (final device in devices)
      if (device.id != self && !device.isForgotten) device.id,
  };

  /// Whether nothing that another phone has written can be missing here.
  ///
  /// The listing must name exactly the segments this phone holds: one more
  /// is a phone or an edit it does not know yet, one less is a cloud that
  /// is not the one it thinks. All of them must be replayed. And each
  /// phone's numbers must run from 1 without a gap, because a missing
  /// segment may be the one in which that phone still used a file.
  late final bool isComplete = _readEverything();

  bool _readEverything() {
    final held = {for (final segment in segments) segment.remoteName};
    if (held.length != listedSegmentNames.length ||
        !held.containsAll(listedSegmentNames)) {
      return false;
    }
    final numbers = {for (final device in others) device: <int>{}};
    for (final segment in segments) {
      final seqs = numbers[segment.deviceId];
      if (seqs == null) {
        continue; // this phone itself, or one that has no say any more
      }
      if (segment.appliedAt == null) {
        return false;
      }
      seqs.add(segment.seq);
    }
    return numbers.values.every(
      (seqs) => [
        for (var seq = 1; seq <= seqs.length; seq++) seq,
      ].every(seqs.contains),
    );
  }

  /// Whether every phone has let go of [garbage].
  bool mayDelete(RemoteGarbage garbage) =>
      isComplete &&
      garbage.confirmedBy.containsAll(others) &&
      !unsentDeletions.any(
        (deleted) => switch (deleted.kind) {
          TombstoneEntityKind.entry => deleted.id == garbage.entryId,
          TombstoneEntityKind.asset => deleted.id == garbage.assetId,
          TombstoneEntityKind.version || TombstoneEntityKind.export => false,
        },
      );
}
