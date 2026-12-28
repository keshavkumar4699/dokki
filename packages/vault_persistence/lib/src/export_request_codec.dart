/// JSON codec for [ExportRequest] (§6.3: `request_json` is the replayable
/// source of truth).
///
/// The domain defines no canonical wire format for requests, so this
/// package owns one. Corrupt data surfaces as a [FormatException], which
/// `guardDb` translates to `DATABASE_FAILURE`.
library;

import 'dart:convert';

import 'package:vault_domain/vault_domain.dart';

/// Serialises [request] to JSON text.
String encodeExportRequest(ExportRequest request) => jsonEncode({
  'schema': request.requestSchemaVersion,
  'source': _encodeSource(request.source),
  'format': request.format.dbValue,
  'raster': request.raster == null ? null : _encodeRaster(request.raster!),
  'quality': _encodeQuality(request.quality),
  'page': request.page == null ? null : _encodePage(request.page!),
  if (request.sheet != null) 'sheet': _encodeSheet(request.sheet!),
  if (request.marks.isNotEmpty)
    'marks': [for (final mark in request.marks) _encodeMark(mark)],
  'color': _encodeColor(request.color),
  'caption': request.caption == null ? null : _encodeCaption(request.caption!),
  'extensions': request.extensions,
});

/// Parses a request written by [encodeExportRequest].
ExportRequest decodeExportRequest(String json) {
  final map = (jsonDecode(json) as Map).cast<String, Object?>();
  return ExportRequest(
    source: _decodeSource(_map(map, 'source')),
    format:
        OutputFormat.fromDbValue(_string(map, 'format') ?? '') ??
        _bad('format ${map['format']}'),
    quality: _decodeQuality(_map(map, 'quality')),
    raster: map['raster'] == null ? null : _decodeRaster(_map(map, 'raster')),
    page: map['page'] == null ? null : _decodePage(_map(map, 'page')),
    sheet: map['sheet'] == null ? null : _decodeSheet(_map(map, 'sheet')),
    marks: [for (final mark in _maps(map, 'marks')) _decodeMark(mark)],
    color: map['color'] == null
        ? const ColorSpec()
        : _decodeColor(_map(map, 'color')),
    caption: map['caption'] == null
        ? null
        : _decodeCaption(_map(map, 'caption')),
    extensions: (map['extensions'] as Map? ?? const {}).cast<String, Object?>(),
    requestSchemaVersion: _int(map, 'schema') ?? 1,
  );
}

Object? _encodeSource(ExportSource source) => switch (source) {
  SingleVersionSource(:final versionId) => {
    'kind': 'single',
    'versionId': versionId,
  },
  IdPairSource(:final front, :final back) => {
    'kind': 'idPair',
    'front': front,
    'back': back,
  },
  DocumentPagesSource(:final pages) => {'kind': 'pages', 'pages': pages},
  CurrentOfEntrySource(:final entryId) => {
    'kind': 'currentOfEntry',
    'entryId': entryId,
  },
  SeveralSource(:final parts) => {
    'kind': 'several',
    'parts': [
      for (final part in parts)
        {
          'source': _encodeSource(part.source),
          if (part.sheet != null) 'sheet': _encodeSheet(part.sheet!),
          if (part.page != null) 'page': _encodePage(part.page!),
        },
    ],
  },
};

Object? _encodeSheet(SheetSpec sheet) => {
  'widthMm': sheet.widthMm,
  'heightMm': sheet.heightMm,
  'cells': [
    for (final cell in sheet.cells)
      {
        'left': cell.frame.left,
        'top': cell.frame.top,
        'width': cell.frame.width,
        'height': cell.frame.height,
        'fit': cell.fit.name,
      },
  ],
};

Object? _encodeMark(CopyMark mark) => switch (mark) {
  StampMark(
    :final on,
    :final signature,
    :final lines,
    :final left,
    :final top,
    :final width,
  ) =>
    {
      'kind': 'stamp',
      'on': on,
      'signature': signature,
      'lines': lines,
      'left': left,
      'top': top,
      'width': width,
    },
  AcrossMark(:final on, :final text) => {
    'kind': 'across',
    'on': on,
    'text': text,
  },
  StripMark(:final on, :final lines, :final foot) => {
    'kind': 'strip',
    'on': on,
    'lines': lines,
    'foot': foot,
  },
  CoverMark(:final on, :final area) => {
    'kind': 'cover',
    'on': on,
    'left': area.left,
    'top': area.top,
    'right': area.right,
    'bottom': area.bottom,
  },
};

