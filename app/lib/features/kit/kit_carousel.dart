/// The card at the top of Home (2026-12-22): one thing forms ask for at a
/// time — what it is, the size it leaves in, and Download and Share, one
/// tap each. Swiping or the arrows go round through all seven; a place
/// that is still empty offers the camera instead, and what is there
/// already to choose from. The slider under the
/// card is the file-size limit of the one in front, because that is what
/// changes from form to form.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/action_button.dart';
import '../../core_ui/widgets/item_cover.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import '../vault_list/entry_card.dart' show coverHeroTag;
import 'kit_actions.dart';
import 'kit_choose_sheet.dart';
import 'kit_copy.dart';
import 'kit_providers.dart';
import 'kit_size_sheet.dart';

/// Phones narrower than this get a taller card.
const _narrow = 340.0;

class KitCarousel extends ConsumerStatefulWidget {
  const KitCarousel({required this.kit, super.key});

  final FormKit kit;

  @override
  ConsumerState<KitCarousel> createState() => _KitCarouselState();
}

class _KitCarouselState extends ConsumerState<KitCarousel> {
  static final _count = KitSlot.values.length;

  /// Far enough from either end that nobody swipes to it.
  static final _middle = _count * 500;

  PageController? _pages;
  double _fraction = 0;
  late int _page = _middle + ref.read(kitFrontProvider).index;

  static KitSlot _slotAt(int page) => KitSlot.values[page % _count];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final width = MediaQuery.sizeOf(context).width;
    final fraction = (_cardWidth(width) + _gap) / width;
    if (fraction != _fraction) {
      _fraction = fraction;
      final old = _pages;
      _pages = PageController(viewportFraction: fraction, initialPage: _page);
      WidgetsBinding.instance.addPostFrameCallback((_) => old?.dispose());
    }
  }

  /// Narrower than the side margin, so the next card peeks in and says
  /// there is more.
  static const _gap = 15.0;

  /// The card lines up with everything else on the page, and stays a card
  /// on a tablet.
  static double _cardWidth(double screen) =>
      math.min(screen - 2 * DokkiSpace.gutter, 440);

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  void _turn(int by) => _go(_page + by);

  void _go(int page) {
    final pages = _pages;
    if (pages == null || !pages.hasClients) {
      return;
    }
    if (reduceMotion(context)) {
      pages.jumpToPage(page);
      return;
    }
    unawaited(
      pages.animateToPage(
        page,
        duration: DokkiDuration.page,
        curve: DokkiSprings.gentle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Someone asked for a card from elsewhere (a bar of the kit): go the
    // short way round.
    ref.listen(kitFrontProvider, (_, slot) {
      if (slot == _slotAt(_page)) {
        return;
      }
      var by = (slot.index - _page % _count) % _count;
      if (by > _count / 2) {
        by -= _count;
      }
      _go(_page + by);
    });
    final l = context.l10n;
    final front = ref.watch(kitFrontProvider);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final width = MediaQuery.sizeOf(context).width;
    // On the narrowest phones the words need a line more.
    final height =
        222 +
        math.max<double>(0, scale - 1) * 120 +
        (width < _narrow ? 18 * scale : 0);
    final side = (width - _cardWidth(width)) / 2;
    return Column(
      children: [
        SizedBox(
          height: height,
          child: Stack(
            children: [
              PageView.builder(
                controller: _pages,
                onPageChanged: (page) {
                  _page = page;
                  unawaited(HapticFeedback.selectionClick());
                  ref.read(kitFrontProvider.notifier).state = _slotAt(page);
                },
                itemBuilder: (context, page) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _gap / 2),
                  child: _KitCard(
                    slot: _slotAt(page),
                    entry: widget.kit[_slotAt(page)],
                    pages: _pages!,
                    page: page,
                    // Only the card in front flies to the item's page.
                    front: _slotAt(page) == front,
                  ),
                ),
              ),
              _Arrow(
                left: true,
                side: side,
                gap: _gap,
                tooltip: l.kitPrevious,
                onTap: () => _turn(-1),
              ),
              _Arrow(
                left: false,
                side: side,
                gap: _gap,
                tooltip: l.kitNext,
                onTap: () => _turn(1),
              ),
            ],
          ),
        ),
        const SizedBox(height: DokkiSpace.xs),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: KitLimitSlider(slot: front),
        ),
      ],
    );
  }
}

/// The arrow in the gap between two cards.
class _Arrow extends StatelessWidget {
  const _Arrow({
    required this.left,
    required this.side,
    required this.gap,
    required this.tooltip,
    required this.onTap,
  });

