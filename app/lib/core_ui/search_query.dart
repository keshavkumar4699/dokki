/// What the user typed into a search bar, held against words: however a
/// word is spelt, and in whatever order they come.
library;

final class SearchQuery {
  SearchQuery(String typed) : this._(typed.trim().toLowerCase());

  SearchQuery._(this._whole)
    : _words = _whole.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

  final String _whole;
  final List<String> _words;

  bool get isEmpty => _whole.isEmpty;

  /// Whether [fields] answer it: all of it stands in one of them — or each
  /// of its words does in any of them, so that "asha pan" is Asha's PAN
  /// card.
  bool matches(Iterable<String> fields) {
    if (isEmpty) {
      return false;
    }
    final texts = [for (final field in fields) field.toLowerCase()];
    bool anywhere(String asked) =>
        texts.any((text) => text.contains(asked) || _soundsLikeIn(text, asked));
    return anywhere(_whole) || _words.length > 1 && _words.every(anywhere);
  }

  /// How near [name] comes to it, nearest first: it begins like that, it
  /// has it somewhere, it does not.
  int distanceTo(String name) {
    final lower = name.toLowerCase();
    return lower.startsWith(_whole)
        ? 0
        : matches([name])
        ? 1
        : 2;
  }

  /// Whether [text] has [asked] in another spelling: "aadhar" and "adhaar"
  /// for "aadhaar", "mark sheet" for "marksheet", "bankpassbook" for "bank
  /// passbook". What runs over the end of a word has to begin with one:
  /// "as" is not in "keya sharma".
  static bool _soundsLikeIn(String text, String asked) {
    final wanted = _plain(asked.replaceAll(_gaps, ''));
    // One letter is no spelling: it would be in nearly everything.
    if (wanted.length < 2) {
      return false;
    }
    final joined = StringBuffer();
    final starts = <int>{};
    for (final word in text.split(_gaps)) {
      starts.add(joined.length);
      joined.write(_plain(word));
    }
    final all = joined.toString();
    for (
      var at = all.indexOf(wanted);
      at >= 0;
      at = all.indexOf(wanted, at + 1)
    ) {
      final end = at + wanted.length;
      if (starts.contains(at) || !starts.any((s) => s > at && s < end)) {
        return true;
      }
    }
    return false;
  }

  static final _gaps = RegExp(r'[\s._-]+');

  /// What the spellings of a word have in common: no letter twice in a row.
  static String _plain(String word) =>
      word.replaceAllMapped(RegExp(r'([a-z])\1+'), (match) => match[1]!);
}
