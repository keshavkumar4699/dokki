/// The manual corner editor (Phase 8): dragging moves the nearest corner
/// in normalised coordinates, corners snap to and clamp at the frame, a
/// crossed shape cannot be applied, Auto and Reset do what they say, and
/// Straighten hands the quad back.
library;

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dokki/features/entry_detail/corner_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_domain/vault_domain.dart';

/// A real PNG, drawn rather than hard-coded: `Image.memory` must decode.
Future<Uint8List> _png() async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawRect(
    const Rect.fromLTWH(0, 0, 8, 6),
    Paint()..color = const Color(0xFF3366CC),
  );
  final image = await recorder.endRecording().toImage(8, 6);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

const _detected = Quad(
  PointN(0.2, 0.2),
  PointN(0.8, 0.2),
  PointN(0.8, 0.8),
  PointN(0.2, 0.8),
);

void main() {
  late Uint8List png;

  setUpAll(() async {
    png = await _png();
  });

  /// The editor in a 400×300 box: the 4:3 image fills it exactly, so
  /// normalised (x, y) is at pixel (400x, 300y).
  Widget editor(Quad quad, ValueChanged<Quad> onChanged) => MaterialApp(
    home: Center(
      child: SizedBox(
        width: 400,
        height: 300,
        child: CornerEditor(
          bytes: png,
          aspectRatio: 4 / 3,
          quad: quad,
          onChanged: onChanged,
        ),
      ),
    ),
  );

  Offset editorOffset(WidgetTester tester) =>
      tester.getTopLeft(find.byType(CornerEditor));

  testWidgets('dragging near a corner moves that corner', (tester) async {
    var quad = _detected;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) =>
            editor(quad, (q) => setState(() => quad = q)),
      ),
    );
    final origin = editorOffset(tester);
    // Top-left corner sits at (80, 60); grab 10 px off it and drag. The
    // corner keeps that offset from the finger rather than jumping.
    final gesture = await tester.startGesture(origin + const Offset(90, 66));
    await tester.pump();
    await gesture.moveBy(const Offset(-40, -30));
    await tester.pump();
    await gesture.up();
    await tester.pump();
    expect(quad.topLeft.x, closeTo(0.1, 0.01));
    expect(quad.topLeft.y, closeTo(0.1, 0.01));
    // The other corners did not move.
    expect(quad.topRight, _detected.topRight);
    expect(quad.bottomRight, _detected.bottomRight);
    expect(quad.bottomLeft, _detected.bottomLeft);
  });

  testWidgets('a touch far from every corner moves nothing', (tester) async {
    var changed = 0;
    await tester.pumpWidget(editor(_detected, (_) => changed++));
    final origin = editorOffset(tester);
    final gesture = await tester.startGesture(origin + const Offset(200, 150));
    await gesture.moveBy(const Offset(50, 50));
    await gesture.up();
    await tester.pump();
    expect(changed, 0);
  });

  testWidgets('corners clamp to the frame and snap onto its edge', (
    tester,
  ) async {
    var quad = _detected;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) =>
            editor(quad, (q) => setState(() => quad = q)),
      ),
    );
    final origin = editorOffset(tester);
    // Drag the bottom-right corner (320, 240) well past the frame.
    final gesture = await tester.startGesture(origin + const Offset(320, 240));
    await gesture.moveBy(const Offset(200, 200));
    await gesture.up();
    await tester.pump();
    expect(quad.bottomRight, const PointN(1, 1));
    // Snap: a corner left 6 px short of the edge lands on it.
    final again = await tester.startGesture(origin + const Offset(80, 60));
    await again.moveTo(origin + const Offset(6, 6));
    await again.up();
    await tester.pump();
    expect(quad.topLeft, const PointN(0, 0));
  });

  group('the editor screen', () {
    Widget host({
      required Quad? detected,
      required Future<Quad?> Function() redetect,
      required void Function(Quad?) onResult,
      void Function(int turns)? onTurns,
    }) => MaterialApp(
      home: Builder(
        builder: (context) => Center(
          child: FilledButton(
            onPressed: () async {
              final result = await showCornerEditor(
                context,
                bytes: png,
                aspectRatio: 4 / 3,
                detected: detected,
                redetect: redetect,
              );
              onResult(result?.quad);
              onTurns?.call(result?.turns ?? -1);
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    testWidgets('a detected quad can be applied straight away', (tester) async {
      Quad? result;
      await tester.pumpWidget(
        host(
          detected: _detected,
          redetect: () async => null,
          onResult: (q) => result = q,
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Adjust corners'), findsOneWidget);
      expect(find.textContaining('Drag the corners'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Done'));
      await tester.pumpAndSettle();
      expect(result, _detected);
    });

    testWidgets('Rotate turns the picture and the corners with it', (
      tester,
    ) async {
      Quad? result;
      var turns = 0;
      await tester.pumpWidget(
        host(
          detected: _detected,
          redetect: () async => null,
          onResult: (q) => result = q,
          onTurns: (t) => turns = t,
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rotate'));
      await tester.pumpAndSettle();
      final editor = tester.widget<CornerEditor>(find.byType(CornerEditor));
      expect(editor.quarterTurns, 1);
      expect(editor.aspectRatio, closeTo(3 / 4, 1e-9));
      await tester.tap(find.widgetWithText(FilledButton, 'Done'));
      await tester.pumpAndSettle();
      expect(turns, 1);
      expect(result, turnQuad(_detected));
    });

    testWidgets('no detection starts from the full frame and says so', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(detected: null, redetect: () async => _detected, onResult: (_) {}),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Couldn’t find the edges'), findsOneWidget);
      final editor = tester.widget<CornerEditor>(find.byType(CornerEditor));
      expect(editor.quad, Quad.fullFrame);
      // Auto runs the detector again and takes what it finds.
      await tester.tap(find.text('Auto'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<CornerEditor>(find.byType(CornerEditor)).quad,
        _detected,
      );
      // Reset goes back to the full frame.
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<CornerEditor>(find.byType(CornerEditor)).quad,
        Quad.fullFrame,
      );
    });

    testWidgets('a crossed shape cannot be applied', (tester) async {
      Quad? result = _detected;
      await tester.pumpWidget(
        host(
          detected: _detected,
          redetect: () async => null,
          onResult: (q) => result = q,
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      // Drag the top-left corner across to the bottom-right side: the
      // polygon now crosses itself.
      final origin = tester.getTopLeft(find.byType(CornerEditor));
      final rect = CornerEditor.imageRect(
        tester.getSize(find.byType(CornerEditor)),
        4 / 3,
      );
      Offset at(double x, double y) =>
          origin + rect.topLeft + Offset(x * rect.width, y * rect.height);
      final gesture = await tester.startGesture(at(0.2, 0.2));
      await gesture.moveTo(at(0.95, 0.95));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.textContaining('must not cross'), findsOneWidget);
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Done'),
      );
      expect(button.onPressed, isNull);
      // Back out: nothing is applied.
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      expect(result, isNull);
    });
  });

  group('turning the corners', () {
    test('a quarter turn moves (x, y) to (1 − y, x), the bottom-left '
        'corner becoming the top-left', () {
      const q = Quad(
        PointN(0.1, 0.2),
        PointN(0.9, 0.1),
        PointN(0.8, 0.9),
        PointN(0.2, 0.8),
      );
      final t = turnQuad(q);
      expect(t.topLeft.x, closeTo(1 - 0.8, 1e-9));
      expect(t.topLeft.y, closeTo(0.2, 1e-9));
      expect(t.topRight.x, closeTo(1 - 0.2, 1e-9));
      expect(t.topRight.y, closeTo(0.1, 1e-9));
      expect(t.isProper(), isTrue);
      expect(turnQuad(q, 4), q);
      expect(isWholeFrame(turnQuad(Quad.fullFrame)), isTrue);
    });
  });
}
