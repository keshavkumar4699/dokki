/// What a picked or shared file's name says about what is in it.
library;

/// The title to suggest for a file called [name] (`10th_marksheet (1).pdf`
/// → `10th marksheet`), or `null` when the name says nothing: a camera's
/// `IMG_20261228_101530`, a messenger's `DOC-20261228-WA0003`.
///
/// Numbers do not come along, years aside. The title is also what the file
/// is called when it leaves dokki, and in the name of an official paper
/// the number is the card's own.
String? titleFromFileName(String? name) {
  if (name == null) {
    return null;
  }
  final words = name
      .split('/')
      .last
      .replaceAll(_ending, '')
      // "(1)": the second download of the same file.
      .replaceAll(_again, ' ')
      .replaceAll(_betweenWords, ' ')
      .split(' ')
      .where((word) => word.isNotEmpty && !_isNumber(word))
      .map((word) => _eAadhaar.hasMatch(word) ? 'Aadhaar' : word)
      .toList();
  if (!words.any((word) => _saysSomething(word.toLowerCase()))) {
    return null;
  }
  final title = words.join(' ');
  final long = title.length > _longest ? title.substring(0, _longest) : title;
  return long[0].toUpperCase() + long.substring(1).trimRight();
}

/// As much as the field for the name takes.
const _longest = 60;

final _ending = RegExp(r'(\.[A-Za-z0-9]{2,5})+$');
final _again = RegExp(r'\s*\(\d+\)');

/// Signs that stand for a space. The hyphen of "e-Aadhaar" does not.
final _betweenWords = RegExp(r'(?<!(?:^|[\s_])[A-Za-z])-+|[\s_+,.]+|%20');

/// What the one downloaded from UIDAI is called; people call it Aadhaar.
final _eAadhaar = RegExp(r'^e-?aadhaar$', caseSensitive: false);

final _year = RegExp(r'^(19|20)\d\d$');
final _digit = RegExp(r'\d');
final _letters = RegExp(r'[\p{L}\p{M}]{3,}', unicode: true);

/// A card's number or a part of it, a date, a running number.
bool _isNumber(String word) {
  final digits = _digit.allMatches(word).length;
  return digits >= 4 && !_year.hasMatch(word) ||
      digits == word.length && !_year.hasMatch(word);
}

bool _saysSomething(String word) =>
    _letters.hasMatch(word) && !_empty.contains(word);

/// What cameras, messengers and scanners call everything.
const _empty = {
  'adobe',
  'camera',
  'camscanner',
  'capture',
  'compressed',
  'copy',
  'cropped',
  'dcim',
  'doc',
  'document',
  'download',
  'dsc',
  'edited',
  'file',
  'final',
  'image',
  'images',
  'img',
  'new',
  'output',
  'page',
  'pdf',
  'photo',
  'pic',
  'picker',
  'picture',
  'pxl',
  'scaled',
  'scan',
  'scanned',
  'scanner',
  'screenshot',
  'signed',
  'snapseed',
  'unsigned',
  'untitled',
  'whatsapp',
};
