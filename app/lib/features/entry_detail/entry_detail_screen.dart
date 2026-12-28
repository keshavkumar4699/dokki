/// One item (2026-12-22): its cover on a cream page with what matters
/// about it, and below, on the dark, the reason people come here — the
/// file a form wants, in the size it wants, with Download and Share at the
/// thumb. Notes, pages and earlier exports follow.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/export_copy.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/theme.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/action_button.dart';
import '../../core_ui/widgets/action_dock.dart';
import '../../core_ui/widgets/close_up.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/item_cover.dart';
import '../../core_ui/widgets/stat_row.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../core_ui/widgets/thumbnail_image.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import '../exporting/deliver.dart';
import '../exporting/export_sheet.dart';
import '../folders/move_to_folder_sheet.dart';
import '../folders/person_avatar.dart';
import '../kit/kit_actions.dart';
import '../kit/kit_choose_sheet.dart';
import '../kit/kit_copy.dart';
import '../kit/kit_providers.dart';
import '../kit/kit_size_sheet.dart';
import '../reading/paper_facts.dart';
import '../reading/paper_lines.dart';
import '../vault_list/entry_card.dart' show coverHeroTag;
import 'edit_details_sheet.dart';
import 'edit_screen.dart';
import 'version_history_sheet.dart';

/// Above this width the viewer and the details sit side by side.
const _wideBreakpoint = 720.0;

class EntryDetailScreen extends ConsumerStatefulWidget {
  const EntryDetailScreen({
    required this.entryId,
    this.fromFolder,
    this.justSaved,
    super.key,
  });

  final EntryId entryId;

  /// The person's folder this entry was opened from: their pill then
  /// leads back to it instead of opening it again on top.
  final FolderId? fromFolder;

  /// Set when the entry was saved a moment ago: what to say about it. The
  /// screen says it once, with the obvious next step as the action.
  final String? justSaved;

  @override
  ConsumerState<EntryDetailScreen> createState() => _EntryDetailScreenState();
}

class _EntryDetailScreenState extends ConsumerState<EntryDetailScreen> {
  final PageController _pages = PageController();
  int _index = 0;
  bool _busy = false;
  bool _announced = false;

