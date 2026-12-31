/// The papers of a copy side by side, each with its place in the file: a
/// tap shows it, and a finger that stays on it carries it somewhere else.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/item_cover.dart';
import '../../l10n/l10n.dart';
import '../vault_list/pick_card.dart' show PlaceBadge;

class ItemStrip extends StatefulWidget {
  const ItemStrip({
    required this.items,
    required this.inView,
    required this.onTap,
    required this.onReorder,
    super.key,
  });

  final List<VaultEntry> items;

  /// The one whose page is shown.
  final EntryId inView;
  final ValueChanged<EntryId> onTap;

  /// All of them, in their new order.
  final ValueChanged<List<EntryId>> onReorder;

  @override
  State<ItemStrip> createState() => _ItemStripState();
}

class _ItemStripState extends State<ItemStrip> {
  static const _width = 46.0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = widget.items;
    return Padding(
      padding: const EdgeInsets.only(bottom: DokkiSpace.sm),
      child: SizedBox(
        height: _width * coverRatio + 6,
        child: Center(
          child: ReorderableListView.builder(
            scrollDirection: Axis.horizontal,
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.gutter),
            buildDefaultDragHandles: false,
            itemCount: items.length,
            onReorderStart: (_) => unawaited(HapticFeedback.selectionClick()),
            onReorderItem: (from, to) {
              final ids = [for (final item in items) item.id];
              ids.insert(to, ids.removeAt(from));
              widget.onReorder(ids);
            },
            proxyDecorator: (child, index, animation) => AnimatedBuilder(
              animation: animation,
              builder: (context, child) => Transform.scale(
                scale: 1 + 0.08 * Curves.easeOut.transform(animation.value),
                child: child,
              ),
              child: Material(type: MaterialType.transparency, child: child),
            ),
            itemBuilder: (context, i) {
              final item = items[i];
              final name = item.title?.trim().isNotEmpty ?? false
                  ? item.title!
                  : l.entryUntitled(item.type.name);
              return ReorderableDelayedDragStartListener(
                key: ValueKey(item.id),
                index: i,
                child: Semantics(
                  button: true,
                  selected: item.id == widget.inView,
                  label: '${i + 1}, $name',
                  excludeSemantics: true,
                  onTap: () => widget.onTap(item.id),
                  child: GestureDetector(
                    onTap: () => widget.onTap(item.id),
                    child: PressScale(
                      scale: 0.94,
                      child: AnimatedContainer(
                        duration: DokkiDuration.fast,
                        width: _width + 6,
                        margin: EdgeInsets.only(
                          right: i == items.length - 1 ? 0 : 6,
                        ),
                        padding: const EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: item.id == widget.inView
                                ? DokkiColors.sky
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ItemCover(
                              type: item.type,
                              versionId:
                                  item.liveAssets.firstOrNull?.currentVersionId,
                              size: ThumbnailSizeClass.s,
                              radius: 8,
                              shadow: false,
                            ),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: Padding(
                                padding: const EdgeInsets.all(2),
                                child: PlaceBadge(i + 1, size: 20),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
