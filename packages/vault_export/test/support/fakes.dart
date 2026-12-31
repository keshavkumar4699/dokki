/// Fakes for the export pipeline: a raster with a known size curve, an
/// in-memory blob store, a recording repository and a canned resolver.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:vault_domain/vault_domain.dart';

/// A raster whose encoded size follows a known, monotonic curve:
/// `bytes = area × (0.02 + 0.0098 × quality)` for JPEG, and a fixed
/// `area × 1.2` for PNG. Downscaling multiplies the area.
final class CurveRaster implements PreparedRaster {
  CurveRaster({
    required this.width,
    required this.height,
    int? sourceWidth,
    int? sourceHeight,
    this.parent,
  }) : sourceWidth = sourceWidth ?? width,
       sourceHeight = sourceHeight ?? height;

  @override
  final int width;
  @override
  final int height;
  @override
  final int sourceWidth;
  @override
  final int sourceHeight;

  /// The raster this one was downscaled from, for disposal assertions.
  final CurveRaster? parent;

  final List<int> probedQualities = [];
  bool disposed = false;

  int bytesAt(OutputFormat format, int quality) {
    final area = width * height;
    return switch (format) {
      OutputFormat.png => (area * 1.2).round(),
      _ => (area * (0.02 + 0.0098 * quality)).round(),
    };
  }

  @override
  Future<int> measure(OutputFormat format, int quality) async {
    probedQualities.add(quality);
    return bytesAt(format, quality);
  }

  @override
  Future<EncodedRaster> encode(OutputFormat format, int quality) async =>
      EncodedRaster(
        // A JPEG starts with its start-of-image marker; the rest is filler
        // of the measured size.
        bytes: [
          if (format == OutputFormat.jpeg) ...[0xFF, 0xD8],
          ...List<int>.filled(
            bytesAt(format, quality) - (format == OutputFormat.jpeg ? 2 : 0),
            0x42,
          ),
        ],
        width: width,
        height: height,
        format: format,
        quality: quality,
      );

  @override
  Future<PreparedRaster> downscale(double factor) async => CurveRaster(
    width: math.max(1, (width * factor).round()),
    height: math.max(1, (height * factor).round()),
    sourceWidth: sourceWidth,
    sourceHeight: sourceHeight,
    parent: this,
  );

  @override
  void dispose() => disposed = true;
}

final class FakeRasterEngine implements RasterEngine {
  FakeRasterEngine({this.width = 1000, this.height = 800, this.failure});

  final int width;
  final int height;
  final VaultFailure? failure;
  RasterPlan? lastPlan;
  CurveRaster? lastRaster;

  /// Every raster handed out, in order (the PDF path prepares several).
  final List<CurveRaster> prepared = [];
  final List<RasterPlan> plans = [];

  /// The sheets asked for, with the pictures put on each.
  final List<({List<String> sources, SheetPlan plan})> sheets = [];

  /// The most rasters alive (prepared, not yet disposed) at any moment:
  /// the peak-memory assertion for long documents.
  int maxAlive = 0;

  @override
  Future<Result<PreparedRaster, VaultFailure>> prepare(
    BlobHandle source, {
    required RasterPlan plan,
    CancellationToken? cancel,
  }) async {
    lastPlan = plan;
    plans.add(plan);
    if (failure != null) {
      return Err(failure!);
    }
    return Ok(
      _handOut(
        CurveRaster(
          width: plan.width ?? width,
          height: plan.height ?? height,
          sourceWidth: width,
          sourceHeight: height,
        ),
      ),
    );
  }

  @override
  Future<Result<PreparedRaster, VaultFailure>> prepareSheet(
    List<BlobHandle> sources, {
    required SheetPlan plan,
    CancellationToken? cancel,
  }) async {
    sheets.add((
      sources: [for (final source in sources) source.token],
      plan: plan,
    ));
    if (failure != null) {
      return Err(failure!);
    }
    return Ok(_handOut(CurveRaster(width: plan.width, height: plan.height)));
  }

  CurveRaster _handOut(CurveRaster raster) {
    lastRaster = raster;
    prepared.add(raster);
    final alive = prepared.where((r) => !r.disposed).length;
    if (alive > maxAlive) {
      maxAlive = alive;
    }
    return raster;
  }
}

