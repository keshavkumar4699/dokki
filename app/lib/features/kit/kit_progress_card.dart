/// How much of a kit is ready, one bar for each thing forms ask for, and
/// the whole of it into Downloads with one button. On Home it is the
/// user's own kit; on a person's page it is theirs.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/sparkle.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../l10n/l10n.dart';
import 'kit_actions.dart';
import 'kit_bars.dart';
import 'kit_copy.dart';

class KitProgressCard extends StatelessWidget {
  const KitProgressCard({
    required this.kit,
    required this.onReady,
    this.folderId,
    super.key,
  });

  final FormKit kit;

  /// A bar that is filled was tapped. An empty one opens the camera on
  /// what it is waiting for.
  final ValueChanged<KitSlot> onReady;

  /// Whose kit it is, when it is not the user's own.
  final FolderId? folderId;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final next = kit.next;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return Sparkle(
      trigger: kit.isComplete ? 'complete' : null,
      child: DokkiPanel(
        tone: PanelTone.haze,
        padding: const EdgeInsets.fromLTRB(18, 16, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.kitTitle, style: text.titleLarge),
                      const SizedBox(height: 2),
                      Text(
                        next == null
                            ? l.kitComplete
                            : l.kitProgress(
                                kit.ready,
                                kit.total,
                                next.label(l),
                              ),
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: DokkiSpace.sm),
                if (kit.ready > 0) _WholeKit(kit: kit),
              ],
            ),
            const SizedBox(height: DokkiSpace.lg),
            KitBars(
              kit: kit,
              height: 118 + 14 * math.min(scale, 2),
              onTap: (slot) => kit[slot] == null
                  ? unawaited(scanForKit(context, slot, folderId: folderId))
                  : onReady(slot),
            ),
          ],
        ),
      ),
    );
  }
}

/// The whole kit, ready for a form, into Downloads at once.
class _WholeKit extends ConsumerStatefulWidget {
  const _WholeKit({required this.kit});

  final FormKit kit;

  @override
  ConsumerState<_WholeKit> createState() => _WholeKitState();
}

class _WholeKitState extends ConsumerState<_WholeKit> {
  bool _busy = false;
  int _times = 0;

  Future<void> _run() async {
    setState(() => _busy = true);
    final done = await downloadKit(context, ref, widget.kit);
    if (mounted) {
      setState(() {
        _busy = false;
        if (done) {
          _times++;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) => Sparkle(
    trigger: _times == 0 ? null : _times,
    child: _busy
        ? const SizedBox.square(
            dimension: 48,
            child: Padding(
              padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          )
        : RoundButton(
            icon: Icons.download_rounded,
            tooltip: context.l10n.kitDownloadAll(widget.kit.ready),
            fill: DokkiColors.sky,
            onPressed: _run,
          ),
  );
}