  @override
  void initState() {
    super.initState();
    // For Recent on the home screen; a failure to note it is nobody's
    // problem.
    unawaited(ref.read(appGraphProvider).recents.openedEntry(widget.entryId));
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  /// Whether the vault's list has the item yet: what is said about a new
  /// one counts what is in the form kit, and that comes from the list.
  bool get _isListed {
    final all = ref.watch(entriesProvider(null));
    return all.hasError ||
        (all.valueOrNull?.any((other) => other.id == widget.entryId) ?? false);
  }

  /// The place whose size this item leaves in.
  KitSlot _slotOf(VaultEntry entry) =>
      sizeSlotOf(entry.type, entry.title, entry.tags);

  String _titleOf(VaultEntry entry) => entry.title?.isNotEmpty ?? false
      ? entry.title!
      : context.l10n.entryUntitled(entry.type.name);

  /// The file for a form, into Downloads.
  Future<bool> _download(VaultEntry entry) => downloadForForm(
    context,
    ref,
    entry.id,
    title: _titleOf(entry),
    size: ref.readKitSize(_slotOf(entry)),
  );

  /// The same file, to the share sheet.
  Future<void> _share(VaultEntry entry) async {
    setState(() => _busy = true);
    await shareForForm(
      context,
      ref,
      entry.id,
      title: _titleOf(entry),
      size: ref.readKitSize(_slotOf(entry)),
    );
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  Future<bool> _run(
    Future<Result<Object?, VaultFailure>> Function() action, {
    String? success,
  }) async {
    setState(() => _busy = true);
    final result = await action();
    if (!mounted) {
      return false;
    }
    setState(() => _busy = false);
    return result.fold(
      (_) {
        if (success != null) {
          showDone(ScaffoldMessenger.of(context), success);
        }
        return true;
      },
      (failure) {
        showFailureSnack(
          context,
          failure,
          onRetry: () => _run(action, success: success),
        );
        return false;
      },
    );
  }

  /// The editor opens on the whole entry, at the page in view: edits
  /// line up there, pages are added there, and nothing lands until Save
  /// (each edited page as one new version, the old one in history).
  Future<void> _edit(VaultEntry entry, int index) async {
    final result = await showEntryEditor(
      Navigator.of(context),
      EditExisting(entry, startIndex: index),
    );
    if (result != null && mounted) {
      showDone(ScaffoldMessenger.of(context), result.message);
    }
  }

  /// "Saved", and what comes next. For the form kit: the first thing still
  /// missing from it. Of a kind the kit has no one of yet: the offer to put
  /// it there. Otherwise: whose this is.
  void _announce(String message) {
    if (!mounted) {
      return;
    }
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final entry = ref.read(entryProvider(widget.entryId)).valueOrNull;
    if (entry == null) {
      showDone(messenger, message);
      return;
    }
    final person = entry.folderId;
    final kit = ref.read(kitProvider(person));
    final place = KitSlot.ofItem(entry.type, entry.title, entry.tags);
    final next = kit.next;
    void once(VoidCallback act) => mounted ? act() : null;
    if (kit.placesOf(entry.id).isNotEmpty) {
      showDone(
        messenger,
        '$message ${l.kitReady(kit.ready, kit.total)}.',
        nextLabel: next == null ? null : l.kitScanNext(next.shortLabel(l)),
        onNext: next == null
            ? null
            : () => once(
                () => unawaited(addForKit(context, next, person: person)),
              ),
      );
    } else if (place != null && kit[place] == null) {
      showDone(
        messenger,
        message,
        nextLabel: l.savedNextKit,
        onNext: () => once(
          () => unawaited(
            putInKit(context, ref, entry.id, place, person: person),
          ),
        ),
      );
    } else if (person == null) {
      showDone(
        messenger,
        message,
        nextLabel: l.savedNextAddPerson,
        onNext: () => once(() {
          final current = ref.read(entryProvider(widget.entryId)).valueOrNull;
          unawaited(showMoveToFolderSheet(context, current ?? entry));
        }),
      );
    } else {
      showDone(messenger, message);
    }
  }

  /// The page goes at once, with Undo; it is removed for real when the
  /// snackbar goes (no "are you sure?" — Undo is the way back).
  void _deleteAsset(Asset asset) {
    final l = context.l10n;
    final remove = ref.read(appGraphProvider).deleteAsset;
    final shownAt = _index;
    if (_index > 0) {
      setState(() => _index -= 1);
    }
    showRemoved(
      messenger: ScaffoldMessenger.of(context),
      l: l,
      removals: ref.read(pendingRemovalsProvider.notifier),
      id: asset.id,
      commit: () => remove.execute(asset.id),
      message: l.undoPageRemoved,
      openSettings: openSettingsFrom(context),
      onUndo: () {
        if (mounted) {
          setState(() => _index = shownAt);
          if (_pages.hasClients) {
            _pages.jumpToPage(shownAt);
          }
        }
      },
    );
  }

  /// The entry goes at once — the screen closes on the way back to where
  /// it was opened from — with Undo; it is deleted for real when the
  /// snackbar goes.
  void _deleteEntry(VaultEntry entry) {
    final l = context.l10n;
    final delete = ref.read(appGraphProvider).deleteEntry;
    showRemoved(
      messenger: ScaffoldMessenger.of(context),
      l: l,
      removals: ref.read(pendingRemovalsProvider.notifier),
      id: entry.id,
      commit: () => delete.execute(entry.id),
      message: l.undoEntryDeleted(entry.type.name),
      openSettings: openSettingsFrom(context),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final entry = ref.watch(entryProvider(widget.entryId));
    return entry.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(),
        body: DokkiGround(
          child: FailureState(
            copy: describeError(context.l10n, error),
            onRetry: () => ref.invalidate(entryStreamProvider(widget.entryId)),
            onBack: () => context.pop(),
          ),
        ),
      ),
      data: (entry) {
        if (entry == null || entry.isDeleted) {
          return Scaffold(
            extendBodyBehindAppBar: true,
            appBar: AppBar(),
            body: DokkiGround(
              child: EmptyState(
                icon: Icons.delete_outline,
                title: context.l10n.detailDeletedTitle,
                message: context.l10n.detailDeletedMessage,
                action: FilledButton(
                  onPressed: () => context.go(Routes.vault),
                  child: Text(context.l10n.commonBackToVault),
                ),
              ),
            ),
          );
        }
        if (widget.justSaved case final message?
            when !_announced && _isListed) {
          _announced = true;
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _announce(message),
          );
        }
        return _build(context, entry);
      },
    );
  }

