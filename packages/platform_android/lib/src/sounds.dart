/// The app's few short sounds: `dokki/vault_sounds`.
library;

import 'package:flutter/services.dart';

import 'error_boundary.dart';

final class NativeSounds {
  const NativeSounds();

  static const MethodChannel _channel = MethodChannel('dokki/vault_sounds');

  /// Loads the sound files, so the first one starts with its tap.
  Future<void> prepare() =>
      guardChannel(() => _channel.invokeMethod<void>('prepare'));

  /// Plays `open`, `snap`, `done` or `ready`. False when nothing will be
  /// heard: the phone is on silent or vibrate, or in a call.
  Future<bool> play(String name) async {
    final heard = await guardChannel(
      () => _channel.invokeMethod<bool>('play', {'name': name}),
    );
    return heard ?? false;
  }
}