Object? _encodeRaster(RasterSpec spec) => {
  'width': spec.width,
  'height': spec.height,
  'unit': spec.unit.name,
  'dpi': spec.dpi,
  'fit': spec.fit.name,
  'filter': spec.filter.name,
};

Object? _encodeQuality(QualitySpec spec) => {
  'quality': spec.quality,
  'targetBytes': spec.targetBytes,
  'maxBytes': spec.maxBytes,
  'minBytes': spec.minBytes,
  'minQualityFloor': spec.minQualityFloor,
  'allowDownscale': spec.allowDownscale,
};

Object? _encodePage(PageLayoutSpec spec) => {
  'paper': spec.paper.name,
  'orientation': spec.orientation.name,
  'margins': {
    'left': spec.margins.left,
    'top': spec.margins.top,
    'right': spec.margins.right,
    'bottom': spec.margins.bottom,
  },
  'spacingMm': spec.spacingMm,
  'layout': spec.layout.dbValue,
  'gridColumns': spec.gridColumns,
  'gridRows': spec.gridRows,
  'cellFit': spec.cellFit.name,
  'centerContent': spec.centerContent,
  'customWidthMm': spec.customWidthMm,
  'customHeightMm': spec.customHeightMm,
  'contentWidthMm': spec.contentWidthMm,
  'copies': spec.copies,
  'captionBandMm': spec.captionBandMm,
};

Object? _encodeCaption(CaptionSpec spec) => {
  'text': spec.text,
  'heightMm': spec.heightMm,
  'fontSizePt': spec.fontSizePt,
};

CaptionSpec _decodeCaption(Map<String, Object?> map) => CaptionSpec(
  text: _string(map, 'text') ?? '',
  heightMm: (map['heightMm'] as num?)?.toDouble() ?? 6,
  fontSizePt: (map['fontSizePt'] as num?)?.toDouble() ?? 7,
);

Object? _encodeColor(ColorSpec spec) => {
  'grayscale': spec.grayscale,
  'bw': spec.bw,
  'backgroundColor': spec.backgroundColor,
};

ExportSource _decodeSource(Map<String, Object?> map) => switch (_string(
  map,
  'kind',
)) {
  'single' => SingleVersionSource(
    _string(map, 'versionId') ?? _bad('versionId'),
  ),
  'idPair' => IdPairSource(
    front: map['front'] as String?,
    back: map['back'] as String?,
  ),
  'pages' => DocumentPagesSource(
    (map['pages'] as List? ?? const []).cast<String>(),
  ),
  'currentOfEntry' => CurrentOfEntrySource(
    _string(map, 'entryId') ?? _bad('entryId'),
  ),
  'several' => SeveralSource([
    for (final part in _maps(map, 'parts'))
      ExportPart(
        _decodeSource(_map(part, 'source')),
        sheet: part['sheet'] == null ? null : _decodeSheet(_map(part, 'sheet')),
        page: part['page'] == null ? null : _decodePage(_map(part, 'page')),
      ),
  ]),
  _ => _bad('source kind ${map['kind']}'),
};

SheetSpec _decodeSheet(Map<String, Object?> map) => SheetSpec(
  widthMm: _double(map, 'widthMm'),
  heightMm: _double(map, 'heightMm'),
  cells: [
    for (final cell in _maps(map, 'cells'))
      SheetCell(
        RectMm(
          _double(cell, 'left'),
          _double(cell, 'top'),
          _double(cell, 'width'),
          _double(cell, 'height'),
        ),
        fit:
            FitMode.values.asNameMap()[_string(cell, 'fit')] ?? FitMode.contain,
      ),
  ],
);

/// A mark this build does not know is refused, not left out: a copy that
/// was to hide something must not leave without it.
CopyMark _decodeMark(Map<String, Object?> map) {
  final on = _int(map, 'on');
  List<String> lines() => (map['lines'] as List? ?? const []).cast<String>();
  switch (_string(map, 'kind')) {
    case 'stamp':
      return StampMark(
        on: on,
        signature: map['signature'] as String?,
        lines: lines(),
        left: _double(map, 'left'),
        top: _double(map, 'top'),
        width: _double(map, 'width'),
      );
    case 'across':
      return AcrossMark(_string(map, 'text') ?? '', on: on);
    case 'strip':
      return StripMark(lines(), foot: _double(map, 'foot'), on: on);
    case 'cover':
      final (left, top, right, bottom) = (
        _double(map, 'left'),
        _double(map, 'top'),
        _double(map, 'right'),
        _double(map, 'bottom'),
      );
      if (left < 0 ||
          top < 0 ||
          right > 1 ||
          bottom > 1 ||
          left >= right ||
          top >= bottom) {
        _bad('cover $left $top $right $bottom');
      }
      return CoverMark(RectN(left, top, right, bottom), on: on);
    default:
      _bad('mark ${map['kind']}');
  }
}

