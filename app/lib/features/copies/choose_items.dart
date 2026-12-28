/// Which papers a copy is made of (2026-12-28). Tapped one after the
/// other, they get the order they are tapped in; a new one can be shot or
/// taken from the phone's gallery right here.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/search_query.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/action_dock.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/search_field.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import '../capture_import/capture_flow.dart';
import '../vault_list/entry_search.dart';
import '../vault_list/files_tab.dart' show newestFirst;
import '../vault_list/pick_card.dart';
import 'copy_tools.dart';

/// From a tool to the copy: asks what the copy is of, then opens it with
/// [tool] in hand.
Future<void> startCopy(BuildContext context, CopyTool tool) async {
  final l = context.l10n;
  final router = GoRouter.of(context);
  final onPhoto = tool == CopyTool.named || tool == CopyTool.under;
  final picked = await pickItems(
    context,
    title: onPhoto
        ? l.copyPickPhoto
        : tool == CopyTool.hide
        ? l.copyPickPaper
        : l.copyPickPapers,
    hint: onPhoto || tool == CopyTool.hide ? null : l.copyPickOrder,
    // A detail is hidden on one paper, a name goes on one photo: there the
    // first tap is the answer.
    several: !onPhoto && tool != CopyTool.hide,
    only: onPhoto ? EntryType.photo : null,
  );
  if (picked != null && picked.isNotEmpty) {
    unawaited(router.push(Routes.copy(picked, start: tool.name)));
  }
}

/// Lets the user pick among the vault's items: one, or [several] in the
/// order they are tapped. [chosen] are those picked already. `null`: they
/// went back.
Future<List<EntryId>?> pickItems(
  BuildContext context, {
  required String title,
  String? hint,
  bool several = true,
  EntryType? only,
  List<EntryId> chosen = const [],
}) => Navigator.of(context, rootNavigator: true).push<List<EntryId>>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => ItemPicker(
      title: title,
      hint: hint,
      several: several,
      only: only,
      chosen: chosen,
    ),
  ),
);

class ItemPicker extends ConsumerStatefulWidget {
  const ItemPicker({
    required this.title,
    this.hint,
    this.several = true,
    this.only,
    this.chosen = const [],
    super.key,
  });

  final String title;
  final String? hint;
  final bool several;

  /// The one kind that will do.
  final EntryType? only;
  final List<EntryId> chosen;

  @override
  ConsumerState<ItemPicker> createState() => _ItemPickerState();
}

class _ItemPickerState extends ConsumerState<ItemPicker> {
  final _words = TextEditingController();
  final _focus = FocusNode();
  late final List<EntryId> _chosen = [...widget.chosen];

  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
  }

  @override
  void dispose() {
    _focus.dispose();
    _words.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  void _done() => Navigator.of(context).pop([..._chosen]);

  void _tap(EntryId id) {
    unawaited(HapticFeedback.selectionClick());
    if (!widget.several) {
      Navigator.of(context).pop([id]);
      return;
    }
    setState(() => _chosen.remove(id) ? null : _chosen.add(id));
  }

  /// A new one goes in after those that are picked.
  Future<void> _add(AddFrom from) async {
    if (widget.only == null) {
      // It is a paper most likely; the camera still offers the others.
      ref.read(lastAddKindProvider.notifier).state = EntryType.document;
    }
    final id = await addAnything(
      context,
      kind: widget.only,
      from: from,
      open: false,
    );
    if (id == null || !mounted) {
      return;
    }
    if (widget.several) {
      setState(() => _chosen.add(id));
    } else {
      Navigator.of(context).pop([id]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final only = widget.only;
    final folders = ref.watch(foldersProvider).valueOrNull ?? const <Folder>[];
    final people = {for (final f in folders) f.id: f};
    final all = [
      for (final entry in newestFirst(
        ref.watch(entriesProvider(null)).valueOrNull ?? const [],
      ))
        if (only == null || entry.type == only) entry,
    ];
    final query = SearchQuery(_words.text);
    final found = query.isEmpty
        ? [
            // Papers are what is wanted; photos and signatures can go into
            // a file as well.
            for (final papers in [true, false])
              for (final entry in all)
                if (_isPaper(entry.type) == papers) entry,
          ]
        : searchEntries(l, query, all, people: people);
    final hint = widget.hint;
    const gutter = EdgeInsets.symmetric(horizontal: DokkiSpace.gutter);
    Widget row(Widget child, {double top = DokkiSpace.lg}) =>
        SliverToBoxAdapter(
          child: Padding(
            padding: gutter.copyWith(top: top),
            child: child,
          ),
        );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        extendBody: true,
        body: DokkiGround(
          child: Builder(
            builder: (context) => CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                row(
                  Row(
                    children: [
                      RoundButton(
                        icon: Icons.close_rounded,
                        tooltip: l.commonClose,
                        size: 40,
                        fill: Colors.transparent,
                        color: DokkiColors.cream,
                        outlined: true,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: DokkiSpace.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.title, style: text.headlineSmall),
                            if (hint != null)
                              Text(
                                hint,
                                style: text.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  top: DokkiSpace.md + MediaQuery.paddingOf(context).top,
                ),
                if (all.isNotEmpty)
                  row(
                    CreamSearchField(
                      hint: l.searchFiles,
                      words: _words,
                      focus: _focus,
                      open: _focus.hasFocus || _words.text.isNotEmpty,
                      onChanged: _changed,
                      onClose: () {
                        _focus.unfocus();
                        setState(_words.clear);
                      },
                    ),
                  ),
                if (query.isEmpty)
                  row(
                    FadeSlideIn(
                      child: Row(
                        children: [
                          Expanded(
                            child: SourceButton(
                              label: l.sourceCamera,
                              icon: Icons.photo_camera_rounded,
                              onTap: () => unawaited(_add(AddFrom.camera)),
                            ),
                          ),
                          const SizedBox(width: DokkiSpace.md),
                          Expanded(
                            child: SourceButton(
                              label: l.sourceGallery,
                              icon: Icons.photo_library_rounded,
                              onTap: () => unawaited(_add(AddFrom.gallery)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (found.isNotEmpty) ...[
                  if (query.isEmpty)
                    row(Text(l.kitChooseFiles, style: text.titleMedium)),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: DokkiSpace.md),
                  ),
                  PickGrid(
                    entries: found,
                    people: people,
                    isChosen: (entry) => _chosen.contains(entry.id),
                    placeOf: (entry) => _chosen.indexOf(entry.id) + 1,
                    onTap: (entry) => _tap(entry.id),
                  ),
                ] else if (!query.isEmpty)
                  row(
                    EmptyState(
                      icon: Icons.search_off_rounded,
                      title: l.homeNoMatches,
                      message: l.homeNoMatchesMessage,
                    ),
                  ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height:
                        DokkiSpace.xl +
                        MediaQuery.paddingOf(context).bottom +
                        MediaQuery.viewInsetsOf(context).bottom,
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: widget.several
            ? ActionDock(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: _chosen.isEmpty ? null : _done,
                      child: Text(l.copyContinue(_chosen.length)),
                    ),
                  ),
                ],
              )
            : null,
      ),
    );
  }

  static bool _isPaper(EntryType type) =>
      type == EntryType.document || type == EntryType.id;
}
