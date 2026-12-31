/// The few words a copy may need from the user: a name as it goes on
/// papers, what the copy is for, what the file is called.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core_ui/insets.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../l10n/l10n.dart';
import 'copy_tools.dart';

/// Asks for one line of [words]. `null`: nothing was written, or they
/// thought better of it.
Future<String?> askWords(
  BuildContext context, {
  required String title,
  required String label,
  required String words,
  int most = 60,
  bool names = false,
}) async {
  final written = await _ask(context, title, [
    _Field(label, words, most: most, names: names),
  ]);
  final line = written?.single ?? '';
  return line.isEmpty ? null : line;
}

/// Asks for what stands under a signature. Without words, "Self attested"
/// it is.
Future<({String words, String name})?> askStampWords(
  BuildContext context, {
  required String words,
  required String name,
}) async {
  final l = context.l10n;
  final written = await _ask(context, l.copyEditWords, [
    _Field(l.copyStampWords, words, most: 40, hint: selfAttested),
    _Field(l.copyNameField, name, most: 48, names: true),
  ]);
  if (written == null) {
    return null;
  }
  return (
    words: written[0].isEmpty ? selfAttested : written[0],
    name: written[1],
  );
}

final class _Field {
  const _Field(
    this.label,
    this.words, {
    required this.most,
    this.names = false,
    this.hint,
  });

  final String label;
  final String words;
  final int most;

  /// It is somebody's name: every word of it begins with a capital.
  final bool names;
  final String? hint;
}

Future<List<String>?> _ask(
  BuildContext context,
  String title,
  List<_Field> fields,
) => showModalBottomSheet<List<String>>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  sheetAnimationStyle: DokkiMotion.sheet,
  builder: (_) => _WordsSheet(title: title, fields: fields),
);

class _WordsSheet extends StatefulWidget {
  const _WordsSheet({required this.title, required this.fields});

  final String title;
  final List<_Field> fields;

  @override
  State<_WordsSheet> createState() => _WordsSheetState();
}

class _WordsSheetState extends State<_WordsSheet> {
  late final List<TextEditingController> _words = [
    for (final field in widget.fields)
      TextEditingController(text: field.words)
        ..selection = TextSelection.collapsed(offset: field.words.length),
  ];

  @override
  void dispose() {
    for (final words in _words) {
      words.dispose();
    }
    super.dispose();
  }

  void _done() {
    unawaited(HapticFeedback.selectionClick());
    Navigator.of(context).pop([for (final words in _words) words.text.trim()]);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final last = widget.fields.length - 1;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        DokkiSpace.gutter,
        0,
        DokkiSpace.gutter,
        DokkiSpace.lg + sheetBottomInset(context),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.title, style: Theme.of(context).textTheme.headlineSmall),
          for (final (i, field) in widget.fields.indexed) ...[
            const SizedBox(height: DokkiSpace.lg),
            TextField(
              controller: _words[i],
              autofocus: i == 0,
              maxLength: field.most,
              textCapitalization: field.names
                  ? TextCapitalization.words
                  : TextCapitalization.sentences,
              textInputAction: i == last
                  ? TextInputAction.done
                  : TextInputAction.next,
              onSubmitted: i == last ? (_) => _done() : null,
              decoration: InputDecoration(
                labelText: field.label,
                hintText: field.hint,
                counterText: '',
              ),
            ),
          ],
          const SizedBox(height: DokkiSpace.lg),
          FilledButton(onPressed: _done, child: Text(l.commonDone)),
        ],
      ),
    );
  }
}
