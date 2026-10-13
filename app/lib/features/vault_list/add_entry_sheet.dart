/// "Add" bottom sheet: pick a type, then camera or gallery. Creation runs
/// through `CreateEntryUseCase`; progress and failures are surfaced here.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import '../capture_import/capture_source_sheet.dart';
import '../capture_import/image_source_picker.dart';

final imageSourcePickerProvider = Provider<ImageSourcePicker>(
  (_) => ImageSourcePicker(),
);

Future<void> showAddEntrySheet(
  BuildContext context, {
  EntryType? preselected,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  sheetAnimationStyle: DokkiMotion.sheet,
  builder: (_) => _AddEntrySheet(preselected: preselected),
);

class _AddEntrySheet extends ConsumerStatefulWidget {
  const _AddEntrySheet({this.preselected});

  final EntryType? preselected;

  @override
  ConsumerState<_AddEntrySheet> createState() => _AddEntrySheetState();
}

class _AddEntrySheetState extends ConsumerState<_AddEntrySheet> {
  late EntryType _type = widget.preselected ?? EntryType.photo;
  bool _busy = false;
  double? _progress;

  Future<void> _capture(CaptureSource source) async {
    final picker = ref.read(imageSourcePickerProvider);
    // A document is usually several photos: the gallery picker takes them
    // all at once and they become pages in the order picked.
    final List<ImportSource> picked;
    if (_type == EntryType.document && source == CaptureSource.gallery) {
      picked = await picker.pickMany();
    } else {
      final one = await picker.pick(source);
      picked = one == null ? const [] : [one];
    }
    if (picked.isEmpty || !mounted) {
      return;
    }
    setState(() {
      _busy = true;
      _progress = null;
    });
    final result = await ref
        .read(appGraphProvider)
        .createEntry
        .execute(
          CreateEntryCommand(
            type: _type,
            source: picked.first,
            // Something to recognise it by from the first second: four
            // digits, the way a counter clerk labels a form. A camera
            // shot carries no name of its own, and "Untitled photo" is
            // the same for every one of them. A picked file that *does*
            // carry a real name keeps it (the use case prefers the
            // command's title, so only pass one when there is none).
            title: picked.first.displayName == null ? _serialTitle() : null,
            extraPages: picked.skip(1).toList(growable: false),
          ),
          progress: (done, total) {
            if (mounted && total != null && total > 0) {
              setState(() => _progress = done / total);
            }
          },
        );
    if (!mounted) {
      return;
    }
    final created = result.okOrNull;
    if (created != null && created.type == EntryType.thumbprint) {
      await _cleanUpImpression(created);
      if (!mounted) {
        return;
      }
    }
    setState(() => _busy = false);
    result.fold((entry) {
      ref.read(appGraphProvider).analytics.report(VaultEvent.entryCreated);
      Navigator.of(context).pop();
      context.push(Routes.entry(entry.id));
    }, (failure) => showFailureSnack(context, failure));
  }

  /// A thumb impression is a photo of ink on paper; phones cannot hand an
  /// app a fingerprint image from their own sensor. Clean it up straight
  /// away — dark ridges on white, cropped square — as a second version, so
  /// the photo as taken stays in history and Undo is one tap away. A
  /// failure here is not an error: the photo is still saved.
  Future<void> _cleanUpImpression(VaultEntry entry) async {
    final asset = entry.liveAssets.firstOrNull;
    if (asset == null) {
      return;
    }
    final opened = await ref.read(appGraphProvider).startEdit.execute(asset.id);
    final session = opened.okOrNull;
    if (session == null) {
      return;
    }
    session.addAll(DocumentFilterOps.thumbImpression);
    final saved = await session.save();
    if (saved.isErr) {
      await session.discard();
    }
  }

  /// `0000`–`9999`, from the vault's own randomness (§8.1: no bare
  /// `Random()` outside the composition root).
  String _serialTitle() {
    final random = ref.read(appBootProvider).random;
    return random.nextInt(10000).toString().padLeft(4, '0');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final style = EntryTypeStyle.of(_type);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        DokkiSpace.gutter,
        0,
        DokkiSpace.gutter,
        DokkiSpace.xl + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.addSheetTitle, style: text.headlineSmall),
          const SizedBox(height: DokkiSpace.lg),
          // Three to a row: big enough to hit without looking, and every
          // type visible at once — no scrolling, no second screen.
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = DokkiSpace.sm;
              final width = (constraints.maxWidth - gap * 2) / 3;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final type in EntryType.values)
                    SizedBox(
                      width: width,
                      child: _TypeTile(
                        type: type,
                        selected: _type == type,
                        onTap: _busy
                            ? null
                            : () => setState(() => _type = type),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: DokkiSpace.lg),
          AnimatedSwitcher(
            duration: DokkiDuration.normal,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.25),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topLeft,
              children: [...previous, ?current],
            ),
            child: Text(
              style.hint(context.l10n),
              key: ValueKey(_type),
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: DokkiSpace.xl),
          // The sheet keeps its footprint while the buttons give way to
          // the progress bar; the height eases rather than jumps.
          AnimatedSize(
            duration: DokkiDuration.normal,
            curve: DokkiCurves.standard,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: DokkiDuration.normal,
              child: _busy
                  ? Column(
                      key: const ValueKey('busy'),
                      children: [
                        const SizedBox(height: DokkiSpace.md),
                        LinearProgressIndicator(
                          value: _progress,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        const SizedBox(height: DokkiSpace.md),
                        Text(
                          context.l10n.addSheetSaving,
                          style: text.labelLarge?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: DokkiSpace.md),
                      ],
                    )
                  : Row(
                      key: const ValueKey('sources'),
                      children: [
                        Expanded(
                          child: SourceButton(
                            icon: Icons.photo_camera_outlined,
                            label: context.l10n.sourceCamera,
                            primary: true,
                            onTap: () => _capture(CaptureSource.camera),
                          ),
                        ),
                        const SizedBox(width: DokkiSpace.md),
                        Expanded(
                          child: SourceButton(
                            icon: Icons.photo_library_outlined,
                            label: context.l10n.sourceGallery,
                            onTap: () => _capture(CaptureSource.gallery),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One entry type: its icon and name. The selected tile takes the type's
/// tint and an ink outline, and its icon springs up a touch.
class _TypeTile extends StatelessWidget {
  const _TypeTile({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final EntryType type;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = EntryTypeStyle.of(type);
    final radius = BorderRadius.circular(DokkiRadius.tile + 2);
    return Semantics(
      selected: selected,
      button: true,
      child: PressScale(
        enabled: onTap != null,
        child: AnimatedContainer(
          duration: DokkiDuration.normal,
          curve: DokkiCurves.standard,
          decoration: BoxDecoration(
            color: selected ? style.tintOn(scheme) : scheme.surfaceContainerLow,
            borderRadius: radius,
            border: Border.all(
              color: selected ? scheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: DokkiSpace.md + 2,
                  horizontal: DokkiSpace.xs,
                ),
                child: Column(
                  children: [
                    AnimatedScale(
                      scale: selected ? 1.12 : 1,
                      duration: DokkiDuration.slow,
                      curve: DokkiCurves.spring,
                      child: Icon(
                        style.icon,
                        size: 26,
                        color: style.foregroundOn(scheme),
                      ),
                    ),
                    const SizedBox(height: DokkiSpace.sm),
                    Text(
                      style.label(context.l10n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.labelLarge?.copyWith(color: scheme.onSurface),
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
