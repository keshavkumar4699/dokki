/// One person's form kit, place by place (2026-12-28): what is in it, each
/// with its own Download, and what is missing, each with the camera and
/// the gallery. Everything here was put here by the user and leaves only
/// when they say so.
///
/// The files go into Downloads one at a time and stay separate files —
/// also with the button that fetches them all — because a form has a box
/// for each.
///
/// The same page comes up once after signing up ([KitScreen.first]): it
/// asks for the user's own photo and papers, and can be skipped.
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
import '../../core_ui/sounds.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/action_button.dart';
import '../../core_ui/widgets/action_dock.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/item_cover.dart';
import '../../core_ui/widgets/sparkle.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../core_ui/widgets/tight_label.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import '../exporting/deliver.dart';
import '../folders/person_avatar.dart' show firstNameOf;
import 'kit_actions.dart';
import 'kit_choose_sheet.dart';
import 'kit_copy.dart';
import 'kit_providers.dart';
import 'kit_size_sheet.dart';

class KitScreen extends ConsumerStatefulWidget {
  const KitScreen({this.person, this.first = false, super.key});

  /// Whose kit it is; the user's own for `null`.
  final FolderId? person;

  /// Right after signing up.
  final bool first;

  @override
  ConsumerState<KitScreen> createState() => _KitScreenState();
}

class _KitScreenState extends ConsumerState<KitScreen> {
  /// The kit as shown. Lags the real one while another screen is on top,
  /// so a place filled over there fills here in front of the user.
  FormKit? _shown;

  /// What was downloaded from each place since the page opened: its tick
  /// stays until something about the file changes.
  final Map<KitSlot, Object> _fetched = {};

  /// Being made into a file right now.
  KitSlot? _busy;

  /// How far the button for all of them is.
  ({int at, int total})? _run;

  /// What a downloaded file was made of: the item as it was, at a size.
  Object _fileOf(VaultEntrySummary entry, KitSize size) =>
      (entry.id, entry.title, entry.coverVersionId, entry.updatedAt, size);

  bool _isFetched(KitSlot slot, VaultEntrySummary entry) =>
      _fetched[slot] == _fileOf(entry, ref.readKitSize(slot));

  /// One file, and what it is called.
  Future<void> _download(KitSlot slot, VaultEntrySummary entry) async {
    if (_busy != null) {
      return;
    }
    unawaited(HapticFeedback.selectionClick());
    setState(() => _busy = slot);
    final size = ref.readKitSize(slot);
    final done = await downloadForForm(
      context,
      ref,
      entry.id,
      title: titleOf(context.l10n, entry),
      size: size,
    );
    if (mounted) {
      setState(() {
        _busy = null;
        if (done) {
          _fetched[slot] = _fileOf(entry, size);
        }
      });
    }
  }

  /// [slots], one after the other, each as files of its own. A failure
  /// stops there; what was saved by then is ticked, and Retry goes on with
  /// the rest.
  Future<bool> _downloadEach(List<KitSlot> slots) async {
    if (_busy != null) {
      return false;
    }
    final names = <String>[];
    final titles = <ExportId, String>{};
    for (final (i, slot) in slots.indexed) {
      final entry = ref.read(kitProvider(widget.person))[slot];
      if (entry == null) {
        // Taken out while the others were on their way.
        continue;
      }
      setState(() {
        _busy = slot;
        _run = (at: i + 1, total: slots.length);
      });
      final size = ref.readKitSize(slot);
      final title = titleOf(context.l10n, entry);
      final done = await fetchForForm(
        context,
        ref,
        entry.id,
        title: title,
        size: size,
        onRetry: () => unawaited(_downloadEach(slots.sublist(i))),
      );
      if (!mounted) {
        return false;
      }
      if (done == null) {
        setState(() {
          _busy = null;
          _run = null;
        });
        return false;
      }
      setState(() => _fetched[slot] = _fileOf(entry, size));
      names.addAll(done.names);
      for (final id in done.exports) {
        titles[id] = title;
      }
    }
    setState(() {
      _busy = null;
      _run = null;
    });
    if (names.isEmpty) {
      return false;
    }
    sayDownloaded(
      context,
      names,
      onShare: () => unawaited(
        shareExport(context, ref, titles.keys.toList(), titles: titles),
      ),
    );
    return true;
  }

