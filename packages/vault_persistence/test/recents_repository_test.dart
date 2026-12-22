/// The phone's recent visits in `app_meta`: newest first, one per item,
/// bounded, cleared on request — and never in the op log.
library;

import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';
import 'package:vault_persistence/vault_persistence.dart';

import 'support/fixtures.dart';

void main() {
  late AppDatabase db;
  late RecentsRepositoryImpl recents;

  setUp(() async {
    db = await openTestDb();
    recents = RecentsRepositoryImpl(db, limit: 3);
  });

  tearDown(() => db.close());

  RecentVisit visit(RecentKind kind, String id, int minute) => RecentVisit(
    kind: kind,
    id: id,
    at: DateTime.utc(2026, 10, 16, 9, minute),
  );

  test('newest first, one per item, the oldest falling off', () async {
    for (final v in [
      visit(RecentKind.entry, 'e1', 1),
      visit(RecentKind.folder, 'f1', 2),
      visit(RecentKind.entry, 'e2', 3),
      // A second look moves e1 to the front instead of adding it again.
      visit(RecentKind.entry, 'e1', 4),
      visit(RecentKind.entry, 'e3', 5),
    ]) {
      unwrap(await recents.recordVisit(v));
    }
    final list = unwrap(await recents.watchRecents().first);
    expect([for (final v in list) v.id], ['e3', 'e1', 'e2']);
    expect(list[1].at, DateTime.utc(2026, 10, 16, 9, 4));
    // Same id, other kind: a different item.
    unwrap(await recents.recordVisit(visit(RecentKind.folder, 'e3', 6)));
    final after = unwrap(await recents.watchRecents().first);
    expect(
      [for (final v in after) (v.kind, v.id)],
      [
        (RecentKind.folder, 'e3'),
        (RecentKind.entry, 'e3'),
        (RecentKind.entry, 'e1'),
      ],
    );
  });

  test('cleared, and never queued for sync', () async {
    unwrap(await recents.recordVisit(visit(RecentKind.entry, 'e1', 1)));
    expect(await db.select(db.syncLogOps).get(), isEmpty);
    expect(await db.select(db.syncQueue).get(), isEmpty);
    unwrap(await recents.clearRecents());
    expect(unwrap(await recents.watchRecents().first), isEmpty);
  });
}
