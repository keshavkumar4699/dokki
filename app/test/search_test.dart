/// Search finds an item the way people write it (2026-12-22): by name,
/// kind, place in the kit or tag, and whatever the spelling.
library;

import 'package:dokki/features/vault_list/search_screen.dart';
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

  Matcher finds(List<String> queries) => isA<VaultEntrySummary>().having(
    (entry) => [
      for (final query in queries)
        if (!entryMatches(en, entry, query)) query,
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
      expect(entryMatches(en, photo, query), isFalse, reason: query);
    }
    // Digits stay what they are: 11 is not 1.
    final tenth = await item('Class 1 report', EntryType.document);
    expect(entryMatches(en, tenth, '11'), isFalse);
  });

  test('other scripts are matched as written', () async {
    final hi = lookupAppLocalizations(const Locale('hi'));
    final sign = await item('आशा के हस्ताक्षर', EntryType.signature);
    expect(entryMatches(hi, sign, 'हस्ताक्षर'), isTrue);
    expect(entryMatches(hi, sign, 'आशाके'), isTrue);
    expect(entryMatches(hi, sign, 'फ़ोटो'), isFalse);
  });
}
