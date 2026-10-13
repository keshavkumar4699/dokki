/// Clipboard with a fuse (§8.5): anything we put on the clipboard is
/// cleared after 30 seconds, so a copied value does not outlive its need.
///
/// The value is flagged sensitive on the way in (Android 13+ then hides
/// it from the clipboard preview and history), and the clear only fires
/// if the clipboard still holds what we put there — the user may have
/// copied something else since, and that is theirs.
library;

import 'dart:async';

import 'package:flutter/services.dart';

/// The platform-specific parts, swappable in tests.
abstract interface class SensitiveClipboard {
  Future<void> copy(String text);

  /// Clears only when the clipboard still holds [text]; true when it did.
  Future<bool> clearIfStill(String text);
}

/// Flutter's clipboard: no sensitive flag, best-effort compare-and-clear.
final class FlutterClipboard implements SensitiveClipboard {
  const FlutterClipboard();

  @override
  Future<void> copy(String text) =>
      Clipboard.setData(ClipboardData(text: text));

  @override
  Future<bool> clearIfStill(String text) async {
    final current = await Clipboard.getData(Clipboard.kTextPlain);
    if (current?.text != text) {
      return false;
    }
    await Clipboard.setData(const ClipboardData(text: ''));
    return true;
  }
}

/// The fuse itself: one pending clear at a time; a second copy re-arms.
final class ClipboardFuse {
  ClipboardFuse(
    this.clipboard, {
    this.clearAfter = const Duration(seconds: 30),
  });

  final SensitiveClipboard clipboard;
  final Duration clearAfter;
  Timer? _pending;

  /// The value the fuse is watching, for tests and for `dispose`.
  String? _armedFor;

  Future<void> copy(String text) async {
    await clipboard.copy(text);
    _pending?.cancel();
    _armedFor = text;
    _pending = Timer(clearAfter, () async {
      _armedFor = null;
      await clipboard.clearIfStill(text);
    });
  }

  bool get armed => _armedFor != null;

  void dispose() {
    _pending?.cancel();
    _pending = null;
    _armedFor = null;
  }
}
