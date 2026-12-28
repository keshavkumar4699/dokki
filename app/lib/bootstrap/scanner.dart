/// dokki's own camera, as the features see it: a preview texture, the
/// document's corners while the camera moves, and a still that goes
/// straight into the vault. The plugin behind it lives in the composition
/// root; nothing here names it.
library;

import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

/// Why the camera did not start (or shoot).
enum ScannerProblem {
  /// The user said no to the camera permission.
  permissionDenied,

  /// No back camera, or it would not open.
  noCamera,

  /// Anything else; trying again may help.
  failed,
}

/// A running camera: the texture to draw and how it is turned.
final class ScannerView {
  const ScannerView({
    required this.textureId,
    required this.width,
    required this.height,
    required this.rotationDegrees,
    required this.handlesRotation,
    required this.hasTorch,
  });

  final int textureId;

  /// The preview buffer's size in the sensor's orientation.
  final int width;
  final int height;

  /// Clockwise turn that makes the buffer upright.
  final int rotationDegrees;

  /// The texture already arrives upright.
  final bool handlesRotation;
  final bool hasTorch;

  /// The upright preview's width ÷ height.
  double get uprightAspect {
    final quarter = (rotationDegrees ~/ 90).isOdd;
    final w = quarter ? height : width;
    final h = quarter ? width : height;
    return h == 0 ? 3 / 4 : w / h;
  }
}

/// What the camera sees of a document, frame by frame.
final class ScanFrame {
  const ScanFrame(this.points, {this.steady = false});

  /// The page's corners in the upright preview, normalised
  /// `[x0, y0, … x3, y3]`; `null` while there is none.
  final List<double>? points;

  /// The page has held still long enough to take the shot.
  final bool steady;
}

/// A still waiting to be sealed: [source] streams the JPEG; [discard]
/// deletes the plaintext file — call it as soon as sealing is done.
final class ScannedShot {
  const ScannedShot({required this.source, required this.discard});

  final ImportSource source;
  final Future<void> Function() discard;
}

abstract interface class DocumentScanner {
  /// Opens the back camera, asking for permission the first time. With
  /// [traceDocuments], [corners] reports the page it sees.
  Future<Result<ScannerView, ScannerProblem>> start({
    required bool traceDocuments,
  });

  /// Starts or stops looking for a page while the camera runs: a face
  /// needs none.
  Future<void> trace({required bool on});

  /// The page the camera sees, with every camera frame: its corners and
  /// whether it is holding still.
  Stream<ScanFrame> corners();

  Future<Result<ScannedShot, ScannerProblem>> capture();

  Future<void> torch({required bool on});

  Future<void> stop();
}