  /// Out of the first page, whatever is on it.
  void _finish() {
    ref.read(appBootProvider).introduceKit = false;
    context.go(Routes.vault);
  }

  FormKit _kitNow(BuildContext context) {
    final now = ref.watch(kitProvider(widget.person));
    final before = _shown;
    if (before == null) {
      return _shown = now;
    }
    if (!TickerMode.valuesOf(context).enabled) {
      return before;
    }
    final gained = [
      for (final MapEntry(key: slot, value: entry) in now.items.entries)
        if (before[slot]?.id != entry.id) (slot, entry.id),
    ];
    if (gained.isNotEmpty) {
      final cheers = ref.read(kitCheersProvider);
      final loud = gained.where(cheers.isNews).length;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && loud > 0) {
          unawaited(HapticFeedback.mediumImpact());
          playSound(this.context, DokkiSound.ready);
        }
      });
    }
    return _shown = now;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final kit = _kitNow(context);
    final folder = widget.person == null
        ? null
        : ref
              .watch(foldersProvider)
              .valueOrNull
              ?.where((f) => f.id == widget.person)
              .firstOrNull;
    final theirs = folder != null && !isOwnFolder(folder);
    // Not in Downloads yet, as they are now; with all of them there, the
    // button starts over.
    final ready = [
      for (final slot in KitSlot.values)
        if (kit[slot] != null) slot,
    ];
    final left = [
      for (final slot in ready)
        if (_fetched[slot] != _fileOf(kit[slot]!, ref.watchKitSize(slot))) slot,
    ];
    final each = left.isEmpty ? ready : left;
    final run = _run;
    final first = widget.first;
    return PopScope(
      // Back is "not now", as the button says.
      canPop: !first,
      onPopInvokedWithResult: (left, _) {
        if (!left) {
          _finish();
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        // The status bar sits on cream.
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          extendBody: true,
          body: DokkiGround(
            child: Builder(
              builder: (context) => ListView(
                padding: EdgeInsets.only(
                  bottom: DokkiSpace.xl + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  _Top(
                    title: first
                        ? l.setupTitle
                        : theirs
                        ? l.kitOf(firstNameOf(folder))
                        : l.kitTitle,
                    body: first ? l.setupBody : l.kitBody,
                    kit: kit,
                    onBack: first
                        ? null
                        : () => context.canPop()
                              ? context.pop()
                              : context.go(Routes.vault),
                  ),
                  const SizedBox(height: DokkiSpace.lg),
                  for (final (i, slot) in KitSlot.values.indexed)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        DokkiSpace.gutter,
                        0,
                        DokkiSpace.gutter,
                        DokkiSpace.sm,
                      ),
                      child: FadeSlideIn.staggered(
                        i + 1,
                        child: _Place(
                          slot: slot,
                          entry: kit[slot],
                          person: widget.person,
                          // One thing at a time: the first that is missing
                          // says how to get a good one.
                          next: slot == kit.next,
                          first: first,
                          busy: _busy == slot,
                          fetched:
                              kit[slot] != null && _isFetched(slot, kit[slot]!),
                          onDownload: _busy != null
                              ? null
                              : () => unawaited(_download(slot, kit[slot]!)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: first
              ? ActionDock(
                  children: [
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: DokkiDuration.normal,
                        child: kit.ready == 0
                            ? OutlinedButton(
                                key: const ValueKey('skip'),
                                onPressed: _finish,
                                child: Text(l.setupSkip),
                              )
                            : FilledButton(
                                key: const ValueKey('go'),
                                onPressed: _finish,
                                child: Text(l.commonContinue),
                              ),
                      ),
                    ),
                  ],
                )
              : each.isEmpty
              ? null
              : ActionDock(
                  children: [
                    Expanded(
                      child: ActionButton(
                        label: run == null
                            ? l.kitDownloadEach(each.length)
                            : l.kitDownloadingOf(run.at, run.total),
                        doneLabel: l.kitDownloaded,
                        icon: Icons.download_rounded,
                        onPressed: _busy != null && run == null
                            ? null
                            : () => _downloadEach(each),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// The cream part: whose kit, what it is, and how much of it is there.
class _Top extends StatelessWidget {
  const _Top({
    required this.title,
    required this.body,
    required this.kit,
    required this.onBack,
  });

  final String title;
  final String body;
  final FormKit kit;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final onBack = this.onBack;
    return CreamZone(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(DokkiRadius.bar),
      ),
      child: Builder(
        // The words in the cream page's own theme.
        builder: (context) {
          final text = Theme.of(context).textTheme;
          final quiet = Theme.of(context).colorScheme.onSurfaceVariant;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              DokkiSpace.md,
              MediaQuery.paddingOf(context).top +
                  (onBack == null ? DokkiSpace.xl : DokkiSpace.sm),
              DokkiSpace.md,
              DokkiSpace.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (onBack != null) ...[
                  CreamBar(
                    backLabel: l.commonBack,
                    onBack: onBack,
                    actions: const [],
                  ),
                  const SizedBox(height: DokkiSpace.md),
                ],
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DokkiSpace.gutter - DokkiSpace.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: text.headlineMedium),
                      const SizedBox(height: DokkiSpace.xs),
                      Text(
                        body,
                        style: text.bodyMedium?.copyWith(color: quiet),
                      ),
                      const SizedBox(height: DokkiSpace.lg),
                      _Progress(kit: kit),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// "3 of 7 ready", and a line that says the same.
class _Progress extends StatelessWidget {
  const _Progress({required this.kit});

  final FormKit kit;

  @override
  Widget build(BuildContext context) {
    final still = reduceMotion(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.kitReady(kit.ready, kit.total),
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: DokkiSpace.sm),
        ExcludeSemantics(
          child: Row(
            children: [
              for (final (i, slot) in KitSlot.values.indexed) ...[
                if (i > 0) const SizedBox(width: 5),
                Expanded(
                  child: AnimatedContainer(
                    duration: still ? Duration.zero : DokkiDuration.slow,
                    curve: DokkiCurves.enter,
                    height: 8,
                    decoration: BoxDecoration(
                      color: kit[slot] == null
                          ? DokkiColors.ink.withValues(alpha: 0.12)
                          : DokkiColors.ink,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// One place: what is in it, or how to fill it.
class _Place extends ConsumerWidget {
  const _Place({
    required this.slot,
    required this.entry,
    required this.person,
    required this.next,
    required this.first,
    required this.busy,
    required this.fetched,
    required this.onDownload,
  });

  final KitSlot slot;
  final VaultEntrySummary? entry;
  final FolderId? person;

  /// The first place still empty.
  final bool next;

  /// On the page after signing up, where nothing is downloaded yet.
  final bool first;
  final bool busy;
  final bool fetched;
  final VoidCallback? onDownload;

  static const _cover = Size(52, 52 * coverRatio);

  /// The two round buttons, and the gap before them.
  static const _buttons = 2 * 48 + DokkiSpace.sm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entry = this.entry;
    final open = entry == null && next;
    return Sparkle(
      trigger: entry?.id,
      child: DokkiPanel(
        tone: entry == null ? PanelTone.smoke : PanelTone.haze,
        radius: DokkiRadius.tile,
        padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
        onTap: () => entry == null
            ? unawaited(
                chooseForKit(context, ref, slot, person: person, open: false),
              )
            : unawaited(context.push(Routes.entry(entry.id), extra: person)),
        child: AnimatedSize(
          duration: reduceMotion(context)
              ? Duration.zero
              : DokkiDuration.normal,
          curve: DokkiCurves.enter,
          alignment: Alignment.topCenter,
          child: LayoutBuilder(
            builder: (context, box) {
              final cover = entry == null && !open ? _cover * 0.72 : _cover;
              // On a narrow phone, with large text or beside a long word
              // the buttons go under the words, or neither would have room.
              final room =
                  box.maxWidth - cover.width - DokkiSpace.md - _buttons;
              final under =
                  open ||
                  room / MediaQuery.textScalerOf(context).scale(1) < 90 ||
                  room <
                      longestWord(
                        context,
                        slot.label(context.l10n),
                        Theme.of(context).textTheme.titleMedium,
                      );
              final words = entry == null
                  ? _Missing(slot: slot, tip: open)
                  : _Filled(slot: slot, entry: entry);
              final buttons = entry == null
                  ? _GetIt(slot: slot, person: person, labelled: open)
                  : _UseIt(
                      slot: slot,
                      entry: entry,
                      person: person,
                      download: !first,
                      busy: busy,
                      fetched: fetched,
                      onDownload: onDownload,
                    );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      SizedBox.fromSize(
                        size: cover,
                        child: entry == null
                            ? CoverGap(type: slot.type, radius: 10)
                            : ItemCover(
                                type: entry.type,
                                versionId: entry.coverVersionId,
                                radius: 10,
                                shadow: false,
                              ),
                      ),
                      const SizedBox(width: DokkiSpace.md),
                      Expanded(child: words),
                      if (!under) ...[
                        const SizedBox(width: DokkiSpace.sm),
                        buttons,
                      ],
                    ],
                  ),
                  if (under) ...[
                    const SizedBox(height: DokkiSpace.sm),
                    if (open)
                      buttons
                    else
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: buttons,
                      ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// What an empty place is for — and, for the first of them, how to get a
/// good one.
class _Missing extends StatelessWidget {
  const _Missing({required this.slot, required this.tip});

  final KitSlot slot;
  final bool tip;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(slot.label(l), style: text.titleMedium),
        if (tip) ...[
          const SizedBox(height: 2),
          Text(
            slot.tip(l),
            style: text.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

/// The camera, and the gallery — or what is in dokki already, once
/// something there would suit.
class _GetIt extends ConsumerWidget {
  const _GetIt({
    required this.slot,
    required this.person,
    required this.labelled,
  });

  final KitSlot slot;
  final FolderId? person;

  /// As buttons with words on them.
  final bool labelled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final none = ref.watch(kitOfferProvider((slot, person))).suiting.isEmpty;
    final other = none ? l.sourceGallery : l.kitChoose;
    final otherIcon = none
        ? Icons.photo_library_rounded
        : Icons.auto_awesome_motion_rounded;
    Future<void> scan() =>
        addForKit(context, slot, person: person, open: false);
    Future<void> choose() =>
        chooseOrPick(context, ref, slot, person: person, open: false);
    if (!labelled) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RoundButton(
            icon: Icons.photo_camera_rounded,
            tooltip: '${l.kitScan}: ${slot.label(l)}',
            size: 40,
            onPressed: () => unawaited(scan()),
          ),
          RoundButton(
            icon: otherIcon,
            tooltip: '$other: ${slot.label(l)}',
            size: 40,
            fill: Colors.transparent,
            color: DokkiColors.cream,
            outlined: true,
            onPressed: () => unawaited(choose()),
          ),
        ],
      );
    }
    Widget button(
      String label,
      IconData icon,
      Future<void> Function() run, {
      bool quiet = false,
    }) => ActionButton(
      compact: true,
      quiet: quiet,
      label: label,
      icon: icon,
      onPressed: () async {
        // Another screen, not work to wait for.
        unawaited(run());
        return false;
      },
    );
    final camera = button(l.kitScan, Icons.photo_camera_rounded, scan);
    final files = button(other, otherIcon, choose, quiet: true);
    final widest = math.max(
      ActionButton.compactWidth(context, l.kitScan),
      ActionButton.compactWidth(context, other),
    );
    return LayoutBuilder(
      builder: (context, box) =>
          // Beside each other as long as both can be read there.
          widest * 0.9 > (box.maxWidth - DokkiSpace.sm) / 2
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                camera,
                const SizedBox(height: DokkiSpace.sm),
                files,
              ],
            )
          : Row(
              children: [
                Expanded(child: camera),
                const SizedBox(width: DokkiSpace.sm),
                Expanded(child: files),
              ],
            ),
    );
  }
}

/// What is in a place, and the size its file has.
class _Filled extends ConsumerWidget {
  const _Filled({required this.slot, required this.entry});

  final KitSlot slot;
  final VaultEntrySummary entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final quiet = Theme.of(context).colorScheme.onSurfaceVariant;
    final size = ref.watchKitSize(slot);
    final name = titleOf(l, entry);
    final lines = largeText(MediaQuery.textScalerOf(context)) ? 3 : 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(slot.label(l), style: text.titleMedium),
        if (name.toLowerCase() != slot.label(l).toLowerCase())
          Text(
            name,
            maxLines: lines,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.copyWith(color: quiet),
          ),
        const SizedBox(height: 2),
        _SizeLine(size: size),
      ],
    );
  }
}

/// "3.5 × 4.5 cm · 20–50 KB"; without room for both, each has a line of
/// its own.
class _SizeLine extends StatelessWidget {
  const _SizeLine({required this.size});

  final KitSize size;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final parts = [size.shape(l), size.limitLabel(l)];
    final wide = lineWidth(context, parts.join(' · '), style);
    return LayoutBuilder(
      builder: (context, box) =>
          Text(parts.join(wide > box.maxWidth ? '\n' : ' · '), style: style),
    );
  }
}

/// Download, and everything else that can be done with a filled place.
class _UseIt extends ConsumerWidget {
  const _UseIt({
    required this.slot,
    required this.entry,
    required this.person,
    required this.download,
    required this.busy,
    required this.fetched,
    required this.onDownload,
  });

  final KitSlot slot;
  final VaultEntrySummary entry;
  final FolderId? person;
  final bool download;
  final bool busy;
  final bool fetched;
  final VoidCallback? onDownload;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final label = slot.label(l);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!download)
          const Icon(Icons.check_circle_rounded, color: DokkiColors.sky)
        else if (busy)
          Semantics(
            label: '${l.kitDownload}: $label',
            liveRegion: true,
            child: const SizedBox.square(
              dimension: 48,
              child: Padding(
                padding: EdgeInsets.all(13),
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
          )
        else
          AnimatedSwitcher(
            duration: DokkiDuration.normal,
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: RoundButton(
              key: ValueKey(fetched),
              icon: fetched ? Icons.check_rounded : Icons.download_rounded,
              tooltip: '${fetched ? l.kitDownloaded : l.kitDownload}: $label',
              fill: fetched ? DokkiColors.cream : DokkiColors.sky,
              onPressed: onDownload,
            ),
          ),
        PopupMenuButton<String>(
          tooltip: '${l.commonMore}: $label',
          icon: const Icon(Icons.more_vert_rounded, color: DokkiColors.cream),
          onSelected: (value) => unawaited(switch (value) {
            'share' => shareForForm(
              context,
              ref,
              entry.id,
              title: titleOf(l, entry),
              size: ref.readKitSize(slot),
            ),
            'size' => showKitSizeSheet(context, slot),
            'change' => chooseForKit(
              context,
              ref,
              slot,
              person: person,
              open: false,
            ),
            _ => takeOutOfKit(context, ref, slot, person: person),
          }),
          itemBuilder: (_) => [
            for (final (value, icon, words) in [
              ('share', Icons.ios_share_rounded, l.commonShare),
              ('size', Icons.straighten_rounded, l.kitSizeChange),
              ('change', Icons.swap_horiz_rounded, l.kitChange),
              ('out', Icons.remove_circle_outline_rounded, l.kitTakeOut),
            ])
              PopupMenuItem(
                value: value,
                child: Row(
                  children: [
                    Icon(icon, size: 20),
                    const SizedBox(width: DokkiSpace.md),
                    Flexible(child: Text(words)),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
