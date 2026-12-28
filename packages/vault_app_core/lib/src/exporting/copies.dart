/// A copy that leaves (2026-12-28): one of the vault's items or several,
/// in the order the user put them, with whatever is to be drawn on them —
/// a signature, what the copy is for, a name and a date.
///
/// The screen that shows a copy before it leaves and the file that leaves
/// are made from the same [CopyPlan]: the same pictures, put together the
/// same way. A mark's place on one is its place on the other.
library;

import 'dart:math' as math;

import 'package:vault_domain/vault_domain.dart';

import 'export_use_cases.dart' show A4PdfPreset;
import 'form_sizes.dart';

/// One of the vault's pictures in a copy, and its size in pixels.
typedef CopySource = ({VersionId id, int width, int height});

/// One picture of a copy, as it leaves.
final class CopyPicture {
  const CopyPicture({
    required this.entryId,
    required this.sources,
    this.sheet,
    this.room,
  });

  /// The item it is of; of the first of them where several came together.
  final EntryId entryId;

  /// A single one, or those put together on [sheet], in its order.
  final List<CopySource> sources;
  final SheetSpec? sheet;

  /// White space kept free for a signature, if there is any.
  final RectN? room;

  /// Width ÷ height.
  double get aspect {
    final sheet = this.sheet;
    return sheet != null
        ? sheet.widthMm / sheet.heightMm
        : sources.single.width / sources.single.height;
  }

  /// How wide it is on paper, in millimetres. A scanned page is taken to
  /// be an A4 one, whichever way it lies.
  double get widthMm => sheet?.widthMm ?? (aspect > 1 ? 297 : 210);

  double get heightMm => widthMm / aspect;

  /// The bar that covers [place] — a piece of print on picture [index] of
  /// [sources] — with a little around it, so nothing of it looks out.
  /// `null` where none of it is on this picture.
  RectN? cover(int index, Quad place) {
    final source = sources[index];
    final wide = sheet?.widthMm ?? source.width.toDouble();
    final high = sheet?.heightMm ?? source.height.toDouble();
    final cell = sheet?.cells[index] ?? SheetCell(RectMm(0, 0, wide, high));
    final frame = cell.frame;
    final scale = [
      frame.width / source.width,
      frame.height / source.height,
    ].reduce(cell.fit == FitMode.cover ? math.max : math.min);
    final (width, height) = (source.width * scale, source.height * scale);
    final corners = [
      for (final p in place.corners)
        (
          frame.left + (frame.width - width) / 2 + p.x * width,
          frame.top + (frame.height - height) / 2 + p.y * height,
        ),
    ];
    double side((double, double) a, (double, double) b) =>
        math.sqrt(math.pow(a.$1 - b.$1, 2) + math.pow(a.$2 - b.$2, 2));
    final around =
        (side(corners[0], corners[3]) + side(corners[1], corners[2])) /
        2 *
        0.12;
    double x(double at) =>
        (at.clamp(frame.left, frame.right) / wide).clamp(0, 1);
    double y(double at) =>
        (at.clamp(frame.top, frame.bottom) / high).clamp(0, 1);
    final xs = [for (final (x, _) in corners) x];
    final ys = [for (final (_, y) in corners) y];
    final (left, right) = (
      x(xs.reduce(math.min) - around),
      x(xs.reduce(math.max) + around),
    );
    final (top, bottom) = (
      y(ys.reduce(math.min) - around),
      y(ys.reduce(math.max) + around),
    );
    return left < right && top < bottom
        ? RectN(left, top, right, bottom)
        : null;
  }

  /// How it sits on a PDF's page: two cards like a photocopy, at their
  /// real size from the top-left corner, anything else over the whole
  /// page.
  PageLayoutSpec get page => sources.length > 1
      ? PageLayoutSpec(
          paper: PaperSize.a4,
          layout: LayoutMode.tile,
          contentWidthMm: widthMm,
          centerContent: false,
        )
      : const PageLayoutSpec(paper: PaperSize.a4);

  ExportSource get _source => sources.length == 1
      ? SingleVersionSource(sources.single.id)
      : DocumentPagesSource([for (final source in sources) source.id]);
}

final class CopyPlan {
  const CopyPlan(this.pictures);

  /// [items] one after the other: every page of a document as a picture of
  /// its own, an ID's two sides on one. With [room] an ID gets white space
  /// under it for a signature — a card has none to spare, and what is on
  /// it must stay readable.
  factory CopyPlan.of(List<VaultEntry> items, {bool room = false}) => CopyPlan([
    for (final item in items)
      ...switch (item.type) {
        EntryType.id => _card(item, room: room),
        _ => [
          for (final source in _sources(item))
            CopyPicture(entryId: item.id, sources: [source]),
        ],
      },
  ]);

