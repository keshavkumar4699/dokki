/// Android lets people make all text twice as large. Whatever has a fixed
/// place then still shows its words whole.
library;

import 'package:dokki/bootstrap/scanner.dart' show ScannerProblem;
import 'package:dokki/core_ui/feedback.dart';
import 'package:dokki/core_ui/theme.dart';
import 'package:dokki/core_ui/tokens.dart';
import 'package:dokki/core_ui/widgets/action_dock.dart';
import 'package:dokki/core_ui/widgets/common.dart';
import 'package:dokki/features/capture_import/name_sheet.dart';
import 'package:dokki/features/settings/settings_screen.dart';
import 'package:dokki/features/vault_list/entry_card.dart';
import 'package:dokki/features/vault_list/files_tab.dart';
import 'package:dokki/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'lock_gate_test.dart' show app;
import 'support/fakes.dart';
import 'support/fonts.dart';
import 'support/test_graph.dart';

void main() {
  setUpAll(loadDokkiFonts);

  /// The whole app on a small phone at the largest text.
  Future<void> smallPhone(WidgetTester tester, TestGraph g) async {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1
      // Its status bar, and the bar that takes one home.
      ..padding = const FakeViewPadding(top: 32, bottom: 24)
      ..viewPadding = const FakeViewPadding(top: 32, bottom: 24);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
  }

  /// [part] stands whole inside what scrolls it: nothing of it is cut off
  /// before anyone has scrolled.
  void expectWhole(WidgetTester tester, Finder part) {
    final view = tester.getRect(
      find
          .ancestor(of: part, matching: find.byType(SingleChildScrollView))
          .first,
    );
    final at = tester.getRect(part);
    expect(at.top, greaterThanOrEqualTo(view.top), reason: '$part');
    expect(at.bottom, lessThanOrEqualTo(view.bottom), reason: '$part');
  }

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

  testWidgets('another phone in the backup and its Remove both have room', (
    tester,
  ) async {
    final g = TestGraph(unlocked: true, signedIn: true);
    g.syncState.phones = [
      DeviceRecord(
        id: '1a2b3c4d-0000-4000-8000-000000000001',
        label: '',
        isSelf: false,
        createdAt: g.clock.now().subtract(const Duration(days: 1)),
      ),
    ];
    await smallPhone(tester, g);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    Future<void> scroll(double step) => tester.scrollUntilVisible(
      find.text('Remove'),
      step,
      scrollable: find
          .descendant(
            of: find.byType(SettingsTab),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await scroll(100);
    await tester.ensureVisible(find.text('Remove'));
    await tester.pumpAndSettle();
    final words = tester.getRect(find.text('Last change: Yesterday'));
    final remove = tester.getRect(find.text('Remove'));
    expect(remove.top, greaterThan(words.bottom));

    // At the usual size it stands beside them. (The page got shorter.)
    tester.platformDispatcher.textScaleFactorTestValue = 1;
    await tester.pumpAndSettle();
    await scroll(-100);
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text('Remove')).left,
      greaterThan(tester.getRect(find.text('Last change: Yesterday')).right),
    );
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

  testWidgets('a question keeps its words clear of the round corners', (
    tester,
  ) async {
    await pump(
      tester,
      QuestionDialog(
        title: 'Discard the edits?',
        message: 'Nothing has been saved yet.',
        answers: [TextButton(onPressed: () {}, child: const Text('Discard'))],
      ),
    );
    final box = tester.getRect(
      find
          .descendant(of: find.byType(Dialog), matching: find.byType(Material))
          .first,
    );
    for (final words in ['Discard the edits?', 'Nothing has been saved yet.']) {
      expect(
        tester.getRect(find.text(words)).left - box.left,
        DokkiSpace.xl,
        reason: words,
      );
    }
  });

  testWidgets('the colours of a new backdrop are in sight at once', (
    tester,
  ) async {
    final g = TestGraph(unlocked: true);
    unwrap(
      await g.graph.createEntry.execute(
        CreateEntryCommand(
          type: EntryType.photo,
          title: 'Passport photo',
          source: sourceOf(300, 400),
        ),
      ),
    );
    await smallPhone(tester, g);
    await tester.tap(find.byTooltip('Files'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byType(EntryCard),
      200,
      scrollable: find
          .descendant(
            of: find.byType(FilesTab),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.byType(EntryCard));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(EntryCard));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Backdrop'));
    await tester.pumpAndSettle();
    for (final colour in [
      'Light blue',
      'White',
      'Off-white',
      'Grey',
      'Red',
      'Own colour',
    ]) {
      expectWhole(
        tester,
        find.descendant(
          of: find.bySemanticsLabel(colour),
          matching: find.byType(AnimatedContainer),
        ),
      );
    }
    expect(
      find.widgetWithText(FilledButton, 'Save').hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets(
    'without the camera, what is wrong and the ways on are in sight',
    (tester) async {
      final g = TestGraph(unlocked: true);
      g.scanner.startResult = const Err(ScannerProblem.permissionDenied);
      await smallPhone(tester, g);
      await tester.tap(find.bySemanticsLabel('Add'));
      await tester.pumpAndSettle();
      // Refused twice: the longer way on, and so two rows of buttons.
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Open settings').hitTestable(), findsOneWidget);
      expect(find.text('Gallery').hitTestable(), findsOneWidget);
      expectWhole(tester, find.text('dokki needs the camera'));
    },
  );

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
