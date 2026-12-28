/// Hiding details on a copy (2026-12-28): what a finger leaves, moves and
/// takes away again.
library;

import 'package:dokki/core_ui/theme.dart';
import 'package:dokki/features/copies/copy_page.dart';
import 'package:dokki/features/copies/cover_editor.dart';
import 'package:dokki/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

void main() {
  /// 400 x 600 of canvas under a picture of the same shape: a hundredth of
  /// the picture is 4 across and 6 down.
  const canvas = Size(400, 600);

  late List<RectN> covers;
  late List<bool> kept;
  int? picked;

  setUp(() {
    covers = const [];
    kept = [];
    picked = null;
  });

  Future<void> show(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Align(
        alignment: Alignment.topLeft,
        child: SizedBox.fromSize(
          size: canvas,
          child: StatefulBuilder(
            builder: (context, setState) => CoverCanvas(
              aspectRatio: canvas.aspectRatio,
              covers: covers,
              picked: picked,
              onPick: (i) => setState(() => picked = i),
              onChanged: (next, {required keep}) => setState(() {
                covers = next;
                kept.add(keep);
              }),
              child: const ColoredBox(color: Colors.white),
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> draw(WidgetTester tester, Offset from, Offset to) async {
    final finger = await tester.startGesture(from);
    await finger.moveTo(Offset.lerp(from, to, 0.5)!);
    await tester.pump();
    await finger.moveTo(to);
    await tester.pump();
    await finger.up();
    await tester.pump();
  }

  void isAt(RectN bar, double left, double top, double right, double bottom) {
    expect(bar.left * 400, moreOrLessEquals(left, epsilon: 0.01));
    expect(bar.top * 600, moreOrLessEquals(top, epsilon: 0.01));
    expect(bar.right * 400, moreOrLessEquals(right, epsilon: 0.01));
    expect(bar.bottom * 600, moreOrLessEquals(bottom, epsilon: 0.01));
  }

  testWidgets('a finger along a line of print covers the line; over a block '
      'of it, the block', (tester) async {
    await show(tester);
    await draw(tester, const Offset(100, 200), const Offset(300, 204));
    isAt(covers.single, 100, 189, 300, 215);
    expect(kept.last, isTrue);
    // It can be moved at once.
    expect(picked, 0);

    await draw(tester, const Offset(60, 400), const Offset(200, 500));
    expect(covers, hasLength(2));
    isAt(covers.last, 60, 400, 200, 500);
    expect(picked, 1);
  });

  testWidgets('off the edge of the picture it ends at the edge; beside the '
      'picture there is nothing to cover', (tester) async {
    await show(tester);
    await draw(tester, const Offset(300, 590), const Offset(399, 599));
    isAt(covers.single, 300, 581.5, 399, 600);
    covers = const [];
    picked = null;
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: CoverCanvas(
          aspectRatio: 4,
          covers: covers,
          picked: null,
          onPick: (_) {},
          onChanged: (next, {required keep}) => covers = next,
          child: const ColoredBox(color: Colors.white),
        ),
      ),
    );
    await draw(tester, const Offset(20, 20), const Offset(300, 40));
    expect(covers, isEmpty);
  });

  testWidgets('a touch picks the bar under it; beside it, none', (
    tester,
  ) async {
    covers = const [RectN(0.2, 0.2, 0.6, 0.3), RectN(0.4, 0.2, 0.8, 0.3)];
    await show(tester);
    await tester.tapAt(const Offset(100, 150));
    await tester.pump();
    expect(picked, 0);
    // Where two lie over each other: the one on top.
    await tester.tapAt(const Offset(200, 150));
    await tester.pump();
    expect(picked, 1);
    await tester.tapAt(const Offset(50, 500));
    await tester.pump();
    expect(picked, isNull);
    // A touch is no bar.
    expect(covers, hasLength(2));
    expect(kept, isEmpty);
  });

  testWidgets('the picked bar moves with the finger and stays on the '
      'picture; a corner pulls it', (tester) async {
    covers = const [RectN(0.25, 0.25, 0.75, 0.5)];
    await show(tester);
    await tester.tapAt(const Offset(200, 225));
    await tester.pump();
    await draw(tester, const Offset(200, 225), const Offset(240, 285));
    isAt(covers.single, 140, 210, 340, 360);
    await draw(tester, const Offset(200, 250), const Offset(-300, 250));
    isAt(covers.single, 0, 210, 200, 360);

    // The bottom-right corner; the top-left one stays.
    await draw(tester, const Offset(200, 360), const Offset(300, 420));
    isAt(covers.single, 0, 210, 300, 420);
    // Pulled over to the other side it is a bar there.
    await draw(tester, const Offset(300, 420), const Offset(100, 150));
    isAt(covers.single, 0, 150, 100, 210);
    expect(covers, hasLength(1));
  });

  testWidgets('a thin bar is moved from its middle, not pulled: its corners '
      'are all near', (tester) async {
    covers = const [RectN(0.25, 0.25, 0.75, 0.28)];
    await show(tester);
    await tester.tapAt(const Offset(200, 159));
    await tester.pump();
    await draw(tester, const Offset(110, 159), const Offset(110, 219));
    isAt(covers.single, 100, 210, 300, 228);
  });

  testWidgets('two fingers zoom in and draw nothing; a bar drawn close up '
      'is where the finger was on the picture', (tester) async {
    await show(tester);
    final one = await tester.startGesture(const Offset(160, 300));
    await one.moveBy(const Offset(-10, 0));
    final two = await tester.startGesture(const Offset(250, 300), pointer: 7);
    await tester.pump();
    expect(covers, isEmpty);
    // Twice as far apart, from the middle of the picture.
    await one.moveTo(const Offset(100, 300));
    await two.moveTo(const Offset(300, 300));
    await tester.pump();
    await one.up();
    await two.up();
    await tester.pump();
    expect(covers, isEmpty);
    expect(kept.where((keep) => keep), isEmpty);

    // The picture is 2 times its size around its middle.
    await draw(tester, const Offset(200, 300), const Offset(300, 380));
    final bar = covers.single;
    const zoom = 200 / 100;
    expect(bar.left, moreOrLessEquals(0.5, epsilon: 0.01));
    expect(bar.top, moreOrLessEquals(0.5, epsilon: 0.01));
    expect(bar.right, moreOrLessEquals(0.5 + 100 / 400 / zoom, epsilon: 0.01));
    expect(bar.bottom, moreOrLessEquals(0.5 + 80 / 600 / zoom, epsilon: 0.01));

    // And back out with one tap.
    await tester.tap(find.byIcon(Icons.zoom_out_map_rounded));
    await tester.pump();
    expect(find.byIcon(Icons.zoom_out_map_rounded), findsNothing);
  });

  testWidgets('a second finger after a while leaves the bar that was drawn', (
    tester,
  ) async {
    await show(tester);
    final one = await tester.startGesture(const Offset(100, 300));
    await one.moveTo(
      const Offset(200, 300),
      timeStamp: const Duration(milliseconds: 200),
    );
    await one.moveTo(
      const Offset(300, 300),
      timeStamp: const Duration(milliseconds: 600),
    );
    await tester.pump();
    final two = await tester.createGesture(pointer: 8);
    await two.down(
      const Offset(50, 100),
      timeStamp: const Duration(milliseconds: 700),
    );
    await tester.pump();
    expect(covers, hasLength(1));
    expect(kept.last, isTrue);
    await one.up();
    await two.up();
    await tester.pump();
    expect(covers, hasLength(1));
  });

  testWidgets('a touch the phone takes away changes nothing', (tester) async {
    await show(tester);
    final finger = await tester.startGesture(const Offset(100, 300));
    await finger.moveBy(const Offset(120, 0));
    await tester.pump();
    expect(covers, hasLength(1));
    await finger.cancel();
    await tester.pump();
    expect(covers, isEmpty);
    expect(kept.where((keep) => keep), isEmpty);
  });

  group('the editor', () {
    Covers? done;
    late bool closed;

    const pictures = [
      CopyPicture(
        entryId: 'e1',
        sources: [(id: 'v1', width: 400, height: 600)],
      ),
      CopyPicture(
        entryId: 'e2',
        sources: [(id: 'v2', width: 400, height: 600)],
      ),
    ];

    Future<void> open(WidgetTester tester, {Covers covers = const {}}) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      done = null;
      closed = false;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: DokkiTheme.dark(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  done = await showCoverEditor(
                    context,
                    pictures: pictures,
                    types: const [EntryType.document, EntryType.document],
                    covers: covers,
                  );
                  closed = true;
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    Future<void> bar(WidgetTester tester, double at) async {
      final page = tester.getRect(find.byType(CopyPage));
      final from = page.topLeft + Offset(page.width * 0.3, page.height * at);
      await draw(tester, from, from + Offset(page.width * 0.4, 0));
      await tester.pumpAndSettle();
    }

    testWidgets('gives back the bars of every page', (tester) async {
      await open(tester);
      await bar(tester, 0.3);
      await bar(tester, 0.6);
      await tester.tap(find.byTooltip('Next page'));
      await tester.pumpAndSettle();
      expect(find.text('Page 2 of 2'), findsOneWidget);
      await bar(tester, 0.5);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(done!['v1'], hasLength(2));
      expect(done!['v2'], hasLength(1));
      expect(done!['v2']!.single.left, closeTo(0.3, 0.01));
      expect(done!['v2']!.single.right, closeTo(0.7, 0.01));
    });

    testWidgets('Undo takes back one thing at a time, on the page it was '
        'done on', (tester) async {
      await open(
        tester,
        covers: const {
          'v1': [RectN(0.1, 0.1, 0.2, 0.2)],
        },
      );
      Finder button(String tooltip) => find.ancestor(
        of: find.byTooltip(tooltip),
        matching: find.byType(IconButton),
      );
      bool isOn(String tooltip) =>
          tester
              .widget<IconButton>(
                find.widgetWithIcon(
                  IconButton,
                  tooltip == 'Undo'
                      ? Icons.undo_rounded
                      : Icons.delete_outline_rounded,
                ),
              )
              .onPressed !=
          null;
      expect(button('Undo').evaluate().length, lessThanOrEqualTo(1));
      expect(isOn('Undo'), isFalse);
      expect(isOn('Remove this bar'), isFalse);
      await bar(tester, 0.5);
      // The one just drawn is picked, and can go again.
      expect(isOn('Remove this bar'), isTrue);
      await tester.tap(find.byTooltip('Remove this bar'));
      await tester.pumpAndSettle();
      expect(isOn('Remove this bar'), isFalse);
      await tester.tap(find.byTooltip('Next page'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Undo'));
      await tester.pumpAndSettle();
      expect(find.text('Page 1 of 2'), findsOneWidget);
      await tester.tap(find.byTooltip('Undo'));
      await tester.pumpAndSettle();
      expect(isOn('Undo'), isFalse);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(done!['v1'], const [RectN(0.1, 0.1, 0.2, 0.2)]);
    });

    testWidgets('closed with nothing done, it does not ask', (tester) async {
      await open(tester);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(closed, isTrue);
      expect(done, isNull);
    });
  });
}
