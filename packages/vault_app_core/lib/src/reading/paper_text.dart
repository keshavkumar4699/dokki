/// What was read on a paper, and what of it is worth offering
/// (2026-12-28): the lines a person could read as well, the numbers and
/// dates a form asks for, and which paper it is.
///
/// Nothing here is certain, and nothing is done with it but showing it:
/// the user copies a number, taps a name or covers a line, or does not.
library;

import 'dart:math' as math;

import 'package:vault_domain/vault_domain.dart';

import 'paper_details.dart';
import 'paper_kind.dart';
import 'paper_layout.dart';

/// A line as it can be shown: without the words at its ends that the
/// reader could not make out — most often the same thing in Hindi or
/// another script, which it does not know.
final class TextLine {
  const TextLine(this.line, this.from, this.to);

  final PaperLine line;
  final int from;
  final int to;

  String get text => line.text.substring(from, to);

  Quad get place => line.part(from, to);
}

final class PaperText {
  factory PaperText(Iterable<PaperLine> read) {
    final layout = PaperLayout(read);
    return PaperText._([
      for (final cell in layout.cells) ?_legible(cell.line),
    ], layout);
  }

  PaperText._(this.lines, this._layout);

  static final empty = PaperText(const []);

  /// What can be shown, in the order it is read.
  final List<TextLine> lines;
  final PaperLayout _layout;

  bool get isEmpty => lines.isEmpty;

  /// Numbers, dates and names a form asks for, the paper's own number
  /// first.
  late final List<PaperDetail> details = findDetails(_layout, kind);

  /// Where the first eight digits of an Aadhaar number are, wherever the
  /// paper has it: what a masked copy leaves out.
  late final List<TextLine> aadhaarDigits = findAadhaarDigits(_layout, kind);

  /// The lines, cut where a detail begins or ends: what one would cover
  /// each by itself. "DOB: 14/08/1990" is two of them, an Aadhaar number its
  /// first eight digits and its last four.
  late final List<TextLine> pieces = () {
    final parts = [
      ...aadhaarDigits,
      for (final detail in details) ...detail.parts,
    ];
    return [
      for (final line in lines)
        ..._cut(line, parts.where((part) => identical(part.line, line.line))),
      for (final part in aadhaarDigits)
        if (!lines.any((line) => identical(line.line, part.line))) part,
    ];
  }();

  static Iterable<TextLine> _cut(TextLine whole, Iterable<TextLine> at) sync* {
    final TextLine(:line, :from, :to) = whole;
    final borders = {
      from,
      to,
      for (final part in at) ...[
        part.from.clamp(from, to),
        part.to.clamp(from, to),
      ],
    }.toList()..sort();
    for (var i = 1; i < borders.length; i++) {
      final text = line.text.substring(borders[i - 1], borders[i]);
      if (text.contains(_letterOrDigit)) {
        final start = borders[i - 1] + text.length - text.trimLeft().length;
        yield TextLine(line, start, start + text.trim().length);
      }
    }
  }

  /// Which paper it is, when it says so plainly; never for a photo.
  late final PaperKind? kind = recognisePaper(_layout);

  /// All of it, as it would be typed: what stands side by side on one
  /// line, the next below on the next.
  late final String all = () {
    final legible = {for (final line in lines) line.line: line.text};
    return [
      for (final row in _layout.rows)
        [for (final cell in row) ?legible[cell.line]].join('  '),
    ].where((row) => row.isNotEmpty).join('\n');
  }();

  /// How sure the reader has to be of a word at a line's end, and of what
  /// is left of the line, on the whole. Measured on photographed papers in
  /// English and eight Indian scripts: printed English is above 0.94,
  /// another script hardly ever above 0.8.
  static const _wordSure = 0.72;
  static const _lineSure = 0.85;

  static TextLine? _legible(PaperLine line) {
    final words = _words(line);
    while (words.isNotEmpty && words.first.sure < _wordSure) {
      words.removeAt(0);
    }
    while (words.isNotEmpty && words.last.sure < _wordSure) {
      words.removeLast();
    }
    if (words.isEmpty) {
      return null;
    }
    final from = words.first.from;
    final to = words.last.to;
    if (line.sureOf(from, to) < _lineSure ||
        !line.text.substring(from, to).contains(_letterOrDigit)) {
      return null;
    }
    return TextLine(line, from, to);
  }

  static final _letterOrDigit = RegExp('[A-Za-z0-9]');

  /// The words of [line]; a slash ends one too, as in "नाम/Name".
  static List<({int from, int to, double sure})> _words(PaperLine line) {
    final words = <({int from, int to, double sure})>[];
    var from = 0;
    for (var i = 0; i <= line.text.length; i++) {
      final end = i == line.text.length || line.text[i] == ' ';
      final slash = !end && line.text[i] == '/' && !_amongDigits(line.text, i);
      if (end || slash) {
        if (i > from) {
          words.add((from: from, to: i, sure: line.sureOf(from, i)));
        }
        from = i + 1;
      }
    }
    return words;
  }

  static bool _amongDigits(String text, int i) =>
      i > 0 &&
      i + 1 < text.length &&
      _digit.hasMatch(text[i - 1]) &&
      _digit.hasMatch(text[i + 1]);

  static final _digit = RegExp('[0-9]');

  /// Says how much was read, never what.
  @override
  String toString() => 'PaperText(${lines.length} lines)';
}

extension PaperLinePart on PaperLine {
  /// How sure the reader is of the signs from [from] to [to], spaces aside.
  double sureOf(int from, int to) {
    var sum = 0.0;
    var signs = 0;
    for (var i = from; i < to; i++) {
      if (text[i] != ' ') {
        sum += sure[i];
        signs++;
      }
    }
    return signs == 0 ? 0 : sum / signs;
  }

  /// How sure it is of the least sure one of them.
  double leastSureOf(int from, int to) {
    var least = 1.0;
    for (var i = from; i < to; i++) {
      if (text[i] != ' ') {
        least = math.min(least, sure[i]);
      }
    }
    return from >= to ? 0 : least;
  }

  /// How sure it is of sign [i] where only what [as] makes of one can be:
  /// its second choice may come to the same.
  double sureAs(int i, String? Function(String sign) as) {
    final read = as(text[i]);
    return read != null && as(rivals[i]) == read
        ? sure[i] + rivalSure[i]
        : sure[i];
  }

  /// Where on the paper the signs from [from] to [to] are.
  Quad part(int from, int to) {
    double edge(int i) => i <= 0
        ? 0
        : i >= text.length
        ? 1
        : (at[i - 1] + at[i]) / 2;
    final (a, b) = (edge(from), edge(to));
    PointN between(PointN start, PointN end, double t) => PointN(
      (start.x + (end.x - start.x) * t).clamp(0, 1),
      (start.y + (end.y - start.y) * t).clamp(0, 1),
    );
    return Quad(
      between(place.topLeft, place.topRight, a),
      between(place.topLeft, place.topRight, b),
      between(place.bottomLeft, place.bottomRight, b),
      between(place.bottomLeft, place.bottomRight, a),
    );
  }
}