RasterSpec _decodeRaster(Map<String, Object?> map) => RasterSpec(
  width: _int(map, 'width'),
  height: _int(map, 'height'),
  unit:
      DimensionUnit.values.asNameMap()[_string(map, 'unit')] ??
      DimensionUnit.px,
  dpi: _int(map, 'dpi'),
  fit: FitMode.values.asNameMap()[_string(map, 'fit')] ?? FitMode.cover,
  filter:
      ResampleFilter.values.asNameMap()[_string(map, 'filter')] ??
      ResampleFilter.lanczos,
);

QualitySpec _decodeQuality(Map<String, Object?> map) => QualitySpec(
  quality: _int(map, 'quality'),
  targetBytes: _int(map, 'targetBytes'),
  maxBytes: _int(map, 'maxBytes'),
  minBytes: _int(map, 'minBytes'),
  minQualityFloor: _int(map, 'minQualityFloor') ?? 40,
  allowDownscale: map['allowDownscale'] as bool? ?? true,
);

PageLayoutSpec _decodePage(Map<String, Object?> map) {
  final margins = map['margins'] == null
      ? const EdgeInsetsMm()
      : _decodeMargins(_map(map, 'margins'));
  return PageLayoutSpec(
    paper: PaperSize.values.asNameMap()[_string(map, 'paper')] ?? PaperSize.a4,
    orientation:
        Orientation.values.asNameMap()[_string(map, 'orientation')] ??
        Orientation.portrait,
    margins: margins,
    spacingMm: (map['spacingMm'] as num?)?.toDouble() ?? 8,
    layout:
        LayoutMode.fromDbValue(_string(map, 'layout') ?? '') ??
        LayoutMode.single,
    gridColumns: _int(map, 'gridColumns') ?? 2,
    gridRows: _int(map, 'gridRows') ?? 2,
    cellFit:
        CellFit.values.asNameMap()[_string(map, 'cellFit')] ?? CellFit.fitCell,
    centerContent: map['centerContent'] as bool? ?? true,
    customWidthMm: (map['customWidthMm'] as num?)?.toDouble(),
    customHeightMm: (map['customHeightMm'] as num?)?.toDouble(),
    contentWidthMm: (map['contentWidthMm'] as num?)?.toDouble(),
    copies: _int(map, 'copies') ?? 1,
    captionBandMm: (map['captionBandMm'] as num?)?.toDouble() ?? 0,
  );
}

EdgeInsetsMm _decodeMargins(Map<String, Object?> map) => EdgeInsetsMm(
  left: (map['left'] as num?)?.toDouble() ?? 10,
  top: (map['top'] as num?)?.toDouble() ?? 10,
  right: (map['right'] as num?)?.toDouble() ?? 10,
  bottom: (map['bottom'] as num?)?.toDouble() ?? 10,
);

ColorSpec _decodeColor(Map<String, Object?> map) => ColorSpec(
  grayscale: map['grayscale'] as bool? ?? false,
  bw: map['bw'] as bool? ?? false,
  backgroundColor: _int(map, 'backgroundColor'),
);

Map<String, Object?> _map(Map<String, Object?> parent, String key) =>
    (parent[key] as Map? ?? const {}).cast<String, Object?>();

List<Map<String, Object?>> _maps(Map<String, Object?> parent, String key) => [
  for (final item in parent[key] as List? ?? const [])
    (item as Map).cast<String, Object?>(),
];

double _double(Map<String, Object?> map, String key) =>
    (map[key] as num?)?.toDouble() ?? _bad(key);

String? _string(Map<String, Object?> map, String key) => map[key] as String?;

int? _int(Map<String, Object?> map, String key) => (map[key] as num?)?.toInt();

Never _bad(String detail) =>
    throw FormatException('Corrupt export request: $detail');
