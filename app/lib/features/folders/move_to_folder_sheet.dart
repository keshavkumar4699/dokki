/// Filing an entry under a person: pick one, make a new one on the spot,
/// or take the entry out of its folder. One tap moves it.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/insets.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../l10n/l10n.dart';
import 'person_avatar.dart';
import 'person_sheet.dart';

Future<void> showMoveToFolderSheet(BuildContext context, VaultEntry entry) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      sheetAnimationStyle: DokkiMotion.sheet,
      builder: (_) => _MoveSheet(entry: entry),
    );

class _MoveSheet extends ConsumerStatefulWidget {
  const _MoveSheet({required this.entry});

  final VaultEntry entry;

  @override
  ConsumerState<_MoveSheet> createState() => _MoveSheetState();
}

class _MoveSheetState extends ConsumerState<_MoveSheet> {
  /// The row being moved into, while the move runs.
  Object? _moving;

  static const _out = Object();

  Future<void> _move(Folder? to) async {
    if (_moving != null) {
      return;
    }
    if (to?.id == widget.entry.folderId) {
      Navigator.of(context).pop();
      return;
    }
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final openSettings = openSettingsFrom(context);
    final folders = ref.read(appGraphProvider).folders;
    final entryId = widget.entry.id;
    final from = widget.entry.folderId;
    setState(() => _moving = to?.id ?? _out);
    final moved = await folders.moveEntry(entryId, to?.id);
    if (!mounted) {
      return;
    }
    switch (moved) {
      case Ok():
        Navigator.of(context).pop();
        // Undo is the move back: one more move, synced like any other.
        showDone(
          messenger,
          to == null ? l.moveTakenOut : l.moveDone(to.name),
          icon: Icons.drive_file_move_outline,
          nextLabel: l.commonUndo,
          onNext: () async {
            final back = await folders.moveEntry(entryId, from);
            if (back case Err(:final error)) {
              showFailure(messenger, l, error, openSettings: openSettings);
            }
          },
        );
      case Err(:final error):
        setState(() => _moving = null);
        showFailureSnack(context, error, onRetry: () => _move(to));
    }
  }

  Future<void> _newPerson() async {
    final created = await showPersonSheet(context);
    if (created != null && mounted) {
      await _move(created);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final folders = ref.watch(foldersProvider).valueOrNull ?? const [];
    final faces = facesFor(
      ref.watch(entriesProvider(null)).valueOrNull ?? const [],
    );
    final current = widget.entry.folderId;

    Widget trailing(Object id, {required bool selected}) => AnimatedSwitcher(
      duration: DokkiDuration.fast,
      child: _moving == id
          ? const SizedBox.square(
              key: ValueKey('moving'),
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : selected
          ? PopIn(
              key: const ValueKey('here'),
              child: Icon(Icons.check_circle_rounded, color: scheme.primary),
            )
          : const SizedBox.square(key: ValueKey('none'), dimension: 20),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: sheetBottomInset(context)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              DokkiSpace.gutter,
              0,
              DokkiSpace.gutter,
              DokkiSpace.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.moveTitle, style: text.headlineSmall),
                const SizedBox(height: DokkiSpace.xs),
                Text(
                  l.moveBody,
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: DokkiSpace.lg),
              children: [
                for (final (i, folder) in folders.indexed)
                  FadeSlideIn.staggered(
                    i,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: DokkiSpace.gutter,
                      ),
                      leading: PersonAvatar(
                        folder: folder,
                        size: 44,
                        fallback: faces[folder.id],
                      ),
                      title: Text(folder.name),
                      subtitle: switch (personDetails(context, folder)) {
                        final details? => Text(details),
                        null => null,
                      },
                      trailing: trailing(
                        folder.id,
                        selected: folder.id == current,
                      ),
                      onTap: () => _move(folder),
                    ),
                  ),
                FadeSlideIn.staggered(
                  folders.length,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: DokkiSpace.gutter,
                    ),
                    leading: CircleAvatar(
                      radius: 22,
                      backgroundColor: scheme.surfaceContainerHighest,
                      child: Icon(
                        Icons.person_add_alt_1_rounded,
                        color: scheme.primary,
                      ),
                    ),
                    title: Text(l.peopleAdd),
                    onTap: _moving == null ? _newPerson : null,
                  ),
                ),
                if (current != null)
                  FadeSlideIn.staggered(
                    folders.length + 1,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: DokkiSpace.gutter,
                      ),
                      leading: CircleAvatar(
                        radius: 22,
                        backgroundColor: scheme.surfaceContainerHighest,
                        child: Icon(
                          Icons.folder_off_outlined,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      title: Text(l.moveOut),
                      trailing: trailing(_out, selected: false),
                      onTap: () => _move(null),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
