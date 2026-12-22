/// Platform security controls (§8.5): `dokki/vault_security`.
library;

import 'dart:async';

import 'package:flutter/services.dart';

import 'error_boundary.dart';

final class NativeSecurity {
  const NativeSecurity();

  static const MethodChannel _channel = MethodChannel('dokki/vault_security');

  static final StreamController<void> _phoneLocked =
      StreamController<void>.broadcast(onListen: _listen);

  static void _listen() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'phoneLocked') {
        _phoneLocked.add(null);
      }
      return null;
    });
  }

  /// Fires when the phone's own lock comes on — not merely when the screen
  /// goes dark (2026-12-22). Kotlin has already zeroed the keys by then;
  /// the listener closes the vault and shows the lock.
  Stream<void> get phoneLockedEvents => _phoneLocked.stream;

  /// `FLAG_SECURE` on the vault activity plus
  /// `setRecentsScreenshotEnabled(false)` on API 33+. Applied ALWAYS, not
  /// conditionally (§8.5).
  Future<void> applySecureWindow() =>
      guardChannel(() => _channel.invokeMethod<void>('applySecureWindow'));

  /// Whether a secure device lock (PIN/pattern/password) is set. The app
  /// refuses to create a vault without one (§8.3).
  Future<bool> hasDeviceLock() async {
    final result = await guardChannel(
      () => _channel.invokeMethod<bool>('hasDeviceLock'),
    );
    return result ?? false;
  }

  /// Opens one of the phone's own settings pages — `security` (screen
  /// lock), `storage`, or `app` (this app's permissions) — falling back to
  /// the main Settings screen. False when nothing could open.
  Future<bool> openSystemSettings(String page) async {
    final opened = await guardChannel(
      () => _channel.invokeMethod<bool>('openSystemSettings', {'page': page}),
    );
    return opened ?? false;
  }

  /// Free bytes on the vault's filesystem (§7.6); -1 when unmeasurable.
  Future<int> freeDiskSpace() async {
    final result = await guardChannel(
      () => _channel.invokeMethod<int>('freeDiskSpace'),
    );
    return result ?? -1;
  }

  /// Puts [text] on the clipboard flagged sensitive (Android 13+ hides it
  /// from the clipboard preview and history). The caller schedules the
  /// clear (§8.5).
  Future<void> copySensitive(String text) => guardChannel(
    () => _channel.invokeMethod<void>('copySensitive', {'text': text}),
  );

  /// Clears the clipboard if it still holds [text]. True when it did.
  Future<bool> clearClipboardIfMatches(String text) async {
    final cleared = await guardChannel(
      () => _channel.invokeMethod<bool>('clearClipboardIfMatches', {
        'text': text,
      }),
    );
    return cleared ?? false;
  }

  /// Advisory root/debugger/emulator signals (§8.7 T4, Phase 9).
  Future<List<String>> rootSignals() async {
    final result = await guardChannel(
      () => _channel.invokeMethod<Object?>('rootSignals'),
    );
    if (result is List<Object?>) {
      return result.map((Object? s) => s as String).toList(growable: false);
    }
    return const [];
  }
}
