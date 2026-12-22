/// The name a new entry gets before the user names it: "Untitled photo",
/// then "Untitled photo 2", "Untitled photo 3"… — the base name in the
/// app's language, numbered past whatever the vault already holds.
library;

/// [base] itself when no title in [existing] is it, otherwise `base n`
/// for the smallest free n ≥ 2. Titles compare trimmed and
/// case-insensitively, so a renamed "untitled photo" still counts.
String nextUntitledTitle(String base, Iterable<String?> existing) {
  String key(String s) => s.trim().toLowerCase();
  final taken = {
    for (final title in existing)
      if (title != null && title.trim().isNotEmpty) key(title),
  };
  if (!taken.contains(key(base))) {
    return base;
  }
  for (var n = 2; ; n++) {
    final candidate = '$base $n';
    if (!taken.contains(key(candidate))) {
      return candidate;
    }
  }
}
