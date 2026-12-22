/// The shelf's cards (2026-12-22): each keeps its own picture when the
/// ones before it come and go, and a picture stays inside its frame.
library;

import 'dart:convert';

import 'package:dokki/bootstrap/providers.dart';
import 'package:dokki/core_ui/motion.dart';
import 'package:dokki/core_ui/widgets/item_cover.dart';
import 'package:dokki/features/folders/person_card.dart';
import 'package:dokki/features/vault_list/entry_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'lock_gate_test.dart' show app;
import 'support/fakes.dart';
import 'support/test_graph.dart';

/// One white pixel.
final _picture = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8/5+hHgAHggJ/'
  'PchI7wAAAABJRU5ErkJggg==',
);

void main() {
  late TestGraph g;

  setUp(() => g = TestGraph(unlocked: true));

  Future<VaultEntry> add(String title) async {
    g.clock.advance(const Duration(minutes: 1));
    return unwrap(
      await g.graph.createEntry.execute(
        CreateEntryCommand(
          type: EntryType.photo,
          title: title,
          source: sourceOf(300, 400),
        ),
      ),
    );
  }

  Future<void> start(WidgetTester tester, String tab) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(tab));
    await tester.pumpAndSettle();
  }

  testWidgets('when an item goes, the cards after it move up as they are', (
    tester,
  ) async {
    await add('Third');
    await add('Second');
    final first = await add('First');
    await start(tester, 'Files');
    State card(String name) => tester.state(
      find.descendant(
        of: find.widgetWithText(EntryCard, name),
        matching: find.byType(FadeSlideIn),
      ),
    );
    final second = card('Second');
    final third = card('Third');
    unwrap(await g.graph.deleteEntry.execute(first.id));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(EntryCard, 'First'), findsNothing);
    expect(card('Second'), same(second));
    expect(card('Third'), same(third));
  });

  testWidgets('and so do people', (tester) async {
    final people = [
      for (final name in ['Asha', 'Dev', 'Keya'])
        unwrap(await g.graph.folders.create(name: name)),
    ];
    await start(tester, 'People');
    State card(String name) => tester.state(
      find.ancestor(
        of: find.widgetWithText(PersonCard, name),
        matching: find.byType(FadeSlideIn),
      ),
    );
    final dev = card('Dev');
    final keya = card('Keya');
    unwrap(await g.graph.folders.delete(people.first.id));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(PersonCard, 'Asha'), findsNothing);
    expect(card('Dev'), same(dev));
    expect(card('Keya'), same(keya));
  });

  // A card's picture changes while the item's own page is on top: after an
  // edit, on every way back. Flutter then leaves the frame thinking that
  // nothing in it has a layer, and paints the picture past its round corners
  // and its lean.
  testWidgets('a picture that changes under another page stays in its frame', (
    tester,
  ) async {
    final version = ValueNotifier('v1');
    addTearDown(version.dispose);
    final pages = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appBootProvider.overrideWithValue(g.boot),
          openVaultProvider.overrideWith((ref) => g.graph),
          thumbnailBytesProvider.overrideWith(
            (ref, key) => Future.delayed(
              const Duration(milliseconds: 40),
              () => _picture,
            ),
          ),
        ],
        child: MaterialApp(
          navigatorKey: pages,
          home: Center(
            child: SizedBox(
              width: 100,
              height: 134,
              child: ValueListenableBuilder(
                valueListenable: version,
                builder: (_, id, _) => ItemCover(
                  type: EntryType.photo,
                  versionId: id,
                  tilt: coverTilt,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    Future<void> settle() async {
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
    }

    /// What cuts or turns the picture knows that it has a layer of its own.
    void framed(String when) {
      var frames = 0;
      void look(RenderObject part) {
        if (part is RenderTransform || part is RenderClipRRect) {
          frames++;
          expect(part.needsCompositing, isTrue, reason: '$when: $part');
        }
        part.visitChildren(look);
      }

      look(tester.renderObject(find.byType(ItemCover)));
      expect(frames, greaterThan(1), reason: when);
      expect(find.byType(Image), findsOneWidget, reason: when);
    }

    await settle();
    framed('at first');
    pages.currentState!.push<void>(
      MaterialPageRoute(builder: (_) => const Scaffold()),
    );
    await settle();
    version.value = 'v2';
    await settle();
    pages.currentState!.pop();
    await settle();
    framed('after the change');
  });
}
