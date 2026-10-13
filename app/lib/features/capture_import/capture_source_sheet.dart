/// "Camera or gallery?" — the same two tiles the Add sheet shows, on
/// their own for adding one image to an existing entry (an ID's back).
library;

import 'package:flutter/material.dart';

import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../l10n/l10n.dart';
import 'image_source_picker.dart';

/// `null` when dismissed without choosing.
Future<CaptureSource?> showCaptureSourceSheet(
  BuildContext context, {
  required String title,
}) => showModalBottomSheet<CaptureSource>(
  context: context,
  useSafeArea: true,
  sheetAnimationStyle: DokkiMotion.sheet,
  builder: (context) => Padding(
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
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: DokkiSpace.xl),
        Row(
          children: [
            Expanded(
              child: SourceButton(
                icon: Icons.photo_camera_outlined,
                label: context.l10n.sourceCamera,
                primary: true,
                onTap: () => Navigator.of(context).pop(CaptureSource.camera),
              ),
            ),
            const SizedBox(width: DokkiSpace.md),
            Expanded(
              child: SourceButton(
                icon: Icons.photo_library_outlined,
                label: context.l10n.sourceGallery,
                onTap: () => Navigator.of(context).pop(CaptureSource.gallery),
              ),
            ),
          ],
        ),
      ],
    ),
  ),
);

/// One big tap target with an icon and a word. The [primary] one is
/// filled with ink, so the likelier choice is the obvious one.
class SourceButton extends StatelessWidget {
  const SourceButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = primary ? scheme.onPrimary : scheme.onSurface;
    final radius = BorderRadius.circular(DokkiRadius.card);
    return PressScale(
      scale: 0.95,
      child: Material(
        color: primary ? scheme.primary : scheme.surfaceContainerLow,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: DokkiSpace.xl - 2),
            child: Column(
              children: [
                Icon(icon, size: 28, color: fg),
                const SizedBox(height: DokkiSpace.sm),
                Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(color: fg),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
