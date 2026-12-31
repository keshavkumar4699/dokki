/// The names files leave the vault under: what the user called the item.
library;

import 'package:flutter/widgets.dart' show StringCharacters;

/// One file stem per title, in order. A name nobody gave falls back to
/// [fallback]; files that would share a name are numbered ("Aadhaar 1",
/// "Aadhaar 2"), without regard to case — the phone's Download folder has
/// none.
List<String> fileStems(List<String?> titles, {required String fallback}) {
  final stems = [for (final title in titles) _stem(title) ?? fallback];
  final total = <String, int>{};
  for (final stem in stems) {
    total.update(stem.toLowerCase(), (n) => n + 1, ifAbsent: () => 1);
  }
  final seen = <String, int>{};
  return [
    for (final stem in stems)
      if (total[stem.toLowerCase()] == 1)
        stem
      else
        '$stem ${seen.update(stem.toLowerCase(), (n) => n + 1, ifAbsent: () => 1)}',
  ];
}

/// [title] minus what a file name cannot hold, kept short; `null` when
/// nothing usable is left. Cut between whole letters: half an emoji or a
/// Hindi letter without its vowel sign is not the name the user gave.
String? _stem(String? title) {
  final cleaned = (title ?? '')
      .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F\x7F]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(RegExp(r'^[. ]+|[. ]+$'), '');
  if (cleaned.isEmpty) {
    return null;
  }
  // 60 letters, and no more bytes than a file name may have (255 with the
  // number and the extension): an Indian letter can take a dozen.
  final kept = StringBuffer();
  var units = 0;
  for (final letter in cleaned.characters.take(60)) {
    units += letter.length;
    if (units > 75) {
      break;
    }
    kept.write(letter);
  }
  return kept.toString().trimRight();
}
