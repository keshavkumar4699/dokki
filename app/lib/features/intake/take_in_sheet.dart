/// What came in, on a sheet of its own (2026-12-28): what it looks like,
/// and what it is to become. A locked PDF asks for its password first, and
/// a file that cannot be read says why.
///
/// Shared from another app, one tap says what it is, and the usual editor
/// follows. Picked for something that is settled already, only a PDF's
/// pages are asked about, and only where there are several.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/intake.dart';
import '../../core_ui/insets.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/even_row.dart';
import '../../core_ui/widgets/item_cover.dart' show coverRatio;
import '../../l10n/l10n.dart';
import '../capture_import/scan_outcome.dart';
import '../vault_list/pick_card.dart' show PlaceBadge, SourceButton;
import 'inbox.dart';

/// What the user wants of what came in.
typedef TakenIn = ({EntryType type, List<InPage> pages});

/// Asks what is to become of the next lot in [inbox]: which of its pages,
/// and with no [type], what they are. For a settled type, [most] is how
/// many pages it takes. `null`: nothing.
Future<TakenIn?> showTakeInSheet(
  NavigatorState navigator,
  Inbox inbox, {
  EntryType? type,
  int? most,
}) => showModalBottomSheet<TakenIn>(
  context: navigator.context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  sheetAnimationStyle: DokkiMotion.sheet,
  builder: (_) => TakeInSheet(inbox: inbox, type: type, most: most),
);

class TakeInSheet extends StatefulWidget {
  const TakeInSheet({required this.inbox, this.type, this.most, super.key});

  final Inbox inbox;

  /// What the pages are for; `null` asks.
  final EntryType? type;

  /// How many pages [type] takes, any number for `null`.
  final int? most;

  @override
  State<TakeInSheet> createState() => _TakeInSheetState();
}

class _TakeInSheetState extends State<TakeInSheet> {
  /// What is asked about; `null` while the files are being read.
  Lot? _lot;

  /// A password is being tried, or a file once more.
  bool _busy = false;

  final _glances = _Line();

  /// The pages that are ticked, of [PagesLot.pages].
  final Set<int> _chosen = {};

  int get _most => math.min(widget.most ?? mostPages, mostPages);

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  Future<void> _open() async {
    await widget.inbox.open();
    if (mounted) {
      _show();
    }
  }

  /// What is next comes up: with all its pages ticked, or as many as
  /// there is room for.
  void _show() {
    final lot = widget.inbox.next;
    final type = widget.type;
    if (lot == null) {
      Navigator.of(context).pop();
    } else if (lot is PagesLot &&
        type != null &&
        lot.asksNothing(widget.most)) {
      Navigator.of(context).pop((type: type, pages: lot.pages));
    } else {
      setState(() {
        _lot = lot;
        _busy = false;
        _chosen.clear();
        if (lot is PagesLot && (type == null || _most > 1)) {
          _chosen.addAll(Iterable.generate(math.min(_most, lot.pages.length)));
        }
      });
    }
  }

  void _tap(PagesLot lot, int i) {
    unawaited(HapticFeedback.selectionClick());
    final type = widget.type;
    if (type != null && _most == 1) {
      // The first tap is the answer.
      Navigator.of(context).pop((type: type, pages: [lot.pages[i]]));
      return;
    }
    setState(() {
      if (!_chosen.remove(i)) {
        if (_chosen.length >= _most) {
          _chosen.remove(_chosen.first);
        }
        _chosen.add(i);
      }
    });
  }

  void _tickAll(PagesLot lot, {required bool on}) => setState(() {
    _chosen.clear();
    if (on) {
      _chosen.addAll(Iterable.generate(math.min(_most, lot.pages.length)));
    }
  });

  /// As many of the ticked pages as a [type] is made of, in their order.
  void _take(PagesLot lot, EntryType type) {
    final pages = [
      for (final (i, page) in lot.pages.indexed)
        if (_chosen.contains(i)) page,
    ];
    unawaited(HapticFeedback.selectionClick());
    Navigator.of(context).pop((
      type: type,
      pages: pages.take(mostPicturesOf(type) ?? mostPages).toList(),
    ));
  }

  Future<void> _retry([String? password]) async {
    setState(() => _busy = true);
    await widget.inbox.retry(password);
    if (mounted) {
      _show();
    }
  }

