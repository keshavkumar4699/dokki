/// `EditSession`: ops accumulate against a scratch preview and nothing
/// reaches the version graph until Save — then exactly one derived
/// version, the old one in history. Discard leaves no blob behind.
library;

import 'package:test/test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'support/fakes.dart';
import 'support/in_memory_entry_repository.dart';

final class _FakeEdgeDetector implements EdgeDetector {
  Quad? quad;
  final List<String> seen = [];
  Quad? lastHeld;

  @override
  Future<Result<Quad?, VaultFailure>> detect(
    BlobHandle source, {
    Quad? held,
    ProgressSink? progress,
  }) async {
    seen.add(source.token);
    lastHeld = held;
    return Ok(quad);
  }
}

const _skewed = Quad(
  PointN(0.1, 0.1),
  PointN(0.9, 0.05),
  PointN(0.95, 0.9),
  PointN(0.05, 0.95),
);

void main() {
  late InMemoryEntryRepository repo;
  late InMemoryBlobStore store;
  late FakeImageProcessor images;
  late _FakeEdgeDetector detector;
  late VersionServices services;
  late StartEditSessionUseCase start;
  late Asset asset;
  late VaultContext context;

  setUp(() async {
    repo = InMemoryEntryRepository();
    final ids = SequenceIds();
    store = InMemoryBlobStore(ids: ids);
    images = FakeImageProcessor(store);
    detector = _FakeEdgeDetector();
    context = testContext(ids: ids);
    services = VersionServices(
      context: context,
      entries: repo,
      blobStore: store,
      images: images,
      thumbnails: FakeThumbnailProvider(),
    );
    start = StartEditSessionUseCase(services: services, detector: detector);
    final entry = unwrap(
      await CreateEntryUseCase(
        context: context,
        entries: repo,
        importer: AssetImporter(
          context: context,
          blobStore: store,
          images: images,
        ),
      ).execute(
        CreateEntryCommand(type: EntryType.photo, source: sourceOf(400, 300)),
      ),
    );
    asset = entry.assets.single;
  });

  tearDown(() => repo.dispose());

  Future<Asset> reload() async => unwrap(await repo.findAsset(asset.id));

  test('opening makes a scratch preview and touches no version', () async {
    final before = store.blobs.length;
    final session = unwrap(await start.execute(asset.id));
    expect(store.blobs.length, before + 1);
    expect(session.isDirty, isFalse);
    expect(session.baseVersionId, asset.currentVersionId);
    expect((await reload()).versions, hasLength(1));
    // The untouched preview is the scratch copy itself.
    final bytes = unwrap(await session.preview());
    expect(FakeImageProcessor.decode(bytes).$3, '');
  });

  test(
    'ops preview cumulatively from the base; undo shortens the list',
    () async {
      final session = unwrap(await start.execute(asset.id))
        ..add(const RotateOp(1));
      var (w, h, log) = FakeImageProcessor.decode(
        unwrap(await session.preview()),
      );
      expect((w, h), (300, 400));
      expect(log, 'rotate;');
      expect(session.aspectRatio, closeTo(0.75, 1e-9));

      session.add(const FilterOp('grayscale'));
      (w, h, log) = FakeImageProcessor.decode(unwrap(await session.preview()));
      expect(log, 'rotate;filter;');

      expect(session.undo(), const FilterOp('grayscale'));
      (w, h, log) = FakeImageProcessor.decode(unwrap(await session.preview()));
      expect(log, 'rotate;');
      expect(session.undo(), const RotateOp(1));
      expect(session.undo(), isNull);
      expect(session.isDirty, isFalse);

      // Still one version: previewing is not committing.
      expect((await reload()).versions, hasLength(1));
    },
  );

  test(
    'setOps puts a whole new list in place and leaves the sliders',
    () async {
      final session = unwrap(await start.execute(asset.id))
        ..addAll(DocumentFilter.lighten.ops)
        ..add(const RotateOp(1))
        ..setAdjustments(const AdjustOp(shadows: 0.2))
        // Another look takes the first one's place, behind the turn.
        ..setOps(const [RotateOp(1), FilterOp('grayscale')]);
      expect(session.ops, const [
        RotateOp(1),
        FilterOp('grayscale'),
        AdjustOp(shadows: 0.2),
      ]);
      // From its own list too: nothing is lost on the way.
      session.setOps(session.ops.take(1));
      expect(session.ops, const [RotateOp(1), AdjustOp(shadows: 0.2)]);
      session
        ..setOps(const [])
        ..setAdjustments(const AdjustOp());
      expect(session.isDirty, isFalse);
    },
  );

  test('a re-render purges the previous scratch: at most base + one', () async {
    final session = unwrap(await start.execute(asset.id));
    final before = store.blobs.length;
    session.add(const RotateOp(1));
    unwrap(await session.preview());
    expect(store.blobs.length, before + 1);
    session.add(const RotateOp(1));
    unwrap(await session.preview());
    expect(store.blobs.length, before + 1);
    session
      ..undo()
      ..undo();
    unwrap(await session.preview());
    expect(store.blobs.length, before);
  });

  test('save commits one derived version with the whole recipe and keeps '
      'the old one in history', () async {
    final session = unwrap(await start.execute(asset.id));
    final original = asset.currentVersionId;
    session
      ..add(const RotateOp(1))
      ..add(const DenoiseOp(DenoiseStrength.strong))
      ..add(const FilterOp('bw'));
    final blobsBefore = store.blobs.length;
    final saved = unwrap(await session.save()).asset;
    expect(saved.versions, hasLength(2));
    expect(saved.currentVersionId, isNot(original));
    expect(saved.versions.map((v) => v.id), contains(original));
    final current = saved.currentVersion!;
    expect(current.parentVersionId, original);
    expect(current.recipe!.ops, [
      const RotateOp(1),
      const DenoiseOp(DenoiseStrength.strong),
      const FilterOp('bw'),
    ]);
    // Applied once, natively, on the full-resolution current version —
    // the last `apply` the fake saw is that one, not a preview render.
    expect(images.applied.last, current.recipe!.ops);
    // Scratch copies gone; the new version's blob is the only addition.
    expect(store.blobs.length, blobsBefore - 1 + 1);
    expect(() => session.add(const RotateOp(1)), throwsStateError);
  });

  test('discard leaves no blob and no version behind', () async {
    final before = store.blobs.length;
    final session = unwrap(await start.execute(asset.id))
      ..add(const RotateOp(1));
    unwrap(await session.preview());
    await session.discard();
    expect(store.blobs.length, before);
    expect((await reload()).versions, hasLength(1));
    await session.discard(); // idempotent
  });

  test('saving nothing closes without a version', () async {
    final session = unwrap(await start.execute(asset.id));
    final saved = unwrap(await session.save()).asset;
    expect(saved.versions, hasLength(1));
  });

  test('a shared filter lands on the other pages, each as a version of its '
      'own, without the page-only edits; a page that fails is named, the '
      'rest still take it', () async {
    final doc = unwrap(
      await CreateEntryUseCase(
        context: context,
        entries: repo,
        importer: AssetImporter(
          context: context,
          blobStore: store,
          images: images,
        ),
      ).execute(
        CreateEntryCommand(
          type: EntryType.document,
          source: sourceOf(400, 300),
          extraPages: [sourceOf(400, 300), sourceOf(400, 300)],
        ),
      ),
    );
    final pages = doc.liveAssets.toList();
    final session = unwrap(await start.execute(pages[1].id))
      ..add(const RotateOp(1))
      ..add(const FilterOp('grayscale'), alsoToSiblings: true)
      ..setAdjustments(const AdjustOp(brightness: 0.2));
    expect(session.sharedOps, [const FilterOp('grayscale')]);
    // Page 3's bytes are on the cloud: it cannot take the edit.
    repo.markRemoteOnly(pages[2].currentVersionId);
    final steps = <(int, int?)>[];
    final saved = unwrap(
      await session.save(
        applyAlsoTo: [pages[0].id, pages[2].id],
        progress: (done, total) => steps.add((done, total)),
      ),
    );
    expect(saved.asset.id, pages[1].id);
    expect(saved.appliedAlsoTo, [pages[0].id]);
    expect(saved.failed.keys, [pages[2].id]);
    expect(saved.failed[pages[2].id], isA<BlobNotDownloaded>());
    expect(steps, [(1, 3), (2, 3), (3, 3)]);
    final edited = unwrap(await repo.findAsset(pages[1].id));
    expect(edited.versions, hasLength(2));
    expect(edited.currentVersion!.recipe!.ops, [
      const RotateOp(1),
      const FilterOp('grayscale'),
      const AdjustOp(brightness: 0.2),
    ]);
    final other = unwrap(await repo.findAsset(pages[0].id));
    expect(other.versions, hasLength(2));
    expect(other.currentVersion!.recipe!.ops, [const FilterOp('grayscale')]);
    expect(unwrap(await repo.findAsset(pages[2].id)).versions, hasLength(1));
  });

  test('nothing shared: the other pages are left alone', () async {
    final session = unwrap(await start.execute(asset.id))
      ..add(const RotateOp(1));
    final saved = unwrap(await session.save(applyAlsoTo: [asset.id]));
    expect(saved.appliedAlsoTo, isEmpty);
    expect(saved.failed, isEmpty);
  });

  test('sliders are one slot: set in place, cleared at zero', () async {
    final session = unwrap(await start.execute(asset.id))
      ..setAdjustments(const AdjustOp(contrast: 0.3))
      ..setAdjustments(const AdjustOp(contrast: 0.3, shadows: -0.2));
    expect(session.ops, [const AdjustOp(contrast: 0.3, shadows: -0.2)]);
    expect(session.isDirty, isTrue);
    session.setAdjustments(const AdjustOp());
    expect(session.ops, isEmpty);
    expect(session.isDirty, isFalse);
    expect(session.undo(), isNull);
    await session.discard();
  });

  test('a backdrop is painted after the looks, whenever they were chosen, '
      'and what moves pixels keeps its side of it', () async {
    final session = unwrap(await start.execute(asset.id));
    const backdrop = BackgroundOp(
      BackgroundSpec(color: 0xFFFFFFFF, method: BackgroundMethod.segment),
    );
    const crop = CropOp(RectN(0.1, 0.1, 0.9, 0.9));
    session
      ..add(const RotateOp(1))
      ..add(backdrop)
      ..add(crop)
      ..addAll(const [BrightnessOp(0.1), FilterOp('grayscale')])
      ..setAdjustments(const AdjustOp(warmth: 0.2));
    expect(session.ops, const [
      RotateOp(1),
      BrightnessOp(0.1),
      FilterOp('grayscale'),
      AdjustOp(warmth: 0.2),
      backdrop,
      crop,
    ]);
    // A thumb's filter also cuts the picture: that is no look.
    session
      ..setOps(const [backdrop, FilterOp('thumb'), SharpenOp(0.2)])
      ..setAdjustments(const AdjustOp());
    expect(session.ops, const [SharpenOp(0.2), backdrop, FilterOp('thumb')]);
    await session.discard();
  });

  test('the eraser works on the picture as photographed: before the looks, '
      'and on its side of what moves pixels', () async {
    const wiped = EraseOp([
      BrushStroke(keep: false, radius: 0.02, points: [0.1, 0.1, 0.2, 0.2]),
    ]);
    const more = EraseOp([
      BrushStroke(keep: true, radius: 0.02, points: [0.5, 0.5]),
    ]);
    const crop = CropOp(RectN(0.1, 0.1, 0.9, 0.9));
    final session = unwrap(await start.execute(asset.id))
      ..setOps(const [
        RotateOp(1),
        FilterOp('page.magic'),
        SharpenOp(0.25),
        wiped,
        crop,
        more,
      ])
      ..setAdjustments(const AdjustOp(warmth: 0.2));
    expect(session.ops, const [
      RotateOp(1),
      wiped,
      FilterOp('page.magic'),
      SharpenOp(0.25),
      crop,
      more,
      AdjustOp(warmth: 0.2),
    ]);
    // It is compared with the picture it found.
    unwrap(await session.before());
    expect(images.applied.last, const [RotateOp(1), crop]);
    // A thumb's filter also cuts the picture: the strokes are in its square.
    session
      ..setOps(const [FilterOp('thumb'), SharpenOp(0.2), wiped])
      ..setAdjustments(const AdjustOp());
    expect(session.ops, const [FilterOp('thumb'), wiped, SharpenOp(0.2)]);

    // Its brush asks for the picture stroke by stroke.
    final lined = session.ops;
    unwrap(await session.preview());
    final before = store.blobs.length;
    final view = unwrap(
      await session.viewWith(const [FilterOp('page.magic'), more]),
    );
    expect(images.applied.last, const [more, FilterOp('page.magic')]);
    expect(view.bytes, isNotEmpty);
    expect(view.aspectRatio, 400 / 300);
    expect(session.ops, lined);
    expect(store.blobs.length, before);
    await session.discard();
  });

  test('the brush sees the picture as far as the backdrop, with any backdrop '
      'or none, and leaves nothing behind', () async {
    final session = unwrap(await start.execute(asset.id));
    const white = BackgroundOp(
      BackgroundSpec(color: 0xFFFFFFFF, method: BackgroundMethod.segment),
    );
    final brushed = BackgroundOp(
      white.spec.copyWith(
        strokes: const [
          BrushStroke(keep: false, radius: 0.02, points: [0.1, 0.1, 0.2, 0.2]),
        ],
      ),
    );
    // Before there is one, it goes at the end.
    session.add(const RotateOp(1));
    unwrap(await session.viewBackdrop(white));
    expect(images.applied.last, const [RotateOp(1), white]);

    session
      ..add(white)
      ..add(const CropOp(RectN(0, 0, 0.5, 1)))
      ..add(const BrightnessOp(0.1));
    unwrap(await session.preview());
    final before = store.blobs.length;
    final view = unwrap(await session.viewBackdrop(brushed));
    expect(images.applied.last, [
      const RotateOp(1),
      const BrightnessOp(0.1),
      brushed,
    ]);
    expect(view.aspectRatio, 300 / 400);
    expect(view.bytes, isNotEmpty);
    unwrap(await session.viewBackdrop(null));
    expect(images.applied.last, const [RotateOp(1), BrightnessOp(0.1)]);
    expect(store.blobs.length, before);
    // Nothing was lined up by looking.
    expect(session.ops, contains(white));
    expect(session.ops, isNot(contains(brushed)));
    await session.discard();
  });

  test('a glance shows every pending op at once, and leaves nothing behind '
      'it', () async {
    final session = unwrap(await start.execute(asset.id))
      ..add(const RotateOp(1))
      ..setAdjustments(const AdjustOp(warmth: 0.3));
    unwrap(await session.preview());
    final before = store.blobs.length;
    final view = unwrap(await session.glance());
    expect(images.applied.last, session.ops);
    expect(view.aspectRatio, session.aspectRatio);
    expect(store.blobs.length, before);
    await session.discard();
  });

  test('a look not chosen yet is shown with the sliders and the backdrop in '
      'their places, and nothing is lined up by looking', () async {
    const backdrop = BackgroundOp(
      BackgroundSpec(color: 0xFFFFFFFF, method: BackgroundMethod.segment),
    );
    final session = unwrap(await start.execute(asset.id))
      ..setOps(const [backdrop, FilterOp('grayscale')])
      ..setAdjustments(const AdjustOp(warmth: 0.3));
    unwrap(await session.preview());
    final lined = session.ops;
    final before = store.blobs.length;
    unwrap(await session.glance(instead: const [backdrop, FilterOp('bw')]));
    expect(images.applied.last, const [
      FilterOp('bw'),
      AdjustOp(warmth: 0.3),
      backdrop,
    ]);
    unwrap(await session.glance(instead: const []));
    expect(images.applied.last, const [AdjustOp(warmth: 0.3)]);
    expect(session.ops, lined);
    expect(store.blobs.length, before);
    await session.discard();
  });

  test('before is the same frame with no look, no sliders and its own '
      'background', () async {
    const crop = CropOp(RectN(0, 0, 0.5, 1));
    final session = unwrap(await start.execute(asset.id))
      ..setOps(const [
        RotateOp(1),
        BackgroundOp(BackgroundSpec(color: 0xFFFFFFFF)),
        FilterOp('page.magic'),
        SharpenOp(0.25),
        crop,
      ])
      ..setAdjustments(const AdjustOp(brightness: 0.4));
    final view = unwrap(await session.before());
    expect(images.applied.last, const [RotateOp(1), crop]);
    unwrap(await session.preview());
    expect(view.aspectRatio, session.aspectRatio);

    // Sharpen cuts a thumb square. Without a frame set inside the square,
    // the photo as it was says more; with one, it needs the square.
    session.setOps(const [FilterOp('thumb'), RotateOp(1)]);
    unwrap(await session.before());
    expect(images.applied.last, const [RotateOp(1)]);
    session.setOps(const [FilterOp('thumb'), crop, RotateOp(1)]);
    unwrap(await session.before());
    expect(images.applied.last, const [FilterOp('thumb'), crop, RotateOp(1)]);
    await session.discard();
  });

  test('resume after a lock carries the unsaved edits to a fresh session '
      'and leaves no scratch behind', () async {
    final before = store.blobs.length;
    final old = unwrap(await start.execute(asset.id))
      ..add(const RotateOp(1))
      ..setAdjustments(const AdjustOp(brightness: 0.2));
    unwrap(await old.preview());
    // The vault locked and opened again: a fresh use case (a fresh graph)
    // takes the edit up.
    final fresh = StartEditSessionUseCase(
      services: services,
      detector: detector,
    );
    final resumed = unwrap(await fresh.resume(old));
    expect(old.isClosed, isTrue);
    expect(resumed.ops, old.ops);
    expect(resumed.adjustments, const AdjustOp(brightness: 0.2));
    expect(resumed.baseVersionId, asset.currentVersionId);
    // Only the fresh session's own scratch: the old base and render went.
    expect(store.blobs.length, before + 1);
    final (_, _, log) = FakeImageProcessor.decode(
      unwrap(await resumed.preview()),
    );
    expect(log, startsWith('rotate;'));
    await resumed.discard();
    expect(store.blobs.length, before);
  });

  test('resume refuses when the picture moved on during the lock', () async {
    final old = unwrap(await start.execute(asset.id))..add(const RotateOp(1));
    unwrap(
      await CommitEditUseCase(
        services,
      ).execute(asset.id, const EditRecipe([RotateOp(2)])),
    );
    final resumed = await start.resume(old);
    expect(resumed.errOrNull, isA<InvalidAsset>());
    expect(old.isClosed, isFalse);
    expect(old.ops, const [RotateOp(1)]);
    await old.discard();
  });

  test('save refuses when the current version moved underneath', () async {
    final session = unwrap(await start.execute(asset.id))
      ..add(const RotateOp(1));
    // Another edit lands first (a peer's, or a history switch).
    unwrap(
      await CommitEditUseCase(
        services,
      ).execute(asset.id, const EditRecipe([RotateOp(2)])),
    );
    final saved = await session.save();
    expect(saved.errOrNull, isA<InvalidAsset>());
    expect((await reload()).versions, hasLength(2));
    await session.discard();
  });

  test(
    'detect runs on the preview as it stands, after the pending ops',
    () async {
      detector.quad = _skewed;
      final session = unwrap(await start.execute(asset.id));
      expect(unwrap(await session.detect()), _skewed);
      session.add(const RotateOp(1));
      expect(unwrap(await session.detect()), _skewed);
      // Two different blobs were looked at: the base, then the rendered one.
      expect(detector.seen.toSet(), hasLength(2));
      session.add(const PerspectiveOp(_skewed));
      expect(
        FakeImageProcessor.decode(unwrap(await session.preview())).$3,
        'rotate;perspective;',
      );
      await session.discard();
    },
  );

  test('detect reads the full-size picture while nothing is pending, and '
      'passes the scanner\'s outline on', () async {
    detector.quad = _skewed;
    final session = unwrap(await start.execute(asset.id));
    const held = Quad(
      PointN(0.12, 0.1),
      PointN(0.88, 0.05),
      PointN(0.93, 0.9),
      PointN(0.06, 0.93),
    );
    expect(unwrap(await session.detect(held: held)), _skewed);
    expect(detector.lastHeld, held);
    expect(detector.seen.single, asset.currentVersion!.blobId);
    session.add(const RotateOp(1));
    expect(unwrap(await session.detect()), _skewed);
    expect(detector.lastHeld, isNull);
    expect(detector.seen.last, isNot(asset.currentVersion!.blobId));
    await session.discard();
  });

  test('without a detector, detect is an honest failure and canDetect is '
      'false', () async {
    final noCv = StartEditSessionUseCase(services: services);
    expect(noCv.canDetect, isFalse);
    final session = unwrap(await noCv.execute(asset.id));
    expect(session.canDetect, isFalse);
    expect((await session.detect()).errOrNull, isA<ImageProcessingFailed>());
    await session.discard();
  });

  test(
    'a version whose bytes are still on the cloud cannot be edited yet',
    () async {
      repo.markRemoteOnly(asset.currentVersionId);
      expect(
        (await start.execute(asset.id)).errOrNull,
        isA<BlobNotDownloaded>(),
      );
    },
  );
}
