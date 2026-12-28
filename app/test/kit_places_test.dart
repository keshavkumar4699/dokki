/// The form kit is the user's to fill (2026-12-28): they are asked for
/// their photo and papers once, after signing up, and can say no; later
/// they scan, pick or choose what goes in each place. dokki never does it
/// for them. What is in it leaves as files of its own, one by one.
library;

import 'dart:typed_data';

import 'package:dokki/bootstrap/providers.dart';
import 'package:dokki/bootstrap/sounds.dart';
import 'package:dokki/features/capture_import/image_source_picker.dart';
import 'package:dokki/features/capture_import/scanner_screen.dart';
import 'package:dokki/features/entry_detail/entry_detail_screen.dart';
import 'package:dokki/features/home/home_tab.dart';
import 'package:dokki/features/kit/kit_screen.dart';
import 'package:dokki/main.dart' show DokkiApp;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'support/fakes.dart';
import 'support/fonts.dart';
import 'support/kit.dart';
import 'support/test_graph.dart';

/// The phone's gallery: hands out the next of [pictures] and notes how
/// many it was asked for (`1` for a single one, `null` for any number).
final class _Gallery extends ImagePicker {
  final List<List<(int, int)>> pictures = [];
  final List<int?> asked = [];

  List<XFile> _next() => [
    for (final (w, h)
        in pictures.isEmpty ? const <(int, int)>[] : pictures.removeAt(0))
      XFile.fromData(
        Uint8List.fromList(FakeImageProcessor.encode(w, h)),
        name: 'IMG_1.jpg',
        mimeType: 'image/jpeg',
      ),
  ];

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    asked.add(1);
    return _next().firstOrNull;
  }

  @override
  Future<List<XFile>> pickMultiImage({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    int? limit,
    bool requestFullMetadata = true,
  }) async {
    asked.add(limit);
    return _next();
  }
}

