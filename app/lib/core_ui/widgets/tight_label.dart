/// Words in a space that does not grow.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A button's or chip's words in ten languages: "IDs" in one is
/// "அடையாள அட்டைகள்" in another. One line where that (nearly) fits, two
/// where the words can break, and only then clearly smaller.
class TightLabel extends StatelessWidget {
  const TightLabel(
    this.text, {
    this.style,
    this.textAlign = TextAlign.center,
    super.key,
  });

  final String text;
  final TextStyle? style;

  /// How two lines sit under each other, and where they start.
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final style = DefaultTextStyle.of(context).style.merge(this.style);
      final width = _twoLines(context, style, box.maxWidth);
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: textAlign == TextAlign.center
            ? Alignment.center
            : AlignmentDirectional.centerStart,
        child: SizedBox(
          width: width,
          child: Text(
            text,
            maxLines: width == null ? 1 : 2,
            textAlign: textAlign,
            style: style,
          ),
        ),
      );
    },
  );

  /// One line a little smaller reads better than two.
  static const _nearly = 0.86;

  /// How wide the text is on two lines, or `null` to keep it on one: it
  /// (nearly) fits there, or breaking it would not make it any larger.
  double? _twoLines(BuildContext context, TextStyle style, double room) {
    if (!room.isFinite) {
      return null;
    }
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    )..layout();
    final oneLine = painter.maxIntrinsicWidth;
    // No narrower than the longest word: a word is never cut in two.
    final broken = math.max(room, painter.minIntrinsicWidth);
    painter.layout(maxWidth: broken);
    final lines = painter.computeLineMetrics().length;
    painter.dispose();
    return oneLine * _nearly > room && broken < oneLine && lines == 2
        ? broken
        : null;
  }
}
