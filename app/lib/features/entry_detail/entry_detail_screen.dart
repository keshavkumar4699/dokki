/// One entry: a rounded viewer over its assets (pages / ID sides), the
/// title and details under it, and a dock of actions at the bottom.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/export_copy.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/thumbnail_image.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import '../exporting/export_sheet.dart';
import '../folders/move_to_folder_sheet.dart';
import '../folders/person_avatar.dart';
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

  /// Share in one tap: the item as it is, to the share sheet.
  Future<void> _share(VaultEntry entry) async {
    setState(() => _busy = true);
    await shareNow(context, ref, entry);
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

  /// "Saved", and what most people do next: file it under a person when
  /// it is in no one's folder, otherwise send it where it is needed.
  void _announce(String message) {
    if (!mounted) {
      return;
    }
    final l = context.l10n;
    final entry = ref.read(entryProvider(widget.entryId)).valueOrNull;
    if (entry == null) {
      showDone(ScaffoldMessenger.of(context), message);
      return;
    }
    final filed = entry.folderId != null;
    showDone(
      ScaffoldMessenger.of(context),
      message,
      nextLabel: filed ? l.savedNextExport : l.savedNextAddPerson,
      onNext: () {
        if (!mounted) {
          return;
        }
        final current =
            ref.read(entryProvider(widget.entryId)).valueOrNull ?? entry;
        unawaited(
          filed
              ? showExportSheet(context, current)
              : showMoveToFolderSheet(context, current),
        );
      },
    );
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
        appBar: AppBar(),
        body: FailureState(
          copy: describeError(context.l10n, error),
          onRetry: () => ref.invalidate(entryStreamProvider(widget.entryId)),
          onBack: () => context.pop(),
        ),
      ),
      data: (entry) {
        if (entry == null || entry.isDeleted) {
          return Scaffold(
            appBar: AppBar(),
            body: EmptyState(
              icon: Icons.delete_outline,
              title: context.l10n.detailDeletedTitle,
              message: context.l10n.detailDeletedMessage,
              action: FilledButton.tonal(
                onPressed: () => context.go(Routes.vault),
                child: Text(context.l10n.commonBackToVault),
              ),
            ),
          );
        }
        if (widget.justSaved case final message? when !_announced) {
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
    final scheme = Theme.of(context).colorScheme;
    final assets = entry.liveAssets.toList(growable: false);
    final index = _index.clamp(0, assets.length - 1);
    final current = assets[index];
    final title = entry.title?.isNotEmpty ?? false
        ? entry.title!
        : context.l10n.entryUntitled(entry.type.name);
    final folders = ref.watch(foldersProvider).valueOrNull;
    final folder = entry.folderId == null
        ? null
        : folders?.where((f) => f.id == entry.folderId).firstOrNull;
    return Scaffold(
      appBar: AppBar(
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_horiz_rounded),
            onSelected: (value) => switch (value) {
              'details' => showEditDetailsSheet(context, entry),
              'move' => showMoveToFolderSheet(context, entry),
              'remove' => _deleteAsset(current),
              'delete' => _deleteEntry(entry),
              _ => null,
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'details',
                child: _MenuRow(
                  icon: Icons.edit_outlined,
                  label: context.l10n.detailEditDetails,
                ),
              ),
              PopupMenuItem(
                value: 'move',
                child: _MenuRow(
                  icon: Icons.drive_file_move_outline,
                  label: context.l10n.detailMoveToFolder,
                ),
              ),
              if (assets.length > 1)
                PopupMenuItem(
                  value: 'remove',
                  enabled: !_busy,
                  child: _MenuRow(
                    icon: Icons.remove_circle_outline_rounded,
                    label: context.l10n.detailRemove,
                  ),
                ),
              PopupMenuItem(
                value: 'delete',
                child: _MenuRow(
                  icon: Icons.delete_outline_rounded,
                  label: context.l10n.commonDelete,
                  color: scheme.error,
                ),
              ),
            ],
          ),
          const SizedBox(width: DokkiSpace.xs),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= _wideBreakpoint;
          final viewer = _viewer(entry, assets, index, current);
          final details = _details(
            entry,
            assets,
            index,
            current,
            title,
            folder,
          );
          if (wide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      DokkiSpace.lg,
                      0,
                      0,
                      DokkiSpace.lg,
                    ),
                    child: viewer,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: DokkiSpace.xxl),
                    children: details,
                  ),
                ),
              ],
            );
          }
          return ListView(
            padding: const EdgeInsets.only(bottom: DokkiSpace.xxl),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.lg),
                child: SizedBox(
                  height: MediaQuery.sizeOf(context).height * 0.5,
                  child: viewer,
                ),
              ),
              ...details,
            ],
          );
        },
      ),
      // Everything a visit is usually for, under the thumb: export is the
      // one filled button; editing, sharing in one tap and history sit
      // beside it.
      bottomNavigationBar: _ActionDock(
        actions: [
          _DockButton(
            icon: Icons.tune_rounded,
            label: context.l10n.detailActionEdit,
            onTap: _busy ? null : () => _edit(entry, index),
          ),
          _DockButton(
            icon: Icons.share_rounded,
            label: context.l10n.commonShare,
            onTap: _busy ? null : () => _share(entry),
          ),
          _DockButton(
            icon: Icons.history_rounded,
            label: context.l10n.detailActionHistory,
            badge: current.versions.length > 1
                ? '${current.versions.length}'
                : null,
            onTap: _busy
                ? null
                : () => showVersionHistorySheet(context, current),
          ),
        ],
        primary: FilledButton.icon(
          onPressed: _busy
              ? null
              : () => showExportSheet(context, entry, visible: current),
          icon: const Icon(Icons.ios_share_rounded, size: 20),
          label: Text(
            context.l10n.detailActionExport,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

  // ── Viewer ────────────────────────────────────────────────────────────
  Widget _viewer(
    VaultEntry entry,
    List<Asset> assets,
    int index,
    Asset current,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(DokkiRadius.card + 6);
    return Column(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: radius,
            child: ColoredBox(
              color: scheme.surfaceContainer,
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _pages,
                    itemCount: assets.length,
                    onPageChanged: (i) => setState(() => _index = i),
                    itemBuilder: (context, i) => _PageParallax(
                      controller: _pages,
                      page: i,
                      fallbackPage: index,
                      child: Padding(
                        padding: const EdgeInsets.all(DokkiSpace.xl),
                        child: _AssetViewer(
                          key: ValueKey(assets[i].id),
                          versionId: assets[i].currentVersionId,
                          aspectRatio: _aspectOf(assets[i]),
                          type: entry.type,
                          heroTag: i == 0 ? coverHeroTag(entry.id) : null,
                        ),
                      ),
                    ),
                  ),
                  // Work in progress: a thin brass line along the bottom
                  // edge and a touch of dimming, instead of a modal spinner
                  // over the image. The bar exists only while busy: an
                  // indeterminate one keeps animating (and the frame clock
                  // ticking) even at opacity 0.
                  Positioned.fill(
                    child: IgnorePointer(
                      ignoring: !_busy,
                      child: AnimatedOpacity(
                        duration: DokkiDuration.normal,
                        opacity: _busy ? 1 : 0,
                        child: ColoredBox(
                          color: scheme.scrim.withValues(alpha: 0.12),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: _busy
                                ? LinearProgressIndicator(
                                    minHeight: 3,
                                    color: scheme.tertiary,
                                    backgroundColor: Colors.transparent,
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (assets.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: DokkiSpace.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (assets.length <= 12) ...[
                  PageDots(count: assets.length, index: index),
                  const SizedBox(width: DokkiSpace.md),
                ],
                AnimatedSwitcher(
                  duration: DokkiDuration.normal,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0, 0.4),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: Text(
                    _slotLabel(context.l10n, current, index, assets.length),
                    key: ValueKey(index),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  static double _aspectOf(Asset asset) {
    final meta = asset.currentVersion?.meta;
    if (meta == null || meta.width <= 0 || meta.height <= 0) {
      return 1;
    }
    return meta.width / meta.height;
  }

  // ── Everything below the viewer ───────────────────────────────────────
  List<Widget> _details(
    VaultEntry entry,
    List<Asset> assets,
    int index,
    Asset current,
    String title,
    Folder? folder,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final now = ref.read(appGraphProvider).context.now();
    final meta = current.currentVersion?.meta;

    return [
      // ── Title, type and size ──────────────────────────────────────────
      FadeSlideIn.staggered(
        1,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            DokkiSpace.gutter,
            DokkiSpace.xl,
            DokkiSpace.md,
            0,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.headlineSmall),
                    const SizedBox(height: DokkiSpace.sm),
                    Wrap(
                      spacing: DokkiSpace.sm,
                      runSpacing: DokkiSpace.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        EntryTypeBadge(entry.type),
                        if (folder != null)
                          _PersonPill(
                            key: ValueKey(folder.id),
                            folder: folder,
                            onTap: () => widget.fromFolder == folder.id
                                ? context.pop()
                                : context.push(Routes.folder(folder.id)),
                          ),
                        AnimatedSwitcher(
                          duration: DokkiDuration.normal,
                          child: Text(
                            '${meta?.width ?? '?'} × ${meta?.height ?? '?'}',
                            key: ValueKey(current.currentVersionId),
                            style: text.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: context.l10n.detailEditDetails,
                onPressed: () => showEditDetailsSheet(context, entry),
                icon: const Icon(Icons.edit_outlined, size: 20),
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
      // ── Note and tags ─────────────────────────────────────────────────
      if ((entry.note?.isNotEmpty ?? false) || entry.tags.isNotEmpty)
        FadeSlideIn.staggered(
          2,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              DokkiSpace.gutter,
              DokkiSpace.lg,
              DokkiSpace.gutter,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (entry.note?.isNotEmpty ?? false)
                  Text(entry.note!, style: text.bodyMedium),
                if (entry.tags.isNotEmpty) ...[
                  if (entry.note?.isNotEmpty ?? false)
                    const SizedBox(height: DokkiSpace.md),
                  Wrap(
                    spacing: DokkiSpace.sm,
                    runSpacing: DokkiSpace.sm,
                    children: [for (final tag in entry.tags) _TagPill(tag)],
                  ),
                ],
              ],
            ),
          ),
        ),
      // ── Pages strip (documents) ───────────────────────────────────────
      if (entry.type == EntryType.document && assets.length > 1) ...[
        SectionHeader(context.l10n.detailSectionPages),
        FadeSlideIn.staggered(
          3,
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
      FadeSlideIn.staggered(4, child: _ExportHistory(entryId: entry.id)),
      FadeSlideIn.staggered(
        5,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            DokkiSpace.gutter,
            DokkiSpace.xl,
            DokkiSpace.gutter,
            0,
          ),
          child: Text(
            context.l10n.detailAddedUpdated(
              relativeTime(context.l10n, entry.createdAt, now),
              relativeTime(context.l10n, entry.updatedAt, now),
            ),
            style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ),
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

/// Recent exports of this entry (§11.7): every run is a row, successful
/// ones can be shared again while their artifact lives, and any can be
/// re-run against the exact versions it recorded. Nothing at all until
/// there is a first export — the action row is the way in.
class _ExportHistory extends ConsumerWidget {
  const _ExportHistory({required this.entryId});

  final EntryId entryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(exportHistoryProvider(entryId));
    final records = history.valueOrNull ?? const [];
    if (records.isEmpty) {
      return const SizedBox.shrink();
    }
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final now = ref.read(appGraphProvider).context.now();
    String title(ExportRecordSummary record) => [
      formatLabel(OutputFormat.fromDbValue(record.format) ?? OutputFormat.jpeg),
      if (record.actualBytes != null) formatBytes(record.actualBytes!),
      if (record.status != 'SUCCESS') context.l10n.exportStatus(record.status),
    ].join(' · ');
    String subtitle(ExportRecordSummary record) => [
      describeExportPurpose(context.l10n, record),
      if (record.format == OutputFormat.pdf.dbValue && record.pageCount != null)
        context.l10n.entryPageCount(record.pageCount!)
      else if (record.outWidth != null && record.outHeight != null)
        '${record.outWidth} × ${record.outHeight}',
      relativeTime(context.l10n, record.createdAt, now),
      if (record.artifactBlobId != null && record.retainArtifact)
        describeKept(context.l10n, record.artifactExpiresAt, now),
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(context.l10n.detailSectionRecentExports),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.lg),
          child: Card(
            child: Column(
              children: [
                for (final (i, record) in records.take(5).indexed) ...[
                  if (i > 0) const Divider(indent: DokkiSpace.lg),
                  ListTile(
                    dense: true,
                    leading: Icon(
                      switch (record.status) {
                        'SUCCESS' => Icons.check_circle_outline,
                        'CANCELLED' => Icons.remove_circle_outline,
                        _ => Icons.error_outline,
                      },
                      color: record.status == 'FAILED'
                          ? scheme.error
                          : scheme.onSurfaceVariant,
                    ),
                    title: Text(title(record), style: text.bodyMedium),
                    subtitle: Text(subtitle(record)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (record.warnings.isNotEmpty)
                          Tooltip(
                            message: record.warnings
                                .map(
                                  (w) => describeExportWarning(context.l10n, w),
                                )
                                .join('\n'),
                            triggerMode: TooltipTriggerMode.tap,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: DokkiSpace.xs,
                              ),
                              child: Icon(
                                Icons.info_outline,
                                size: 20,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        if (record.artifactBlobId != null) ...[
                          IconButton(
                            tooltip: context.l10n.commonShare,
                            icon: const Icon(Icons.share_outlined),
                            onPressed: () =>
                                shareExport(context, ref, [record.id]),
                          ),
                          IconButton(
                            tooltip: context.l10n.commonSaveToDownloads,
                            icon: const Icon(Icons.download_outlined),
                            onPressed: () => saveExportToDownloads(
                              context,
                              ref,
                              [record.id],
                            ),
                          ),
                        ],
                        IconButton(
                          tooltip: context.l10n.exportAgain,
                          icon: const Icon(Icons.replay_outlined),
                          onPressed: () =>
                              showExportAgainSheet(context, entryId, record.id),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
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
    this.heroTag,
    super.key,
  });

  final VersionId versionId;
  final double aspectRatio;
  final EntryType type;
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

    Widget image = ThumbnailImage(
      versionId: shown,
      size: ThumbnailSizeClass.l,
      standIn: ThumbnailSizeClass.m,
      type: widget.type,
      fit: BoxFit.contain,
      borderRadius: BorderRadius.circular(DokkiRadius.tile),
    );
    if (widget.heroTag != null) {
      image = Hero(tag: widget.heroTag!, child: image);
    }

    return Center(
      child: KeyedSubtree(
        key: ValueKey(shown),
        child: AspectRatio(aspectRatio: _shownAspect, child: image),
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
      Text(label, style: TextStyle(color: color)),
    ],
  );
}

/// The person an entry is filed under, as a pill with their face; opens
/// their folder.
class _PersonPill extends StatelessWidget {
  const _PersonPill({required this.folder, required this.onTap, super.key});

  final Folder folder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PopIn(
      from: 0.8,
      child: PressScale(
        child: Material(
          color: scheme.surfaceContainer,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(3, 3, 6, 3),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PersonAvatar(folder: folder, size: 22),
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

/// The bar at the bottom of the entry: secondary actions as labelled
/// icons, and one filled primary button taking the rest of the width.
class _ActionDock extends StatelessWidget {
  const _ActionDock({required this.actions, required this.primary});

  final List<Widget> actions;
  final Widget primary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            DokkiSpace.md,
            DokkiSpace.sm,
            DokkiSpace.lg,
            DokkiSpace.sm,
          ),
          child: Row(
            children: [
              for (var i = 0; i < actions.length; i++)
                FadeSlideIn.staggered(
                  i,
                  offset: const Offset(0, 0.3),
                  child: actions[i],
                ),
              const SizedBox(width: DokkiSpace.sm),
              Expanded(
                child: FadeSlideIn.staggered(
                  actions.length,
                  offset: const Offset(0, 0.3),
                  child: primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DockButton extends StatelessWidget {
  const _DockButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = onTap != null;
    return PressScale(
      scale: 0.9,
      enabled: enabled,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DokkiRadius.tile),
        child: AnimatedOpacity(
          duration: DokkiDuration.fast,
          opacity: enabled ? 1 : 0.4,
          child: SizedBox(
            width: 68,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Badge(
                    isLabelVisible: badge != null,
                    label: Text(badge ?? ''),
                    offset: const Offset(6, -4),
                    child: Icon(icon, color: scheme.onSurface),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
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
        padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.lg),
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
                    color: i == selected ? scheme.primary : Colors.transparent,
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
