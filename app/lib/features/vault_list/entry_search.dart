/// Finding an item by what the user calls it: its name, what it is
/// ("signature", "10th") or whose it is.
library;

import 'package:flutter/widgets.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../core_ui/search_query.dart';
import '../../core_ui/tokens.dart';
import '../../l10n/l10n.dart';
import '../kit/kit_copy.dart';

/// The words of the app's language, and the English ones: "photo" is typed
/// in every language.
List<AppLocalizations> searchLanguages(AppLocalizations l) => [
  l,
  if (!l.localeName.startsWith('en'))
    lookupAppLocalizations(const Locale('en')),
];

/// What [entry] answers to; [whose] is the person it is filed under.
List<String> wordsOf(
  AppLocalizations l,
  VaultEntrySummary entry, {
  Folder? whose,
}) => [
  entry.title ?? '',
  for (final words in searchLanguages(l)) ...[
    EntryTypeStyle.of(entry.type).label(words),
    EntryTypeStyle.of(entry.type).pluralLabel(words),
    ?KitSlot.of(entry)?.label(words),
  ],
  ...visibleTags(entry.tags),
  if (whose != null) ...wordsOfPerson(whose),
];

/// What a person answers to: their name, and what they are to the user.
List<String> wordsOfPerson(Folder person) => [person.name, ?person.relation];

/// The items that answer [query], those called most like it first; within
/// that, in the order they came.
List<VaultEntrySummary> searchEntries(
  AppLocalizations l,
  SearchQuery query,
  Iterable<VaultEntrySummary> entries, {
  required Map<FolderId, Folder> people,
}) => _nearestFirst(query, [
  for (final entry in entries)
    if (query.matches(wordsOf(l, entry, whose: people[entry.folderId]))) entry,
], (entry) => entry.title ?? '');

/// The people who answer [query], in the same order of things.
List<Folder> searchPeople(SearchQuery query, Iterable<Folder> people) =>
    _nearestFirst(query, [
      for (final person in people)
        if (query.matches(wordsOfPerson(person))) person,
    ], (person) => person.name);

List<T> _nearestFirst<T>(
  SearchQuery query,
  List<T> found,
  String Function(T) nameOf,
) {
  final rows = [
    for (final (i, one) in found.indexed)
      (far: query.distanceTo(nameOf(one)), i: i, one: one),
  ]..sort((a, b) => a.far != b.far ? a.far - b.far : a.i - b.i);
  return [for (final row in rows) row.one];
}
