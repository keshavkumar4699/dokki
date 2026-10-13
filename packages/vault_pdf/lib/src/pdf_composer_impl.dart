/// `PdfComposerImpl` (§11.3 step 6, §11.5): the `PdfComposer` port over
/// `package:pdf`. Takes `PlacedCell`s (pure mm geometry from the layout
/// engine) plus rasters already prepared at the size each frame needs,
/// and emits document bytes.
///
/// No pixel ever lives here (M10): the export engine has the raster
/// engine — native on device — decode each image at the smallest
/// sufficient scale and hold it outside the Dart heap; this composer only
/// asks each raster for its JPEG at the probed `quality` and embeds those
/// bytes. §11.4's size control is therefore the engine's: it prepares the
/// rasters per effective-DPI round and probes quality per attempt; the
/// composer never iterates on its own.
///
/// Metadata policy (§15.6): a bare `pw.Document` writes no `/Info`
/// dictionary at all — no title, author, producer, or path. The
/// metadata-leak test asserts this, it is not assumed.
library;

import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:vault_domain/vault_domain.dart';

import 'error_boundary.dart';

final class PdfComposerImpl implements PdfComposer {
  const PdfComposerImpl();

  /// Points per millimetre: 1 pt = 1/72 in, 1 in = 25.4 mm.
  static const double mmToPt = 72.0 / 25.4;

  @override
  Future<Result<List<int>, VaultFailure>> compose(
    PdfComposeRequest request, {
    ProgressSink? progress,
    CancellationToken? cancel,
  }) => guardPdf(() async {
    final spec = request.spec;
    final base = spec.paperMm;
    final oriented = spec.orientation == Orientation.landscape
        ? (width: base.height, height: base.width)
        : (width: base.width, height: base.height);
    final pageFormat = PdfPageFormat(
      oriented.width * mmToPt,
      oriented.height * mmToPt,
    );

    // One placement per content index (the layout engine emits exactly
    // one cell per content item), so embedding follows placement order.
    final embedded = <int, pw.MemoryImage>{};
    for (var i = 0; i < request.images.length; i++) {
      cancel?.throwIfCancelled();
      embedded[i] = await _embed(request, imageIndex: i);
      progress?.call(i + 1, request.images.length);
    }

    final caption = request.caption != null && !request.caption!.isEmpty
        ? request.caption
        : null;
    final band = caption?.heightMm ?? 0.0;
    final doc = pw.Document();
    final pageCount = request.placements.isEmpty
        ? 0
        : request.placements
                  .map((c) => c.pageIndex)
                  .reduce((a, b) => a > b ? a : b) +
              1;
    for (var page = 0; page < pageCount; page++) {
      final cells = [
        for (final cell in request.placements)
          if (cell.pageIndex == page) cell,
      ];
      doc.addPage(
        pw.Page(
          pageFormat: pageFormat,
          margin: pw.EdgeInsets.zero,
          build: (context) => pw.Stack(
            children: [
              for (final cell in cells) ...[
                pw.Positioned(
                  left: cell.frame.left * mmToPt,
                  top: cell.frame.top * mmToPt,
                  // The frame is already aspect-fitted by the layout
                  // engine; fill places it exactly, without re-fitting.
                  // A caption's band was reserved inside the frame, so
                  // the image takes what is above it.
                  child: pw.Image(
                    embedded[cell.contentIndex]!,
                    width: cell.frame.width * mmToPt,
                    height: (cell.frame.height - band) * mmToPt,
                    fit: pw.BoxFit.fill,
                  ),
                ),
                if (caption != null)
                  pw.Positioned(
                    left: cell.frame.left * mmToPt,
                    top: (cell.frame.bottom - band) * mmToPt,
                    child: pw.SizedBox(
                      width: cell.frame.width * mmToPt,
                      height: band * mmToPt,
                      child: pw.Center(
                        child: pw.Text(
                          caption.text,
                          maxLines: 1,
                          overflow: pw.TextOverflow.clip,
                          style: pw.TextStyle(
                            fontSize: caption.fontSizePt,
                            color: PdfColors.black,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      );
    }
    cancel?.throwIfCancelled();
    return doc.save();
  });

  /// The raster's JPEG at the probed quality, as the bytes `package:pdf`
  /// embeds verbatim (DCTDecode). An encoder failure on a page is a
  /// [PdfGenerationFailed] naming that page (§13, Phase 6).
  Future<pw.MemoryImage> _embed(
    PdfComposeRequest request, {
    required int imageIndex,
  }) async {
    final encoded = await guardPdfPage(
      imageIndex,
      () =>
          request.images[imageIndex].encode(OutputFormat.jpeg, request.quality),
    );
    return pw.MemoryImage(Uint8List.fromList(encoded.bytes));
  }
}
