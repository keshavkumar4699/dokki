/// Title / note / tags editor.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/insets.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../l10n/l10n.dart';

/// [note]: the cursor starts in the note, not in the name.
Future<void> showEditDetailsSheet(
  BuildContext context,
  VaultEntry entry, {
  bool note = false,
}) => showModalBottomSheet<void>(
  context: context,
  sheetAnimationStyle: DokkiMotion.sheet,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _EditDetailsSheet(entry: entry, note: note),
);

class _EditDetailsSheet extends ConsumerStatefulWidget {
  const _EditDetailsSheet({required this.entry, required this.note});

  final VaultEntry entry;
  final bool note;

  @override
  ConsumerState<_EditDetailsSheet> createState() => _EditDetailsSheetState();
}

class _EditDetailsSheetState extends ConsumerState<_EditDetailsSheet> {
  late final _title = TextEditingController(text: widget.entry.title ?? '');
  late final _note = TextEditingController(text: widget.entry.note ?? '');
  late final _tags = TextEditingController(
    text: visibleTags(widget.entry.tags).join(', '),
  );
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    _tags.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final result = await ref
        .read(appGraphProvider)
        .updateEntryDetails
        .execute(
          widget.entry.id,
          title: _title.text,
          note: _note.text,
          tags: [
            ..._tags.text.split(',').map((t) => t.trim()),
            // The form kits it is in: not on show here, and not lost.
            ...widget.entry.tags.where(KitMark.isMark),
          ],
        );
    if (!mounted) {
      return;
    }
    setState(() => _saving = false);
    result.fold(
      (_) => Navigator.of(context).pop(),
      (failure) => showFailureSnack(context, failure),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = sheetBottomInset(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        DokkiSpace.gutter,
        0,
        DokkiSpace.gutter,
        DokkiSpace.xl + bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.detailSectionDetails,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: DokkiSpace.lg),
          TextField(
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: context.l10n.detailsFieldTitle,
            ),
            autofocus: !widget.note,
          ),
          const SizedBox(height: DokkiSpace.md),
          TextField(
            controller: _note,
            autofocus: widget.note,
            minLines: 2,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: context.l10n.detailsFieldNote,
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: DokkiSpace.md),
          TextField(
            controller: _tags,
            decoration: InputDecoration(
              labelText: context.l10n.detailsFieldTags,
              helperText: context.l10n.detailsTagsHelper,
            ),
          ),
          const SizedBox(height: DokkiSpace.xl),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(context.l10n.commonSave),
          ),
        ],
      ),
    );
  }
}
