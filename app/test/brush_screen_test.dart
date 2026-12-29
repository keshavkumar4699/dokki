/// The brush: one finger paints a stroke in the picture's own shares, two
/// zoom and never paint, closer in the same brush is finer, and what it
/// does shows at once.
library;

import 'dart:ui' as ui;

import 'package:dokki/features/entry_detail/backdrop_panel.dart';
import 'package:dokki/features/entry_detail/brush_screen.dart';
import 'package:dokki/features/entry_detail/loupe.dart';
import 'package:dokki/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_domain/vault_domain.dart';

const _photo = Color(0xFF2244AA);
const _wall = Color(0xFFFFFFFF);

ui.Image _filled(Color color) {
  final recorder = ui.PictureRecorder();
  Canvas(
    recorder,
  ).drawRect(const Rect.fromLTWH(0, 0, 30, 40), Paint()..color = color);
  return recorder.endRecording().toImageSync(30, 40);
}

void main() {
  late List<BrushStroke> strokes;
  late bool restoring;
  final boundary = GlobalKey();

  /// A 3 : 4 picture that fills 300 × 400 exactly: (x, y) of it is at
  /// (300 x, 400 y).
  Future<void> show(WidgetTester tester, {bool pictures = true}) async {
    strokes = [];
    restoring = false;
    final original = pictures ? _filled(_photo) : null;
    final cut = pictures ? _filled(_wall) : null;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            height: 400,
            child: RepaintBoundary(
              key: boundary,
              child: StatefulBuilder(
                builder: (context, setState) => BrushCanvas(
                  picture: cut,
                  original: original,
                  aspectRatio: 3 / 4,
                  color: _wall,
                  keep: restoring,
                  radius: 20,
                  pending: strokes,
                  onStroke: (s) => setState(() => strokes = [...strokes, s]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<Color> pixel(WidgetTester tester, int x, int y) async {
    final box =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final data = await tester.runAsync(() async {
      final image = await box.toImage();
      return image.toByteData();
    });
    final at = (y * 300 + x) * 4;
    return Color.fromARGB(
      data!.getUint8(at + 3),
      data.getUint8(at),
      data.getUint8(at + 1),
      data.getUint8(at + 2),
    );
  }

  Matcher about(Color color) => predicate<Color>(
    (c) =>
        (c.r - color.r).abs() < 0.03 &&
        (c.g - color.g).abs() < 0.03 &&
        (c.b - color.b).abs() < 0.03,
    'about $color',
  );

  testWidgets('a finger paints a stroke, as shares of the picture', (
    tester,
  ) async {
    await show(tester);
    final finger = await tester.startGesture(const Offset(30, 40));
    await tester.pump();
    expect(find.byType(Loupe), findsOneWidget);
    await finger.moveTo(const Offset(150, 40));
    await finger.moveTo(const Offset(150, 200));
    await tester.pump();
    // Nothing is said before the finger is up.
    expect(strokes, isEmpty);
    await finger.up();
    await tester.pumpAndSettle();
    expect(find.byType(Loupe), findsNothing);
    expect(strokes, const [
      // The longer edge is 400: a radius of 20 is a twentieth of it.
      BrushStroke(
        keep: false,
        radius: 0.05,
        points: [0.1, 0.1, 0.5, 0.1, 0.5, 0.5],
      ),
    ]);
    // A tap paints a dot.
    await tester.tapAt(const Offset(150, 300));
    await tester.pumpAndSettle();
    expect(strokes.last.points, const [0.5, 0.75]);
  });

  testWidgets('Restore brings the photo back under the finger; what was cut '
      'away shows faintly', (tester) async {
    await show(tester);
    expect(await pixel(tester, 150, 200), about(_wall));
    restoring = true;
    await tester.pumpWidget(const SizedBox());
    final original = _filled(_photo);
    final cut = _filled(_wall);
    Widget canvas(List<BrushStroke> pending) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 300,
          height: 400,
          child: RepaintBoundary(
            key: boundary,
            child: BrushCanvas(
              picture: cut,
              original: original,
              aspectRatio: 3 / 4,
              color: _wall,
              keep: true,
              radius: 20,
              pending: pending,
              onStroke: strokes.add,
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(
      canvas(const [
        BrushStroke(keep: true, radius: 0.05, points: [0.2, 0.5, 0.8, 0.5]),
        BrushStroke(keep: false, radius: 0.05, points: [0.8, 0.8]),
      ]),
    );
    await tester.pumpAndSettle();
    expect(await pixel(tester, 150, 200), about(_photo));
    expect(await pixel(tester, 240, 320), about(_wall));
    final ghost = await pixel(tester, 150, 100);
    expect(ghost.r, inExclusiveRange(_photo.r, 0.95));
    expect(ghost.r, greaterThan(0.55), reason: 'only faintly');
    await tester.tapAt(const Offset(150, 100));
    await tester.pumpAndSettle();
    expect(strokes.single.keep, isTrue);
  });

  testWidgets('on a paper either brush only marks where it went', (
    tester,
  ) async {
    final page = _filled(_wall);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            height: 400,
            child: RepaintBoundary(
              key: boundary,
              child: BrushCanvas(
                picture: page,
                original: null,
                aspectRatio: 3 / 4,
                color: _photo.withValues(alpha: 0.5),
                keep: true,
                radius: 20,
                pending: const [
                  BrushStroke(keep: true, radius: 0.05, points: [0.5, 0.5]),
                  BrushStroke(keep: false, radius: 0.05, points: [0.5, 0.8]),
                ],
                onStroke: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // What is under it still shows through.
    final mark = Color.lerp(_wall, _photo, 0.5)!;
    expect(await pixel(tester, 150, 200), about(mark));
    expect(await pixel(tester, 150, 320), about(mark));
    // Nothing else changes for the brush that keeps.
    expect(await pixel(tester, 150, 100), about(_wall));
  });

  testWidgets('two fingers zoom and never paint; closer in, the same brush '
      'is finer and lands where the finger is', (tester) async {
    await show(tester);
    final one = await tester.startGesture(const Offset(100, 200));
    await tester.pump();
    final two = await tester.startGesture(const Offset(200, 200), pointer: 9);
    await tester.pump();
    expect(find.byType(Loupe), findsNothing);
    // Twice as far apart around the middle: twice as large.
    await one.moveTo(const Offset(50, 200));
    await two.moveTo(const Offset(250, 200));
    await tester.pump();
    await two.up();
    // The finger that stays must not start painting.
    await one.moveTo(const Offset(80, 260));
    await one.up();
    await tester.pumpAndSettle();
    expect(strokes, isEmpty);
    expect(find.byTooltip('Show the whole picture'), findsOneWidget);

    await tester.tapAt(const Offset(75, 100));
    await tester.pumpAndSettle();
    final dot = strokes.single;
    expect(dot.radius, 0.025);
    // Half as far from the middle as it looks.
    expect(dot.points[0], closeTo(0.375, 0.001));
    expect(dot.points[1], closeTo(0.375, 0.001));

    await tester.tap(find.byTooltip('Show the whole picture'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Show the whole picture'), findsNothing);
    expect(strokes, hasLength(1));
    await tester.tapAt(const Offset(75, 100));
    await tester.pumpAndSettle();
    expect(strokes.last.points, const [0.25, 0.25]);
    expect(strokes.last.radius, 0.05);
  });

  testWidgets('a stroke under way when another finger lands is kept', (
    tester,
  ) async {
    await show(tester);
    final one = await tester.createGesture();
    await one.down(const Offset(60, 80));
    await one.moveTo(
      const Offset(240, 80),
      timeStamp: const Duration(milliseconds: 500),
    );
    final two = await tester.createGesture(pointer: 9);
    await two.down(
      const Offset(200, 300),
      timeStamp: const Duration(milliseconds: 600),
    );
    await tester.pump();
    expect(strokes.single.points, const [0.2, 0.2, 0.8, 0.2]);
    await two.up();
    await one.up();
    await tester.pumpAndSettle();
    expect(strokes, hasLength(1));
  });

  testWidgets('without a picture there is nothing to paint on', (tester) async {
    await show(tester, pictures: false);
    await tester.tapAt(const Offset(150, 200));
    await tester.pumpAndSettle();
    expect(strokes, isEmpty);
  });

  test('the pad has every colour, and finds one again', () {
    expect(ColorPad.colorAt(const Offset(0.3, 0)), about(Colors.white));
    expect(
      ColorPad.colorAt(const Offset(0.3, 1)).computeLuminance(),
      lessThan(0.02),
    );
    for (final spot in const [
      Offset(0.1, 0.3),
      Offset(0.6, 0.62),
      Offset(0.95, 0.5),
    ]) {
      final color = ColorPad.colorAt(spot);
      expect((ColorPad.spotOf(color) - spot).distance, lessThan(0.03));
    }
    // Blue is right of green, which is right of red.
    expect(ColorPad.colorAt(const Offset(0, 0.5)).r, greaterThan(0.8));
    expect(ColorPad.colorAt(const Offset(1 / 3, 0.5)).g, greaterThan(0.8));
    expect(ColorPad.colorAt(const Offset(2 / 3, 0.5)).b, greaterThan(0.8));
  });
}
