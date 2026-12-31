/// Draws the marks of a copy into the picture that leaves (2026-12-28),
/// with the code that shows them on the screen (`core_ui/copy_marks.dart`).
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:vault_domain/vault_domain.dart';

import '../core_ui/copy_marks.dart';

/// The ink of a signature on pure white (`SignatureInk.of`).
typedef InkOf = Future<Result<Uint8List, VaultFailure>> Function(VersionId id);

final class CopyMarkPainter implements MarkPainter {
  const CopyMarkPainter({required this.ink});

  final InkOf ink;

  /// Words across a whole page are drawn no larger than this and stretched:
  /// they are faint, and a sheet at print size would be 35 MB of them.
  static const _acrossEdge = 1600;

  @override
  Future<Result<List<RasterPatch>, VaultFailure>> paint(
    List<CopyMark> marks, {
    required int width,
    required int height,
  }) async {
    final size = ui.Size(width.toDouble(), height.toDouble());
    final patches = <RasterPatch>[];
    for (final mark in marks) {
      final Result<RasterPatch?, VaultFailure> patch;
      switch (mark) {
        case CoverMark(:final area):
          patch = Ok(RasterPatch.filled(area, markCover.toARGB32()));
        case StampMark():
          patch = await _stamp(mark, size);
        case StripMark(:final lines):
          final art = StripArt(lines);
          patch = art.isEmpty
              ? const Ok(null)
              : await _drawn(art.boxOf(mark, size), size, art.paint);
          art.dispose();
        case AcrossMark(:final text):
          final art = AcrossArt(text);
          final scale = math.min<double>(1, _acrossEdge / size.longestSide);
          patch = await _drawn(
            ui.Offset.zero & size,
            size,
            (canvas, box) => art.paint(canvas, box.size),
            scale: scale,
          );
          art.dispose();
      }
      switch (patch) {
        case Ok(:final value):
          if (value != null) {
            patches.add(value);
          }
        case Err(:final error):
          return Err(error);
      }
    }
    return Ok(patches);
  }

  Future<Result<RasterPatch?, VaultFailure>> _stamp(
    StampMark mark,
    ui.Size size,
  ) async {
    InkPicture? picture;
    if (mark.signature case final id?) {
      final found = await ink(id);
      if (found case Err(:final error)) {
        return Err(error);
      }
      picture = await InkPicture.decode(found.okOrNull!);
      if (picture == null) {
        // Better no copy than one that says "signed" and is not.
        return const Err(ImageProcessingFailed('signature: no ink in it'));
      }
    }
    final art = StampArt(lines: mark.lines, ink: picture);
    final patch = art.isEmpty
        ? const Ok<RasterPatch?, VaultFailure>(null)
        : await _drawn(art.boxOf(mark, size), size, art.paint);
    art.dispose();
    picture?.dispose();
    return patch;
  }

  /// What [paint] draws in [box] on a picture of [size], as a picture of
  /// its own: as many pixels as it covers, or [scale] of them.
  static Future<Result<RasterPatch?, VaultFailure>> _drawn(
    ui.Rect box,
    ui.Size size,
    void Function(ui.Canvas canvas, ui.Rect box) paint, {
    double scale = 1,
  }) async {
    // Whole pixels, and none off the picture.
    final area = ui.Rect.fromLTRB(
      math.max(0, box.left.floorToDouble()),
      math.max(0, box.top.floorToDouble()),
      math.min(size.width, box.right.ceilToDouble()),
      math.min(size.height, box.bottom.ceilToDouble()),
    );
    if (area.isEmpty) {
      return const Ok(null);
    }
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder)
      ..scale(scale)
      ..translate(-area.left, -area.top);
    paint(canvas, box);
    final drawing = recorder.endRecording();
    final image = await drawing.toImage(
      math.max(1, (area.width * scale).round()),
      math.max(1, (area.height * scale).round()),
    );
    drawing.dispose();
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (png == null) {
      return const Err(ImageProcessingFailed('marks: no picture of them'));
    }
    return Ok(
      RasterPatch.drawn(
        RectN(
          area.left / size.width,
          area.top / size.height,
          area.right / size.width,
          area.bottom / size.height,
        ),
        png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
      ),
    );
  }
}
