/// What goes on a copy, and the small conveniences of a request.
library;

import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';

void main() {
  const marks = <CopyMark>[
    StampMark(
      left: 0.6,
      top: 0.8,
      width: 0.3,
      signature: 'v-sign',
      lines: ['Self attested', 'Anita'],
    ),
    AcrossMark('Only for KYC'),
    StripMark(['ANITA', '28-12-2026'], foot: 0.75),
    CoverMark(RectN(0.1, 0.2, 0.5, 0.25)),
  ];

  test('a mark is on every picture until it is put on one', () {
    for (final mark in marks) {
      expect(mark.isOn(0), isTrue);
      expect(mark.isOn(7), isTrue);
      final second = mark.onto(1);
      expect(second.isOn(0), isFalse);
      expect(second.isOn(1), isTrue);
      expect(second, isNot(mark));
      // Nothing else about it has changed.
      expect(second.onto(null), mark);
    }
  });

  test('marks are the same when all of them is', () {
    const stamp = StampMark(left: 0.1, top: 0.2, width: 0.3, lines: ['a', 'b']);
    expect(
      stamp,
      StampMark(left: 0.1, top: 0.2, width: 0.3, lines: List.of(['a', 'b'])),
    );
    expect(stamp.at(0.1, 0.2), stamp);
    expect(stamp.at(0.5, 0.2).left, 0.5);
    expect(stamp.at(0.5, 0.2, width: 0.4).width, 0.4);
    expect(
      stamp,
      isNot(const StampMark(left: 0.1, top: 0.2, width: 0.3, lines: ['a'])),
    );
    expect(const StripMark(['a']), isNot(const StripMark(['a'], foot: 0.5)));
  });

  test('a request keeps what a copy of it leaves out', () {
    const request = ExportRequest(
      source: SingleVersionSource('v-1'),
      format: OutputFormat.pdf,
      quality: QualitySpec(quality: 90),
      page: PageLayoutSpec(paper: PaperSize.a5),
      marks: marks,
      extensions: {'kept': true},
    );
    final other = request.copyWith(source: const SingleVersionSource('v-2'));
    expect((other.source as SingleVersionSource).versionId, 'v-2');
    expect(other.format, OutputFormat.pdf);
    expect(other.quality.quality, 90);
    expect(other.page!.paper, PaperSize.a5);
    expect(other.marks, marks);
    expect(other.extensions, {'kept': true});
  });

  test('a page put on another\'s paper keeps everything but the paper', () {
    const own = PageLayoutSpec(
      paper: PaperSize.a5,
      layout: LayoutMode.tile,
      contentWidthMm: 85.6,
      centerContent: false,
      copies: 2,
    );
    final moved = own.onPaperOf(
      const PageLayoutSpec(
        paper: PaperSize.custom,
        orientation: Orientation.landscape,
        customWidthMm: 100,
        customHeightMm: 200,
      ),
    );
    expect(moved.paperMm, (width: 100, height: 200));
    expect(moved.orientation, Orientation.landscape);
    expect(moved.layout, LayoutMode.tile);
    expect(moved.contentWidthMm, 85.6);
    expect(moved.centerContent, isFalse);
    expect(moved.copies, 2);
  });
}
