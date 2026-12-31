/// Small shared widgets: type badge, empty state, section header, rows of
/// chips, grouped list, page dots and the security-affordance chip.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../l10n/l10n.dart';
import '../motion.dart';
import '../tokens.dart';
import 'tight_label.dart';

/// A compact pill naming the entry type with its icon and hue.
class EntryTypeBadge extends StatelessWidget {
  const EntryTypeBadge(this.type, {this.dense = false, super.key});

  final EntryType type;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = EntryTypeStyle.of(type);
    final fg = style.foregroundOn(scheme);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: style.tintOn(scheme),
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: dense ? 8 : 10,
          vertical: dense ? 3 : 5,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(style.icon, size: dense ? 12 : 14, color: fg),
            const SizedBox(width: DokkiSpace.xs),
            Text(
              style.label(context.l10n),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The entry type as a small coloured mark: the type's icon in a soft
/// rounded square of its hue.
class EntryTypeMark extends StatelessWidget {
  const EntryTypeMark(this.type, {this.size = 36, super.key});

  final EntryType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = EntryTypeStyle.of(type);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: style.tintOn(scheme),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: SizedBox.square(
        dimension: size,
        child: Icon(
          style.icon,
          size: size * 0.5,
          color: style.foregroundOn(scheme),
        ),
      ),
    );
  }
}

