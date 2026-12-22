/// The app's few short sounds, and whether the user wants them
/// (2026-12-22).
///
/// The switch is kept outside the vault, like the language: the first
/// sound is the vault opening, before the database could be read.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'error_boundary.dart';

/// When dokki makes a sound. The files, and "silent when the phone is",
/// live in `platform_android`.
enum DokkiSound {
  /// The vault opened.
  open,

  /// A shot was taken.
  snap,

  /// Something the user asked for is done: saved, downloaded, shared.
  done,

  /// A place in the form kit was filled.
  ready,
}

abstract interface class SoundPlayer {
  /// Loads the files, so the first sound starts with its tap.
  void prepare();

  void play(DokkiSound sound);
}

/// Hosts without the platform plugin, and tests.
final class SilentSounds implements SoundPlayer {
  const SilentSounds();

  @override
  void prepare() {}

  @override
  void play(DokkiSound sound) {}
}

/// The switch in Settings: a file that is only there when sounds are off.
final class SoundPreference {
  SoundPreference._(this._file);

  final File _file;

  static Future<SoundPreference> open() async {
    final support = await getApplicationSupportDirectory();
    return SoundPreference._(File(p.join(support.path, 'sounds_off')));
  }

  Future<bool> isOn() async => await readFileQuietly(_file) == null;

  /// False if the disk refused — the choice still holds for this run.
  Future<bool> write({required bool on}) =>
      writeFileQuietly(_file, on ? null : 'off');
}
