/// Items in a form kit, for tests that need one filled.
library;

import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'fakes.dart';
import 'test_graph.dart';

/// A new item of the kind [slot] is for, filed under [folderId], and put
/// into [slot] of that person's kit — the user's own for `null`.
Future<VaultEntry> addTo(
  TestGraph g,
  String? title, {
  required KitSlot slot,
  FolderId? folderId,
}) async {
  final entry = unwrap(
    await g.graph.createEntry.execute(
      CreateEntryCommand(
        type: slot.type,
        title: title,
        tags: slot.tags,
        source: sourceOf(700, 900),
        folderId: folderId,
      ),
    ),
  );
  unwrap(await g.graph.kitPlaces.put(entry.id, slot, person: folderId));
  return entry;
}
