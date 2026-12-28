/// The form kit on Home (2026-12-22): each thing a form asks for is one
/// tap from Downloads or the share sheet, in the size the form wants and
/// under the name the user gave it — and any other size is theirs to set.
library;

import 'package:dokki/bootstrap/providers.dart';
import 'package:dokki/bootstrap/sounds.dart';
import 'package:dokki/core_ui/widgets/surfaces.dart';
import 'package:dokki/features/exporting/deliver.dart';
import 'package:dokki/features/kit/kit_progress_card.dart';
import 'package:dokki/features/kit/kit_providers.dart';
import 'package:dokki/features/settings/settings_screen.dart';
import 'package:dokki/main.dart' show DokkiApp;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'lock_gate_test.dart' show app;
import 'support/fakes.dart';
import 'support/kit.dart';
import 'support/test_graph.dart';

void main() {
  late TestGraph g;

  setUp(() => g = TestGraph(unlocked: true));

  /// An item the user put into [slot] of the kit of whoever it belongs to.
  Future<VaultEntry> add(
    String? title, {
    KitSlot slot = KitSlot.photo,
    FolderId? folderId,
  }) => addTo(g, title, slot: slot, folderId: folderId);

  /// The app in a phone-shaped window (a Pixel's 411 × 891).
  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(KitProgressCard)));

  Future<void> openSizes(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel(RegExp('^Size: ')));
    await tester.pumpAndSettle();
    expect(find.text('Size'), findsOneWidget);
    expect(find.textContaining('Passport photo: pick what'), findsOneWidget);
  }

  testWidgets('one tap on Home: the photo at the size forms want, in '
      'Downloads under its own name', (tester) async {
    await add('Asha 2026');
    await start(tester);
    await tester.tap(find.text('Download').hitTestable());
    await tester.pumpAndSettle();

    final raster = g.exportEngine.requests.single.raster!;
    // 3.5 × 4.5 cm at 300 dots an inch, 20–50 KB.
    expect((raster.width, raster.height), (413, 531));
    expect(g.exportEngine.requests.single.quality.maxBytes, 50 * 1024);
    expect(g.downloadNames, ['Asha 2026.bin']);
    expect(find.text('Saved to Downloads: Asha 2026.bin'), findsOneWidget);
    expect(g.sounds.played, contains(DokkiSound.done));
    // Nothing left the phone.
    expect(g.shared, isEmpty);
  });

  testWidgets('Share sends the same file, with where to get dokki', (
    tester,
  ) async {
    await add('Asha 2026');
    await start(tester);
    await tester.tap(find.byTooltip('Share').hitTestable().first);
    await tester.pumpAndSettle();
    expect(g.sharedNames, ['Asha 2026.bin']);
    expect(g.sharedTexts.single, contains(playStoreUrl));
    expect(g.savedToDownloads, isEmpty);
  });

  testWidgets('a file nobody took makes no sound and claims nothing', (
    tester,
  ) async {
    await add('Asha 2026');
    g.shareTaken = false;
    await start(tester);
    g.sounds.played.clear();
    await tester.tap(find.byTooltip('Share').hitTestable().first);
    await tester.pumpAndSettle();
    expect(g.sharedNames, ['Asha 2026.bin']);
    expect(g.sounds.played, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a form with another size: picked once, used and remembered', (
    tester,
  ) async {
    await add('Asha 2026');
    await start(tester);
    await openSizes(tester);
    await tester.tap(find.text('PAN card'));
    await tester.pumpAndSettle();
    // The sheet has done its work and is gone.
    expect(find.text('Size'), findsNothing);
    expect(find.text('2.5 × 3.5 cm'), findsOneWidget);

    await tester.tap(find.text('Download').hitTestable());
    await tester.pumpAndSettle();
    final raster = g.exportEngine.requests.single.raster!;
    // PAN is the one that asks for 200 dots an inch.
    expect((raster.width, raster.height), (197, 276));
    expect(g.exportEngine.requests.single.quality.maxBytes, 20 * 1024);
    expect(g.choices.all, contains('kit.size.photo'));
  });

  testWidgets('a size of one’s own: any sides, in cm or pixels, any file '
      'size; what cannot be is said, not guessed', (tester) async {
    await add('Asha 2026');
    await start(tester);
    await openSizes(tester);
    await tester.tap(find.text('My own size'));
    await tester.pumpAndSettle();

    // It starts from the size in use, and says what it comes to.
    Finder field(String label) => find.widgetWithText(TextField, label);
    expect(find.textContaining('413 × 531 px'), findsOneWidget);
    expect(find.textContaining('Closure'), findsNothing);

    await tester.ensureVisible(field('Width'));
    await tester.enterText(field('Width'), '0');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Use this size'));
    await tester.tap(find.text('Use this size'));
    await tester.pumpAndSettle();
    expect(find.text('Check this number'), findsOneWidget);
    expect(g.choices.all, isEmpty);

    // "2,5" is how half the world writes it.
    await tester.enterText(field('Width'), '2,5');
    await tester.enterText(field('Height'), '3');
    await tester.enterText(field('Max (KB)'), '40');
    await tester.enterText(field('Min (KB)'), '');
    await tester.pumpAndSettle();
    expect(find.text('295 × 354 px · Up to 40 KB'), findsOneWidget);

    // The same picture, counted in pixels.
    await tester.ensureVisible(find.text('Pixels'));
    await tester.tap(find.text('Pixels'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, '295'), findsOneWidget);
    expect(find.widgetWithText(TextField, '354'), findsOneWidget);
    await tester.enterText(field('Width'), '300');
    await tester.enterText(field('Height'), '400');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Use this size'));
    await tester.tap(find.text('Use this size'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Download').hitTestable());
    await tester.pumpAndSettle();
    final raster = g.exportEngine.requests.single.raster!;
    expect((raster.width, raster.height), (300, 400));
    expect(g.exportEngine.requests.single.quality.maxBytes, 40 * 1024);
  });

  testWidgets('the slider is the file size, and holds after a restart', (
    tester,
  ) async {
    await add('Asha 2026');
    await start(tester);
    final slider = find.byType(BubbleSlider);
    expect(find.text('50 KB'), findsOneWidget);
    await tester.drag(slider, const Offset(400, 0));
    await tester.pumpAndSettle();
    expect(find.text('500 KB'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    expect(find.text('500 KB'), findsOneWidget);
  });

  testWidgets('everybody’s kit is their own', (tester) async {
    final me = unwrap(
      await g.graph.folders.create(name: 'Keya', relation: 'Me'),
    );
    final asha = unwrap(
      await g.graph.folders.create(name: 'Asha', relation: 'Sister'),
    );
    await add('Mine', folderId: me.id);
    await add('Hers', folderId: asha.id);
    await add('Her sign', slot: KitSlot.signature, folderId: asha.id);
    await add('No one’s', slot: KitSlot.id);
    await start(tester);
    final read = container(tester);
    Map<KitSlot, String?> kit(FolderId? person) => read
        .read(kitProvider(person))
        .items
        .map((slot, entry) => MapEntry(slot, entry.title));
    expect(kit(null), {KitSlot.photo: 'Mine', KitSlot.id: 'No one’s'});
    expect(kit(me.id), kit(null));
    expect(kit(asha.id), {
      KitSlot.photo: 'Hers',
      KitSlot.signature: 'Her sign',
    });
    expect(find.text('Hi, Keya'), findsOneWidget);
  });

  testWidgets('sounds off in Settings: dokki is silent', (tester) async {
    await add('Asha 2026');
    await start(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Sounds'),
      120,
      scrollable: find
          .descendant(
            of: find.byType(SettingsTab),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.text('Sounds'));
    await tester.pumpAndSettle();
    g.sounds.played.clear();
    await tester.tap(find.text('Sounds'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Download').hitTestable());
    await tester.pumpAndSettle();
    expect(g.savedToDownloads, hasLength(1));
    expect(g.sounds.played, isEmpty);
  });

  group('the backup card', () {
    testWidgets('off: one tap turns it on', (tester) async {
      await add('Asha 2026');
      await start(tester);
      await tester.scrollUntilVisible(
        find.text('Backup'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Off. Tap to keep a copy in your Google Drive.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Backup'));
      await tester.pumpAndSettle();
      expect(g.syncLink.connected, hasLength(1));
    });

    /// Home with the backup in [status].
    Future<void> startWith(WidgetTester tester, SyncStatus status) async {
      await add('Asha 2026');
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appBootProvider.overrideWithValue(g.boot),
            syncStatusProvider.overrideWith((ref) => Stream.value(status)),
          ],
          child: const DokkiApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Backup'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
    }

    testWidgets('all of it in Drive: when, and every item counted', (
      tester,
    ) async {
      await startWith(
        tester,
        SyncStatus(
          enabled: true,
          running: false,
          pendingOps: 0,
          openConflicts: 0,
          lastCycleAt: g.clock.now().subtract(const Duration(minutes: 3)),
        ),
      );
      expect(find.text('Backed up 3 min ago'), findsOneWidget);
      expect(find.text('1/1'), findsOneWidget);
    });

    testWidgets('signed out: says so, and the tap signs in again', (
      tester,
    ) async {
      await startWith(
        tester,
        const SyncStatus(
          enabled: true,
          running: false,
          pendingOps: 1,
          openConflicts: 0,
          lastError: SyncAuthRequired(),
        ),
      );
      expect(
        find.text('Backup paused: sign in to Google again'),
        findsOneWidget,
      );
      expect(find.text('1/1'), findsNothing);
      await tester.tap(find.text('Backup'));
      await tester.pumpAndSettle();
      expect(g.syncLink.connected, hasLength(1));
    });
  });
}
