/// An item as a cover on a shelf (2026-12-22): a portrait tile, a little
/// tilted, with a soft shadow. A photo or a page fills it, like a book's
/// jacket; a signature, a thumb impression or a card is a print laid on a
/// cover of its kind's colour — so a shelf of covers reads at a glance,
/// whatever shape the things on them have.
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:vault_domain/vault_domain.dart';

import '../tokens.dart';
import 'thumbnail_image.dart';

/// How far a cover leans, in radians (about four degrees).
const coverTilt = 0.065;

/// A cover's height for its width, everywhere one is shown whole.
const coverRatio = 1.34;

class ItemCover extends StatelessWidget {
  const ItemCover({
    required this.type,
    required this.versionId,
    this.size = ThumbnailSizeClass.m,
    this.standIn,
    this.tilt = 0,
    this.radius = 14,
    this.shadow = true,
    this.heroTag,
    super.key,
  });

  final EntryType type;

  /// What is on it; `null` shows the kind's own cover.
  final VersionId? versionId;
  final ThumbnailSizeClass size;
  final ThumbnailSizeClass? standIn;
  final double tilt;
  final double radius;
  final bool shadow;

  /// Set where the cover flies to and from the item's own page.
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(radius);
    final cover = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: corners,
        boxShadow: shadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.32),
                  blurRadius: 14,
                  offset: const Offset(-2, 6),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: corners,
        child: _Face(
          type: type,
          versionId: versionId,
          size: size,
          standIn: standIn,
        ),
      ),
    );
    return CoverHero(tag: heroTag, angle: tilt, child: cover);
  }
}

/// A leaning cover that flies between screens. In flight it straightens
/// (or leans back) on the way, instead of snapping to the other end's
/// angle. Without a [tag] it stays where it is.
class CoverHero extends StatelessWidget {
  const CoverHero({
    required this.tag,
    required this.child,
    this.angle = 0,
    super.key,
  });

  final Object? tag;
  final double angle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cover = TiltedCover(angle: angle, child: child);
    return tag == null
        ? cover
        : Hero(tag: tag!, flightShuttleBuilder: _fly, child: cover);
  }

  static Widget _fly(
    BuildContext context,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext from,
    BuildContext to,
  ) {
    final leaving = (from.widget as Hero).child;
    final landing = (to.widget as Hero).child;
    final push = direction == HeroFlightDirection.push;
    // On a pop the animation runs backwards: 1 is always the page on top.
    final below = push ? leaving : landing;
    final above = push ? landing : leaving;
    double lean(Widget cover) => cover is TiltedCover ? cover.angle : 0;
    return AnimatedBuilder(
      animation: animation,
      // The page's own picture flies both ways: it is the sharper one.
      child: above is TiltedCover ? above.child : above,
      builder: (_, child) => Transform.rotate(
        angle: lerpDouble(lean(below), lean(above), animation.value)!,
        child: child,
      ),
    );
  }
}

/// [child], leaning by [angle].
class TiltedCover extends StatelessWidget {
  const TiltedCover({required this.angle, required this.child, super.key});

  final double angle;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      angle == 0 ? child : Transform.rotate(angle: angle, child: child);
}

class _Face extends StatelessWidget {
  const _Face({
    required this.type,
    required this.versionId,
    required this.size,
    required this.standIn,
  });

  final EntryType type;
  final VersionId? versionId;
  final ThumbnailSizeClass size;
  final ThumbnailSizeClass? standIn;

  @override
  Widget build(BuildContext context) {
    final style = EntryTypeStyle.of(type);
    final version = versionId;
    if (version != null &&
        (type == EntryType.photo || type == EntryType.document)) {
      return SizedBox.expand(
        child: ThumbnailImage(
          versionId: version,
          size: size,
          standIn: standIn,
          type: type,
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, box) => Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _JacketPainter(style.hue)),
          Positioned(
            left: box.maxWidth * 0.1,
            top: box.maxWidth * 0.1,
            child: Icon(
              style.icon,
              size: box.maxWidth * 0.2,
              color: DokkiColors.ink.withValues(alpha: 0.72),
            ),
          ),
          if (version == null)
            Center(
              child: Icon(
                style.icon,
                size: box.maxWidth * 0.42,
                color: DokkiColors.ink.withValues(alpha: 0.8),
              ),
            )
          else
            Center(
              child: _Print(
                type: type,
                versionId: version,
                size: size,
                standIn: standIn,
                width: box.maxWidth * 0.86,
              ),
            ),
        ],
      ),
    );
  }
}

/// The card, signature or impression itself, white paper round it.
class _Print extends StatelessWidget {
  const _Print({
    required this.type,
    required this.versionId,
    required this.size,
    required this.standIn,
    required this.width,
  });

  final EntryType type;
  final VersionId versionId;
  final ThumbnailSizeClass size;
  final ThumbnailSizeClass? standIn;
  final double width;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    // A bank card's shape for an ID, the form's box for the other two.
    height: width / (type == EntryType.id ? 1.586 : 35 / 15),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(width * 0.05),
      boxShadow: [
        BoxShadow(
          color: DokkiColors.ink.withValues(alpha: 0.22),
          blurRadius: 5,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    clipBehavior: Clip.antiAlias,
    child: ThumbnailImage(
      versionId: versionId,
      size: size,
      standIn: standIn,
      type: type,
      fit: BoxFit.contain,
    ),
  );
}

/// The kind's colour with two broad rings, like a printed jacket.
class _JacketPainter extends CustomPainter {
  const _JacketPainter(this.hue);

  final Color hue;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = hue);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.11
      ..color = Colors.white.withValues(alpha: 0.28);
    final center = Offset(size.width * 0.9, size.height * 0.96);
    canvas
      ..drawCircle(center, size.width * 0.34, ring)
      ..drawCircle(center, size.width * 0.62, ring);
  }

  @override
  bool shouldRepaint(_JacketPainter oldDelegate) => oldDelegate.hue != hue;
}

/// The place where a cover will be: a dashed outline in the kind's
/// colour, its icon, and a small "+".
class CoverGap extends StatelessWidget {
  const CoverGap({required this.type, this.radius = 14, super.key});

  final EntryType type;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final style = EntryTypeStyle.of(type);
    return CustomPaint(
      painter: _DashPainter(style.hue, radius),
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          alignment: Alignment.center,
          children: [
            Icon(style.icon, size: box.maxWidth * 0.4, color: style.hue),
            Positioned(
              bottom: box.maxWidth * 0.12,
              child: Icon(
                Icons.add_rounded,
                size: box.maxWidth * 0.2,
                color: style.hue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.hue, this.radius);

  final Color hue;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(1),
      Radius.circular(radius),
    );
    canvas.drawRRect(shape, Paint()..color = hue.withValues(alpha: 0.12));
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = hue.withValues(alpha: 0.85);
    const dash = 7.0;
    const gap = 7.0;
    for (final edge in (Path()..addRRect(shape)).computeMetrics()) {
      for (var at = 0.0; at < edge.length; at += dash + gap) {
        canvas.drawPath(edge.extractPath(at, at + dash), line);
      }
    }
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) =>
      oldDelegate.hue != hue || oldDelegate.radius != radius;
}
