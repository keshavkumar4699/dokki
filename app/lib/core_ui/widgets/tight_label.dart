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
    double? broken;
    if (oneLine * _nearly > room) {
      // No narrower than the longest word: a word is never cut in two. Then
      // as little wider as makes two lines of it.
      final least = math.max(room, painter.minIntrinsicWidth);
      for (var width = least; width < oneLine; width += least / 10) {
        painter.layout(maxWidth: width);
        if (painter.computeLineMetrics().length == 2) {
          broken = width;
          break;
        }
      }
    }
    painter.dispose();
    return broken;
  }
}

/// The width [text]'s longest word takes. In less than that, the word
/// would be broken in its middle.
double longestWord(BuildContext context, String text, TextStyle? style) =>
    _measured(context, text, style, (painter) => painter.minIntrinsicWidth);

/// The width [text] takes on one line.
double lineWidth(BuildContext context, String text, TextStyle? style) =>
    _measured(context, text, style, (painter) => painter.maxIntrinsicWidth);

double _measured(
  BuildContext context,
  String text,
  TextStyle? style,
  double Function(TextPainter painter) width,
) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
  )..layout();
  final measured = width(painter);
  painter.dispose();
  return measured;
}

/// A field's name inside the field: smaller in a narrow one, instead of
/// "Max (K…".
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(text, maxLines: 1),
  );
}

/// A name the user gave, in a place of a fixed size. It can be of any
/// length, so unlike dokki's own words it gets only a little smaller, and
/// ends in "…" where that is not enough.
class FittingText extends StatelessWidget {
  const FittingText(
    this.text, {
    required this.style,
    this.maxLines = 1,
    super.key,
  });

  final String text;
  final TextStyle style;
  final int maxLines;

  static const _sizes = [1.0, 0.95, 0.9, 0.85, 0.8];

  TextStyle _at(double size) =>
      style.copyWith(fontSize: style.fontSize! * size);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      bool fits(double size) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: _at(size)),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          locale: Localizations.maybeLocaleOf(context),
          maxLines: maxLines,
        )..layout(maxWidth: box.maxWidth);
        // On two lines a long word could also break in its middle.
        final whole =
            !painter.didExceedMaxLines &&
            painter.minIntrinsicWidth <= box.maxWidth;
        painter.dispose();
        return whole;
      }

      return Text(
        text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: _at(_sizes.firstWhere(fits, orElse: () => _sizes.last)),
      );
    },
  );
}
