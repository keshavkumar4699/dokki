/// A bar over a piece of print, on a copy put together from several
/// pictures (2026-12-28): it has to lie where the print ends up.
library;

import 'package:test/test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

CopySource source(int n, int width, int height) =>
    (id: 'v$n', width: width, height: height);

Quad box(double left, double top, double right, double bottom) => Quad(
  PointN(left, top),
  PointN(right, top),
  PointN(right, bottom),
  PointN(left, bottom),
);

Matcher rect(double left, double top, double right, double bottom) =>
    isA<RectN>()
        .having((r) => r.left, 'left', closeTo(left, 1e-9))
        .having((r) => r.top, 'top', closeTo(top, 1e-9))
        .having((r) => r.right, 'right', closeTo(right, 1e-9))
        .having((r) => r.bottom, 'bottom', closeTo(bottom, 1e-9));

void main() {
  test('on a picture of its own: the print, and a little around it', () {
    final picture = CopyPicture(entryId: 'e', sources: [source(1, 1000, 500)]);
    // 50 px high, so 6 px more on every side.
    expect(
      picture.cover(0, box(0.2, 0.4, 0.5, 0.5)),
      rect(0.194, 0.388, 0.506, 0.512),
    );
    // Print at the very edge: no further than the picture.
    expect(picture.cover(0, box(0, 0.9, 0.5, 1)), rect(0, 0.888, 0.506, 1));
  });

  test('tilted print is covered from corner to corner', () {
    final picture = CopyPicture(entryId: 'e', sources: [source(1, 1000, 1000)]);
    final bar = picture.cover(
      0,
      const Quad(
        PointN(0.2, 0.30),
        PointN(0.6, 0.38),
        PointN(0.6, 0.42),
        PointN(0.2, 0.34),
      ),
    )!;
    expect(bar.left, lessThan(0.2));
    expect(bar.top, lessThan(0.30));
    expect(bar.right, greaterThan(0.6));
    expect(bar.bottom, greaterThan(0.42));
  });

  group('on a sheet', () {
    // Two cards on one page of 200 × 400 mm: the first fills its cell and
    // is cut for it, the second is shown whole, with white beside it.
    final picture = CopyPicture(
      entryId: 'e',
      sources: [source(1, 1000, 500), source(2, 500, 500)],
      sheet: const SheetSpec(
        widthMm: 200,
        heightMm: 400,
        cells: [
          SheetCell(RectMm(50, 40, 100, 100), fit: FitMode.cover),
          SheetCell(RectMm(20, 200, 160, 80)),
        ],
      ),
    );

    test('where the picture is shown whole', () {
      // 80 mm across in the middle of 160: from 60 to 140.
      expect(
        picture.cover(1, box(0.25, 0.5, 0.75, 0.75)),
        rect(
          (60 + 20 - 2.4) / 200,
          (200 + 40 - 2.4) / 400,
          (60 + 60 + 2.4) / 200,
          (200 + 60 + 2.4) / 400,
        ),
      );
    });

    test('where it is cut to its cell', () {
      // 200 mm across, of which the middle 100 are seen.
      expect(
        picture.cover(0, box(0.4, 0.4, 0.9, 0.6)),
        rect(
          (50 + 30 - 2.4) / 200,
          (40 + 40 - 2.4) / 400,
          150 / 200,
          (40 + 60 + 2.4) / 400,
        ),
      );
      // What was cut off needs no bar.
      expect(picture.cover(0, box(0, 0.4, 0.2, 0.6)), isNull);
    });
  });
}
