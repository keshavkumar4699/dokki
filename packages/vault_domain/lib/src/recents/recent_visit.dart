/// What this phone opened lately: an entry or a person's folder, and when.
/// Local to the device — it is how this person uses this phone, so it is
/// never written to the op log or synced.
library;

import '../ids.dart';

enum RecentKind { entry, folder }

final class RecentVisit {
  const RecentVisit({required this.kind, required this.id, required this.at});

  final RecentKind kind;

  /// An [EntryId] or a [FolderId], by [kind].
  final String id;
  final DateTime at;

  @override
  bool operator ==(Object other) =>
      other is RecentVisit &&
      other.kind == kind &&
      other.id == id &&
      other.at == at;

  @override
  int get hashCode => Object.hash(kind, id, at);
}
