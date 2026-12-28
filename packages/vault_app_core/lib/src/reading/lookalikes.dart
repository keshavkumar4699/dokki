/// Signs a camera and a reader take for each other, and searching text
/// that may have a few of them wrong.
library;

import 'dart:math' as math;

const _asDigit = {
  'O': '0', 'o': '0', 'Q': '0', 'D': '0', //
  'I': '1', 'l': '1', '|': '1', 'i': '1', '!': '1',
  'Z': '2', 'z': '2',
  'S': '5', 's': '5', r'$': '5',
  'G': '6', 'b': '6',
  'B': '8',
};

const _asLetter = {
  '0': 'O', '1': 'I', '2': 'Z', '5': 'S', '6': 'G', '8': 'B', //
};

/// The digit [sign] is, or looks like where only a digit can be.
String? digitFor(String sign) =>
    isDigit(sign.codeUnitAt(0)) ? sign : _asDigit[sign];

/// The capital letter [sign] is, or looks like where only a letter can be.
String? letterFor(String sign) {
  final code = sign.toUpperCase().codeUnitAt(0);
  return isLetter(code) ? sign.toUpperCase() : _asLetter[sign];
}

bool isDigit(int code) => code >= 0x30 && code <= 0x39;

bool isLetter(int code) =>
    (code >= 0x41 && code <= 0x5A) || (code >= 0x61 && code <= 0x7A);

/// [text] in capitals, digits among letters read as the letters they look
/// like, everything else gone: "D0B : " is DOB.
String bareWords(String text) {
  final out = StringBuffer();
  for (var i = 0; i < text.length; i++) {
    final code = text.codeUnitAt(i);
    if (isLetter(code)) {
      out.write(text[i].toUpperCase());
    } else if (isDigit(code)) {
      final beside =
          (i > 0 && isLetter(text.codeUnitAt(i - 1))) ||
          (i + 1 < text.length && isLetter(text.codeUnitAt(i + 1)));
      if (beside && _asLetter.containsKey(text[i])) {
        out.write(_asLetter[text[i]]);
      }
    }
  }
  return out.toString();
}

/// How many letters have to be put in, taken out or changed to make [b] of
/// [a].
int changes(String a, String b) {
  final row = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 0; i < a.length; i++) {
    var corner = row[0]++;
    for (var j = 1; j <= b.length; j++) {
      final change = corner + (a.codeUnitAt(i) == b.codeUnitAt(j - 1) ? 0 : 1);
      corner = row[j];
      row[j] = math.min(change, math.min(row[j], row[j - 1]) + 1);
    }
  }
  return row.last;
}

/// Whether [text] contains [words], one sign in seven being allowed to be
/// wrong, missing or too many. Both without spaces ([bareWords]).
bool says(String text, String words) => Wording._(text, null).says(words);

/// A text to look for phrases in, across its lines; a phrase begins where
/// a word does.
final class Wording {
  factory Wording(Iterable<String> lines) {
    final letters = StringBuffer();
    final starts = <int>{};
    for (final word in lines.expand((line) => line.split(_notInWords))) {
      final bare = bareWords(word);
      if (bare.isNotEmpty) {
        starts.add(letters.length);
        letters.write(bare);
      }
    }
    return Wording._(letters.toString(), starts);
  }

  const Wording._(this._letters, this._starts);

  static final _notInWords = RegExp("[^A-Za-z0-9'’.]+");

  /// In capitals and without spaces.
  final String _letters;

  /// Where words begin; `null`: anywhere.
  final Set<int>? _starts;

  bool _startsAt(int i) => _starts?.contains(i) ?? true;

  bool says(String words) {
    for (
      var i = _letters.indexOf(words);
      i >= 0;
      i = _letters.indexOf(words, i + 1)
    ) {
      if (_startsAt(i)) {
        return true;
      }
    }
    final errors = words.length ~/ 7;
    if (errors == 0 || _letters.length < words.length - errors) {
      return false;
    }
    // The fewest changes that make [words] from any part of the text that
    // begins where it may.
    final never = words.length + 1;
    final row = List<int>.generate(never, (i) => _startsAt(0) ? i : never);
    for (var t = 0; t < _letters.length; t++) {
      var corner = row[0];
      row[0] = _startsAt(t + 1) ? 0 : never;
      for (var w = 1; w <= words.length; w++) {
        final change =
            corner +
            (_letters.codeUnitAt(t) == words.codeUnitAt(w - 1) ? 0 : 1);
        corner = row[w];
        row[w] = math.min(change, math.min(row[w], row[w - 1]) + 1);
      }
      if (row[words.length] <= errors) {
        return true;
      }
    }
    return false;
  }
}

/// The check digit of Aadhaar numbers and virtual IDs (Verhoeff): one wrong
/// digit, or two that changed places, never pass.
bool verhoeff(String digits) {
  var check = 0;
  for (var i = 0; i < digits.length; i++) {
    final digit = digits.codeUnitAt(digits.length - 1 - i) - 0x30;
    check = _times[check][_moved[i % 8][digit]];
  }
  return digits.isNotEmpty && check == 0;
}

const _times = [
  [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
  [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
  [2, 3, 4, 0, 1, 7, 8, 9, 5, 6],
  [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
  [4, 0, 1, 2, 3, 9, 5, 6, 7, 8],
  [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
  [6, 5, 9, 8, 7, 1, 0, 4, 3, 2],
  [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
  [8, 7, 6, 5, 9, 3, 2, 1, 0, 4],
  [9, 8, 7, 6, 5, 4, 3, 2, 1, 0],
];

const _moved = [
  [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
  [1, 5, 7, 6, 2, 8, 3, 0, 9, 4],
  [5, 8, 0, 3, 7, 9, 6, 1, 4, 2],
  [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
  [9, 4, 5, 3, 1, 2, 6, 8, 7, 0],
  [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
  [2, 7, 9, 3, 8, 0, 6, 4, 1, 5],
  [7, 0, 4, 6, 9, 1, 3, 2, 5, 8],
];
