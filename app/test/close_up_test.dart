/// A paper as close as the eye wants it (2026-12-28).
library;

import 'package:dokki/core_ui/theme.dart';
import 'package:dokki/core_ui/widgets/close_up.dart';
import 'package:dokki/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> open(WidgetTester tester, {int index = 0}) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: DokkiTheme.dark(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showCloseUp(
              context,
              count: 3,
              index: index,
              aspectOf: (_) => 0.5,
              labelOf: (i) => 'Page ${i + 1} of 3',
              picture: (_, i) =>
                  ColoredBox(key: ValueKey('p$i'), color: Colors.white),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Rect page(WidgetTester tester, int i) =>
      tester.getRect(find.byKey(ValueKey('p$i')));

  Future<void> twice(WidgetTester tester, Offset at) async {
    await tester.tapAt(at);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tapAt(at);
    await tester.pumpAndSettle();
  }

  double hint(WidgetTester tester) => tester
      .widget<AnimatedOpacity>(
        find.ancestor(
          of: find.textContaining('Two fingers'),
          matching: find.byType(AnimatedOpacity),
        ),
      )
      .opacity;

  testWidgets('opens on the page that was touched; a double tap goes to the '
      'place under the finger, and back', (tester) async {
    await open(tester, index: 1);
    expect(find.text('Page 2 of 3'), findsOneWidget);
    final whole = page(tester, 1);
    expect(whole.size, const Size(400, 800));
    expect(hint(tester), 1);

    const finger = Offset(300, 600);
    await twice(tester, finger);
    final near = page(tester, 1);
    expect(near.width, closeTo(400 * CloseUp.tapped, 0.5));
    // Three quarters across and down the page, before and now.
    expect((finger.dx - near.left) / near.width, closeTo(0.75, 0.001));
    expect((finger.dy - near.top) / near.height, closeTo(0.75, 0.001));
    expect(hint(tester), 0);

    await twice(tester, finger);
    expect(page(tester, 1), whole);
    expect(hint(tester), 1);
  });

  testWidgets('a finger turns the pages, and moves the page once it is '
      'near', (tester) async {
    await open(tester);
    await tester.drag(find.byKey(const ValueKey('p0')), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('Page 2 of 3'), findsOneWidget);

    await twice(tester, const Offset(200, 400));
    final before = page(tester, 1);
    await tester.dragFrom(const Offset(200, 400), const Offset(-150, -90));
    await tester.pumpAndSettle();
    expect(find.text('Page 2 of 3'), findsOneWidget);
    final after = page(tester, 1);
    expect(after.left, lessThan(before.left - 100));
    expect(after.top, lessThan(before.top - 40));
  });

  testWidgets('two fingers bring it nearer, up to a limit', (tester) async {
    await open(tester);
    final one = await tester.startGesture(const Offset(180, 400));
    final two = await tester.startGesture(const Offset(220, 400), pointer: 5);
    for (var i = 1; i <= 10; i++) {
      await one.moveTo(Offset(180 - 17.0 * i, 400));
      await two.moveTo(Offset(220 + 17.0 * i, 400));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await one.up();
    await two.up();
    await tester.pumpAndSettle();
    final near = page(tester, 0).width / 400;
    expect(near, greaterThan(2.5));
    expect(near, lessThanOrEqualTo(CloseUp.nearest + 0.01));
  });

  testWidgets('Close closes it', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(CloseUp), findsNothing);
  });
}