  void _leaveOut() {
    widget.inbox.leaveOut();
    _show();
  }

  @override
  Widget build(BuildContext context) {
    final lot = _lot;
    final child = switch (lot) {
      LockedLot() => _Locked(
        key: ObjectKey(lot.file),
        lot: lot,
        busy: _busy,
        onOpen: _retry,
        // Alone, closing the sheet does it.
        onSkip: widget.inbox.isLast ? null : _leaveOut,
      ),
      RefusedLot() => _Refused(
        lot: lot,
        busy: _busy,
        onRetry: lot.problem == IntakeProblem.failed ? _retry : null,
        onClose: _leaveOut,
      ),
      PagesLot() || null => _pages(lot as PagesLot?),
    };
    return AnimatedSize(
      duration: reduceMotion(context) ? Duration.zero : DokkiDuration.normal,
      curve: DokkiCurves.enter,
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: DokkiSpace.lg + sheetBottomInset(context),
        ),
        child: child,
      ),
    );
  }

  static const _inset = EdgeInsets.symmetric(horizontal: DokkiSpace.gutter);

  Widget _pages(PagesLot? lot) {
    final l = context.l10n;
    final type = widget.type;
    final total = lot?.pages.length ?? 0;
    final all = _chosen.length == math.min(total, _most);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: _inset,
          child: Row(
            children: [
              Expanded(
                child: _Heading(
                  type == null ? l.intakeTitle : l.intakeWhichPages(_most),
                  name: lot?.name,
                  count: total > 1 && _most > 1
                      ? l.intakeSome(_chosen.length, total)
                      : null,
                ),
              ),
              if (total > 2 && _most > 2)
                TextButton(
                  onPressed: () => _tickAll(lot!, on: !all),
                  child: Text(all ? l.intakeNone : l.homeFilterAll),
                ),
            ],
          ),
        ),
        const SizedBox(height: DokkiSpace.lg),
        _Pictures(
          lot: lot,
          line: _glances,
          chosen: _chosen,
          // A single picture is what it is; there is nothing to tick.
          onTap: total > 1 ? (i) => _tap(lot!, i) : null,
        ),
        if (type == null) ...[
          const SizedBox(height: DokkiSpace.lg),
          _Kinds(
            onTake: lot == null || _chosen.isEmpty
                ? null
                : (type) => _take(lot, type),
          ),
        ] else if (_most > 1) ...[
          const SizedBox(height: DokkiSpace.lg),
          Padding(
            padding: _inset,
            child: FilledButton(
              onPressed: lot == null || _chosen.isEmpty
                  ? null
                  : () => _take(lot, type),
              child: Text(l.intakeAdd(math.max(1, _chosen.length))),
            ),
          ),
        ],
      ],
    );
  }
}

/// The question, and under it which file it is about.
class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.name, this.count});

  final String title;
  final String? name;

  /// "3 of 12".
  final String? count;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final small = text.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final name = this.name;
    final count = this.count;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(title, style: text.headlineSmall)),
        if (name != null || count != null) ...[
          const SizedBox(height: 2),
          Row(
            children: [
              if (name != null)
                Flexible(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: small,
                  ),
                ),
              if (count != null)
                Text(name == null ? count : '  ·  $count', style: small),
            ],
          ),
        ],
      ],
    );
  }
}

/// Document and ID, the papers; under them what is one picture. The same
/// places every time.
class _Kinds extends StatelessWidget {
  const _Kinds({required this.onTake});

  /// `null` while there is nothing to take.
  final ValueChanged<EntryType>? onTake;

  static const _rows = [
    [EntryType.document, EntryType.id],
    [EntryType.photo, EntryType.signature, EntryType.thumbprint],
  ];

