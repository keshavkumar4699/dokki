/// The home screen's Add pill: it steps aside while a long grid scrolls
/// down, but a grid too short to scroll never hides it.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'lock_gate_test.dart' show app;
import 'support/fakes.dart';
import 'support/test_graph.dart';

Future<TestGraph> _vaultWith(int entries) async {
  final g = TestGraph(unlocked: true);
  for (var i = 0; i < entries; i++) {
    unwrap(
      await g.graph.createEntry.execute(
        CreateEntryCommand(
          type: EntryType.photo,
          title: 'Entry $i',
          source: sourceOf(120, 100),
        ),
      ),
    );
  }
  return g;
}

Offset _pillOffset(WidgetTester tester) => tester
    .widget<AnimatedSlide>(
      find.ancestor(
        of: find.byType(FloatingActionButton),
        matching: find.byType(AnimatedSlide),
      ),
    )
    .offset;

void main() {
  testWidgets('a short grid keeps the pill whatever the finger does', (
    tester,
  ) async {
    final g = await _vaultWith(2);
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    expect(_pillOffset(tester), Offset.zero);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(_pillOffset(tester), Offset.zero);
  });

  testWidgets('a long grid hides the pill going down, shows it coming up', (
    tester,
  ) async {
    final g = await _vaultWith(30);
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(_pillOffset(tester), isNot(Offset.zero));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 200));
    await tester.pumpAndSettle();
    expect(_pillOffset(tester), Offset.zero);
  });
}
