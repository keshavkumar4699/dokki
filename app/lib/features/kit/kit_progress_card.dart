/// How much of a kit is ready, one bar for each thing forms ask for, and
/// the way to the whole of it. On Home it is the user's own kit; on a
/// person's page it is theirs.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/sparkle.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import 'kit_bars.dart';
import 'kit_choose_sheet.dart';
import 'kit_copy.dart';

class KitProgressCard extends ConsumerWidget {
  const KitProgressCard({
    required this.kit,
    required this.onReady,
    this.folderId,
    super.key,
  });

  final FormKit kit;

  /// A bar that is filled was tapped. An empty one asks what goes there.
  final ValueChanged<KitSlot> onReady;

  /// Whose kit it is, when it is not the user's own.
  final FolderId? folderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final next = kit.next;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final person = folderId;
    void openKit() => unawaited(
      context.push(person == null ? Routes.kit : Routes.kitOf(person)),
    );
    return Sparkle(
      trigger: kit.isComplete ? 'complete' : null,
      child: DokkiPanel(
        tone: PanelTone.haze,
        padding: const EdgeInsets.fromLTRB(18, 16, 14, 14),
        onTap: openKit,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PillHeading(
              title: l.kitTitle,
              style: Theme.of(context).textTheme.titleLarge,
              detail: next == null
                  ? l.kitComplete
                  : l.kitProgress(kit.ready, kit.total, next.label(l)),
              action: kit.ready == 0 ? l.kitSetUp : l.kitSeeAll,
              onAction: openKit,
            ),
            const SizedBox(height: DokkiSpace.lg),
            KitBars(
              kit: kit,
              height: 118 + 14 * math.min(scale, 2),
              onTap: (slot) => kit[slot] == null
                  ? unawaited(chooseForKit(context, ref, slot, person: person))
                  : onReady(slot),
            ),
          ],
        ),
      ),
    );
  }
}
