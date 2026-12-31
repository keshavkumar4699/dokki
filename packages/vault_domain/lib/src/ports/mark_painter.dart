/// `MarkPainter` port: turns [CopyMark]s into drawings that can be laid on
/// a picture.
///
/// Words are drawn by the app itself, with the phone's own letters — a name
/// in Tamil comes out in Tamil — and by the same code that shows them on
/// the screen before, so the copy looks as it did there.
library;

import '../export/copy_mark.dart';
import '../failures/vault_failure.dart';
import '../result.dart';
import 'raster_engine.dart';

abstract interface class MarkPainter {
  /// [marks] as they come out on a picture of [width] × [height] px, the
  /// first at the bottom.
  Future<Result<List<RasterPatch>, VaultFailure>> paint(
    List<CopyMark> marks, {
    required int width,
    required int height,
  });
}