  @override
  Widget build(BuildContext context) => Padding(
    padding: _TakeInSheetState._inset,
    child: AnimatedOpacity(
      duration: DokkiDuration.normal,
      opacity: onTake == null ? 0.45 : 1,
      child: IgnorePointer(
        ignoring: onTake == null,
        child: Column(
          spacing: DokkiSpace.md,
          children: [
            for (final (i, row) in _rows.indexed)
              FadeSlideIn.staggered(
                i,
                child: EvenRow(
                  spacing: DokkiSpace.md,
                  children: [
                    for (final type in row)
                      SourceButton(
                        label: EntryTypeStyle.of(type).label(context.l10n),
                        icon: EntryTypeStyle.of(type).icon,
                        onTap: () => onTake?.call(type),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// The pages beside each other, the ticked ones numbered in the order they
/// will have. One alone is shown whole.
class _Pictures extends StatelessWidget {
  const _Pictures({
    required this.lot,
    required this.line,
    required this.chosen,
    required this.onTap,
  });

  /// `null` while the files are being read.
  final PagesLot? lot;
  final _Line line;
  final Set<int> chosen;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pages = lot?.pages;
    // A small phone needs the room for the buttons.
    final height = math.min<double>(
      200,
      math.max(112, MediaQuery.sizeOf(context).height * 0.24),
    );
    if (pages == null || pages.length == 1) {
      return Padding(
        padding: _TakeInSheetState._inset,
        child: SizedBox(
          height: height,
          child: _Glance(
            key: pages == null ? null : ObjectKey(pages.single),
            page: pages?.single,
            line: line,
            fit: BoxFit.contain,
          ),
        ),
      );
    }
    final order = [
      for (var i = 0; i < pages.length; i++)
        if (chosen.contains(i)) i,
    ];
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: _TakeInSheetState._inset,
        itemCount: pages.length,
        separatorBuilder: (_, _) => const SizedBox(width: DokkiSpace.md),
        itemBuilder: (context, i) {
          final at = order.indexOf(i) + 1;
          return SizedBox(
            width: height / coverRatio,
            child: Semantics(
              button: true,
              selected: at > 0,
              label: l.slotPageOf(i + 1, pages.length),
              excludeSemantics: true,
              onTap: () => onTap?.call(i),
              child: PressScale(
                child: GestureDetector(
                  onTap: () => onTap?.call(i),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedOpacity(
                        duration: DokkiDuration.fast,
                        opacity: at > 0 || chosen.isEmpty ? 1 : 0.55,
                        child: _Glance(
                          key: ObjectKey(pages[i]),
                          page: pages[i],
                          line: line,
                        ),
                      ),
                      if (at > 0) ...[
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              DokkiRadius.chip,
                            ),
                            border: Border.all(
                              color: DokkiColors.sky,
                              width: 3,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 6,
                          top: 6,
                          child: PopIn(
                            key: ValueKey(at),
                            child: PlaceBadge(at, size: 24),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The small pictures are drawn one after the other, by one process.
final class _Line {
  Future<void> _last = Future.value();

  void add(Future<void> Function() job) => _last = _last.then((_) => job());
}

/// A small picture of one page, fetched when it comes into view.
class _Glance extends StatefulWidget {
  const _Glance({
    required this.page,
    required this.line,
    this.fit = BoxFit.cover,
    super.key,
  });

  final InPage? page;
  final _Line line;
  final BoxFit fit;

  @override
  State<_Glance> createState() => _GlanceState();
}

class _GlanceState extends State<_Glance> {
  Uint8List? _picture;

  /// It cannot be drawn; the reason is given when it is taken.
  bool _blank = false;

  @override
  void initState() {
    super.initState();
    if (widget.page case final page?) {
      widget.line.add(() => _fetch(page));
    }
  }

  Future<void> _fetch(InPage page) async {
    // A fling has passed it by before its turn came.
    if (!mounted) {
      return;
    }
    final picture = await page.glance();
    if (mounted) {
      setState(() {
        _picture = picture;
        _blank = picture == null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final picture = _picture;
    final rounded = BorderRadius.circular(DokkiRadius.chip);
    if (picture != null) {
      final image = Image.memory(
        picture,
        fit: widget.fit,
        // Headings are at the top.
        alignment: widget.fit == BoxFit.cover
            ? Alignment.topCenter
            : Alignment.center,
        excludeFromSemantics: true,
        gaplessPlayback: true,
      );
      return FadeSlideIn(
        offset: Offset.zero,
        duration: DokkiDuration.normal,
        child: widget.fit == BoxFit.contain
            // Rounded where the picture ends, not the room around it.
            ? Center(
                child: ClipRRect(borderRadius: rounded, child: image),
              )
            : ClipRRect(borderRadius: rounded, child: image),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: DokkiColors.cream.withValues(alpha: 0.08),
        borderRadius: rounded,
      ),
      child: Center(
        child: _blank
            ? const Icon(Icons.broken_image_outlined, color: Colors.white54)
            : const SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
      ),
    );
  }
}

/// The password of a locked PDF. It is used once, on this phone, and kept
/// nowhere; the pages that are taken from the PDF need none.
class _Locked extends StatefulWidget {
  const _Locked({
    required this.lot,
    required this.busy,
    required this.onOpen,
    required this.onSkip,
    super.key,
  });

  final LockedLot lot;
  final bool busy;
  final Future<void> Function(String password) onOpen;

  /// Goes on with the files that came with it.
  final VoidCallback? onSkip;

  @override
  State<_Locked> createState() => _LockedState();
}

class _LockedState extends State<_Locked> {
  final _password = TextEditingController();
  final _focus = FocusNode();

  /// Typed since the last try: what was wrong is being put right.
  bool _changed = false;

  @override
  void dispose() {
    _password.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    if (widget.busy || _password.text.isEmpty) {
      return;
    }
    await widget.onOpen(_password.text);
    if (!mounted) {
      return;
    }
    setState(() => _changed = false);
    _focus.requestFocus();
    // On a small screen the button is at the foot, and what was wrong out
    // of sight above it.
    final field = _focus.context;
    if (field != null && field.mounted) {
      await Scrollable.ensureVisible(
        field,
        alignment: 0.5,
        duration: DokkiDuration.normal,
        curve: DokkiCurves.enter,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: _TakeInSheetState._inset,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const TileIcon(Icons.lock_rounded, color: DokkiColors.sky),
              const SizedBox(width: DokkiSpace.md),
              Expanded(child: _Heading(l.intakeLocked, name: widget.lot.name)),
            ],
          ),
          const SizedBox(height: DokkiSpace.lg),
          TextField(
            controller: _password,
            focusNode: _focus,
            autofocus: true,
            // In sight: it is a name and a date of birth, on the user's own
            // phone, and hardest to type when it cannot be read.
            keyboardType: TextInputType.visiblePassword,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            enableSuggestions: false,
            enableIMEPersonalizedLearning: false,
            onChanged: (_) => setState(() => _changed = true),
            onSubmitted: (_) => _open(),
            decoration: InputDecoration(
              labelText: l.intakePassword,
              errorMaxLines: 3,
              errorText: widget.lot.wrong && !_changed
                  ? l.intakeWrongPassword
                  : null,
            ),
          ),
          const SizedBox(height: DokkiSpace.md),
          Text(
            l.intakePasswordHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: DokkiSpace.lg),
          FilledButton(
            onPressed: widget.busy || _password.text.isEmpty ? null : _open,
            child: widget.busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : Text(l.intakeOpen),
          ),
          if (widget.onSkip case final onSkip?) ...[
            const SizedBox(height: DokkiSpace.sm),
            TextButton(
              onPressed: widget.busy ? null : onSkip,
              child: Text(l.setupSkip),
            ),
          ],
        ],
      ),
    );
  }
}

/// Why a file is not taken in, and the way on.
class _Refused extends StatelessWidget {
  const _Refused({
    required this.lot,
    required this.busy,
    required this.onRetry,
    required this.onClose,
  });

  final RefusedLot lot;
  final bool busy;

  /// Where trying again may help.
  final VoidCallback? onRetry;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final retry = onRetry;
    return Padding(
      padding: _TakeInSheetState._inset,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              TileIcon(
                Icons.error_outline_rounded,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(width: DokkiSpace.md),
              Expanded(child: _Heading(l.intakeRefused, name: lot.name)),
            ],
          ),
          const SizedBox(height: DokkiSpace.lg),
          Text(
            l.intakeProblem(lot.problem.name),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: DokkiSpace.xl),
          if (retry != null) ...[
            FilledButton(
              onPressed: busy ? null : retry,
              child: Text(l.commonRetry),
            ),
            const SizedBox(height: DokkiSpace.sm),
          ],
          OutlinedButton(
            onPressed: busy ? null : onClose,
            child: Text(l.commonClose),
          ),
        ],
      ),
    );
  }
}
