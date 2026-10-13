/// The user's language choice, kept outside the vault.
///
/// It has to apply before the vault is unlocked — on the welcome, the PIN
/// pad, the restore flow — so it cannot live in the encrypted database. It
/// is not sensitive either: one language tag in a file in app-private
/// storage, excluded from backup like everything else (§7.1).
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'error_boundary.dart';

final class LanguagePreference {
  LanguagePreference._(this._file);

  final File _file;

  static Future<LanguagePreference> open() async {
    final support = await getApplicationSupportDirectory();
    return LanguagePreference._(File(p.join(support.path, 'language')));
  }

  /// The saved language tag (`hi`, `ta`, …), or null to follow the
  /// phone. An unreadable file is treated as no choice, never as an error:
  /// the worst case is the phone's own language.
  Future<String?> read() async {
    final text = await readFileQuietly(_file);
    final tag = text?.trim();
    return (tag == null || tag.isEmpty) ? null : tag;
  }

  /// Saves [tag], or clears the choice when it is null. False if the disk
  /// refused — the language still changes for this run.
  Future<bool> write(String? tag) => writeFileQuietly(_file, tag);
}
