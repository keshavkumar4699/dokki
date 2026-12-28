/// Search finds an item the way people write it (2026-12-22): by name,
/// kind, place in the kit or tag, by whose it is, and whatever the
/// spelling or the order of the words.
library;

import 'package:dokki/core_ui/search_query.dart';
import 'package:dokki/features/vault_list/entry_search.dart';
import 'package:dokki/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'support/fakes.dart';
import 'support/test_graph.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  Future<VaultEntrySummary> item(
    String title,
    EntryType type, {
    List<String> tags = const [],
  }) async {
    final g = TestGraph(unlocked: true);
    unwrap(
      await g.graph.createEntry.execute(
        CreateEntryCommand(
          type: type,
          title: title,
          tags: tags,
          source: sourceOf(400, 300),
        ),
      ),
    );
    return (await g.graph.queries.watchEntries().first).okOrNull!.single;
  }

  bool matches(
    VaultEntrySummary entry,
    String typed, {
    AppLocalizations? l,
    Folder? whose,
  }) => SearchQuery(typed).matches(wordsOf(l ?? en, entry, whose: whose));

  Matcher finds(List<String> queries) => isA<VaultEntrySummary>().having(
    (entry) => [
      for (final query in queries)
        if (!matches(entry, query)) query,
    ],
    'does not answer to',
    isEmpty,
  );

  test('every way people spell it', () async {
    final aadhaar = await item('Aadhaar', EntryType.id);
    expect(aadhaar, finds(['aadhaar', 'aadhar', 'adhaar', 'adhar', 'id']));
    final marks = await item('10th marksheet', EntryType.document);
    expect(marks, finds(['10th', 'mark sheet', 'mark-sheet', 'marksheet']));
    final book = await item('Bank passbook', EntryType.document);
    expect(book, finds(['pass book', 'bankpassbook', 'documents']));
  });

  test('what it is, whatever it is called', () async {
    final photo = await item('IMG 2041', EntryType.photo);
    expect(photo, finds(['photo', 'photos', 'passport', '2041']));
    final paper = await item('Scan 3', EntryType.document, tags: ['12th']);
    expect(paper, finds(['12th', '12th marksheet']));
  });

  test('and nothing else', () async {
    final photo = await item('Asha', EntryType.photo);
    for (final query in ['aadhaar', 'zzz', 'signature', '10th']) {
      expect(matches(photo, query), isFalse, reason: query);
    }
    // Digits stay what they are: 11 is not 1.
    final tenth = await item('Class 1 report', EntryType.document);
    expect(matches(tenth, '11'), isFalse);
    // One letter is looked for as it is, not as a spelling.
    expect(matches(photo, 'x'), isFalse);
    expect(matches(photo, ' '), isFalse);
    // Nor is the end of one word and the beginning of the next a word.
    final keya = await item('Keya Sharma', EntryType.document);
    expect(matches(keya, 'as'), isFalse);
    expect(matches(keya, 'keyasha'), isTrue);
    expect(matches(keya, 'harma'), isTrue);
  });

  test('whose it is, in any order and with half the words', () async {
    final pan = await item('PAN card', EntryType.id);
    final asha = unwrap(
      await TestGraph(
        unlocked: true,
      ).graph.folders.create(name: 'Asha Rao', relation: 'Mother'),
    );
    for (final query in ['asha', 'asha pan', 'pan asha', 'mother pan']) {
      expect(matches(pan, query, whose: asha), isTrue, reason: query);
    }
    expect(matches(pan, 'asha passport', whose: asha), isFalse);
    expect(matches(pan, 'asha'), isFalse);
  });

  test('what is called most like it comes first', () async {
    final g = TestGraph(unlocked: true);
    for (final title in ['Lease PAN copy', 'Company deed', 'PAN card']) {
      unwrap(
        await g.graph.createEntry.execute(
          CreateEntryCommand(
            type: EntryType.document,
            title: title,
            tags: title.startsWith('Company') ? const ['pan'] : const [],
            source: sourceOf(400, 300),
          ),
        ),
      );
    }
    final entries = (await g.graph.queries.watchEntries().first).okOrNull!;
    expect(
      [
        for (final e in searchEntries(
          en,
          SearchQuery('pan'),
          entries,
          people: const {},
        ))
          e.title,
      ],
      ['PAN card', 'Lease PAN copy', 'Company deed'],
    );
  });

  test('other scripts are matched as written', () async {
    final hi = lookupAppLocalizations(const Locale('hi'));
    final sign = await item('आशा के हस्ताक्षर', EntryType.signature);
    expect(matches(sign, 'हस्ताक्षर', l: hi), isTrue);
    expect(matches(sign, 'आशाके', l: hi), isTrue);
    expect(matches(sign, 'फ़ोटो', l: hi), isFalse);
    // The English words work in every language.
    expect(matches(sign, 'signature', l: hi), isTrue);
  });
}
