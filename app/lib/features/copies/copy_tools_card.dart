/// The tools on Home (2026-12-28): what else a form may ask for — several
/// papers in one file, a signature on a copy, a number hidden, a name on
/// the photo. Each asks which paper, and opens the copy with the tool in
/// hand.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../l10n/l10n.dart';
import 'choose_items.dart';
import 'copy_tools.dart';

class CopyToolsCard extends StatelessWidget {
  const CopyToolsCard({super.key});

  static const _tools = [
    [CopyTool.add, CopyTool.sign],
    [CopyTool.hide, CopyTool.named],
  ];

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    const gap = SizedBox(width: DokkiSpace.md, height: DokkiSpace.md);
    // Large words get the whole width.
    final one = largeText(MediaQuery.textScalerOf(context));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.toolsTitle, style: Theme.of(context).textTheme.titleMedium),
        for (final [first, second] in _tools) ...[
          gap,
          if (one) ...[
            _Tile(first),
            gap,
            _Tile(second),
          ] else
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _Tile(first)),
                  gap,
                  Expanded(child: _Tile(second)),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.tool);

  final CopyTool tool;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final name = l.toolName(tool.name);
    final body = l.toolBody(tool.name);
    return DokkiPanel(
      radius: DokkiRadius.tile,
      padding: const EdgeInsets.all(14),
      semanticLabel: '$name. $body',
      onTap: () => unawaited(startCopy(context, tool)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            tool == CopyTool.add ? Icons.picture_as_pdf_rounded : tool.icon,
            size: 26,
            color: DokkiColors.sky,
          ),
          const SizedBox(height: DokkiSpace.sm),
          Text(name, style: text.titleSmall?.copyWith(fontSize: 16)),
          const SizedBox(height: 2),
          Text(
            body,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
