/// Playing the app's sounds, and the switch for them, as Riverpod state.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../bootstrap/providers.dart';
import '../bootstrap/sounds.dart';

export '../bootstrap/sounds.dart' show DokkiSound;

/// Overridden in `main()` with the opened preference file. Null in tests
/// and when the file could not be opened: the choice then lasts for the
/// run.
final soundPreferenceProvider = Provider<SoundPreference?>((_) => null);

/// Read from disk before `runApp`. Overridden in `main()`.
final initialSoundsOnProvider = Provider<bool>((_) => true);

/// Whether dokki makes sounds (Settings).
final soundsOnProvider = StateNotifierProvider<SoundSwitch, bool>(
  (ref) => SoundSwitch(
    ref.watch(soundPreferenceProvider),
    on: ref.watch(initialSoundsOnProvider),
  ),
);

final class SoundSwitch extends StateNotifier<bool> {
  SoundSwitch(this._store, {required bool on}) : super(on);

  final SoundPreference? _store;

  Future<void> set({required bool on}) async {
    state = on;
    await _store?.write(on: on);
  }
}

/// Plays [sound] if sounds are on; the phone's own silent mode is
/// respected further down.
void playSound(BuildContext context, DokkiSound sound) {
  final container = ProviderScope.containerOf(context, listen: false);
  if (container.read(soundsOnProvider)) {
    container.read(appBootProvider).sounds.play(sound);
  }
}
