/// What is put on a copy as it leaves dokki (2026-12-28): a signature with
/// "Self attested" under it, what the copy may be used for across it, a
/// name and a date along the foot of a photo, a bar over the digits nobody
/// needs to see.
///
/// The paper in the vault is never touched. A mark belongs to one export,
/// and it is drawn into the pixels of the picture that leaves: nobody can
/// lift it off again.
///
/// Places are shares of that picture — 0 to 1 from its top-left corner — so
/// a mark sits in the same spot whatever size the picture comes out at.
library;

import '../ids.dart';
import '../imaging/geometry.dart';

sealed class CopyMark {
  const CopyMark({this.on});

  /// The picture it goes on, counted from 0 in the order they leave, or
  /// null for every one of them.
  final int? on;

  /// Whether it goes on picture [index].
  bool isOn(int index) => on == null || on == index;

  /// The same mark on picture [index] instead, or on every one of them.
  CopyMark onto(int? index);
}

/// A signature, words, or both, the words under the signature.
final class StampMark extends CopyMark {
  const StampMark({
    required this.left,
    required this.top,
    required this.width,
    this.signature,
    this.lines = const [],
    super.on,
  });

  /// The picture of a signature; only its ink is drawn.
  final VersionId? signature;
  final List<String> lines;

  /// Its top-left corner and how wide it is. How high follows from what is
  /// on it.
  final double left;
  final double top;
  final double width;

  /// The same stamp at another place, or of another size.
  StampMark at(double left, double top, {double? width}) => StampMark(
    left: left,
    top: top,
    width: width ?? this.width,
    signature: signature,
    lines: lines,
    on: on,
  );

  @override
  StampMark onto(int? index) => StampMark(
    left: left,
    top: top,
    width: width,
    signature: signature,
    lines: lines,
    on: index,
  );

  @override
  bool operator ==(Object other) =>
      other is StampMark &&
      other.on == on &&
      other.signature == signature &&
      _same(other.lines, lines) &&
      other.left == left &&
      other.top == top &&
      other.width == width;

  @override
  int get hashCode =>
      Object.hash(on, signature, Object.hashAll(lines), left, top, width);
}

/// Words across the whole picture, faint enough to read through: what this
/// copy is for.
final class AcrossMark extends CopyMark {
  const AcrossMark(this.text, {super.on});

  final String text;

  @override
  AcrossMark onto(int? index) => AcrossMark(text, on: index);

  @override
  bool operator ==(Object other) =>
      other is AcrossMark && other.on == on && other.text == text;

  @override
  int get hashCode => Object.hash(on, text);
}

/// A white strip across the picture with words on it, as high as they
/// need: the name and the date a form wants on a photo.
final class StripMark extends CopyMark {
  const StripMark(this.lines, {this.foot = 1, super.on});

  final List<String> lines;

  /// Where the strip ends: 1 at the very foot of the picture, less where
  /// something else — a signature — comes below the photo.
  final double foot;

  @override
  StripMark onto(int? index) => StripMark(lines, foot: foot, on: index);

  @override
  bool operator ==(Object other) =>
      other is StripMark &&
      other.on == on &&
      other.foot == foot &&
      _same(other.lines, lines);

  @override
  int get hashCode => Object.hash(on, foot, Object.hashAll(lines));
}

/// A solid bar over [area].
final class CoverMark extends CopyMark {
  const CoverMark(this.area, {super.on});

  final RectN area;

  @override
  CoverMark onto(int? index) => CoverMark(area, on: index);

  @override
  bool operator ==(Object other) =>
      other is CoverMark && other.on == on && other.area == area;

  @override
  int get hashCode => Object.hash(on, area);
}

bool _same(List<String> a, List<String> b) {
  if (a.length != b.length) {
    return false;
  }
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}
