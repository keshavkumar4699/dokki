/// Android lets people make all text twice as large. Whatever has a fixed
/// place then still shows its words whole.
library;

import 'package:dokki/core_ui/feedback.dart';
import 'package:dokki/core_ui/theme.dart';
import 'package:dokki/core_ui/tokens.dart';
import 'package:dokki/core_ui/widgets/action_dock.dart';
import 'package:dokki/core_ui/widgets/common.dart';
import 'package:dokki/features/capture_import/name_sheet.dart';
import 'package:dokki/features/vault_list/entry_card.dart';
import 'package:dokki/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_app_core/vault_app_core.dart';

import 'lock_gate_test.dart' show app;
import 'support/fakes.dart';
import 'support/test_graph.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child, {double text = 2}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: DokkiTheme.dark(),
          home: MediaQuery.withClampedTextScaling(
            minScaleFactor: text,
            maxScaleFactor: text,
            child: Scaffold(
              body: Align(alignment: Alignment.bottomCenter, child: child),
            ),
          ),
        ),
      );

  testWidgets('every ready name is whole on its card', (tester) async {
    // Measured in the letters dokki is really set in.
    final outfit = FontLoader(DokkiFont.family);
    for (final weight in ['Regular', 'Medium', 'SemiBold']) {
      outfit.addFont(rootBundle.load('assets/fonts/Outfit-$weight.ttf'));
    }
    await outfit.load();
    final g = TestGraph(unlocked: true);
    final l = lookupAppLocalizations(const Locale('en'));
    final names = [for (final idea in NameIdea.values) idea.label(l)];
    for (final (i, name) in names.indexed) {
      unwrap(
        await g.graph.createEntry.execute(
          CreateEntryCommand(
            type: NameIdea.values[i].type,
            title: name,
            source: sourceOf(400, 250),
          ),
        ),
      );
    }

    // A narrow phone, long enough to show them all at once.
    tester.view
      ..physicalSize = const Size(360, 6000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    // The steps of Android's own text-size slider.
    for (final text in [1.0, 1.15, 1.3, 1.5, 1.8, 2.0]) {
      tester.platformDispatcher.textScaleFactorTestValue = text;
      await tester.pumpWidget(app(g));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Files'));
      await tester.pumpAndSettle();
      expect(find.byType(EntryCard), findsNWidgets(names.length));
      for (var i = 0; i < names.length; i++) {
        // Its name is the only one of them among a card's words, but for
        // a signature, whose kind is called the same.
        final name = find.descendant(
          of: find.byType(EntryCard).at(i),
          matching: find.byWidgetPredicate(
            (w) => w is Text && names.contains(w.data),
          ),
        );
        final words = tester.renderObject<RenderParagraph>(name.first);
        expect(
          words.didExceedMaxLines,
          isFalse,
          reason: '${words.text.toPlainText()} at $text',
        );
      }
    }
  });

  testWidgets('the names on the dock are not cut off', (tester) async {
    await pump(
      tester,
      ActionDock(
        children: [
          DockButton(icon: Icons.edit, label: 'Edit', onTap: () {}),
          DockButton(icon: Icons.share, label: 'Share', onTap: () {}),
          Expanded(
            child: FilledButton(onPressed: () {}, child: const Text('Save')),
          ),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
    final dock = tester.getRect(find.byType(ActionDock));
    for (final name in ['Edit', 'Share']) {
      expect(tester.getRect(find.text(name)).bottom, lessThan(dock.bottom));
    }
  });

  testWidgets('a message and its button both have room', (tester) async {
    var added = 0;
    Rect words() => tester.getRect(find.text('Saved in your vault.'));
    Rect button() => tester.getRect(find.text('Add Sign'));
    Future<void> say(double text, void Function() check) async {
      tester.platformDispatcher.textScaleFactorTestValue = text;
      await tester.pumpWidget(
        MaterialApp(
          theme: DokkiTheme.dark(),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showDone(
                  ScaffoldMessenger.of(context),
                  'Saved in your vault.',
                  nextLabel: 'Add Sign',
                  onNext: () => added++,
                ),
                child: const Text('Say it'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Say it'));
      await tester.pumpAndSettle();
      check();
      // Until it has gone by itself.
      await tester.pump(const Duration(seconds: 7));
      await tester.pumpAndSettle();
    }

    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    // As usual: the next step beside the words.
    await say(1, () => expect(button().left, greaterThan(words().right)));
    // Twice as large: under them, and the words have the whole width.
    await say(2, () {
      expect(button().top, greaterThanOrEqualTo(words().bottom));
      expect(words().width, greaterThan(240));
    });
    expect(added, 0);
  });

  testWidgets('rows of chips stay apart', (tester) async {
    Future<double> gap(double text) async {
      await pump(
        tester,
        SizedBox(
          width: 200,
          child: ChipRows(
            children: [
              for (final name in ['Signature', 'Marksheet'])
                ActionChip(label: Text(name), onPressed: () {}),
            ],
          ),
        ),
        text: text,
      );
      // The chips themselves, not the touch height around them.
      Rect chip(int i) => tester.getRect(
        find
            .descendant(
              of: find.byType(ActionChip).at(i),
              matching: find.byType(Material),
            )
            .first,
      );
      return chip(1).top - chip(0).bottom;
    }

    expect(await gap(1), greaterThan(4));
    expect(await gap(2), greaterThan(4));
  });

  testWidgets('a long word fits its part of a split button', (tester) async {
    await pump(
      tester,
      SizedBox(
        width: 240,
        child: SegmentedButton<int>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: 0, label: SegmentLabel('Centimetres')),
            ButtonSegment(value: 1, label: SegmentLabel('Pixels')),
          ],
          selected: const {0},
          onSelectionChanged: (_) {},
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.text('Centimetres')).right,
      lessThan(tester.getRect(find.text('Pixels')).left),
    );
    expect(
      tester.getRect(find.text('Centimetres')).left,
      greaterThan(tester.getRect(find.byType(SegmentedButton<int>)).left),
    );
  });
}