/// A centred, calm empty state with one clear action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.art,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  /// Replaces the icon tile with a larger illustration.
  final Widget? art;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // Scrolls rather than overflows on short viewports (landscape, split
    // screen), while staying centred whenever it fits.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(DokkiSpace.xxl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              art ??
                  PopIn(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: SizedBox.square(
                        dimension: 88,
                        child: Icon(
                          icon,
                          size: 36,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
              const SizedBox(height: DokkiSpace.xl),
              FadeSlideIn.staggered(
                1,
                child: Text(
                  title,
                  style: text.headlineSmall,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: DokkiSpace.sm),
              FadeSlideIn.staggered(
                2,
                child: Text(
                  message,
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              if (action != null) ...[
                const SizedBox(height: DokkiSpace.xl),
                FadeSlideIn.staggered(3, child: action!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A home-screen section's heading: the title in the ink colour, an
/// optional quiet note beside it (a count), and an optional action on
/// the right ("See all") — what makes the page read as a few clear parts.
class SectionTitle extends StatelessWidget {
  const SectionTitle(
    this.title, {
    this.note,
    this.action,
    this.onAction,
    super.key,
  });

  final String title;
  final String? note;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DokkiSpace.gutter,
        DokkiSpace.xl,
        DokkiSpace.sm,
        DokkiSpace.sm,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 36),
        child: Row(
          children: [
            // The title and its note take all the room the action leaves,
            // so the action sits at the edge.
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (note != null) ...[
                    const SizedBox(width: DokkiSpace.sm),
                    Text(
                      note!,
                      style: text.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (action != null && onAction != null)
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(
                    horizontal: DokkiSpace.md,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(action!),
                    const Icon(Icons.chevron_right_rounded, size: 18),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A quiet label above a group of settings or detail sections.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DokkiSpace.gutter + DokkiSpace.xs,
        DokkiSpace.xl,
        DokkiSpace.gutter,
        DokkiSpace.sm,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Whether the phone's text is set well above the usual size (Android goes
/// to twice): what stands side by side then goes one under the other, and
/// names get a second line.
bool largeText(TextScaler scaler) => scaler.scale(1) > 1.3;

/// As far as the words on a card two across a phone grow with the phone's
/// text size: any larger and "10th marksheet" is cut off. The page behind
/// the card has them as large as the phone asks for.
const cardTextScale = 1.6;

/// The lines a card gives the name on it: a second one as soon as the
/// phone's text is larger than usual.
int cardNameLines(TextScaler scaler) => scaler.scale(1) > 1.1 ? 2 : 1;

/// The name on a card two across a phone.
class CardName extends StatelessWidget {
  const CardName(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) => FittingText(
    name,
    maxLines: cardNameLines(MediaQuery.textScalerOf(context)),
    style: Theme.of(context).textTheme.titleSmall!,
  );
}

/// Chips in as many rows as they need. At an ordinary text size the touch
/// height around each chip already keeps the rows apart; larger text fills
/// that height, so then they get a gap of their own.
class ChipRows extends StatelessWidget {
  const ChipRows({
    required this.children,
    this.alignment = WrapAlignment.start,
    super.key,
  });

  final List<Widget> children;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: alignment,
    spacing: DokkiSpace.sm,
    runSpacing: largeText(MediaQuery.textScalerOf(context)) ? DokkiSpace.sm : 0,
    children: children,
  );
}

/// A question over the page, its answers under it. Material cuts a dialog's
/// margins to a third at Android's largest text; with corners as round as
/// these the words would run into them, so the margins are its own.
class QuestionDialog extends StatelessWidget {
  const QuestionDialog({
    required this.title,
    required this.message,
    required this.answers,
    super.key,
  });

  final String title;
  final String message;
  final List<Widget> answers;

  @override
  Widget build(BuildContext context) => AlertDialog(
    // Long words in large letters on a small phone.
    scrollable: true,
    titlePadding: EdgeInsets.zero,
    contentPadding: EdgeInsets.zero,
    title: Padding(
      padding: const EdgeInsets.fromLTRB(
        DokkiSpace.xl,
        DokkiSpace.xl,
        DokkiSpace.xl,
        0,
      ),
      child: Text(title),
    ),
    content: Padding(
      padding: const EdgeInsets.fromLTRB(
        DokkiSpace.xl,
        DokkiSpace.lg,
        DokkiSpace.xl,
        DokkiSpace.xl,
      ),
      child: Text(message),
    ),
    actions: answers,
  );
}

/// Chips in a single line that scrolls sideways: as high as its words need,
/// and running on to the edge of the screen instead of stopping dead at
/// the margin it stands in. It fades out on the side where there is more.
class ChipStrip extends StatefulWidget {
  const ChipStrip({
    required this.children,
    this.height,
    this.controller,
    super.key,
  });

  final List<Widget> children;

  /// For what is not a chip, but goes in a line like them.
  final double? height;
  final ScrollController? controller;

  @override
  State<ChipStrip> createState() => _ChipStripState();
}

class _ChipStripState extends State<ChipStrip> {
  static const _margin = DokkiSpace.gutter;

  bool _before = false;
  bool _after = false;

  bool _look(ScrollMetrics at) {
    final before = at.extentBefore > 1;
    final after = at.extentAfter > 1;
    if (before != _before || after != _after) {
      setState(() {
        _before = before;
        _after = after;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height:
        widget.height ??
        20 + 20 * math.max(1, MediaQuery.textScalerOf(context).scale(1)),
    child: LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth + 2 * _margin;
        return OverflowBox(
          minWidth: width,
          maxWidth: width,
          child: NotificationListener<Notification>(
            onNotification: (n) => switch (n) {
              ScrollMetricsNotification(:final metrics) => _look(metrics),
              ScrollUpdateNotification(:final metrics) => _look(metrics),
              _ => false,
            },
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (rect) => LinearGradient(
                colors: [
                  if (_before) Colors.transparent else Colors.black,
                  Colors.black,
                  Colors.black,
                  if (_after) Colors.transparent else Colors.black,
                ],
                stops: [0, 1.5 * _margin / width, 1 - 1.5 * _margin / width, 1],
              ).createShader(rect),
              child: ListView.separated(
                controller: widget.controller,
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                padding: const EdgeInsets.symmetric(horizontal: _margin),
                itemCount: widget.children.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: DokkiSpace.sm),
                itemBuilder: (_, i) => widget.children[i],
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// A page's name: always one line, smaller where the language and the
/// phone's text size together leave it no room. Broken in the middle of
/// the word it would be no name.
class PageTitle extends StatelessWidget {
  const PageTitle(this.text, {this.style, super.key});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(
      text,
      maxLines: 1,
      style: style ?? Theme.of(context).textTheme.headlineMedium,
    ),
  );
}

/// The words on one part of a `SegmentedButton`: one line, smaller where
/// its share of the width is too little for them.
class SegmentLabel extends StatelessWidget {
  const SegmentLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(text, maxLines: 1, softWrap: false),
  );
}

/// Rows grouped on one rounded card, separated by hairlines — the inset
/// list every settings-like screen uses.
class ListGroup extends StatelessWidget {
  const ListGroup({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final visible = children;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.gutter),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < visible.length; i++) ...[
              if (i > 0) const Divider(indent: 68, height: 1),
              visible[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// A list row's leading icon in a soft rounded square.
class TileIcon extends StatelessWidget {
  const TileIcon(this.icon, {this.color, this.background, super.key});

  final IconData icon;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background ?? scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(DokkiRadius.chip),
      ),
      child: SizedBox.square(
        dimension: 36,
        child: Icon(icon, size: 20, color: color ?? scheme.onSurface),
      ),
    );
  }
}

/// Page dots: the active one stretches into a pill, and the stretch
/// springs from dot to dot as the page changes.
class PageDots extends StatelessWidget {
  const PageDots({
    required this.count,
    required this.index,
    this.color,
    super.key,
  });

  final int count;
  final int index;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final active = color ?? Theme.of(context).colorScheme.onSurface;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: DokkiDuration.slow,
            curve: DokkiCurves.spring,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == index ? 20 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == index ? active : active.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}

/// A short fact beside a heading: "Current", "Kept until 3 August".
class FactChip extends StatelessWidget {
  const FactChip(this.label, {this.icon = Icons.lock_outline, super.key});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: scheme.tertiaryContainer,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: DokkiSpace.md,
          vertical: 6,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: scheme.onTertiaryContainer),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: scheme.onTertiaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Relative time for list rows ("just now", "3 min ago", "Yesterday").
String relativeTime(AppLocalizations l, DateTime when, DateTime now) {
  final diff = now.difference(when);
  if (diff.inMinutes < 1) {
    return l.timeJustNow;
  }
  if (diff.inMinutes < 60) {
    return l.timeMinutesAgo(diff.inMinutes);
  }
  if (diff.inHours < 24) {
    return l.timeHoursAgo(diff.inHours);
  }
  if (diff.inDays == 1) {
    return l.timeYesterday;
  }
  if (diff.inDays < 7) {
    return l.timeDaysAgo(diff.inDays);
  }
  final local = when.toLocal();
  return '${local.day}/${local.month}/${local.year}';
}
