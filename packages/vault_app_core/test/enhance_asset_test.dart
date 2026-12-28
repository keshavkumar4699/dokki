/// `EnhanceAssetUseCase` (Phase 8): detection → perspective commit, the
/// two-step path the corner editor uses, and the honest failures — no
/// confident quad, a degenerate quad, bytes not downloaded yet.
library;

import 'package:test/test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'support/fakes.dart';
import 'support/in_memory_entry_repository.dart';

final class _FakeEdgeDetector implements EdgeDetector {
  Quad? quad;
  int calls = 0;

  @override
  Future<Result<Quad?, VaultFailure>> detect(
    BlobHandle source, {
    Quad? held,
    ProgressSink? progress,
  }) async {
    calls++;
    return Ok(quad);
  }
}

const _skewed = Quad(
  PointN(0.1, 0.1),
  PointN(0.9, 0.05),
  PointN(0.95, 0.9),
  PointN(0.05, 0.95),
);

const _bowTie = Quad(PointN(0, 0), PointN(1, 1), PointN(1, 0), PointN(0, 1));

void main() {
  late InMemoryEntryRepository repo;
  late InMemoryBlobStore store;
  late FakeImageProcessor images;
  late _FakeEdgeDetector detector;
  late VersionServices services;
  late EnhanceAssetUseCase enhance;
  late Asset asset;

  setUp(() async {
    repo = InMemoryEntryRepository();
    final ids = SequenceIds();
    store = InMemoryBlobStore(ids: ids);
    images = FakeImageProcessor(store);
    detector = _FakeEdgeDetector();
    final context = testContext(ids: ids);
    services = VersionServices(
      context: context,
      entries: repo,
      blobStore: store,
      images: images,
      thumbnails: FakeThumbnailProvider(),
    );
    enhance = EnhanceAssetUseCase(services: services, detector: detector);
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
        CreateEntryCommand(
          type: EntryType.document,
          source: sourceOf(400, 300),
        ),
      ),
    );
    asset = entry.assets.single;
  });

  tearDown(() => repo.dispose());

  group('execute (one shot)', () {
    test('a detected quad commits a perspective-corrected version', () async {
      detector.quad = _skewed;
      final updated = unwrap(await enhance.execute(asset.id));
      expect(detector.calls, 1);
      expect(updated.versions, hasLength(2));
      final derived = updated.currentVersion!;
      expect(derived.isOriginal, isFalse);
      expect(derived.parentVersionId, asset.currentVersionId);
      expect(derived.recipe!.ops.single, isA<PerspectiveOp>());
      final op = derived.recipe!.ops.single as PerspectiveOp;
      expect(op.quad.topLeft, const PointN(0.1, 0.1));
      expect(updated.currentVersionId, derived.id);
    });

    test(
      'no confident quad is an honest failure, not a silent no-op',
      () async {
        detector.quad = null;
        final result = await enhance.execute(asset.id);
        expect(result.errOrNull, isA<ImageProcessingFailed>());
        // Nothing was committed: the pointer and history are untouched.
        final reloaded = unwrap(await repo.findAsset(asset.id));
        expect(reloaded.versions, hasLength(1));
        expect(reloaded.currentVersionId, asset.currentVersionId);
      },
    );
  });

  group('detect + apply (the corner editor path)', () {
    test('detect hands back the corners without committing', () async {
      detector.quad = _skewed;
      final quad = unwrap(await enhance.detect(asset.id));
      expect(quad, _skewed);
      final reloaded = unwrap(await repo.findAsset(asset.id));
      expect(reloaded.versions, hasLength(1));
    });

    test('a detector quad a warp cannot accept counts as "no quad"', () async {
      detector.quad = _bowTie;
      final quad = unwrap(await enhance.detect(asset.id));
      expect(quad, isNull);
    });

    test('apply commits the user-adjusted quad', () async {
      const adjusted = Quad(
        PointN(0.2, 0.15),
        PointN(0.85, 0.1),
        PointN(0.9, 0.85),
        PointN(0.15, 0.9),
      );
      final updated = unwrap(await enhance.apply(asset.id, adjusted));
      expect(detector.calls, 0);
      final op = updated.currentVersion!.recipe!.ops.single as PerspectiveOp;
      expect(op.quad, adjusted);
    });

    test('apply refuses a degenerate quad before any pixels move', () async {
      final result = await enhance.apply(asset.id, _bowTie);
      expect(result.errOrNull, isA<ImageProcessingFailed>());
      expect(images.applied, isEmpty);
      final reloaded = unwrap(await repo.findAsset(asset.id));
      expect(reloaded.versions, hasLength(1));
    });

    test(
      'a version whose bytes are still on the cloud is BlobNotDownloaded',
      () async {
        repo.markRemoteOnly(asset.currentVersionId);
        detector.quad = _skewed;
        final detected = await enhance.detect(asset.id);
        expect(detected.errOrNull, isA<BlobNotDownloaded>());
        expect(detector.calls, 0);
        final applied = await enhance.apply(asset.id, _skewed);
        expect(applied.errOrNull, isA<BlobNotDownloaded>());
        final rotated = await CommitEditUseCase(
          services,
        ).execute(asset.id, const EditRecipe([RotateOp(1)]));
        expect(rotated.errOrNull, isA<BlobNotDownloaded>());
      },
    );
  });
}