void main() {
  late TestGraph g;
  late _Gallery gallery;

  setUpAll(loadDokkiFonts);
  setUp(() {
    g = TestGraph(unlocked: true);
    gallery = _Gallery();
  });

  /// An item nobody put in a kit.
  Future<VaultEntry> add(
    String? title, {
    EntryType type = EntryType.photo,
    List<String> tags = const [],
    FolderId? folderId,
  }) async => unwrap(
    await g.graph.createEntry.execute(
      CreateEntryCommand(
        type: type,
        title: title,
        tags: tags,
        source: sourceOf(700, 900),
        folderId: folderId,
      ),
    ),
  );

  /// The app in a phone-shaped window (a Pixel's 411 × 891).
  Future<void> start(
    WidgetTester tester, {
    Size size = const Size(1080, 2340),
    double ratio = 2.625,
    double text = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = ratio;
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appBootProvider.overrideWithValue(g.boot),
          imageSourcePickerProvider.overrideWithValue(
            ImageSourcePicker(picker: gallery),
          ),
        ],
        child: const DokkiApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<List<VaultEntrySummary>> entries() async =>
      unwrap(await g.repo.listEntries());

  /// What is in the user's own kit, by name.
  Future<Map<KitSlot, String?>> kit([FolderId? person]) async => {
    for (final MapEntry(:key, :value) in FormKit.of(
      await entries(),
      person: person,
    ).items.entries)
      key: value.title,
  };

  /// The kit's own page, from Home.
  Future<void> openKit(WidgetTester tester, {bool empty = false}) async {
    final button = find.text(empty ? 'Set up' : 'See all');
    await tester.scrollUntilVisible(
      button,
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.byType(KitScreen), findsOneWidget);
  }

  /// The rows of the page or sheet in front, scrolled to [finder].
  Future<void> reach(WidgetTester tester, Finder finder, {Type? on}) async {
    await tester.scrollUntilVisible(
      finder,
      80,
      scrollable: find
          .descendant(
            of: find.byType(on ?? KitScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
  }

  Finder save() => find.widgetWithText(FilledButton, 'Save');

  /// Takes the picture and keeps the name dokki suggests.
  Future<void> shoot(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('Take picture'));
    await tester.pumpAndSettle();
    await tester.tap(save());
    await tester.pumpAndSettle();
    await tester.tap(save().last);
    await tester.pumpAndSettle();
  }

  group('after signing up', () {
    setUp(
      () => g = TestGraph(hasVault: false)
        ..signInAs = const CloudAccount(
          email: 'me@example.com',
          kind: AccountKind.google,
        ),
    );

    Future<void> signUp(WidgetTester tester) async {
      await start(tester);
      await tester.tap(find.text('Continue with Google'));
      await tester.pumpAndSettle();
      expect(find.text('Your photo and papers'), findsOneWidget);
    }

    testWidgets('dokki asks for my photo and papers; one tap skips it, and '
        'Home has it for later', (tester) async {
      await signUp(tester);
      expect(find.text('Passport photo'), findsOneWidget);
      expect(find.text('Signature'), findsOneWidget);
      expect(find.text('ID card'), findsOneWidget);
      expect(find.text('Continue'), findsNothing);
      await tester.tap(find.text('Skip for now'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeTab), findsOneWidget);
      expect(await entries(), isEmpty);
      expect(g.boot.introduceKit, isFalse);
      await openKit(tester, empty: true);
      // The same places, without being asked again.
      expect(find.text('Your photo and papers'), findsNothing);
      expect(find.text('Form kit'), findsWidgets);
    });

    testWidgets('Back is no as well, not the way out of the app', (
      tester,
    ) async {
      await signUp(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(HomeTab), findsOneWidget);
    });

    testWidgets('one after the other: what is saved is in its place, and the '
        'next one is up', (tester) async {
      await signUp(tester);
      g.scanner.shots.addAll([(300, 400), (400, 300)]);
      expect(
        find.text('Stand before a plain, light wall in even light.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Scan now'));
      await tester.pumpAndSettle();
      expect(find.text('Take a photo'), findsOneWidget);
      await shoot(tester);

      // Back here, not on the photo's own page.
      expect(find.text('Your photo and papers'), findsOneWidget);
      expect(find.byType(EntryDetailScreen), findsNothing);
      expect(find.text('1 of 7 ready'), findsOneWidget);
      expect(await kit(), {KitSlot.photo: 'Passport photo'});
      expect(g.sounds.played, contains(DokkiSound.ready));
      expect(
        find.text('Sign with a dark pen on plain white paper.'),
        findsOneWidget,
      );

      // This one is in the gallery.
      gallery.pictures.add([(400, 200)]);
      await tester.tap(find.byTooltip('Gallery: Thumb impression'));
      await tester.pumpAndSettle();
      expect(gallery.asked, [1]);
      await tester.tap(save());
      await tester.pumpAndSettle();
      await tester.tap(save().last);
      await tester.pumpAndSettle();
      expect(await kit(), {
        KitSlot.photo: 'Passport photo',
        KitSlot.thumb: 'Left thumb',
      });
      expect(find.text('2 of 7 ready'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeTab), findsOneWidget);
    });
  });

  testWidgets('dokki never picks: a passport photo that was added is a photo, '
      'not me', (tester) async {
    final photo = await add('Passport photo');
    await add('Aadhaar', type: EntryType.id);
    await add('10th marksheet', type: EntryType.document, tags: ['10th']);
    await start(tester);
    expect(await kit(), isEmpty);
    expect(find.text('Scan now').hitTestable(), findsOneWidget);
    expect(find.text('Download').hitTestable(), findsNothing);
    // Nor is it my face, up in the corner.
    expect(
      find.descendant(
        of: find.bySemanticsLabel('My page'),
        matching: find.byIcon(Icons.person_add_alt_1_rounded),
      ),
      findsOneWidget,
    );

    // It is there to choose, once I say so.
    await tester.tap(find.text('Choose').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Which one should your forms get?'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Aadhaar')), findsNothing);
    await tester.tap(find.bySemanticsLabel('Passport photo, Photo'));
    await tester.pumpAndSettle();
    expect(find.text('In the form kit: Passport photo'), findsOneWidget);
    expect(FormKit.of(await entries())[KitSlot.photo]?.id, photo.id);
    expect(find.text('Download').hitTestable(), findsOneWidget);

    // And taken back as fast.
    await tester.tap(find.widgetWithText(SnackBarAction, 'Undo'));
    await tester.pumpAndSettle();
    expect(await kit(), isEmpty);
    expect(find.text('Scan now').hitTestable(), findsOneWidget);
  });

  testWidgets('with nothing in dokki that would do, the gallery is one tap; '
      'a card has two sides', (tester) async {
    await add('Lease', type: EntryType.document, tags: ['12th']);
    await start(tester);
    await openKit(tester, empty: true);
    gallery.pictures.add([(856, 540), (856, 540)]);
    await reach(tester, find.byTooltip('Gallery: ID card'));
    await tester.tap(find.byTooltip('Gallery: ID card'));
    await tester.pumpAndSettle();
    expect(gallery.asked, [2]);
    await tester.tap(save());
    await tester.pumpAndSettle();
    // Which ID it is, only the user knows: one tap, and it is saved.
    expect(find.widgetWithText(ActionChip, '10th marksheet'), findsNothing);
    await tester.tap(find.widgetWithText(ActionChip, 'PAN card'));
    await tester.pumpAndSettle();
    expect(await kit(), {KitSlot.id: 'PAN card'});
    expect(
      (await entries()).singleWhere((e) => e.type == EntryType.id).assetCount,
      2,
    );
  });

  testWidgets('any file will do: what looks like something else is behind '
      'one more tap', (tester) async {
    await add('Old scan', type: EntryType.document);
    await start(tester);
    await openKit(tester, empty: true);
    await tester.tap(find.text('Passport photo'));
    await tester.pumpAndSettle();
    expect(find.text('Old scan'), findsNothing);
    await tester.tap(find.text('Show all files'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Old scan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Old scan'));
    await tester.pumpAndSettle();
    expect(await kit(), {KitSlot.photo: 'Old scan'});
  });

  testWidgets('another one takes its place, and out again: the files stay', (
    tester,
  ) async {
    await addTo(g, 'Old photo', slot: KitSlot.photo);
    await add('New photo');
    await start(tester);
    await openKit(tester);
    expect(find.text('Old photo'), findsOneWidget);
    Future<void> menu(String item) async {
      await tester.tap(find.byTooltip('More: Passport photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(item));
      await tester.pumpAndSettle();
    }

    await menu('Choose another');
    await tester.tap(find.bySemanticsLabel('New photo, Photo'));
    await tester.pumpAndSettle();
    expect(await kit(), {KitSlot.photo: 'New photo'});
    // Undo is the one before, not an empty place.
    await tester.tap(find.widgetWithText(SnackBarAction, 'Undo'));
    await tester.pumpAndSettle();
    expect(await kit(), {KitSlot.photo: 'Old photo'});

    await menu('Take out of the kit');
    expect(await kit(), isEmpty);
    expect(await entries(), hasLength(2));
    expect(
      find.text('Taken out of the kit. It is still in your files.'),
      findsOneWidget,
    );
  });

  testWidgets('a new scan for a place that is taken: the old one is not back '
      'when the new one goes', (tester) async {
    await addTo(g, 'Old sign', slot: KitSlot.signature);
    await start(tester);
    await openKit(tester);
    g.scanner.shots.add((400, 200));
    await reach(tester, find.byTooltip('More: Signature'));
    await tester.tap(find.byTooltip('More: Signature'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose another'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Camera'));
    await tester.pumpAndSettle();
    await shoot(tester);
    expect(await kit(), {KitSlot.signature: 'Signature'});
    final fresh = (await entries()).singleWhere((e) => e.title == 'Signature');
    unwrap(await g.graph.deleteEntry.execute(fresh.id));
    expect(await kit(), isEmpty);
  });

  group('on an item’s own page', () {
    Future<void> open(WidgetTester tester, String title) async {
      await tester.tap(find.byTooltip('Files'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      expect(find.byType(EntryDetailScreen), findsOneWidget);
    }

    testWidgets('one tap puts it in my kit, and one takes it out', (
      tester,
    ) async {
      await addTo(g, 'Old sign', slot: KitSlot.signature);
      await add('My sign', type: EntryType.signature);
      await start(tester);
      await open(tester, 'My sign');
      final use = find.text('Use in my form kit');
      await reach(tester, use, on: EntryDetailScreen);
      expect(find.text('Signature · Instead of “Old sign”'), findsOneWidget);
      await tester.tap(use);
      await tester.pumpAndSettle();
      expect(await kit(), {KitSlot.signature: 'My sign'});
      expect(find.text('In my form kit'), findsOneWidget);
      expect(use, findsNothing);
      await tester.tap(find.byTooltip('Take out of the kit'));
      await tester.pumpAndSettle();
      expect(await kit(), isEmpty);
      expect(use, findsOneWidget);
    });

    testWidgets('a paper that does not say what it is: which one?', (
      tester,
    ) async {
      final asha = unwrap(await g.graph.folders.create(name: 'Asha Rao'));
      await add('Scan 7', type: EntryType.document, folderId: asha.id);
      await start(tester);
      await open(tester, 'Scan 7');
      final use = find.text('Use in Asha’s form kit');
      await reach(tester, use, on: EntryDetailScreen);
      await tester.tap(use);
      await tester.pumpAndSettle();
      expect(find.text('What is it for your forms?'), findsOneWidget);
      await tester.tap(find.text('12th marksheet'));
      await tester.pumpAndSettle();
      expect(await kit(asha.id), {KitSlot.marks12: 'Scan 7'});
      expect(await kit(), isEmpty);
      expect(find.text('In Asha’s form kit'), findsOneWidget);
    });

    testWidgets('dokki’s own note of it is no tag of mine, and outlives an '
        'edit of the details', (tester) async {
      await addTo(g, 'My marks', slot: KitSlot.marks10);
      await start(tester);
      await open(tester, 'My marks');
      expect(find.textContaining('dokki:kit'), findsNothing);
      await tester.tap(find.text('My marks'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, '10th'), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, '10th'), 'school');
      await tester.ensureVisible(save());
      await tester.tap(save());
      await tester.pumpAndSettle();
      expect(visibleTags((await entries()).single.tags), ['school']);
      expect(await kit(), {KitSlot.marks10: 'My marks'});
    });
  });

  group('into Downloads', () {
    setUp(() async {
      await addTo(g, 'Asha 2026', slot: KitSlot.photo);
      await addTo(g, 'Asha sign', slot: KitSlot.signature);
      await addTo(g, 'Marks', slot: KitSlot.marks10);
    });

    testWidgets('one by one: each has its own button, its own size and its '
        'own name', (tester) async {
      await start(tester);
      await openKit(tester);
      await tester.tap(find.byTooltip('Download: Signature'));
      await tester.pumpAndSettle();
      expect(g.downloadNames, ['Asha sign.bin']);
      expect(find.text('Saved to Downloads: Asha sign.bin'), findsOneWidget);
      expect(g.exportEngine.requests.single.format, OutputFormat.jpeg);
      // It keeps its tick; the others are still to come.
      expect(find.byTooltip('Downloaded: Signature'), findsOneWidget);
      expect(find.byTooltip('Download: Passport photo'), findsOneWidget);
      expect(find.text('Download 2 files'), findsOneWidget);
    });

    testWidgets('all of them: one after the other, as separate files', (
      tester,
    ) async {
      await start(tester);
      await openKit(tester);
      await tester.tap(find.text('Download 3 files'));
      await tester.pumpAndSettle();
      expect(g.downloadNames, ['Asha 2026.bin', 'Asha sign.bin', 'Marks.bin']);
      expect(
        [for (final r in g.exportEngine.requests) r.format],
        [OutputFormat.jpeg, OutputFormat.jpeg, OutputFormat.pdf],
      );
      expect(find.text('3 files saved to Downloads'), findsOneWidget);
      expect(find.byTooltip('Downloaded: Passport photo'), findsOneWidget);
      // Shared from there, each keeps its own name too.
      await tester.tap(find.widgetWithText(SnackBarAction, 'Share'));
      await tester.pumpAndSettle();
      expect(g.sharedNames, ['Asha 2026.bin', 'Asha sign.bin', 'Marks.bin']);
    });

    testWidgets('it stops at the first that fails; what is saved is ticked, '
        'and Retry goes on from there', (tester) async {
      await start(tester);
      await openKit(tester);
      await tester.tap(find.byTooltip('Download: Passport photo'));
      await tester.pumpAndSettle();
      g.downloadsFailure = const StorageIoFailure('full');
      await tester.tap(find.text('Download 2 files'));
      await tester.pumpAndSettle();
      expect(g.downloadNames, ['Asha 2026.bin']);
      expect(find.byTooltip('Downloaded: Passport photo'), findsOneWidget);
      expect(find.byTooltip('Download: Signature'), findsOneWidget);
      g.downloadsFailure = null;
      await tester.tap(find.widgetWithText(SnackBarAction, 'Retry'));
      await tester.pumpAndSettle();
      expect(g.downloadNames, ['Asha 2026.bin', 'Asha sign.bin', 'Marks.bin']);
      expect(find.text('2 files saved to Downloads'), findsOneWidget);
    });

    testWidgets('a tick is about the file that was saved: another size, and '
        'it is to be downloaded again', (tester) async {
      await start(tester);
      await openKit(tester);
      await tester.tap(find.byTooltip('Download: Passport photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('More: Passport photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Change size'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('PAN card'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Download: Passport photo'), findsOneWidget);
      expect(
        find.textContaining(RegExp(r'^2\.5 × 3\.5 cm( · |\n)Up to 20 KB$')),
        findsOneWidget,
      );
    });

    testWidgets('somebody else’s kit has the same page, under their name', (
      tester,
    ) async {
      final asha = unwrap(await g.graph.folders.create(name: 'Asha Rao'));
      await addTo(g, 'Hers', slot: KitSlot.photo, folderId: asha.id);
      await start(tester);
      await tester.tap(find.byTooltip('People'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Asha Rao'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('See all'));
      await tester.pumpAndSettle();
      expect(find.text('Asha’s form kit'), findsOneWidget);
      await tester.tap(find.text('Download 1 file'));
      await tester.pumpAndSettle();
      expect(g.downloadNames, ['Hers.bin']);
      // What is added here is hers, and in her kit.
      g.scanner.shots.add((400, 200));
      await tester.tap(find.text('Scan now'));
      await tester.pumpAndSettle();
      await shoot(tester);
      expect(await kit(asha.id), {
        KitSlot.photo: 'Hers',
        KitSlot.signature: 'Asha Signature',
      });
      expect(find.text('Asha’s form kit'), findsOneWidget);
    });
  });

  for (final (name, size, text) in [
    ('the smallest phone at the largest text', const Size(320, 568), 2.0),
    ('a narrow phone', const Size(320, 568), 1.0),
    ('a tablet', const Size(800, 1280), 1.0),
  ]) {
    testWidgets('holds on $name', (tester) async {
      await addTo(g, 'A name that goes on and on 2026', slot: KitSlot.photo);
      await add('Another photo of mine');
      await start(tester, size: size, ratio: 1, text: text);
      await openKit(tester);
      expect(tester.takeException(), isNull);
      await reach(tester, find.byTooltip('More: Passport photo'));
      await tester.tap(find.byTooltip('More: Passport photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose another'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Which one should your forms get?'), findsOneWidget);
    });
  }
}