  Widget _build(BuildContext context, VaultEntry entry) {
    final assets = entry.liveAssets.toList(growable: false);
    final index = _index.clamp(0, assets.length - 1);
    final current = assets[index];
    final folders = ref.watch(foldersProvider).valueOrNull;
    final folder = entry.folderId == null
        ? null
        : folders?.where((f) => f.id == entry.folderId).firstOrNull;
    final media = MediaQuery.of(context);
    final wide = media.size.width >= _wideBreakpoint;
    final cream = _CreamPage(
      foot: !wide,
      bar: _topBar(entry, assets, current),
      viewer: SizedBox(
        height: wide
            ? null
            : (media.size.height * 0.31).clamp(170.0, 420.0).toDouble(),
        child: _viewer(entry, assets, index),
      ),
      fill: wide,
      children: _facts(entry, assets, index, current, folder),
    );
    final below = _details(entry, assets, index, folder);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // The status bar sits on cream.
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        extendBody: true,
        body: DokkiGround(
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: cream),
                    Expanded(
                      child: Builder(
                        builder: (context) => ListView(
                          padding: EdgeInsets.only(
                            top: media.padding.top,
                            bottom:
                                DokkiSpace.xxl +
                                MediaQuery.paddingOf(context).bottom,
                          ),
                          children: below,
                        ),
                      ),
                    ),
                  ],
                )
              : Builder(
                  builder: (context) => ListView(
                    padding: EdgeInsets.only(
                      bottom:
                          DokkiSpace.xxl + MediaQuery.paddingOf(context).bottom,
                    ),
                    children: [cream, ...below],
                  ),
                ),
        ),
        // Edit and Share, and Download — the one thing this page is for —
        // taking the rest of the width.
        bottomNavigationBar: ActionDock(
          children: [
            DockButton(
              icon: Icons.auto_fix_high_rounded,
              label: context.l10n.detailActionEdit,
              onTap: _busy ? null : () => _edit(entry, index),
            ),
            DockButton(
              icon: Icons.ios_share_rounded,
              label: context.l10n.commonShare,
              onTap: _busy ? null : () => _share(entry),
            ),
            const SizedBox(width: DokkiSpace.sm),
            Expanded(
              child: ActionButton(
                label: context.l10n.kitDownload,
                doneLabel: context.l10n.kitDownloaded,
                icon: Icons.download_rounded,
                onPressed: _busy ? null : () => _download(entry),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topBar(VaultEntry entry, List<Asset> assets, Asset current) {
    final l = context.l10n;
    return CreamBar(
      backLabel: l.commonBack,
      onBack: () => context.canPop() ? context.pop() : context.go(Routes.vault),
      actions: [
        RoundButton(
          icon: Icons.history_rounded,
          tooltip: l.detailActionHistory,
          size: 38,
          outlined: true,
          onPressed: _busy
              ? null
              : () => showVersionHistorySheet(context, current),
        ),
        PopupMenuButton<String>(
          tooltip: l.commonMore,
          padding: EdgeInsets.zero,
          onSelected: (value) => switch (value) {
            'details' => showEditDetailsSheet(context, entry),
            'move' => showMoveToFolderSheet(context, entry),
            'export' => showExportSheet(context, entry, visible: current),
            'remove' => _deleteAsset(current),
            'delete' => _deleteEntry(entry),
            _ => null,
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'details',
              child: _MenuRow(
                icon: Icons.edit_outlined,
                label: l.detailEditDetails,
              ),
            ),
            PopupMenuItem(
              value: 'move',
              child: _MenuRow(
                icon: Icons.drive_file_move_outline,
                label: l.detailMoveToFolder,
              ),
            ),
            PopupMenuItem(
              value: 'export',
              child: _MenuRow(icon: Icons.tune_rounded, label: l.exportTitle),
            ),
            if (assets.length > 1)
              PopupMenuItem(
                value: 'remove',
                enabled: !_busy,
                child: _MenuRow(
                  icon: Icons.remove_circle_outline_rounded,
                  label: l.detailRemove,
                ),
              ),
            PopupMenuItem(
              value: 'delete',
              child: _MenuRow(
                icon: Icons.delete_outline_rounded,
                label: l.commonDelete,
                // The menu is white, like the cream page it opens on.
                color: DokkiTheme.cream().colorScheme.error,
              ),
            ),
          ],
          child: const ExcludeSemantics(
            child: SizedBox.square(
              dimension: 48,
              child: Center(
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: CircleBorder(
                      side: BorderSide(color: Colors.black26),
                    ),
                  ),
                  child: SizedBox.square(
                    dimension: 38,
                    child: Icon(
                      Icons.more_horiz_rounded,
                      size: 20,
                      color: DokkiColors.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Viewer ────────────────────────────────────────────────────────────
  Widget _viewer(VaultEntry entry, List<Asset> assets, int index) => Stack(
    children: [
      PageView.builder(
        controller: _pages,
        clipBehavior: Clip.none,
        itemCount: assets.length,
        onPageChanged: (i) {
          unawaited(HapticFeedback.selectionClick());
          setState(() => _index = i);
        },
        itemBuilder: (context, i) => _PageParallax(
          controller: _pages,
          page: i,
          fallbackPage: index,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DokkiSpace.xl,
              vertical: DokkiSpace.sm,
            ),
            child: _AssetViewer(
              key: ValueKey(assets[i].id),
              versionId: assets[i].currentVersionId,
              aspectRatio: _aspectOf(assets[i]),
              type: entry.type,
              heroTag: i == 0 ? coverHeroTag(entry.id) : null,
              onTap: () => unawaited(_lookCloser(entry.type, assets, i)),
            ),
          ),
        ),
      ),
      // Work in progress: a thin line under the picture instead of a
      // spinner over it. It exists only while busy: an indeterminate bar
      // keeps the frame clock ticking even at opacity 0.
      if (_busy)
        const Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(width: 120, child: LinearProgressIndicator()),
        ),
    ],
  );

  /// Whether it is a paper: then what is printed on it is read.
  static bool _isPaper(EntryType type) =>
      type == EntryType.id || type == EntryType.document;

  /// The pages over the whole screen, to read what is on them, or [copying]
  /// from them.
  Future<void> _lookCloser(
    EntryType type,
    List<Asset> assets,
    int index, {
    bool copying = false,
  }) {
    final l = context.l10n;
    return showCloseUp(
      context,
      count: assets.length,
      index: index,
      mode: _isPaper(type)
          ? copyTextMode(l, [
              for (final asset in assets) asset.currentVersionId,
            ], on: copying)
          : null,
      aspectOf: (i) => _aspectOf(assets[i]),
      labelOf: assets.length == 1
          ? null
          : (i) => _slotLabel(l, assets[i], i, assets.length),
      picture: (_, i) => ThumbnailImage(
        versionId: assets[i].currentVersionId,
        size: ThumbnailSizeClass.l,
        standIn: ThumbnailSizeClass.m,
        type: type,
        fit: BoxFit.contain,
      ),
    );
  }

  static double _aspectOf(Asset asset) {
    final meta = asset.currentVersion?.meta;
    if (meta == null || meta.width <= 0 || meta.height <= 0) {
      return 1;
    }
    return meta.width / meta.height;
  }

  /// Under the picture, still on cream: which page, the name, whose it
  /// is, and three figures — or, of a paper, what it says.
  List<Widget> _facts(
    VaultEntry entry,
    List<Asset> assets,
    int index,
    Asset current,
    Folder? folder,
  ) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final now = ref.read(appGraphProvider).context.now();
    final meta = current.currentVersion?.meta;
    final kind = EntryTypeStyle.of(entry.type);
    const quiet = Color(0xFF5E595F);
    final figures = StatRow([
      Stat(
        l.statPicture,
        Icons.photo_size_select_large_rounded,
        '${meta?.width ?? '?'} × ${meta?.height ?? '?'}',
      ),
      switch (entry.type) {
        EntryType.document => Stat(
          l.detailSectionPages,
          Icons.auto_stories_rounded,
          '${assets.length}',
        ),
        EntryType.id => Stat(
          l.statSides,
          Icons.flip_rounded,
          '${assets.length}/2',
        ),
        _ => Stat(l.statKind, kind.icon, kind.label(l)),
      },
      Stat(
        l.statAdded,
        Icons.schedule_rounded,
        relativeTime(l, entry.createdAt, now),
      ),
    ]);
    return [
      if (assets.length > 1)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (assets.length <= 12) ...[
              PageDots(
                count: assets.length,
                index: index,
                color: DokkiColors.ink,
              ),
              const SizedBox(width: DokkiSpace.md),
            ],
            AnimatedSwitcher(
              duration: DokkiDuration.normal,
              child: Text(
                _slotLabel(l, current, index, assets.length),
                key: ValueKey(index),
                style: text.labelMedium?.copyWith(color: quiet),
              ),
            ),
          ],
        ),
      const SizedBox(height: DokkiSpace.sm),
      // The name is the file's name: a tap changes it.
      Semantics(
        button: true,
        hint: l.detailEditDetails,
        child: InkWell(
          borderRadius: BorderRadius.circular(DokkiRadius.chip),
          onTap: () => showEditDetailsSheet(context, entry),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  _titleOf(entry),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: text.headlineSmall?.copyWith(color: DokkiColors.ink),
                ),
              ),
              const SizedBox(width: DokkiSpace.sm),
              const Icon(Icons.edit_rounded, size: 17, color: quiet),
            ],
          ),
        ),
      ),
      const SizedBox(height: 2),
      Center(
        child: folder == null
            ? Text(
                kind.label(l),
                style: text.titleLarge?.copyWith(color: quiet, fontSize: 18),
              )
            : _PersonPill(
                key: ValueKey(folder.id),
                folder: folder,
                face: ref.watch(facesProvider)[folder.id],
                onTap: () => widget.fromFolder == folder.id
                    ? context.pop()
                    : context.push(Routes.folder(folder.id)),
              ),
      ),
      const SizedBox(height: DokkiSpace.lg),
      if (_isPaper(entry.type))
        PaperFacts(
          pages: entry.type == EntryType.id
              ? [for (final side in assets) side.currentVersionId]
              : [current.currentVersionId],
          figures: figures,
          onAll: () =>
              unawaited(_lookCloser(entry.type, assets, index, copying: true)),
        )
      else
        figures,
    ];
  }

  // ── Everything on the dark ────────────────────────────────────────────
  List<Widget> _details(
    VaultEntry entry,
    List<Asset> assets,
    int index,
    Folder? folder,
  ) {
    final l = context.l10n;
    final hasNote = entry.note?.isNotEmpty ?? false;
    final tags = visibleTags(entry.tags);
    const gutter = EdgeInsets.symmetric(horizontal: DokkiSpace.gutter);
    return [
      FadeSlideIn.staggered(
        1,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            DokkiSpace.gutter,
            DokkiSpace.xl,
            DokkiSpace.gutter,
            0,
          ),
          child: _ForForms(slot: _slotOf(entry)),
        ),
      ),
      FadeSlideIn.staggered(
        2,
        child: Padding(
          padding: gutter.copyWith(top: DokkiSpace.md),
          child: _KitPlaces(entry: entry, folder: folder),
        ),
      ),
      if (entry.type != EntryType.signature &&
          entry.type != EntryType.thumbprint)
        FadeSlideIn.staggered(
          2,
          child: Padding(
            padding: gutter.copyWith(top: DokkiSpace.sm),
            child: _KitRow(
              icon: Icons.draw_rounded,
              title: entry.type == EntryType.photo
                  ? l.copyOpenPhoto
                  : l.copyOpen,
              detail: entry.type == EntryType.photo
                  ? l.copyOpenPhotoBody
                  : l.copyOpenBody,
              onTap: () => unawaited(context.push(Routes.copy([entry.id]))),
            ),
          ),
        ),
      // ── Pages strip (documents) ───────────────────────────────────────
      if (entry.type == EntryType.document && assets.length > 1) ...[
        _Title(l.detailSectionPages),
        FadeSlideIn.staggered(
          2,
          child: _PageStrip(
            assets: assets,
            selected: index,
            type: entry.type,
            busy: _busy,
            onSelect: (i) => _pages.animateToPage(
              i,
              duration: DokkiDuration.slow,
              curve: DokkiCurves.enter,
            ),
            onReorder: (ordered) => _run(
              () => ref
                  .read(appGraphProvider)
                  .reorderPages
                  .execute(entry.id, ordered),
            ),
          ),
        ),
      ],
      // ── Note and tags ─────────────────────────────────────────────────
      _Title(
        l.detailNotes,
        action: KeyButton(
          icon: hasNote ? Icons.edit_rounded : Icons.add_rounded,
          tooltip: l.detailAddNote,
          size: const Size(46, 34),
          onPressed: () => showEditDetailsSheet(context, entry, note: true),
        ),
      ),
      if (hasNote || tags.isNotEmpty)
        FadeSlideIn.staggered(
          3,
          child: Padding(
            padding: gutter,
            child: DokkiPanel(
              radius: DokkiRadius.tile,
              onTap: () => showEditDetailsSheet(context, entry, note: true),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hasNote)
                      Text(
                        entry.note!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    if (tags.isNotEmpty) ...[
                      if (hasNote) const SizedBox(height: DokkiSpace.md),
                      Wrap(
                        spacing: DokkiSpace.sm,
                        runSpacing: DokkiSpace.sm,
                        children: [for (final tag in tags) _TagPill(tag)],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        )
      else
        Padding(
          padding: gutter,
          child: Text(
            l.detailNotesHint,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      _ExportHistory(entryId: entry.id, title: _titleOf(entry)),
    ];
  }

  static String _slotLabel(
    AppLocalizations l,
    Asset asset,
    int index,
    int total,
  ) => switch (asset.role) {
    AssetRole.idFront => l.slotFront,
    AssetRole.idBack => l.slotBack,
    AssetRole.page => l.slotPageOf(index + 1, total),
    AssetRole.primary => '${index + 1} / $total',
  };
}

/// The cream part of the page: its bar, the picture, the facts. It ends in
/// round corners over the dark; side by side with it, it is the whole
/// height.
class _CreamPage extends StatelessWidget {
  const _CreamPage({
    required this.foot,
    required this.fill,
    required this.bar,
    required this.viewer,
    required this.children,
  });

  final bool foot;
  final bool fill;
  final Widget bar;
  final Widget viewer;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => CreamZone(
    borderRadius: foot
        ? const BorderRadius.vertical(bottom: Radius.circular(DokkiRadius.bar))
        : BorderRadius.zero,
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        DokkiSpace.md,
        MediaQuery.paddingOf(context).top + DokkiSpace.sm,
        DokkiSpace.md,
        DokkiSpace.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          bar,
          const SizedBox(height: DokkiSpace.sm),
          if (fill) Expanded(child: viewer) else viewer,
          const SizedBox(height: DokkiSpace.sm),
          for (final (i, child) in children.indexed)
            FadeSlideIn.staggered(i, child: child),
        ],
      ),
    ),
  );
}

/// The size this item leaves in: its shape, one tap from the others, and
/// the file-size limit as a card that fills — drag it to change it.
class _ForForms extends ConsumerWidget {
  const _ForForms({required this.slot});

  final KitSlot slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final size = ref.watchKitSize(slot);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PillHeading(
          title: l.detailForForms,
          detail: size.label(l),
          action: l.kitSizeChange,
          onAction: () => showKitSizeSheet(context, slot),
        ),
        const SizedBox(height: DokkiSpace.lg),
        _LimitCard(slot: slot, size: size),
      ],
    );
  }
}

