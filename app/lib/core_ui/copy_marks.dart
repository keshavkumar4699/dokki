/// How the marks on a copy look (2026-12-28): the signature with its lines,
/// what the copy is for across the page, the name and date on a photo, the
/// bar that hides something.
///
/// The screen that shows a copy and the file that leaves are drawn by the
/// same code here, in shares of the picture, so that one is the other. Words
/// are in the app's typeface, and in the phone's own for the scripts that
/// has no letters for.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:vault_domain/vault_domain.dart';

import 'tokens.dart';

/// What everything on a copy but a signature is written in.
const markInk = Color(0xFF16161C);

/// What hides something: solid, so that nothing under it can be brought
/// back.
const markCover = Color(0xFF000000);

/// A signature's ink, see-through everywhere else and cut to the ink.
final class InkPicture {
  /// Of an [image] that is nothing but ink already.
  const InkPicture(this.image);

  final ui.Image image;

  double get aspect => image.width / image.height;

  void dispose() => image.dispose();

  /// The ink in [bytes], a picture of it on pure white. `null` where there
  /// is no ink, or no picture.
  static Future<InkPicture?> decode(Uint8List bytes) async {
    final ui.Image whole;
    try {
      final codec = await ui.instantiateImageCodec(bytes);
      whole = (await codec.getNextFrame()).image;
      codec.dispose();
    } on Exception {
      return null;
    }
    final width = whole.width;
    final height = whole.height;
    final raw = await whole.toByteData();
    whole.dispose();
    if (raw == null) {
      return null;
    }
    final px = raw.buffer.asUint8List(raw.offsetInBytes, raw.lengthInBytes);
    final columns = Uint32List(width);
    final rows = Uint32List(height);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final i = (y * width + x) * 4;
        // Where the picture is see-through itself, it is as good as white.
        final bare = 255 - px[i + 3];
        final r = px[i] + bare;
        final g = px[i + 1] + bare;
        final b = px[i + 2] + bare;
        // As much of the pixel as every colour has is paper; the rest is
        // ink, already weighed by how much of it there is.
        final paper = math.min(r, math.min(g, b));
        final ink = 255 - paper;
        if (ink < _faint) {
          px.fillRange(i, i + 4, 0);
          continue;
        }
        px[i] = r - paper;
        px[i + 1] = g - paper;
        px[i + 2] = b - paper;
        px[i + 3] = ink;
        if (ink > _solid) {
          columns[x]++;
          rows[y]++;
        }
      }
    }
    final (left, right) = _span(columns);
    final (top, bottom) = _span(rows);
    if (right <= left || bottom <= top) {
      return null;
    }
    final cut = Uint8List((right - left) * (bottom - top) * 4);
    final line = (right - left) * 4;
    for (var y = top; y < bottom; y++) {
      final from = (y * width + left) * 4;
      cut.setRange((y - top) * line, (y - top + 1) * line, px, from);
    }
    final done = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      cut,
      right - left,
      bottom - top,
      ui.PixelFormat.rgba8888,
      done.complete,
    );
    return InkPicture(await done.future);
  }

  /// Less than this is what a JPEG leaves around a stroke.
  static const _faint = 14;

  /// Enough to say that the signature reaches here.
  static const _solid = 70;

  /// From the first to past the last place with more than a speck, and a
  /// little on both sides for the strokes' soft edges.
  static (int, int) _span(Uint32List counts) {
    final first = counts.indexWhere((n) => n > 1);
    final last = counts.lastIndexWhere((n) => n > 1);
    if (first < 0) {
      return (0, 0);
    }
    return (math.max(0, first - 2), math.min(counts.length, last + 3));
  }
}

/// A signature with its lines under it, ready to be drawn at any size.
final class StampArt {
  StampArt({required List<String> lines, this.ink})
    : _lines = [
        for (final line in lines)
          if (line.trim().isNotEmpty) _line(line.trim(), _letters, _wide),
      ] {
    final ink = this.ink;
    if (ink != null) {
      final height = math.min(_wide / ink.aspect, _tallest);
      _sign = Size(height * ink.aspect, height);
    }
    _height =
        _sign.height +
        (_sign.isEmpty || _lines.isEmpty ? 0 : _gap) +
        _lines.fold(0, (sum, line) => sum + line.height);
  }

  /// The stamp is laid out this wide.
  static const _wide = 100.0;

  /// A signature that is as high as it is wide does not push the words off
  /// the page.
  static const _tallest = 46.0;
  static const _gap = 3.0;
  static const _letters = 11.0;

  final InkPicture? ink;
  final List<TextPainter> _lines;
  Size _sign = Size.zero;
  late final double _height;

  /// Its height for a width of 1. There is none without a signature and
  /// words.
  double get ratio => _height / _wide;

