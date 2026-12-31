/// Adding or editing a person: a photo to know them by, their name (what
/// search finds), how they relate to you, and their date of birth.
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/insets.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../l10n/l10n.dart';
import '../capture_import/scanner_screen.dart';
import '../kit/kit_providers.dart';
import 'person_avatar.dart';

/// Opens the sheet; resolves to the person as saved, or `null`. With
/// [self] the new person is the user: the relation is filled in.
Future<Folder?> showPersonSheet(
  BuildContext context, {
  Folder? existing,
  bool self = false,
}) => showModalBottomSheet<Folder>(
  context: context,
  // Over the bar at the foot of the tabs, not above it.
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  sheetAnimationStyle: DokkiMotion.sheet,
  builder: (context) => _PersonSheet(
    existing: existing,
    relation: self ? context.l10n.personRelationName('self') : null,
  ),
);

/// The relations offered as one-tap chips (the field takes anything).
const _relations = [
  'self',
  'spouse',
  'mother',
  'father',
  'son',
  'daughter',
  'brother',
  'sister',
];

class _PersonSheet extends ConsumerStatefulWidget {
  const _PersonSheet({this.existing, this.relation});

  final Folder? existing;

  /// Filled in for a new person.
  final String? relation;

  @override
  ConsumerState<_PersonSheet> createState() => _PersonSheetState();
}

class _PersonSheetState extends ConsumerState<_PersonSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.existing?.name ?? '',
  );
  late final TextEditingController _relation = TextEditingController(
    text: widget.existing?.relation ?? widget.relation ?? '',
  );
  late String? _birthDate = widget.existing?.birthDate;
  late Uint8List? _photo = widget.existing?.photo;
  bool _photoChanged = false;
  bool _working = false;

  @override
  void dispose() {
    _name.dispose();
    _relation.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final l = context.l10n;
    final choice = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      sheetAnimationStyle: DokkiMotion.sheet,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l.sourceCamera),
              onTap: () => Navigator.pop(context, 'camera'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l.sourceGallery),
              onTap: () => Navigator.pop(context, 'gallery'),
            ),
            if (_photo != null)
              ListTile(
                leading: const Icon(Icons.hide_image_outlined),
                title: Text(l.personRemovePhoto),
                onTap: () => Navigator.pop(context, 'remove'),
              ),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) {
      return;
    }
    if (choice == 'remove') {
      setState(() {
        _photo = null;
        _photoChanged = true;
      });
      return;
    }
    final outcome = choice == 'camera'
        ? await showScanner(Navigator.of(context), type: EntryType.photo)
        : await pickFromGallery(ref.read(imageSourcePickerProvider));
    if (outcome == null || outcome.shots.isEmpty || !mounted) {
      return;
    }
    setState(() => _working = true);
    final made = await ref
        .read(appGraphProvider)
        .folders
        .photoFrom(outcome.shots.first.source);
    await outcome.discard?.call();
    if (!mounted) {
      return;
    }
    setState(() {
      _working = false;
      switch (made) {
        case Ok(:final value):
          _photo = value;
          _photoChanged = true;
        case Err(:final error):
          showFailureSnack(context, error);
      }
    });
  }

  Future<void> _pickBirthDate() async {
    final today = ref.read(appGraphProvider).context.now().toLocal();
    final now = DateTime(today.year, today.month, today.day);
    final initial = DateTime.tryParse(_birthDate ?? '') ?? DateTime(1990);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(1900),
      lastDate: now,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked != null && mounted) {
      setState(() {
        _birthDate =
            '${picked.year.toString().padLeft(4, '0')}-'
            '${picked.month.toString().padLeft(2, '0')}-'
            '${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _save() async {
    final folders = ref.read(appGraphProvider).folders;
    setState(() => _working = true);
    final existing = widget.existing;
    final saved = existing == null
        ? await folders.create(
            name: _name.text,
            relation: _relation.text,
            birthDate: _birthDate,
            photo: _photo,
          )
        : await folders.update(
            existing.id,
            name: _name.text,
            relation: _relation.text,
            birthDate: _birthDate ?? '',
            photo: _photoChanged ? (_photo ?? Uint8List(0)) : null,
          );
    if (!mounted) {
      return;
    }
    setState(() => _working = false);
    switch (saved) {
      case Ok(:final value):
        Navigator.of(context).pop(value);
      case Err(:final error):
        showFailureSnack(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final preview = Folder(
      id: widget.existing?.id ?? '',
      name: _name.text.isEmpty ? '?' : _name.text,
      photo: _photo,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
      updatedHlc: const Hlc(0, 0, ''),
      originDevice: '',
    );
    final born = DateTime.tryParse(_birthDate ?? '');
    // Without a picture of their own the app shows the photo in their form
    // kit; so does this preview.
    final face = ref.watch(facesProvider)[widget.existing?.id];
    return Padding(
      padding: EdgeInsets.fromLTRB(
        DokkiSpace.gutter,
        0,
        DokkiSpace.gutter,
        DokkiSpace.xl + sheetBottomInset(context),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.existing == null ? l.personNewTitle : l.personEditTitle,
              style: text.headlineSmall,
            ),
            const SizedBox(height: DokkiSpace.lg),
            Center(
              child: PressScale(
                child: GestureDetector(
                  onTap: _working ? null : _pickPhoto,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AnimatedSwitcher(
                        duration: DokkiDuration.normal,
                        child: PersonAvatar(
                          key: ValueKey((_photo?.length, _name.text)),
                          folder: preview,
                          size: 104,
                          fallback: face,
                        ),
                      ),
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: scheme.primary,
                          child: _working
                              ? SizedBox.square(
                                  dimension: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: scheme.onPrimary,
                                  ),
                                )
                              : Icon(
                                  Icons.photo_camera_outlined,
                                  size: 18,
                                  color: scheme.onPrimary,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: DokkiSpace.xs),
            Text(
              l.personPhotoHint,
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: DokkiSpace.lg),
            TextField(
              controller: _name,
              autofocus: widget.existing == null,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l.personName),
            ),
            const SizedBox(height: DokkiSpace.md),
            TextField(
              controller: _relation,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l.personRelation),
            ),
            const SizedBox(height: DokkiSpace.sm),
            ChipRows(
              children: [
                for (final relation in _relations)
                  ChoiceChip(
                    label: Text(l.personRelationName(relation)),
                    selected: _relation.text == l.personRelationName(relation),
                    onSelected: (_) => setState(
                      () => _relation.text = l.personRelationName(relation),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: DokkiSpace.md),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.cake_outlined),
              title: Text(
                born == null
                    ? l.personBirthDateAdd
                    : DateFormat.yMMMd(
                        Localizations.localeOf(context).toLanguageTag(),
                      ).format(born),
              ),
              subtitle: born == null ? null : Text(l.personBirthDate),
              trailing: born == null
                  ? const Icon(Icons.chevron_right_rounded)
                  : IconButton(
                      tooltip: l.commonClear,
                      onPressed: () => setState(() => _birthDate = null),
                      icon: const Icon(Icons.close_rounded),
                    ),
              onTap: _pickBirthDate,
            ),
            const SizedBox(height: DokkiSpace.lg),
            FilledButton(
              onPressed: _working || _name.text.trim().isEmpty ? null : _save,
              child: Text(
                widget.existing == null ? l.personCreate : l.commonSave,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
