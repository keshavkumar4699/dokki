/// `PdfComposer` port (§11.5, §15.6).
///
/// Swapping the PDF library changes the composer and nothing else. The
/// composer takes `PlacedCell`s plus rasters the engine already prepared
/// at each frame's size (§11.3 step 3–4, outside the Dart heap: M10) and
/// emits bytes; it knows nothing about Flutter, widgets, or screen
/// density (M12).
library;

import '../export/export_request.dart';
import '../export/placed_cell.dart';
import '../failures/vault_failure.dart';
import '../result.dart';
import 'blob_store.dart';
import 'raster_engine.dart';

/// Metadata policy: the composer must emit NO author/producer/path
/// metadata that could leak document names (§15.6).
final class PdfComposeRequest {
  const PdfComposeRequest({
    required this.spec,
    required this.placements,
    required this.images,
    this.quality = 85,
    this.effectiveDpi = 300,
    this.color = const ColorSpec(),
    this.caption,
  });

  final PageLayoutSpec spec;

  /// Printed inside the bottom [CaptionSpec.heightMm] of every cell —
  /// the layout already reserved that band, so the image above it is
  /// drawn in what remains.
  final CaptionSpec? caption;

  /// One placement per image index.
  final List<PlacedCell> placements;

  /// One prepared raster per placement, in the same order — already
  /// decoded at the smallest sufficient scale and sized to the frame at
  /// [effectiveDpi], colour-treated per [color]. The composer only asks
  /// each for its JPEG at [quality].
  final List<PreparedRaster> images;

  /// JPEG quality for embedded images, 1..100 (§11.4). The size solver
  /// probes this per attempt; the composer never iterates on its own.
  final int quality;

  /// Resolution the rasters were prepared for (§11.4): a 4000 px scan in
  /// a 90 mm cell at 300 DPI needs about 1063 px — anything beyond that
  /// is pure waste. Informational here; the engine applied it.
  final int effectiveDpi;

  /// Grayscale / 1-bit / background fill the engine applied while
  /// preparing. Informational here.
  final ColorSpec color;
}

abstract interface class PdfComposer {
  Future<Result<List<int>, VaultFailure>> compose(
    PdfComposeRequest request, {
    ProgressSink? progress,
    CancellationToken? cancel,
  });
}