  bool get isEmpty => _height == 0;

  /// Where [mark] is on a picture of [size].
  Rect boxOf(StampMark mark, Size size) {
    final width = mark.width * size.width;
    return Rect.fromLTWH(
      mark.left * size.width,
      mark.top * size.height,
      width,
      width * ratio,
    );
  }

  void paint(Canvas canvas, Rect box) {
    canvas
      ..save()
      ..translate(box.left, box.top)
      ..scale(box.width / _wide);
    var y = 0.0;
    if (ink case final ink?) {
      canvas.drawImageRect(
        ink.image,
        Offset.zero &
            Size(ink.image.width.toDouble(), ink.image.height.toDouble()),
        Offset((_wide - _sign.width) / 2, 0) & _sign,
        Paint()..filterQuality = FilterQuality.medium,
      );
      y = _sign.height + _gap;
    }
    for (final line in _lines) {
      line.paint(canvas, Offset((_wide - line.width) / 2, y));
      y += line.height;
    }
    canvas.restore();
  }

  void dispose() {
    for (final line in _lines) {
      line.dispose();
    }
  }
}

/// What a copy is for, over and over on a slant across it. Faint: what is
/// under it stays readable, and it cannot be cut off.
final class AcrossArt {
  AcrossArt(String text)
    : _text = _line(
        text.trim(),
        _letters,
        double.infinity,
        color: _faint,
        weight: FontWeight.w600,
      );

  /// A dark blue is told from the black of the print, on paper and on a
  /// black-and-white copy of the copy.
  static const _faint = Color(0x40203A8C);
  static const _letters = 100.0;
  static const _slant = -28 * math.pi / 180;

  final TextPainter _text;

  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || _text.width == 0) {
      return;
    }
    // By the picture's area: two cards side by side get letters for cards,
    // not for the page they are as wide as.
    final letters = math.sqrt(size.width * size.height) * 0.034;
    final scale = letters / _letters;
    final reach = Offset(size.width, size.height).distance / 2 / scale;
    final step = _text.width + 2.4 * _letters;
    const row = 3.6 * _letters;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(size.width / 2, size.height / 2)
      ..rotate(_slant)
      ..scale(scale);
    final rows = (reach / row).ceil();
    final across = (reach / step).ceil() + 1;
    for (var j = -rows; j <= rows; j++) {
      // Every other row starts half a step on, like bricks.
      final shift = j.isEven ? 0.0 : step / 2;
      for (var i = -across; i <= across; i++) {
        _text.paint(
          canvas,
          Offset(
            i * step + shift - _text.width / 2,
            j * row - _text.height / 2,
          ),
        );
      }
    }
    canvas.restore();
  }

  void dispose() => _text.dispose();
}

/// The name and the date on a white strip across a photo.
final class StripArt {
  StripArt(List<String> lines)
    : _lines = [
        for (final line in lines)
          if (line.trim().isNotEmpty)
            _line(line.trim(), _letters, _wide * 0.94, weight: FontWeight.w600),
      ];

  static const _wide = 100.0;
  static const _letters = 9.2;
  static const _air = 1.6;

  final List<TextPainter> _lines;

  bool get isEmpty => _lines.isEmpty;

  /// Its height for a width of 1.
  double get ratio => isEmpty
      ? 0
      : (_lines.fold<double>(0, (sum, line) => sum + line.height) + 2 * _air) /
            _wide;

  /// Where it is on a picture of [size] when it ends at [foot].
  Rect boxOf(StripMark mark, Size size) {
    final height = ratio * size.width;
    return Rect.fromLTWH(
      0,
      mark.foot * size.height - height,
      size.width,
      height,
    );
  }

  void paint(Canvas canvas, Rect box) {
    canvas
      ..drawRect(box, Paint()..color = const Color(0xFFFFFFFF))
      ..save()
      ..translate(box.left, box.top)
      ..scale(box.width / _wide);
    var y = _air;
    for (final line in _lines) {
      line.paint(canvas, Offset((_wide - line.width) / 2, y));
      y += line.height;
    }
    canvas.restore();
  }

  void dispose() {
    for (final line in _lines) {
      line.dispose();
    }
  }
}

/// [text] on one line, smaller where it would be wider than [room].
TextPainter _line(
  String text,
  double letters,
  double room, {
  Color color = markInk,
  FontWeight weight = FontWeight.w500,
}) {
  TextPainter at(double size) => TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: DokkiFont.family,
        fontSize: size,
        height: 1.24,
        color: color,
        fontWeight: weight,
      ),
    ),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  final line = at(letters);
  if (line.width <= room) {
    return line;
  }
  final smaller = at(letters * room / line.width * 0.995);
  line.dispose();
  return smaller;
}