/// The form kits this item is in, each with the way out — and, while it is
/// not in the kit of the one it belongs to, the one tap that puts it
/// there. Nothing gets into a kit without that tap.
class _KitPlaces extends ConsumerWidget {
  const _KitPlaces({required this.entry, required this.folder});

  final VaultEntry entry;
  final Folder? folder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final folder = this.folder;
    final holder = folder == null || isOwnFolder(folder) ? null : folder;
    final kits = ref.watch(kitsProvider);
    final people = {
      for (final other in ref.watch(foldersProvider).valueOrNull ?? <Folder>[])
        other.id: other,
    };
    final mine = [
      for (final MapEntry(key: whose, value: kit) in kits.entries)
        for (final slot in kit.placesOf(entry.id)) (whose, slot),
    ];
    final place = KitSlot.ofItem(entry.type, entry.title, entry.tags);
    final there = place == null ? null : kits[holder?.id]?[place];

    Future<void> use() async {
      final slot = place ?? await askKitPlace(context);
      if (slot != null && context.mounted) {
        await putInKit(context, ref, entry.id, slot, person: holder?.id);
      }
    }

    return Column(
      children: [
        for (final (whose, slot) in mine) ...[
          _KitRow(
            icon: Icons.check_circle_rounded,
            title: switch (people[whose]) {
              null => l.kitUsed,
              final person => l.kitUsedFor(firstNameOf(person)),
            },
            detail: slot.label(l),
            onTap: () =>
                context.push(whose == null ? Routes.kit : Routes.kitOf(whose)),
            onTakeOut: () => takeOutOfKit(context, ref, slot, person: whose),
          ),
          const SizedBox(height: DokkiSpace.sm),
        ],
        if (!mine.any((place) => place.$1 == holder?.id))
          _KitRow(
            icon: Icons.add_circle_outline_rounded,
            title: holder == null ? l.kitUse : l.kitUseFor(firstNameOf(holder)),
            detail: [
              if (place != null) place.label(l),
              if (there != null) l.kitInsteadOf(titleOf(l, there)),
            ].join(' · '),
            onTap: () => unawaited(use()),
          ),
      ],
    );
  }
}