  /// One photo exactly as a form wants it, with [signature] in a box under
  /// it if there is one: some forms take the two as a single file.
  factory CopyPlan.photo(
    VaultEntry photo,
    FormSize size, {
    VaultEntry? signature,
  }) {
    double mm(num px) => px / 300 * 25.4;
    final under = signature == null ? null : _sources(signature).firstOrNull;
    final width = mm(size.widthPx);
    final height = mm(size.heightPx);
    // A signature box is 3.5 x 1.5 cm on nearly every form.
    final box = under == null ? 0.0 : mm((size.widthPx * 15 / 35).round());
    return CopyPlan([
      for (final source in _sources(photo).take(1))
        CopyPicture(
          entryId: photo.id,
          sources: [source, ?under],
          sheet: SheetSpec(
            widthMm: width,
            heightMm: height + box,
            cells: [
              SheetCell(RectMm(0, 0, width, height), fit: size.fit),
              if (under != null) SheetCell(RectMm(0, height, width, box)),
            ],
          ),
        ),
    ]);
  }

  final List<CopyPicture> pictures;

  bool get isEmpty => pictures.isEmpty;

  /// Everything in one PDF of A4 pages, in a file of at most [maxKB].
  ExportRequest asPdf({required int maxKB, List<CopyMark> marks = const []}) =>
      ExportRequest(
        source: SeveralSource([
          for (final picture in pictures)
            ExportPart(
              picture._source,
              sheet: picture.sheet,
              page: picture.page,
            ),
        ]),
        format: OutputFormat.pdf,
        quality: QualitySpec(quality: 90, maxBytes: maxKB * 1024),
        page: const PageLayoutSpec(paper: PaperSize.a4),
        marks: marks,
      );

  /// Every picture as a JPG of its own of at most [maxKB].
  List<ExportRequest> asImages({
    required int maxKB,
    List<CopyMark> marks = const [],
  }) => [
    for (final (index, picture) in pictures.indexed)
      _image(
        picture,
        marks: _marksOn(index, marks),
        quality: QualitySpec(quality: 90, maxBytes: maxKB * 1024),
      ),
  ];

  /// The one photo there is ([CopyPlan.photo]) in exactly [size]'s pixels
  /// — and those of the signature under it — and in its file size.
  ExportRequest asPhoto(FormSize size, {List<CopyMark> marks = const []}) {
    final picture = pictures.single;
    return _image(
      picture,
      marks: marks,
      quality: size.quality,
      raster: RasterSpec(
        width: size.widthPx,
        height: (size.widthPx / picture.aspect).round(),
      ),
      extensions: size.extensions,
    );
  }

  static ExportRequest _image(
    CopyPicture picture, {
    required List<CopyMark> marks,
    required QualitySpec quality,
    RasterSpec? raster,
    Map<String, Object?> extensions = const {},
  }) => ExportRequest(
    source: picture._source,
    format: OutputFormat.jpeg,
    quality: quality,
    raster: raster,
    sheet: picture.sheet,
    marks: marks,
    extensions: extensions,
  );

  static List<CopyMark> _marksOn(int index, List<CopyMark> marks) => [
    for (final mark in marks)
      if (mark.isOn(index)) mark.onto(null),
  ];

  /// An ID's sides next to each other, each as wide as a real card.
  static List<CopyPicture> _card(VaultEntry item, {required bool room}) {
    final sides = _sources(item);
    if (sides.isEmpty) {
      return const [];
    }
    if (sides.length == 1 && !room) {
      return [CopyPicture(entryId: item.id, sources: sides)];
    }
    const width = A4PdfPreset.idCardWidthMm;
    const gap = 8.0;
    final heights = [
      for (final side in sides) width * side.height / side.width,
    ];
    final cards = heights.reduce(math.max);
    final sheetWidth = width * sides.length + gap * (sides.length - 1);
    final sheetHeight = cards + (room ? _signingMm : 0);
    return [
      CopyPicture(
        entryId: item.id,
        sources: sides,
        sheet: SheetSpec(
          widthMm: sheetWidth,
          heightMm: sheetHeight,
          cells: [
            for (final (i, height) in heights.indexed)
              SheetCell(RectMm(i * (width + gap), 0, width, height)),
          ],
        ),
        room: room ? RectN(0, cards / sheetHeight, 1, 1) : null,
      ),
    ];
  }

  /// Room for a signature with two or three lines under it.
  static const _signingMm = 36.0;

  /// The current picture of every side or page of [item], front before
  /// back, pages in their order.
  static List<CopySource> _sources(VaultEntry item) {
    final assets = item.liveAssets.toList()
      ..sort((a, b) {
        final byRole = _rank(a.role).compareTo(_rank(b.role));
        return byRole != 0 ? byRole : a.ordinal.compareTo(b.ordinal);
      });
    return [
      for (final asset in assets)
        if (asset.currentVersion case AssetVersion(:final id, :final meta))
          (id: id, width: meta.width, height: meta.height),
    ];
  }

  static int _rank(AssetRole role) => role == AssetRole.idBack ? 1 : 0;
}
