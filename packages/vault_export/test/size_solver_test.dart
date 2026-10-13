/// The size solver against a synthetic encoder with a known curve
/// (§11.4, §13.7): every branch of the contract, without a real codec.
library;

import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';
import 'package:vault_export/vault_export.dart';

import 'support/fakes.dart';

void main() {
  const solver = SizeSolver();
  // 1000 × 800 → 800 000 px; JPEG bytes = 800 000 × (0.02 + 0.0098 q):
  // q85 = 682 400, q40 (floor) = 329 600, q100 = 800 000.
  CurveRaster raster() => CurveRaster(width: 1000, height: 800);

  test('no constraint: no probe, the requested (default 85) quality', () async {
    final r = raster();
    final s = await solver.solve(
      r,
      format: OutputFormat.jpeg,
      spec: const QualitySpec(),
    );
    expect(s.quality, 85);
    // Nothing bounds the size, so nothing is measured: the caller's
    // encode is the only pass over the bitmap.
    expect(s.bytes, isNull);
    expect(s.outcome, isA<SizeMet>());
    expect(s.probes, 0);
    expect(r.probedQualities, isEmpty);
  });

  test('a target above the encoder ceiling is met at 100', () async {
    // q100 = 800 000 < 1 000 000: the target cannot be approached any
    // closer, and that is not a miss (§11.4 "honestly").
    final s = await solver.solve(
      raster(),
      format: OutputFormat.jpeg,
      spec: const QualitySpec(targetBytes: 1000000),
    );
    expect(s.quality, 100);
    expect(s.bytes, 800000);
    expect(s.outcome, isA<SizeMet>());
  });

  test('intermediate downscale rounds dispose their rasters', () async {
    final r = raster();
    // A cap so far below the floor result that the 0.05 clamp on the
    // shrink factor forces more than one round.
    final s = await solver.solve(
      r,
      format: OutputFormat.jpeg,
      spec: const QualitySpec(maxBytes: 600),
    );
    expect(s.downscaleRounds, greaterThan(1));
    // The input stays alive (the caller owns it); every round between
    // the input and the solution was released on the way.
    expect(r.disposed, isFalse);
    final chain = <CurveRaster>[];
    var current = s.raster as CurveRaster;
    while (current.parent != null) {
      chain.add(current.parent!);
      current = current.parent!;
    }
    expect(chain.last, same(r));
    for (final intermediate in chain.take(chain.length - 1)) {
      expect(intermediate.disposed, isTrue);
    }
    expect((s.raster as CurveRaster).disposed, isFalse);
  });

  test('target within tolerance at the first probe is met', () async {
    final s = await solver.solve(
      raster(),
      format: OutputFormat.jpeg,
      spec: const QualitySpec(targetBytes: 700000),
    );
    expect(s.quality, 85);
    expect(s.outcome, isA<SizeMet>());
    expect(s.probes, 1);
  });

  test('target below the default quality is found by searching down', () async {
    final s = await solver.solve(
      raster(),
      format: OutputFormat.jpeg,
      spec: const QualitySpec(targetBytes: 400000),
    );
    // q48 → 392 320 (within 10 % under 400 000).
    expect(s.bytes, lessThanOrEqualTo(400000));
    expect(s.bytes, greaterThanOrEqualTo(360000));
    expect(s.outcome, isA<SizeMet>());
    expect(s.probes, lessThanOrEqualTo(7));
    expect(s.downscaleRounds, 0);
  });

  test('unspecified quality approaches a large target from below', () async {
    final s = await solver.solve(
      raster(),
      format: OutputFormat.jpeg,
      spec: const QualitySpec(targetBytes: 790000),
    );
    expect(s.quality, greaterThan(85));
    expect(s.bytes, lessThanOrEqualTo(790000));
    expect(s.bytes, greaterThanOrEqualTo(711000));
    expect(s.outcome, isA<SizeMet>());
  });

  test('an explicit quality is never exceeded to chase a target', () async {
    final s = await solver.solve(
      raster(),
      format: OutputFormat.jpeg,
      spec: const QualitySpec(quality: 60, targetBytes: 790000),
    );
    expect(s.quality, 60);
    expect(s.outcome, isA<SizeApproximate>());
  });

  test('maxBytes under the floor without downscale is unattainable', () async {
    final r = raster();
    final s = await solver.solve(
      r,
      format: OutputFormat.jpeg,
      spec: const QualitySpec(maxBytes: 300000, allowDownscale: false),
    );
    expect(s.outcome, isA<SizeUnattainableOutcome>());
    final outcome = s.outcome as SizeUnattainableOutcome;
    expect(outcome.floor, 40);
    expect(outcome.bestBytes, 329600);
    expect(s.qualityFloorReached, isTrue);
    expect(r.probedQualities, contains(40));
  });

  test(
    'maxBytes under the floor with downscale shrinks until it fits',
    () async {
      final s = await solver.solve(
        raster(),
        format: OutputFormat.jpeg,
        spec: const QualitySpec(maxBytes: 300000),
      );
      expect(s.outcome, isA<SizeMet>());
      expect(s.bytes, lessThanOrEqualTo(300000));
      expect(s.downscaleRounds, greaterThanOrEqualTo(1));
      expect(s.raster.width, lessThan(1000));
    },
  );

  test(
    'a missed target under an honoured cap is approximate, not failed',
    () async {
      final s = await solver.solve(
        raster(),
        format: OutputFormat.jpeg,
        spec: const QualitySpec(
          targetBytes: 300000,
          maxBytes: 700000,
          allowDownscale: false,
        ),
      );
      expect(s.outcome, isA<SizeApproximate>());
      expect(s.bytes, lessThanOrEqualTo(700000));
      expect(s.quality, 40);
      expect(s.qualityFloorReached, isTrue);
    },
  );

  test(
    'png ignores quality: a target it cannot meet without shrinking',
    () async {
      final r = raster();
      final s = await solver.solve(
        r,
        format: OutputFormat.png,
        spec: const QualitySpec(targetBytes: 500000, allowDownscale: false),
      );
      expect(r.probedQualities, [100]);
      expect(s.outcome, isA<SizeApproximate>());
      expect(s.qualityFloorReached, isFalse);
    },
  );

  test('png with a cap and downscale shrinks to fit', () async {
    final s = await solver.solve(
      raster(),
      format: OutputFormat.png,
      spec: const QualitySpec(maxBytes: 500000),
    );
    expect(s.outcome, isA<SizeMet>());
    expect(s.bytes, lessThanOrEqualTo(500000));
    expect(s.raster.width, lessThan(1000));
  });

  test('probe budget holds per round', () async {
    final r = raster();
    await solver.solve(
      r,
      format: OutputFormat.jpeg,
      spec: const QualitySpec(targetBytes: 333333, allowDownscale: false),
    );
    expect(r.probedQualities.length, lessThanOrEqualTo(8));
  });

  test('cancellation unwinds between probes', () async {
    final token = CancellationToken()..cancel();
    expect(
      () => solver.solve(
        raster(),
        format: OutputFormat.jpeg,
        spec: const QualitySpec(targetBytes: 100),
        cancel: token,
      ),
      throwsA(isA<OperationCancelledException>()),
    );
  });

  group('minBytes (§11.4, the other direction)', () {
    // q85 = 682 400, q100 = 800 000 (the curve from the file header).

    test(
      'a floor alone seeds one measurement, then grows to clear it',
      () async {
        final r = raster();
        final s = await solver.solve(
          r,
          format: OutputFormat.jpeg,
          spec: const QualitySpec(minBytes: 750000),
        );
        expect(s.bytes, greaterThanOrEqualTo(750000));
        expect(s.bytes, lessThanOrEqualTo(800000));
        expect(s.quality, greaterThan(85));
        expect(s.minBytesMissed, isFalse);
        expect(s.outcome, isA<SizeMet>());
        // The seed probe (q85) plus the growth search.
        expect(r.probedQualities.first, 85);
      },
    );

    test('already at or above the floor: no growth probes spent', () async {
      final r = raster();
      final s = await solver.solve(
        r,
        format: OutputFormat.jpeg,
        spec: const QualitySpec(minBytes: 600000),
      );
      expect(s.quality, 85);
      expect(s.bytes, 682400);
      expect(s.minBytesMissed, isFalse);
      expect(r.probedQualities, [85]);
    });

    test(
      'a floor above the encoder ceiling is missed, not chased forever',
      () async {
        final s = await solver.solve(
          raster(),
          format: OutputFormat.jpeg,
          spec: const QualitySpec(minBytes: 900000),
        );
        // 800 000 (q100) is the most any quality can produce at this size.
        expect(s.quality, 100);
        expect(s.bytes, 800000);
        expect(s.minBytesMissed, isTrue);
        // Not a failure — a floor the source can't support is a warning.
        expect(s.outcome, isA<SizeMet>());
      },
    );

    test(
      'a floor and a cap together: grows without stepping past the cap',
      () async {
        final s = await solver.solve(
          raster(),
          format: OutputFormat.jpeg,
          spec: const QualitySpec(minBytes: 700000, maxBytes: 750000),
        );
        expect(s.bytes, greaterThanOrEqualTo(700000));
        expect(s.bytes, lessThanOrEqualTo(750000));
        expect(s.minBytesMissed, isFalse);
        expect(s.outcome, isA<SizeMet>());
      },
    );

    test('an explicit quality is never raised to chase a floor', () async {
      final s = await solver.solve(
        raster(),
        format: OutputFormat.jpeg,
        spec: const QualitySpec(quality: 85, minBytes: 750000),
      );
      expect(s.quality, 85);
      expect(s.bytes, 682400);
      expect(s.minBytesMissed, isTrue);
    });

    test(
      'png has no quality lever: a floor it misses is just reported',
      () async {
        final r = raster();
        final s = await solver.solve(
          r,
          format: OutputFormat.png,
          spec: const QualitySpec(minBytes: 2000000),
        );
        // Fixed at area × 1.2 regardless of quality (the curve fake).
        expect(s.bytes, 960000);
        expect(s.minBytesMissed, isTrue);
        expect(r.probedQualities, [100]);
      },
    );

    test('png that already clears the floor needs no growth', () async {
      final s = await solver.solve(
        raster(),
        format: OutputFormat.png,
        spec: const QualitySpec(minBytes: 500000),
      );
      expect(s.bytes, 960000);
      expect(s.minBytesMissed, isFalse);
    });

    test('an unattainable ceiling still fails outright; the floor is never '
        'even attempted', () async {
      final s = await solver.solve(
        raster(),
        format: OutputFormat.jpeg,
        spec: const QualitySpec(
          maxBytes: 300000,
          minBytes: 750000,
          allowDownscale: false,
        ),
      );
      expect(s.outcome, isA<SizeUnattainableOutcome>());
      expect(s.minBytesMissed, isFalse);
    });

    test('growth respects the probe budget', () async {
      final r = raster();
      await solver.solve(
        r,
        format: OutputFormat.jpeg,
        spec: const QualitySpec(minBytes: 750000),
      );
      // One seed/ceiling probe plus at most `maxProbes` growth probes.
      expect(r.probedQualities.length, lessThanOrEqualTo(1 + solver.maxProbes));
    });
  });
}