/// Answers with one patch per mark and remembers what it was asked for.
final class FakeMarkPainter implements MarkPainter {
  FakeMarkPainter({this.failure});

  final VaultFailure? failure;
  final List<({List<CopyMark> marks, int width, int height})> asked = [];

  @override
  Future<Result<List<RasterPatch>, VaultFailure>> paint(
    List<CopyMark> marks, {
    required int width,
    required int height,
  }) async {
    asked.add((marks: marks, width: width, height: height));
    return failure != null
        ? Err(failure!)
        : Ok([
            for (final _ in marks)
              const RasterPatch.filled(RectN(0, 0, 1, 1), 0xFF000000),
          ]);
  }
}

final class MemHandle implements BlobHandle {
  const MemHandle(this.token, this.plaintextSize);

  @override
  final String token;
  @override
  final int? plaintextSize;
}

final class MemBlobStore implements BlobStore {
  final Map<BlobId, List<int>> blobs = {};
  final Map<BlobId, StorageClass> classes = {};
  final List<BlobId> purged = [];
  int _next = 0;
  VaultFailure? failNextWrite;

  @override
  Future<Result<BlobHandle, VaultFailure>> openRead(BlobId id) async =>
      blobs.containsKey(id)
      ? Ok(MemHandle(id, blobs[id]!.length))
      : Err(CorruptFile(id));

  @override
  Future<Result<BlobRef, VaultFailure>> write(
    Stream<List<int>> source, {
    required StorageClass storageClass,
    required int expectedSize,
    ProgressSink? progress,
    CancellationToken? cancel,
  }) async {
    final failure = failNextWrite;
    if (failure != null) {
      failNextWrite = null;
      return Err(failure);
    }
    final bytes = <int>[];
    await source.forEach(bytes.addAll);
    final id = 'blob-${_next++}';
    blobs[id] = bytes;
    classes[id] = storageClass;
    return Ok(
      BlobRef(
        id: id,
        storageClass: storageClass,
        relPath: 'mem/$id',
        keyEpoch: 1,
        wrappedDek: const [0],
        plaintextSize: bytes.length,
        ciphertextSize: bytes.length + 64,
        ciphertextSha256: 'ab' * 32,
        plaintextSha256: 'cd' * 32,
      ),
    );
  }

  @override
  Future<Result<List<int>, VaultFailure>> readSmall(
    BlobId id, {
    int maxBytes = 256 * 1024,
  }) async => blobs.containsKey(id) ? Ok(blobs[id]!) : Err(CorruptFile(id));

  @override
  Future<Result<void, VaultFailure>> verify(BlobId id) async => const Ok(null);

  @override
  Stream<List<int>>? ciphertextStream(BlobHandle handle) {
    final bytes = blobs[handle.token];
    return bytes == null ? null : Stream.value(bytes);
  }

  @override
  Future<Result<({int ciphertextSize, String ciphertextSha256}), VaultFailure>>
  writeSealed(
    BlobId id,
    Stream<List<int>> ciphertext, {
    StorageClass storageClass = StorageClass.asset,
    required String expectedCiphertextSha256,
    CancellationToken? cancel,
  }) async {
    final bytes = <int>[];
    await ciphertext.forEach(bytes.addAll);
    blobs[id] = bytes;
    classes[id] = storageClass;
    return Ok((ciphertextSize: bytes.length, ciphertextSha256: 'ab' * 32));
  }

  @override
  Future<Result<void, VaultFailure>> evict(BlobId id) => purge(id);

  @override
  Future<Result<void, VaultFailure>> purge(BlobId id) async {
    blobs.remove(id);
    classes.remove(id);
    purged.add(id);
    return const Ok(null);
  }

  @override
  Future<Result<bool, VaultFailure>> exists(BlobId id) async =>
      Ok(blobs.containsKey(id));
}

/// Only the export methods are real; everything else is unreachable from
/// the engine.
final class RecordingEntries implements EntryRepository {
  final List<ExportRecord> records = [];
  VaultFailure? failNextRecord;

  @override
  Future<Result<void, VaultFailure>> recordExport(ExportRecord record) async {
    final failure = failNextRecord;
    if (failure != null) {
      failNextRecord = null;
      return Err(failure);
    }
    records.add(record);
    return const Ok(null);
  }

  @override
  Future<Result<ExportRecord?, VaultFailure>> findExportRecord(
    ExportId id,
  ) async => Ok(records.where((r) => r.id == id).firstOrNull);

