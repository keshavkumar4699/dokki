/// Putting an item in a place of a form kit, and taking it out again
/// (2026-12-28). Only the user does either; see [KitMark].
library;

import 'package:vault_domain/vault_domain.dart';

import '../context/vault_context.dart';
import '../entries/entry_details.dart';
import '../error_boundary.dart';
import 'form_kit.dart';

/// In all of these, `person` is whose kit it is — the user's own for
/// `null` — and `own` are the folders that are the user's.
final class KitPlaces {
  const KitPlaces({required this.context, required this.entries});

  final VaultContext context;
  final EntryRepository entries;

  /// The tag that puts an item filed in [folder] into [slot]: for one that
  /// is only just being made. [clear] the place of the others afterwards.
  String tagFor(
    KitSlot slot, {
    FolderId? person,
    FolderId? folder,
    Set<FolderId> own = const {},
  }) => KitMark(
    slot: slot,
    at: context.now(),
    person: ownerOf(person, own),
    folder: ownerOf(folder, own),
  ).tag;

  /// Puts item [id] into [slot]. What was there leaves it, and does not
  /// come back by itself when [id] is taken out or deleted.
  Future<Result<void, VaultFailure>> put(
    EntryId id,
    KitSlot slot, {
    FolderId? person,
    Set<FolderId> own = const {},
  }) => guardUseCase(() async {
    final found = await entries.findEntry(id);
    return found.asyncFlatMap((entry) async {
      final put = await _write(id, [
        ..._without(entry.tags, slot, person, own),
        tagFor(slot, person: person, folder: entry.folderId, own: own),
      ]);
      return put.asyncFlatMap(
        (_) => clear(slot, person: person, own: own, except: id),
      );
    });
  });

  /// Whatever is in [slot] leaves it — but not [except]. The items stay
  /// in the vault.
  Future<Result<void, VaultFailure>> clear(
    KitSlot slot, {
    FolderId? person,
    Set<FolderId> own = const {},
    EntryId? except,
  }) => guardUseCase(() async {
    final all = await entries.listEntries();
    return all.asyncFlatMap((list) async {
      for (final entry in list) {
        final kept = _without(entry.tags, slot, person, own);
        if (entry.id == except || kept.length == entry.tags.length) {
          continue;
        }
        if (await _write(entry.id, kept) case Err(:final error)) {
          return Err(error);
        }
      }
      return const Ok(null);
    });
  });

  Future<Result<void, VaultFailure>> _write(EntryId id, List<String> tags) =>
      UpdateEntryDetailsUseCase(
        context: context,
        entries: entries,
      ).execute(id, tags: tags).map((_) {});

  /// [tags] without what puts an item in [slot] of [person]'s kit.
  static List<String> _without(
    List<String> tags,
    KitSlot slot,
    FolderId? person,
    Set<FolderId> own,
  ) {
    bool fills(KitMark? mark) =>
        mark != null &&
        mark.slot == slot &&
        ownerOf(mark.person, own) == ownerOf(person, own);
    return [
      for (final tag in tags)
        if (!fills(KitMark.parse(tag))) tag,
    ];
  }
}
