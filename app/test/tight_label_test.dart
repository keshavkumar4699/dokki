/// A label in a space that does not grow (2026-12-22): ten languages, one
/// button — so a long one breaks before it shrinks.
library;

import 'package:dokki/core_ui/widgets/even_row.dart';
import 'package:dokki/core_ui/widgets/tight_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// [text] at 10 px a letter (the test font is square) in [room] px: how
  /// many lines it takes, and how much it was shrunk.
  Future<(int, double)> lay(
    WidgetTester tester,
    String text,
    double room,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: room,
            child: TightLabel(
              text,
              style: const TextStyle(fontSize: 10, height: 1, letterSpacing: 0),
            ),
          ),
        ),
      ),
    );
    final words = find.text(text);
    final shown = tester.getRect(words);
    // Whatever else: nothing sticks out, nothing is cut.
    expect(shown.width, lessThanOrEqualTo(room + 0.01));
    expect(tester.widget<Text>(words).overflow, isNull);
    final own = tester.getSize(words);
    return ((own.height / 10).round(), shown.width / own.width);
  }

  testWidgets('fits: one line, as it is', (tester) async {
    expect(await lay(tester, 'IDs', 80), (1, 1));
  });

  testWidgets('nearly fits: one line, a little smaller', (tester) async {
    final (lines, scale) = await lay(tester, 'ABCD EFGH', 80);
    expect(lines, 1);
    expect(scale, closeTo(80 / 90, 0.001));
  });

  testWidgets('too long: two lines, at full size', (tester) async {
    expect(await lay(tester, 'ABCDEF GHIJKLM', 80), (2, 1));
  });

  testWidgets('a word longer than the space is never cut in two', (
    tester,
  ) async {
    // Two words: as large as the longer one allows.
    final (lines, scale) = await lay(tester, 'ABCDEFGHIJ KLM', 80);
    expect(lines, 2);
    expect(scale, closeTo(0.8, 0.001));
    // One word has nowhere to break.
    expect(await lay(tester, 'ABCDEFGHIJKLMNOP', 80), (1, 0.5));
  });

  testWidgets('three lines’ worth: a little smaller on two, nothing cut', (
    tester,
  ) async {
    final (lines, scale) = await lay(tester, 'ABCDE FGHIJ KLMNO', 80);
    expect(lines, 2);
    // Two of the words beside each other take 110.
    expect(scale, inInclusiveRange(0.65, 80 / 110));
  });

  testWidgets('the longest word says how narrow a name can stand', (
    tester,
  ) async {
    late double width;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            width = longestWord(
              context,
              'AB CDEFG HI',
              const TextStyle(fontSize: 10, height: 1, letterSpacing: 0),
            );
            return const SizedBox();
          },
        ),
      ),
    );
    expect(width, 50);
  });

  group('a name the user gave', () {
    /// The size [name] is set in, in [room] px, and whether it lost its
    /// end.
    Future<(double, bool)> set(
      WidgetTester tester,
      String name,
      double room, {
      int lines = 1,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: room,
              child: FittingText(
                name,
                maxLines: lines,
                style: const TextStyle(
                  fontSize: 10,
                  height: 1,
                  letterSpacing: 0,
                ),
              ),
            ),
          ),
        ),
      );
      final words = tester.renderObject<RenderParagraph>(find.text(name));
      return (words.text.style!.fontSize!, words.didExceedMaxLines);
    }

    testWidgets('gets a little smaller before it loses its end', (
      tester,
    ) async {
      expect(await set(tester, 'ABCDEFGH', 80), (10, false));
      expect(await set(tester, 'ABCDEFGHI', 82), (9, false));
      expect(await set(tester, 'ABCDEFGHIJ', 80), (8, false));
      expect(await set(tester, 'ABCDEFGHIJKLMN', 80), (8, true));
    });

    testWidgets('on two lines, no word breaks in its middle', (tester) async {
      expect(await set(tester, 'ABCD EFGHIJ', 80, lines: 2), (10, false));
      expect(await set(tester, 'ABCD EFGHIJKLM', 80, lines: 2), (8.5, false));
    });
  });

  testWidgets('tiles beside each other are one size, though one has its '
      'words on two lines', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 320,
            child: EvenRow(
              spacing: 10,
              children: [
                for (final words in ['Photo', 'Left thumb impression', 'ID'])
                  GestureDetector(
                    key: ValueKey(words),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => taps++,
                    child: TightLabel(
                      words,
                      style: const TextStyle(
                        fontSize: 10,
                        height: 1,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    Rect at(String words) => tester.getRect(find.byKey(ValueKey(words)));
    expect(at('Photo').size, at('Left thumb impression').size);
    expect(at('ID').size, at('Photo').size);
    expect(at('Photo').width, 100);
    // Two lines of 10.
    expect(at('Photo').height, 20);
    expect([at('Photo').left, at('ID').left], [0, 220]);
    // The room that a short one was given is its own.
    await tester.tapAt(at('ID').bottomLeft + const Offset(2, -2));
    expect(taps, 1);
  });
}
