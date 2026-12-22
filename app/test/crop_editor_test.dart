/// The crop editor: a locked shape fits the frame, corners resize from
/// the opposite corner, a locked drag keeps the pixel aspect, the
/// rectangle never leaves the image, and Crop hands back what is drawn.
library;

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dokki/features/entry_detail/crop_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_app_core/vault_app_core.dart';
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

void main() {
  late Uint8List png;

  setUpAll(() async {
    png = await _png();
  });

  group('fit', () {
    test('a free crop is the whole frame', () {
      expect(CropEditor.fit(null, 4 / 3), const RectN(0, 0, 1, 1));
    });

    test('a taller shape than the image is width-limited, and centred', () {
      // 35:45 inside a 4:3 photo: the crop is as tall as the frame.
      final rect = CropEditor.fit(35 / 45, 4 / 3);
      expect(rect.top, 0);
      expect(rect.bottom, 1);
      // Normalised width = (35/45) / (4/3) = 0.5833…
      expect(rect.width, closeTo(0.5833, 0.001));
      expect(rect.left, closeTo((1 - rect.width) / 2, 1e-9));
    });

    test('a wider shape than the image is height-limited, and centred', () {
      // A signature box (35:15) inside a 4:3 photo.
      final rect = CropEditor.fit(35 / 15, 4 / 3);
      expect(rect.left, 0);
      expect(rect.right, 1);
      expect(rect.height, closeTo((4 / 3) / (35 / 15), 0.001));
      expect(rect.top, closeTo((1 - rect.height) / 2, 1e-9));
    });

    test('every catalogue size fits inside the frame it is cropped from', () {
      for (final type in EntryType.values) {
        for (final size in printSizesFor(type)) {
          for (final imageAspect in [4 / 3, 3 / 4, 1.0, 16 / 9]) {
            final rect = CropEditor.fit(size.aspectRatio, imageAspect);
            expect(rect.left, greaterThanOrEqualTo(0), reason: size.label);
            expect(rect.top, greaterThanOrEqualTo(0), reason: size.label);
            expect(rect.right, lessThanOrEqualTo(1), reason: size.label);
            expect(rect.bottom, lessThanOrEqualTo(1), reason: size.label);
          }
        }
      }
    });
  });

  group('the editor widget', () {
    /// A 400×300 box: the 4:3 image fills it, so normalised (x, y) is at
    /// pixel (400x, 300y) from the box's top-left.
    Widget editor(
      RectN rect,
      ValueChanged<RectN> onChanged, {
      double? lockedAspect,
    }) => MaterialApp(
      home: Center(
        child: SizedBox(
          width: 400,
          height: 300,
          child: CropEditor(
            bytes: png,
            aspectRatio: 4 / 3,
            rect: rect,
            lockedAspect: lockedAspect,
            onChanged: onChanged,
          ),
        ),
      ),
    );

    Offset at(WidgetTester tester, double x, double y) {
      final box = tester.getTopLeft(find.byType(CropEditor));
      return box + Offset(400 * x, 300 * y);
    }

    testWidgets('dragging a corner moves it and leaves the opposite one', (
      tester,
    ) async {
      var rect = const RectN(0.2, 0.2, 0.8, 0.8);
      await tester.pumpWidget(editor(rect, (r) => rect = r));
      await tester.dragFrom(
        at(tester, 0.2, 0.2),
        const Offset(40, 30), // +0.1 in both axes
      );
      await tester.pump();
      expect(rect.left, closeTo(0.3, 0.01));
      expect(rect.top, closeTo(0.3, 0.01));
      expect(rect.right, closeTo(0.8, 1e-9));
      expect(rect.bottom, closeTo(0.8, 1e-9));
    });

    testWidgets('a locked drag keeps the pixel aspect', (tester) async {
      // Start from the fitted 1:1 crop of a 4:3 image.
      var rect = CropEditor.fit(1, 4 / 3);
      await tester.pumpWidget(editor(rect, (r) => rect = r, lockedAspect: 1));
      await tester.dragFrom(
        at(tester, rect.right, rect.bottom),
        const Offset(-60, 0),
      );
      await tester.pump();
      // Pixels: width * 400 over height * 300 stays square.
      expect(rect.width * 400 / (rect.height * 300), closeTo(1, 0.02));
      expect(rect.left, closeTo(CropEditor.fit(1, 4 / 3).left, 1e-9));
      expect(rect.top, 0);
    });

    testWidgets('a drag never leaves the frame', (tester) async {
      var rect = const RectN(0.2, 0.2, 0.8, 0.8);
      await tester.pumpWidget(editor(rect, (r) => rect = r));
      await tester.dragFrom(at(tester, 0.8, 0.8), const Offset(400, 300));
      await tester.pump();
      expect(rect.right, lessThanOrEqualTo(1));
      expect(rect.bottom, lessThanOrEqualTo(1));

      await tester.pumpWidget(editor(rect, (r) => rect = r));
      await tester.dragFrom(at(tester, 0.5, 0.5), const Offset(-400, -300));
      await tester.pump();
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.top, greaterThanOrEqualTo(0));
      expect(rect.width, closeTo(1 - 0.2, 0.05)); // moving keeps the size
    });
  });

  group('the crop screen', () {
    Widget host(
      void Function(CropResult?) onResult, {
      bool offerStraighten = false,
    }) => MaterialApp(
      home: Builder(
        builder: (context) => Center(
          child: FilledButton(
            onPressed: () async {
              onResult(
                await showCropEditor(
                  context,
                  bytes: png,
                  aspectRatio: 4 / 3,
                  shapes: [
                    for (final size in printSizesFor(EntryType.photo))
                      CropShape(
                        size.label,
                        size.aspectRatio,
                        hint: size.dimensions,
                      ),
                  ],
                  offerStraighten: offerStraighten,
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    testWidgets('opens free, offers the type\'s shapes, and a locked one '
        'fits the frame', (tester) async {
      CropResult? result;
      await tester.pumpWidget(host((r) => result = r));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Free'), findsOneWidget);
      expect(find.text('Passport 35 × 45'), findsOneWidget);
      expect(
        find.text('Drag the corners, or pick a shape to lock it.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Passport 35 × 45'));
      await tester.pumpAndSettle();
      expect(find.text('35 × 45 mm'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Done'));
      await tester.pumpAndSettle();
      final rect = result!.rect;
      expect(result!.turns, 0);
      expect(rect.width * 4 / 3 / rect.height, closeTo(35 / 45, 0.001));
    });

    testWidgets('Rotate turns the picture; a locked shape refits the turned '
        'frame, and Done hands the turn back with the crop', (tester) async {
      CropResult? result;
      await tester.pumpWidget(host((r) => result = r));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Passport 35 × 45'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rotate'));
      await tester.pumpAndSettle();
      final editor = tester.widget<CropEditor>(find.byType(CropEditor));
      expect(editor.quarterTurns, 1);
      expect(editor.aspectRatio, closeTo(3 / 4, 1e-9));
      await tester.tap(find.widgetWithText(FilledButton, 'Done'));
      await tester.pumpAndSettle();
      expect(result!.turns, 1);
      final rect = result!.rect;
      // In the turned (portrait) frame the shape still holds.
      expect(rect.width * 3 / 4 / rect.height, closeTo(35 / 45, 0.001));
    });

    testWidgets('Straighten hands over to the corners, with the turns', (
      tester,
    ) async {
      CropResult? result;
      await tester.pumpWidget(host((r) => result = r, offerStraighten: true));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rotate'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Straighten'));
      await tester.pumpAndSettle();
      expect(result!.straighten, isTrue);
      expect(result!.turns, 1);
    });

    testWidgets('dismissing gives nothing back', (tester) async {
      var called = false;
      CropResult? result;
      await tester.pumpWidget(
        host((r) {
          called = true;
          result = r;
        }),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      // A full-screen dialog closes by its X, not a back arrow.
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      expect(called, isTrue);
      expect(result, isNull);
    });
  });
}
