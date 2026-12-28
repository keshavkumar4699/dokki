/// What was read off a paper, one line of it (2026-12-28).
library;

import 'geometry.dart';

/// One line of writing as the reader saw it. It knows English letters and
/// numbers; a line in another script comes out as nonsense it is not
/// [sure] of. Everything but [place] has one value for each sign of
/// [text]. Private like the paper itself: never stored, never logged.
final class PaperLine {
  const PaperLine({
    required this.text,
    required this.sure,
    required this.rivals,
    required this.rivalSure,
    required this.at,
    required this.place,
  });

  final String text;

  /// How sure the reader is of each sign of [text], 0..1.
  final List<double> sure;

  /// What each sign would be if it is not that one, and how sure of that.
  /// A 0 is often almost an O; where only one of them can be, the two
  /// together are certain.
  final String rivals;
  final List<double> rivalSure;

  /// Where the middle of each sign lies along the line, 0..1.
  final List<double> at;

  /// Where the line is, its corners in the direction it is read: on a
  /// paper photographed upside down `topLeft` is at the lower right.
  final Quad place;

  /// Says how much was read, never what.
  @override
  String toString() => 'PaperLine(${text.length} signs)';
}
