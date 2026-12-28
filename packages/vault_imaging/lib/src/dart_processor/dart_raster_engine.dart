/// `DartRasterEngine`: the reference `RasterEngine` over `package:image`
/// (§11.3 steps 3, 4, 6). Same caveat as `DartImageProcessor`: the whole
/// bitmap lives in the Dart heap, so the plan's decode ceiling is enforced
/// by refusal rather than by subsampling. The native engine replaces it
/// without touching `vault_export`.
library;

import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:vault_domain/vault_domain.dart';

import '../error_boundary.dart';
import '../plaintext_source.dart';
import 'dart_decode.dart';

final class DartRasterEngine implements RasterEngine {
  const DartRasterEngine({required this.source});

  final BlobPlaintextSource source;

  @override
  Future<Result<PreparedRaster, VaultFailure>> prepare(
    BlobHandle handle, {
    required RasterPlan plan,
    CancellationToken? cancel,
  }) => guardImaging('prepareRaster', () async {
    final decoded = decodeImageBytes(
      await readAllPlaintext(source, handle, cancel: cancel),
      maxDecodedPixels: plan.maxDecodedPixels,
      cancel: cancel,
    );
    var image = decoded.image;
    final sourceWidth = image.width;
    final sourceHeight = image.height;
    cancel?.throwIfCancelled();
    if (plan.resizes) {
      image = resizeToFit(
        image,
        width: plan.width,
        height: plan.height,
        fit: plan.fit,
        interpolation: interpolationFor(plan.filter),
        background: plan.color.backgroundColor,
      );
    }
    cancel?.throwIfCancelled();
    image = _coloured(image, plan.color);
    if (plan.patches.isNotEmpty) {
      // A patch may be see-through and a picture may not be: what lies
      // under the mark is the picture on its background.
      image = _patched(_onto(image, plan.color.backgroundColor), plan.patches);
    }
    return DartPreparedRaster._(
      image,
      sourceWidth: sourceWidth,
      sourceHeight: sourceHeight,
      background: plan.color.backgroundColor,
    );
  });

  @override
  Future<Result<PreparedRaster, VaultFailure>> prepareSheet(
    List<BlobHandle> sources, {
    required SheetPlan plan,
    CancellationToken? cancel,
  }) => guardImaging('prepareSheet', () async {
    if (plan.width * plan.height > plan.maxDecodedPixels) {
      throw const ImagingException(InvalidAsset('the sheet is too large'));
    }
    var sheet = img.Image(width: plan.width, height: plan.height)
      ..clear(colorFromArgb(plan.color.backgroundColor ?? 0xFFFFFFFF));
    for (final (index, cell) in plan.cells.indexed) {
      cancel?.throwIfCancelled();
      final decoded = decodeImageBytes(
        await readAllPlaintext(source, sources[index], cancel: cancel),
        maxDecodedPixels: plan.maxDecodedPixels,
        cancel: cancel,
      );
      final fitted = resizeToFit(
        decoded.image,
        width: cell.width,
        height: cell.height,
        fit: cell.fit,
      );
      sheet = img.compositeImage(
        sheet,
        fitted,
        dstX: cell.left + (cell.width - fitted.width) ~/ 2,
        dstY: cell.top + (cell.height - fitted.height) ~/ 2,
      );
    }
    sheet = _patched(_coloured(sheet, plan.color), plan.patches);
    return DartPreparedRaster._(
      sheet,
      sourceWidth: plan.width,
      sourceHeight: plan.height,
      background: plan.color.backgroundColor,
    );
  });

  static img.Image _coloured(img.Image image, ColorSpec color) => color.bw
      ? img.luminanceThreshold(image)
      : color.grayscale
      ? img.grayscale(image)
      : image;

  static img.Image _patched(img.Image image, List<RasterPatch> patches) {
    var marked = image;
    for (final patch in patches) {
      final area = pixelsOf(patch.area, marked.width, marked.height);
      final png = patch.png;
      if (png == null) {
        marked = img.fillRect(
          marked,
          x1: area.left,
          y1: area.top,
          x2: area.right - 1,
          y2: area.bottom - 1,
          color: colorFromArgb(patch.color),
        );
        continue;
      }
      final drawn = img.decodePng(Uint8List.fromList(png));
      if (drawn == null) {
        throw const ImagingException(InvalidAsset('a mark cannot be read'));
      }
      marked = img.compositeImage(
        marked,
        drawn,
        dstX: area.left,
        dstY: area.top,
        dstW: area.right - area.left,
        dstH: area.bottom - area.top,
      );
    }
    return marked;
  }
}

/// The whole pixels [area] touches on a picture of [width] × [height]. A
/// bar over a number reaches out to them: nothing is left half covered at
/// its edge. `NativeImaging.pixelsOf` does the same on the phone.
({int left, int top, int right, int bottom}) pixelsOf(
  RectN area,
  int width,
  int height,
) {
  final left = (area.left * width).floor().clamp(0, width - 1);
  final top = (area.top * height).floor().clamp(0, height - 1);
  return (
    left: left,
    top: top,
    right: (area.right * width).ceil().clamp(left + 1, width),
    bottom: (area.bottom * height).ceil().clamp(top + 1, height),
  );
}

/// [image] without see-through parts: on [background], or on white.
img.Image _onto(img.Image image, int? background) {
  if (!image.hasAlpha) {
    return image;
  }
  final canvas = img.Image(width: image.width, height: image.height)
    ..clear(colorFromArgb(background ?? 0xFFFFFFFF));
  return img.compositeImage(canvas, image);
}

final class DartPreparedRaster implements PreparedRaster {
  DartPreparedRaster._(
    this._image, {
    required this.sourceWidth,
    required this.sourceHeight,
    required int? background,
  }) : _background = background;

  final img.Image _image;
  final int? _background;

  @override
  final int sourceWidth;

  @override
  final int sourceHeight;

  @override
  int get width => _image.width;

  @override
  int get height => _image.height;

  @override
  Future<int> measure(OutputFormat format, int quality) async =>
      _encodeBytes(format, quality).length;

  @override
  Future<EncodedRaster> encode(OutputFormat format, int quality) async =>
      EncodedRaster(
        bytes: _encodeBytes(format, quality),
        width: width,
        height: height,
        format: format,
        quality: quality,
      );

  @override
  Future<PreparedRaster> downscale(double factor) async {
    final w = (width * factor).round().clamp(1, width);
    final h = (height * factor).round().clamp(1, height);
    return DartPreparedRaster._(
      img.copyResize(
        _image,
        width: w,
        height: h,
        interpolation: img.Interpolation.cubic,
      ),
      sourceWidth: sourceWidth,
      sourceHeight: sourceHeight,
      background: _background,
    );
  }

  @override
  void dispose() {}

  List<int> _encodeBytes(OutputFormat format, int quality) => switch (format) {
    OutputFormat.png => img.encodePng(_image),
    OutputFormat.jpeg => img.encodeJpg(_flattened(), quality: quality),
    // package:image cannot encode WebP; PDF is composed, not encoded here.
    OutputFormat.webp || OutputFormat.pdf => throw ImagingException(
      UnsupportedFormat(format.dbValue),
    ),
  };

  /// JPEG has no alpha: composite transparent sources onto the background
  /// so they do not come out black.
  img.Image _flattened() => _onto(_image, _background);
}