class _KitRow extends StatelessWidget {
  const _KitRow({
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
    this.onTakeOut,
  });

  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback onTap;
  final VoidCallback? onTakeOut;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final onTakeOut = this.onTakeOut;
    return DokkiPanel(
      radius: DokkiRadius.tile,
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Icon(icon, size: 26, color: DokkiColors.sky),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleSmall),
                  if (detail.isNotEmpty)
                    Text(
                      detail,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            if (onTakeOut != null)
              IconButton(
                icon: const Icon(Icons.remove_circle_outline_rounded),
                tooltip: l.kitTakeOut,
                onPressed: onTakeOut,
              )
            else
              const SizedBox(width: DokkiSpace.sm),
          ],
        ),
      ),
    );
  }
}

/// "Up to 50 KB", filled as far as that is along the scale. A finger drawn
/// across it changes the limit.
class _LimitCard extends ConsumerWidget {
  const _LimitCard({required this.slot, required this.size});

  final KitSlot slot;
  final KitSize size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final steps = size.steps;
    final last = steps.length - 1;
    final sizes = ref.read(kitSizesProvider.notifier);
    void step(int to) {
      final at = to.clamp(0, last);
      if (steps[at] != size.maxKB) {
        unawaited(HapticFeedback.selectionClick());
        sizes.show(slot, size.withMaxKB(steps[at]));
      }
    }

