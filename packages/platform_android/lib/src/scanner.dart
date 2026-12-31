/// dokki's own camera (`dokki/scanner`): a CameraX preview in a Flutter
/// texture, the document's corners as the camera moves, and full-size
/// stills written to the app's cache for the vault to seal at once.
library;

import 'dart:async';

import 'package:flutter/services.dart';

import 'error_boundary.dart';

/// A running camera: what to draw and how it is turned.
final class ScannerFeed {
  const ScannerFeed({
    required this.textureId,
    required this.width,
    required this.height,
    required this.rotationDegrees,
    required this.handlesRotation,
    required this.hasTorch,
  });

  final int textureId;

  /// The preview buffer's size, in the sensor's orientation.
  final int width;
  final int height;

  /// Clockwise turn that makes the buffer upright.
  final int rotationDegrees;

  /// The texture already arrives upright (no turn to apply in Flutter).
  final bool handlesRotation;
  final bool hasTorch;
}

/// One analysis frame's answer: the page's corners in the upright
/// preview, normalised `[x0, y0, … x3, y3]` (`null` while there is none),
/// and whether it has held still long enough to shoot.
final class ScannerQuad {
  const ScannerQuad(this.points, {this.steady = false});

  final List<double>? points;
  final bool steady;
}

final class NativeScanner {
  const NativeScanner();

  static const MethodChannel _channel = MethodChannel('dokki/scanner');
  static const EventChannel _events = EventChannel('dokki/scanner/events');

  /// Opens the back camera (asking for the permission the first time).
  /// With [detect], [corners] reports the document it sees; [trace] turns
  /// that on and off while the camera runs. Fails with
  /// `PERMISSION_DENIED` or `NO_CAMERA`.
  Future<ScannerFeed> start({required bool detect}) async {
    final map = await guardChannel(
      () => _channel.invokeMapMethod<String, Object?>('start', {
        'detect': detect,
      }),
    );
    final result = map!;
    return ScannerFeed(
      textureId: (result['textureId']! as num).toInt(),
      width: (result['width']! as num).toInt(),
      height: (result['height']! as num).toInt(),
      rotationDegrees: (result['rotation']! as num).toInt(),
      handlesRotation: result['handlesRotation'] == true,
      hasTorch: result['hasTorch'] == true,
    );
  }

  /// Whether [corners] looks for a document at all.
  Future<void> trace({required bool on}) =>
      guardChannel(() => _channel.invokeMethod<void>('trace', {'on': on}));

  /// The document the camera sees, with every camera frame: the outline
  /// moves as the picture does, and says when the page has stopped
  /// moving.
  Stream<ScannerQuad> corners() => _events.receiveBroadcastStream().map((
    event,
  ) {
    final map = (event as Map<Object?, Object?>).cast<String, Object?>();
    if (map['found'] != true) {
      return const ScannerQuad(null);
    }
    return ScannerQuad([
      for (final v in map['points']! as List<Object?>) (v! as num).toDouble(),
    ], steady: map['steady'] == true);
  });

  /// Takes a full-resolution still; answers with the JPEG's path in the
  /// app's cache. The caller seals it and deletes it.
  Future<String> capture() async {
    final path = await guardChannel(
      () => _channel.invokeMethod<String>('capture'),
    );
    return path!;
  }

  Future<void> torch({required bool on}) =>
      guardChannel(() => _channel.invokeMethod<void>('torch', {'on': on}));

  Future<void> stop() =>
      guardChannel(() => _channel.invokeMethod<void>('stop'));
}
