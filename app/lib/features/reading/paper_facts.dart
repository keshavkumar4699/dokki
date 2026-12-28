/// The numbers on a paper where its figures are (2026-12-28): a form asks
/// for the Aadhaar number, not for how many pixels the picture has. One tap
/// copies one, and the form is where it is pasted.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../l10n/l10n.dart';
import 'paper_text.dart';

/// [figures] until something was read on [pages]; then that, in the same
/// place and no higher, so that nothing on the page moves for it.
class PaperFacts extends ConsumerStatefulWidget {
  const PaperFacts({
    required this.pages,
    required this.figures,
    required this.onAll,
    super.key,
  });

  /// Both sides of a card, or the page in view.
  final List<VersionId> pages;
  final Widget figures;

  /// Shows every line there is.
  final VoidCallback onAll;

  @override
  ConsumerState<PaperFacts> createState() => _PaperFactsState();
}

class _PaperFactsState extends ConsumerState<PaperFacts> {
  /// A page is read once it has stayed in view for this long. Most are
  /// only passed by.
  static const _glance = Duration(milliseconds: 500);

  Timer? _wait;
  bool _stays = false;

  @override
  void initState() {
    super.initState();
    _look();
  }

  @override
  void didUpdateWidget(PaperFacts old) {
    super.didUpdateWidget(old);
    if (!listEquals(old.pages, widget.pages)) {
      _look();
    }
  }

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  void _look() {
    _wait?.cancel();
    _stays = widget.pages.every((id) => ref.exists(paperTextProvider(id)));
    if (!_stays) {
      _wait = Timer(_glance, () {
        // Not while it slides away under Back.
        if (ModalRoute.of(context)?.isActive ?? true) {
          setState(() => _stays = true);
        }
      });
    }
  }

  /// What the pages say, one after the other; a card has its number on both
  /// of its sides.
  List<PaperDetail> _details() {
    final seen = <(DetailKind, String)>{};
    final details = <PaperDetail>[];
    for (final id in widget.pages) {
      final text = ref.watch(paperTextProvider(id));
      details.addAll([
        for (final detail in text.valueOrNull?.details ?? const <PaperDetail>[])
          if (seen.add((detail.kind, detail.value))) detail,
      ]);
      if (text.isLoading) {
        break;
      }
    }
    return details;
  }

  @override
  Widget build(BuildContext context) {
    final open = ref.watch(vaultOpenProvider);
    final details = open && _stays ? _details() : const <PaperDetail>[];
    final scale = math.max(1, MediaQuery.textScalerOf(context).scale(1));
    return Stack(
      children: [
        // They keep their place: how high this is never changes.
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: 14 + 40.0 * scale),
          child: Align(
            heightFactor: 1,
            child: ExcludeSemantics(
              excluding: details.isNotEmpty,
              child: AnimatedOpacity(
                duration: DokkiDuration.slow,
                opacity: details.isEmpty ? 1 : 0,
                child: widget.figures,
              ),
            ),
          ),
        ),
        // Under the lock nothing moves, so what waited there to fade would
        // stay: it goes at once.
        if (open)
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: DokkiDuration.slow,
              switchInCurve: DokkiCurves.enter,
              child: details.isEmpty
                  ? const SizedBox.shrink()
                  : _Details(
                      key: ValueKey(widget.pages.first),
                      details: details,
                      onAll: widget.onAll,
                    ),
            ),
          ),
      ],
    );
  }
}

class _Details extends ConsumerStatefulWidget {
  const _Details({required this.details, required this.onAll, super.key});

  final List<PaperDetail> details;
  final VoidCallback onAll;

  @override
  ConsumerState<_Details> createState() => _DetailsState();
}

class _DetailsState extends ConsumerState<_Details> {
  /// The one that was just copied.
  PaperDetail? _copied;
  Timer? _back;

  @override
  void dispose() {
    _back?.cancel();
    super.dispose();
  }

  void _copy(PaperDetail detail) {
    unawaited(copyForForm(ref, detail.value));
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        context.l10n.paperCopied,
        Directionality.of(context),
      ),
    );
    setState(() => _copied = detail);
    _back?.cancel();
    _back = Timer(const Duration(milliseconds: 1600), () {
      setState(() => _copied = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // The page's own margin is half of what a strip runs out into.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.md),
      child: ChipStrip(
        height: double.infinity,
        children: [
          for (final (i, detail) in widget.details.indexed)
            FadeSlideIn.staggered(
              i,
              offset: const Offset(0.3, 0),
              child: _Tile(
                label: l.paperDetail(detail.kind.name, detail.label),
                value: detail.shown,
                icon: identical(detail, _copied)
                    ? Icons.check_rounded
                    : Icons.copy_rounded,
                hint: l.commonCopy,
                onTap: () => _copy(detail),
              ),
            ),
          FadeSlideIn.staggered(
            widget.details.length,
            offset: const Offset(0.3, 0),
            child: _Tile(
              value: l.paperAll,
              icon: Icons.text_fields_rounded,
              onTap: widget.onAll,
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.value,
    required this.icon,
    required this.onTap,
    this.label,
    this.hint,
  });

  final String? label;
  final String value;
  final IconData icon;
  final String? hint;
  final VoidCallback onTap;

  /// An address is longer than the phone is wide.
  static const _widest = 230.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4);
    return Semantics(
      button: true,
      label: [?label, value].join(', '),
      hint: hint,
      excludeSemantics: true,
      onTap: onTap,
      child: PressScale(
        scale: 0.96,
        child: Material(
          color: DokkiColors.stone.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(DokkiRadius.chip),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: _widest * scale),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(DokkiSpace.md, 0, 10, 0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (label != null)
                            Text(
                              label!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.labelMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          Text(
                            value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleSmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: DokkiSpace.md),
                    AnimatedSwitcher(
                      duration: DokkiDuration.fast,
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: Icon(
                        icon,
                        key: ValueKey(icon),
                        size: 17,
                        color: icon == Icons.check_rounded
                            ? scheme.onSurface
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