    void keep() => unawaited(sizes.choose(slot, ref.readKitSize(slot)));
    String label(int to) => KitSize.kbLabel(steps[to.clamp(0, last)]);
    // The words stay inside the blue, so the least it shows is their width.
    final fill = 0.34 + 0.66 * (size.step / last);
    return Semantics(
      slider: true,
      label: l.kitLimit,
      value: label(size.step),
      increasedValue: label(size.step + 1),
      decreasedValue: label(size.step - 1),
      onIncrease: () {
        step(size.step + 1);
        keep();
      },
      onDecrease: () {
        step(size.step - 1);
        keep();
      },
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, box) {
          void at(double x) =>
              step(((x / box.maxWidth - 0.34) / 0.66 * last).round());
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragUpdate: (drag) => at(drag.localPosition.dx),
            onHorizontalDragEnd: (_) => keep(),
            onTapUp: (tap) {
              at(tap.localPosition.dx);
              keep();
            },
            child: FillCard(
              value: fill,
              height: 86,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.kitLimit,
                            style: text.labelLarge?.copyWith(
                              color: DokkiColors.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            size.limitLabel(l),
                            style: text.titleLarge?.copyWith(
                              color: DokkiColors.ink,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.swap_horiz_rounded,
                      color: fill > 0.92 ? DokkiColors.ink : DokkiColors.cream,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A heading on the dark, with its one action.
class _Title extends StatelessWidget {
  const _Title(this.title, {this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      DokkiSpace.gutter,
      DokkiSpace.xl,
      DokkiSpace.gutter,
      DokkiSpace.sm,
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        ?action,
      ],
    ),
  );
}

/// Recent exports of this entry (§11.7): every run is a row, successful
/// ones can be shared again while their artifact lives, and any can be
/// re-run against the exact versions it recorded. Nothing at all until
/// there is a first export — the action row is the way in.
class _ExportHistory extends ConsumerWidget {
  const _ExportHistory({required this.entryId, required this.title});

  final EntryId entryId;

  /// The item's name, for the files.
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(exportHistoryProvider(entryId));
    final records = history.valueOrNull ?? const [];
    if (records.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Title(context.l10n.detailSectionRecentExports),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.gutter),
          child: Card(
            child: Column(
              children: [
                for (final (i, record) in records.take(5).indexed) ...[
                  if (i > 0) const Divider(indent: DokkiSpace.lg),
                  _ExportRow(entryId: entryId, title: title, record: record),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A file made earlier: what it was, and what can be done with it now.
/// While the file is still here that is three things, on a line of their
/// own: beside the words they would leave them no room.
class _ExportRow extends ConsumerWidget {
  const _ExportRow({
    required this.entryId,
    required this.title,
    required this.record,
  });

  final EntryId entryId;
  final String title;
  final ExportRecordSummary record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final now = ref.read(appGraphProvider).context.now();
    final expires = record.artifactExpiresAt;
    final kept = record.artifactBlobId != null;
    final what = [
      formatLabel(OutputFormat.fromDbValue(record.format) ?? OutputFormat.jpeg),
      if (record.actualBytes != null) formatBytes(record.actualBytes!),
      if (record.status != 'SUCCESS') l.exportStatus(record.status),
    ].join(' · ');
    final details = [
      describeExportPurpose(l, record),
      if (record.format == OutputFormat.pdf.dbValue && record.pageCount != null)
        l.entryPageCount(record.pageCount!)
      else if (record.outWidth != null && record.outHeight != null)
        '${record.outWidth} × ${record.outHeight}',
      relativeTime(l, record.createdAt, now),
      if (kept && record.retainArtifact && expires != null)
        describeKept(l, expires, now),
    ].join(' · ');
    final actions = [
      if (record.warnings.isNotEmpty)
        Tooltip(
          message: record.warnings
              .map((w) => describeExportWarning(l, w))
              .join('\n'),
          triggerMode: TooltipTriggerMode.tap,
          child: Padding(
            padding: const EdgeInsets.all(DokkiSpace.md),
            child: Icon(
              Icons.info_outline,
              size: 20,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      if (kept) ...[
        IconButton(
          tooltip: l.commonShare,
          icon: const Icon(Icons.ios_share_rounded),
          onPressed: () => shareExport(context, ref, [record.id], title: title),
        ),
        IconButton(
          tooltip: l.commonSaveToDownloads,
          icon: const Icon(Icons.download_outlined),
          onPressed: () =>
              saveExportToDownloads(context, ref, [record.id], title: title),
        ),
      ],
      IconButton(
        tooltip: l.exportAgain,
        icon: const Icon(Icons.replay_outlined),
        onPressed: () =>
            showExportAgainSheet(context, entryId, record.id, title: title),
      ),
    ];
    return Padding(
      padding: EdgeInsets.fromLTRB(
        DokkiSpace.lg,
        DokkiSpace.md,
        DokkiSpace.sm,
        kept ? 0 : DokkiSpace.md,
      ),
      child: Row(
        crossAxisAlignment: kept
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Icon(
            switch (record.status) {
              'SUCCESS' => Icons.check_circle_outline,
              'CANCELLED' => Icons.remove_circle_outline,
              _ => Icons.error_outline,
            },
            color: record.status == 'FAILED'
                ? scheme.error
                : scheme.onSurfaceVariant,
          ),
          const SizedBox(width: DokkiSpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(what, style: text.bodyMedium),
                const SizedBox(height: 2),
                Text(
                  details,
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (kept)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: actions,
                  ),
              ],
            ),
          ),
          if (!kept) ...actions,
        ],
      ),
    );
  }
}

/// Shrinks and dims a page in proportion to its distance from the
/// viewport centre, so swiping between pages reads as depth, not a slide.
class _PageParallax extends StatelessWidget {
  const _PageParallax({
    required this.controller,
    required this.page,
    required this.fallbackPage,
    required this.child,
  });

  final PageController controller;
  final int page;
  final int fallbackPage;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) {
      return child;
    }
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final position =
            controller.hasClients && controller.position.hasContentDimensions
            ? controller.page ?? fallbackPage.toDouble()
            : fallbackPage.toDouble();
        final distance = (position - page).abs().clamp(0.0, 1.0);
        return Transform.scale(
          scale: 1 - 0.08 * distance,
          child: Opacity(opacity: 1 - 0.35 * distance, child: child),
        );
      },
      child: child,
    );
  }
}

/// One asset in the viewer: the current version's large preview, with the
/// grid's medium preview as a stand-in and a hero for the cover.
class _AssetViewer extends ConsumerStatefulWidget {
  const _AssetViewer({
    required this.versionId,
    required this.aspectRatio,
    required this.type,
    required this.onTap,
    this.heroTag,
    super.key,
  });

  final VersionId versionId;
  final double aspectRatio;
  final EntryType type;
  final VoidCallback onTap;
  final String? heroTag;

  @override
  ConsumerState<_AssetViewer> createState() => _AssetViewerState();
}

class _AssetViewerState extends ConsumerState<_AssetViewer> {
  /// The version whose pixels are on screen. Lags behind
  /// `widget.versionId` until the new version's preview is decrypted, so
  /// a save never flashes a placeholder.
  VersionId? _shown;
  double _shownAspect = 1;

  @override
  Widget build(BuildContext context) {
    final current = widget.versionId;
    // Nothing decrypted is watched while the vault is shut (LockGate).
    final ready =
        ref.watch(vaultOpenProvider) &&
        ref.watch(
          thumbnailBytesProvider((
            versionId: current,
            size: ThumbnailSizeClass.l,
          )).select((state) => !state.isLoading),
        );
    if (_shown == null || (ready && _shown != current)) {
      _shown = current;
      _shownAspect = widget.aspectRatio;
    }
    final shown = _shown!;

    final corners = BorderRadius.circular(DokkiRadius.button);
    return Center(
      child: KeyedSubtree(
        key: ValueKey(shown),
        child: AspectRatio(
          aspectRatio: _shownAspect,
          child: Semantics(
            button: true,
            label: context.l10n.closeUpOpen,
            child: GestureDetector(
              onTap: widget.onTap,
              child: CoverHero(
                tag: widget.heroTag,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: corners,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.24),
                        blurRadius: 22,
                        offset: const Offset(-3, 10),
                      ),
                    ],
                  ),
                  child: ThumbnailImage(
                    versionId: shown,
                    size: ThumbnailSizeClass.l,
                    standIn: ThumbnailSizeClass.m,
                    type: widget.type,
                    fit: BoxFit.contain,
                    borderRadius: corners,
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

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(
        icon,
        size: 20,
        color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      const SizedBox(width: DokkiSpace.md),
      Flexible(
        child: Text(label, style: TextStyle(color: color)),
      ),
    ],
  );
}

/// The person an entry is filed under, as a pill with their face; opens
/// their folder.
class _PersonPill extends StatelessWidget {
  const _PersonPill({
    required this.folder,
    required this.face,
    required this.onTap,
    super.key,
  });

  final Folder folder;

  /// Their newest photo here, for someone without a picture of their own.
  final VersionId? face;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PopIn(
      from: 0.8,
      child: PressScale(
        child: Material(
          color: scheme.surfaceContainerHigh,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(5, 5, 10, 5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PersonAvatar(folder: folder, size: 28, fallback: face),
                  const SizedBox(width: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 160),
                    child: Text(
                      folder.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill(this.tag);

  final String tag;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: scheme.surfaceContainer,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          '#$tag',
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ),
    );
  }
}

class _PageStrip extends StatelessWidget {
  const _PageStrip({
    required this.assets,
    required this.selected,
    required this.type,
    required this.busy,
    required this.onSelect,
    required this.onReorder,
  });

  final List<Asset> assets;
  final int selected;
  final EntryType type;
  final bool busy;
  final ValueChanged<int> onSelect;
  final ValueChanged<List<AssetId>> onReorder;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 96,
      child: ReorderableListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.gutter),
        buildDefaultDragHandles: false,
        itemCount: assets.length,
        // `onReorderItem` already accounts for the removed item, so `to`
        // is the final index (no `to - 1` adjustment as with `onReorder`).
        onReorderItem: (from, to) {
          if (busy) {
            return;
          }
          final ids = assets.map((a) => a.id).toList();
          final moved = ids.removeAt(from);
          ids.insert(to, moved);
          onReorder(ids);
        },
        proxyDecorator: (child, index, animation) => AnimatedBuilder(
          animation: animation,
          builder: (context, child) => Transform.scale(
            scale: 1 + 0.06 * Curves.easeOut.transform(animation.value),
            child: child,
          ),
          child: child,
        ),
        itemBuilder: (context, i) => ReorderableDelayedDragStartListener(
          key: ValueKey(assets[i].id),
          index: i,
          child: Padding(
            padding: const EdgeInsets.only(right: DokkiSpace.sm),
            child: GestureDetector(
              onTap: () => onSelect(i),
              child: AnimatedContainer(
                duration: DokkiDuration.fast,
                width: 72,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(DokkiRadius.chip),
                  border: Border.all(
                    color: i == selected
                        ? scheme.secondary
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ThumbnailImage(
                      versionId: assets[i].currentVersionId,
                      size: ThumbnailSizeClass.s,
                      type: type,
                      borderRadius: BorderRadius.circular(DokkiRadius.chip - 2),
                    ),
                    Positioned(
                      left: 4,
                      bottom: 4,
                      child: _PageNumber('${i + 1}'),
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

class _PageNumber extends StatelessWidget {
  const _PageNumber(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: Colors.black.withValues(alpha: 0.55),
      shape: const StadiumBorder(),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
