/// What a file is called once it has left the vault: the name the user
/// gave the item, made fit for a file system.
library;

import 'dart:convert';

import 'package:dokki/bootstrap/share_names.dart';
import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<String> stems(List<String?> titles) =>
      fileStems(titles, fallback: 'dokki');

  test('the user’s own words, in any script', () {
    expect(stems(['Asha - PAN card']), ['Asha - PAN card']);
    expect(stems(['पासपोर्ट फ़ोटो']), ['पासपोर्ट फ़ोटो']);
  });

  test('without what a file name cannot hold', () {
    expect(stems(['10th / 12th: "marks"?']), ['10th 12th marks']);
    expect(stems(['..hidden.. ']), ['hidden']);
    expect(stems(['two\nlines']), ['two lines']);
  });

  test('a name nobody gave, or one with nothing usable in it', () {
    expect(stems([null]), ['dokki']);
    expect(stems(['  ']), ['dokki']);
    expect(stems(['///']), ['dokki']);
  });

  test('files that would share a name are numbered, whatever the case', () {
    expect(stems(['Aadhaar', 'PAN', 'aadhaar']), [
      'Aadhaar 1',
      'PAN',
      'aadhaar 2',
    ]);
    expect(stems([null, null]), ['dokki 1', 'dokki 2']);
  });

  test('a long name is cut between letters and fits a file system', () {
    for (final letter in ['a', 'क्षि', '👨‍👩‍👧‍👦', 'స్త్రీ']) {
      final stem = stems([letter * 90]).single;
      expect(stem.characters.toSet(), {letter}, reason: letter);
      expect(
        utf8.encode('$stem 12.jpg').length,
        lessThanOrEqualTo(255),
        reason: letter,
      );
    }
  });
}