  @override
  Future<Result<List<ExportRecordSummary>, VaultFailure>> listExportRecords(
    EntryId entryId,
  ) async => const Ok([]);

  @override
  Future<Result<List<BlobId>, VaultFailure>> releaseExportArtifacts({
    required DateTime now,
  }) async => const Ok([]);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

/// A composer with a known size curve so the §11.4 PDF search is tested
/// independently of any real codec: per image,
/// `baseBytes × (0.02 + 0.0098 × quality) × (dpi / 300)`, plus a fixed
/// document overhead. Records every probe.
final class FakePdfComposer implements PdfComposer {
  FakePdfComposer({this.baseBytes = 20000, this.failure});

  final int baseBytes;
  VaultFailure? failure;
  final List<({int quality, int effectiveDpi})> probes = [];
  PdfComposeRequest? lastRequest;

  @override
  Future<Result<List<int>, VaultFailure>> compose(
    PdfComposeRequest request, {
    ProgressSink? progress,
    CancellationToken? cancel,
  }) async {
    lastRequest = request;
    final failure = this.failure;
    if (failure != null) {
      return Err(failure);
    }
    probes.add((quality: request.quality, effectiveDpi: request.effectiveDpi));
    // Like the real composer: every image is asked for its JPEG (which
    // is what drives a streamed raster's prepare → encode → release).
    for (final image in request.images) {
      await image.encode(OutputFormat.jpeg, request.quality);
    }
    final perImage =
        baseBytes *
        (0.02 + 0.0098 * request.quality) *
        (request.effectiveDpi / 300);
    final size = (request.images.length * perImage).round() + 500;
    return Ok(List<int>.filled(size, 0x25));
  }
}

final class CannedResolver implements ExportSourceResolver {
  CannedResolver(this.sources, {this.failure});

  final List<ResolvedSource> sources;
  final VaultFailure? failure;
  ExportSource? lastSource;

  @override
  Future<Result<List<ResolvedSource>, VaultFailure>> resolve(
    ExportSource source,
  ) async {
    lastSource = source;
    return failure != null ? Err(failure!) : Ok(sources);
  }
}

/// Finds every version a source names, in its order, each as a picture of
/// the size [sizes] says (1000 × 800 otherwise).
final class NamingResolver implements ExportSourceResolver {
  NamingResolver({this.sizes = const {}, this.insteadOf = const {}});

  final Map<VersionId, (int, int)> sizes;

  /// Versions that are gone, and what stands in for them.
  final Map<VersionId, VersionId> insteadOf;

  @override
  Future<Result<List<ResolvedSource>, VaultFailure>> resolve(
    ExportSource source,
  ) async => Ok([
    for (final id in switch (source) {
      SingleVersionSource(:final versionId) => [versionId],
      IdPairSource(:final front, :final back) => [?front, ?back],
      DocumentPagesSource(:final pages) => pages,
      CurrentOfEntrySource() || SeveralSource() => <VersionId>[],
    })
      resolved(
        entryId: 'entry-of-$id',
        versionId: id,
        actualVersionId: insteadOf[id],
        width: sizes[id]?.$1 ?? 1000,
        height: sizes[id]?.$2 ?? 800,
      ),
  ]);
}

ResolvedSource resolved({
  String entryId = 'entry-1',
  String assetId = 'asset-1',
  String versionId = 'v-1',
  String? actualVersionId,
  String blobId = 'blob-src',
  int width = 1000,
  int height = 800,
  List<ExportWarning> warnings = const [],
}) => ResolvedSource(
  entryId: entryId,
  assetId: assetId,
  requestedVersionId: versionId,
  versionId: actualVersionId ?? versionId,
  blobId: blobId,
  meta: ImageMeta(
    width: width,
    height: height,
    mime: 'image/jpeg',
    plaintextSha256: 'cd' * 32,
    byteSize: 1234,
  ),
  warnings: warnings,
);

final class FixedClock implements Clock {
  FixedClock(this._now);

  DateTime _now;

  void advance(Duration by) => _now = _now.add(by);

  @override
  DateTime now() => _now;
}

final class SequenceIds implements IdGenerator {
  int _n = 0;

  @override
  String newEntityId() => 'id-${++_n}';

  @override
  String newBlobId() => 'blob-${++_n}';
}