  final bool left;

  /// From the screen's edge to the card, and from there to the next card.
  final double side;
  final double gap;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Its own strip, never over the card's buttons.
    final width = math.max(side, DokkiSpace.gutter);
    final inset = width / 2 - gap / 2;
    return Positioned(
      left: left ? 0 : null,
      right: left ? null : 0,
      top: 0,
      bottom: 0,
      width: width,
      child: Semantics(
        button: true,
        label: tooltip,
        excludeSemantics: true,
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: PressScale(
              scale: 0.7,
              child: Transform.translate(
                // In the gap, not over the card that peeks in beside it.
                offset: Offset((left ? 1 : -1) * inset, 0),
                child: Center(
                  child: Icon(
                    left
                        ? Icons.chevron_left_rounded
                        : Icons.chevron_right_rounded,
                    size: 24,
                    color: DokkiColors.cream,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _KitCard extends ConsumerWidget {
  const _KitCard({
    required this.slot,
    required this.entry,
    required this.pages,
    required this.page,
    required this.front,
  });

  final KitSlot slot;
  final VaultEntrySummary? entry;
  final PageController pages;
  final int page;
  final bool front;

  /// The item's own name — or whose it is, when it is called just what the
  /// card is.
  String _nameLine(AppLocalizations l, WidgetRef ref, VaultEntrySummary entry) {
    final title = titleOf(l, entry);
    if (title.toLowerCase() != slot.label(l).toLowerCase()) {
      return title;
    }
    final people = ref.watch(foldersProvider).valueOrNull ?? const <Folder>[];
    return people.where((f) => f.id == entry.folderId).firstOrNull?.name ?? '';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final size = ref.watchKitSize(slot);
    final entry = this.entry;
    final quiet = scheme.onSurfaceVariant;
    void open() => entry == null
        ? unawaited(chooseForKit(context, ref, slot))
        : unawaited(context.push(Routes.entry(entry.id)));
    return DokkiPanel(
      tone: PanelTone.haze,
      padding: EdgeInsets.zero,
      onTap: open,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 16, 16),
        child: LayoutBuilder(
          builder: (context, box) => Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        slot.label(l),
                        maxLines: 1,
                        style: text.titleMedium?.copyWith(fontSize: 18),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry == null ? slot.tip(l) : _nameLine(l, ref, entry),
                      maxLines: entry != null
                          ? 1
                          : MediaQuery.sizeOf(context).width < _narrow
                          ? 4
                          : 3,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(color: quiet),
                    ),
                    const Spacer(),
                    if (entry == null)
                      _GetIt(slot: slot)
                    else ...[
                      _SizeLine(slot: slot, size: size),
                      const SizedBox(height: DokkiSpace.md),
                      ActionButton(
                        compact: true,
                        label: l.kitDownload,
                        doneLabel: l.kitDownloaded,
                        icon: Icons.download_rounded,
                        onPressed: () => downloadForForm(
                          context,
                          ref,
                          entry.id,
                          title: titleOf(l, entry),
                          size: size,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: DokkiSpace.md),
              SizedBox.fromSize(
                size: _coverSize(
                  box,
                  words: entry == null ? _GetIt.widthOf(context, ref, slot) : 0,
                  textScale: MediaQuery.textScalerOf(context).scale(1),
                ),
                child: _LeaningCover(
                  pages: pages,
                  page: page,
                  child: entry == null
                      ? CoverGap(type: slot.type)
                      : Stack(
                          clipBehavior: Clip.none,
                          fit: StackFit.expand,
                          children: [
                            ItemCover(
                              type: entry.type,
                              versionId: entry.coverVersionId,
                              tilt: coverTilt,
                              heroTag: front ? coverHeroTag(entry.id) : null,
                            ),
                            Positioned(
                              right: -10,
                              bottom: -8,
                              child: _ShareDot(
                                onPressed: () => shareForForm(
                                  context,
                                  ref,
                                  entry.id,
                                  title: titleOf(l, entry),
                                  size: size,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// As big as in the design where there is room; on a narrow phone, with
  /// large text or in a language of long words it gives way to the words
  /// and the buttons.
  static Size _coverSize(
    BoxConstraints box, {
    required double words,
    required double textScale,
  }) {
    final beside = math.max(134 * math.max<double>(1, textScale), words);
    final width = math.min<double>(
      math.min<double>(box.maxHeight - 6, 176) / coverRatio,
      math.max<double>(box.maxWidth - DokkiSpace.md - beside, 84),
    );
    return Size(width, width * coverRatio);
  }
}

/// The two ways to fill the place on the card: the camera; and the
/// phone's gallery — or what dokki has already, once something there
/// would suit.
class _GetIt extends ConsumerWidget {
  const _GetIt({required this.slot});

  final KitSlot slot;

  /// The room the two of them would like.
  static double widthOf(BuildContext context, WidgetRef ref, KitSlot slot) {
    final l = context.l10n;
    return math.max(
      ActionButton.compactWidth(context, l.kitScan),
      ActionButton.compactWidth(
        context,
        _nothingSuits(ref, slot) ? l.sourceGallery : l.kitChoose,
      ),
    );
  }

  static bool _nothingSuits(WidgetRef ref, KitSlot slot) =>
      ref.watch(kitOfferProvider((slot, null))).suiting.isEmpty;

  /// Another screen, not work to wait for: the button is ready again at
  /// once.
  static Future<bool> _open(Future<void> screen) async {
    unawaited(screen);
    return false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final none = _nothingSuits(ref, slot);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ActionButton(
          compact: true,
          label: l.kitScan,
          icon: Icons.photo_camera_rounded,
          onPressed: () => _open(addForKit(context, slot)),
        ),
        const SizedBox(height: DokkiSpace.xs),
        ActionButton(
          compact: true,
          quiet: true,
          label: none ? l.sourceGallery : l.kitChoose,
          icon: none
              ? Icons.photo_library_rounded
              : Icons.auto_awesome_motion_rounded,
          onPressed: () => _open(chooseOrPick(context, ref, slot)),
        ),
      ],
    );
  }
}

/// Drifts and leans with the swipe, a little behind the card it is on.
class _LeaningCover extends StatelessWidget {
  const _LeaningCover({
    required this.pages,
    required this.page,
    required this.child,
  });

  final PageController pages;
  final int page;
  final Widget child;

  @override
  Widget build(BuildContext context) => reduceMotion(context)
      ? child
      : AnimatedBuilder(
          animation: pages,
          child: child,
          builder: (context, child) {
            final at = pages.hasClients && pages.position.haveDimensions
                ? pages.page ?? page.toDouble()
                : pages.initialPage.toDouble();
            final off = (page - at).clamp(-1.0, 1.0);
            return Transform.translate(
              offset: Offset(off * 34, 0),
              child: Transform.rotate(angle: off * 0.16, child: child),
            );
          },
        );
}

/// "3.5 × 4.5 cm", and a tap to change it.
class _SizeLine extends StatelessWidget {
  const _SizeLine({required this.slot, required this.size});

  final KitSlot slot;
  final KitSize size;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '${l.kitSizeTitle}: ${size.shape(l)}, ${size.limitLabel(l)}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(DokkiRadius.chip),
        onTap: () => showKitSizeSheet(context, slot),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: DokkiSpace.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                size.limitLabel(l),
                maxLines: 1,
                style: text.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 1),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        size.shape(l),
                        maxLines: 1,
                        style: text.titleSmall?.copyWith(fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.edit_rounded, size: 15),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Share, on the corner of the cover.
class _ShareDot extends StatefulWidget {
  const _ShareDot({required this.onPressed});

  final Future<bool> Function() onPressed;

  @override
  State<_ShareDot> createState() => _ShareDotState();
}

class _ShareDotState extends State<_ShareDot> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    await widget.onPressed();
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => RoundButton(
    icon: _busy ? Icons.hourglass_top_rounded : Icons.ios_share_rounded,
    tooltip: context.l10n.commonShare,
    onPressed: _busy ? null : _run,
    size: 42,
    fill: DokkiColors.sky,
  );
}

/// The file-size limit for [slot], as the slider under its card: the
/// thing forms differ in most. What it is set to is remembered.
class KitLimitSlider extends ConsumerWidget {
  const KitLimitSlider({required this.slot, super.key});

  final KitSlot slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = ref.watchKitSize(slot);
    final steps = size.steps;
    final last = steps.length - 1;
    KitSize at(double value) =>
        size.withMaxKB(steps[(value * last).round().clamp(0, last)]);
    return BubbleSlider(
      value: size.step / last,
      divisions: last,
      label: KitSize.kbLabel(size.maxKB),
      semanticLabel: context.l10n.kitLimit,
      onChanged: (value) {
        final next = at(value);
        if (next.maxKB != size.maxKB) {
          unawaited(HapticFeedback.selectionClick());
          ref.read(kitSizesProvider.notifier).show(slot, next);
        }
      },
      onChangeEnd: (value) => unawaited(
        ref.read(kitSizesProvider.notifier).choose(slot, at(value)),
      ),
    );
  }
}
