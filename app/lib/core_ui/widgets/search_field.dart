/// The cream search field: on top of every tab, and where something is
/// picked from the vault.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../tokens.dart';
import 'surfaces.dart';
import 'tight_label.dart';

class CreamSearchField extends StatelessWidget {
  const CreamSearchField({
    required this.hint,
    required this.words,
    required this.focus,
    required this.open,
    required this.onChanged,
    required this.onClose,
    super.key,
  });

  /// What it finds: "Search files".
  final String hint;
  final TextEditingController words;
  final FocusNode focus;

  /// In use: the magnifier is an arrow back.
  final bool open;
  final VoidCallback onChanged;
  final VoidCallback onClose;

  static double heightOf(BuildContext context) =>
      math.max(50, 26 + MediaQuery.textScalerOf(context).scale(24));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return CreamZone(
      borderRadius: BorderRadius.circular(DokkiRadius.button),
      child: SizedBox(
        height: heightOf(context),
        child: Center(
          child: TextField(
            controller: words,
            focusNode: focus,
            textInputAction: TextInputAction.search,
            // Names of papers and people are nobody else's to learn.
            enableIMEPersonalizedLearning: false,
            onChanged: (_) => onChanged(),
            decoration: InputDecoration(
              // Made smaller where it has to be, but in the middle of its line.
              hint: Stack(
                alignment: AlignmentDirectional.centerStart,
                children: [const Text(' '), FieldLabel(hint)],
              ),
              isDense: true,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsetsDirectional.only(
                top: DokkiSpace.md,
                bottom: DokkiSpace.md,
                end: DokkiSpace.lg,
              ),
              prefixIcon: AnimatedSwitcher(
                duration: DokkiDuration.fast,
                child: open
                    ? IconButton(
                        key: const ValueKey('back'),
                        tooltip: l.commonBack,
                        onPressed: onClose,
                        icon: const Icon(Icons.arrow_back_rounded),
                      )
                    : const Icon(Icons.search_rounded, key: ValueKey('search')),
              ),
              suffixIcon: words.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l.commonClear,
                      onPressed: () {
                        words.clear();
                        focus.requestFocus();
                        onChanged();
                      },
                      icon: const Icon(Icons.cancel_rounded, size: 20),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
