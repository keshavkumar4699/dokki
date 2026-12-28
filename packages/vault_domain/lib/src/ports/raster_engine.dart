/// `RasterEngine` port: pipeline steps 3, 4 and 6 of §11.3 (decode,
/// raster, encode) behind one seam, so `vault_export` orchestrates the size
/// solver without ever holding a decoded bitmap (M10). The Dart reference
/// implementation lives in `vault_imaging`; the native one in Kotlin.
library;

import '../export/export_request.dart';
import '../failures/vault_failure.dart';
import '../imaging/geometry.dart' show RectN;
import '../imaging/image_op.dart' show FitMode;
import '../result.dart';
import 'blob_store.dart';

/// What the raster step must produce from one source image.
final class RasterPlan {
  const RasterPlan({
    this.width,
    this.height,
    this.fit = FitMode.contain,
    this.filter = ResampleFilter.lanczos,
    this.color = const ColorSpec(),
    this.patches = const [],
    this.maxDecodedPixels = 40 * 1024 * 1024,
  });

  /// Target size in pixels. Both `null` = keep the source size; one `null`
  /// = preserve the aspect ratio.
  final int? width;
  final int? height;
  final FitMode fit;
  final ResampleFilter filter;
  final ColorSpec color;

  /// Laid on the finished picture, in order.
  final List<RasterPatch> patches;

  /// Decode ceiling (R2): the engine decodes at the smallest sufficient
  /// scale and refuses sources that would exceed this even so.
  final int maxDecodedPixels;

  bool get resizes => width != null || height != null;

  RasterPlan copyWith({int? width, int? height, List<RasterPatch>? patches}) =>
      RasterPlan(
        width: width ?? this.width,
        height: height ?? this.height,
        fit: fit,
        filter: filter,
        color: color,
        patches: patches ?? this.patches,
        maxDecodedPixels: maxDecodedPixels,
      );
}

/// Something laid on a picture that leaves: a drawing with see-through
/// parts, or a plain area of one colour.
final class RasterPatch {
  /// A PNG stretched over [area].
  const RasterPatch.drawn(this.area, List<int> this.png) : color = 0;

  /// [area] filled with [color] (ARGB), out to whole pixels: what is under
  /// it does not shine through at the edge.
  const RasterPatch.filled(this.area, this.color) : png = null;

  /// Shares of the picture, from its top-left corner.
  final RectN area;
  final List<int>? png;
  final int color;
}

/// Several pictures put together on one of [width] × [height] px.
final class SheetPlan {
  const SheetPlan({
    required this.width,
    required this.height,
    required this.cells,
    this.color = const ColorSpec(),
    this.patches = const [],
    this.maxDecodedPixels = 40 * 1024 * 1024,
  });

  final int width;
  final int height;

  /// One for each source, in order.
  final List<SheetPlanCell> cells;
  final ColorSpec color;
  final List<RasterPatch> patches;
  final int maxDecodedPixels;
}

/// A place on a [SheetPlan], in its pixels.
final class SheetPlanCell {
  const SheetPlanCell({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
    this.fit = FitMode.contain,
  });

  final int left;
  final int top;
  final int right;
  final int bottom;
  final FitMode fit;

  int get width => right - left;

  int get height => bottom - top;
}

/// Encoded output bytes plus the dimensions they encode.
final class EncodedRaster {
  const EncodedRaster({
    required this.bytes,
    required this.width,
    required this.height,
    required this.format,
    required this.quality,
  });

  final List<int> bytes;
  final int width;
  final int height;
  final OutputFormat format;

  /// The quality the encoder was asked for (irrelevant for PNG).
  final int quality;
}

/// A decoded, rastered image held behind the boundary. Encode as many
/// times as the size solver needs, then [dispose].
abstract interface class PreparedRaster {
  int get width;

  int get height;

  /// Source pixel dimensions before the plan was applied, for the
  /// `upscaledBeyondSource` warning.
  int get sourceWidth;

  int get sourceHeight;

  /// Encode-to-count: the byte size the encoder would produce at [quality]
  /// without materialising an artifact (§11.4 "probe").
  Future<int> measure(OutputFormat format, int quality);

  /// Encode-to-bytes for the final artifact.
  Future<EncodedRaster> encode(OutputFormat format, int quality);

  /// A new raster at `size × factor` (both edges), for the size solver's
  /// downscale rounds. The receiver stays valid.
  Future<PreparedRaster> downscale(double factor);

  void dispose();
}

abstract interface class RasterEngine {
  /// Decodes [source] at the smallest sufficient scale for [plan] and
  /// applies resampling, fit and colour treatment.
  Future<Result<PreparedRaster, VaultFailure>> prepare(
    BlobHandle source, {
    required RasterPlan plan,
    CancellationToken? cancel,
  });

  /// Puts [sources] together on one white picture as [plan] says. Its
  /// source size is the size it was asked for.
  Future<Result<PreparedRaster, VaultFailure>> prepareSheet(
    List<BlobHandle> sources, {
    required SheetPlan plan,
    CancellationToken? cancel,
  });
}
