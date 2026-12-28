/// Clipboard with a fuse (§8.5): anything we put on the clipboard is
/// cleared after 30 seconds, so a copied value does not outlive its need.
/// A number copied off a paper gets longer (2026-12-28): it is on its way
/// into a form in another app, and the field has to be found there first.
///
/// Android lets no app look at the clipboard from the background, and that
/// is where dokki is by then. What was due there goes as soon as the user
/// is back.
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

  /// How long what was copied off a paper stays.
  static const forForms = Duration(minutes: 2);

  final SensitiveClipboard clipboard;
  final Duration clearAfter;
  Timer? _pending;

  /// The value the fuse is watching, for tests and for `dispose`.
  String? _armedFor;

  /// Its time was up, but it could not be found on the clipboard: gone
  /// already, or nobody was allowed to look.
  bool _overdue = false;

  Future<void> copy(String text, {Duration? clearAfter}) async {
    await clipboard.copy(text);
    _pending?.cancel();
    _armedFor = text;
    _overdue = false;
    _pending = Timer(clearAfter ?? this.clearAfter, () async {
      if (await clipboard.clearIfStill(text)) {
        _let(text);
      } else if (_armedFor == text) {
        _overdue = true;
      }
    });
  }

  /// The app is in front again, where it may look.
  Future<void> resumed() async {
    final text = _armedFor;
    if (_overdue && text != null) {
      await clipboard.clearIfStill(text);
      _let(text);
    }
  }

  void _let(String text) {
    if (_armedFor == text) {
      _armedFor = null;
      _overdue = false;
    }
  }

  bool get armed => _armedFor != null;

  void dispose() {
    _pending?.cancel();
    _pending = null;
    _armedFor = null;
    _overdue = false;
  }
}
