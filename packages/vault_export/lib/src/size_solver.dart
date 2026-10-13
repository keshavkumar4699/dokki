/// Pipeline step 7 (§11.4): size targeting, honestly.
///
/// **The size range outranks the dimensions.** A request that asks for
/// both gets the pixels it asked for only while they fit under the cap;
/// past the quality floor the solver scales the raster down — in both
/// axes, so the shape asked for survives as a ratio — and keeps going
/// until the file fits. Only a cap nothing could reach fails the export.
///
/// Compression cannot hit an exact byte count. `targetBytes` is best
/// effort and reports how close it got; `maxBytes` is a hard constraint
/// and exceeding it is a failure, never a silently returned file;
/// `minBytes` is a floor the solver grows toward by raising quality
/// (never dimensions) and, like the target, reports honestly when the
/// source's own detail cannot support it.
library;

import 'dart:math' as math;

import 'package:vault_domain/vault_domain.dart';

sealed class SizeOutcome {
  const SizeOutcome();
}

/// Within tolerance of the target (or under the cap, or unconstrained).
final class SizeMet extends SizeOutcome {
  const SizeMet(this.bytes);

  /// `null` when unconstrained: no probe was spent to learn it.
  final int? bytes;
}

/// Under the cap but outside ±[SizeSolver.tolerance] of the target.
final class SizeApproximate extends SizeOutcome {
  const SizeApproximate({required this.bytes, required this.target});

  final int bytes;
  final int target;
}

/// Even at the quality floor (and after every allowed downscale round)
/// the result exceeds `maxBytes`.
final class SizeUnattainableOutcome extends SizeOutcome {
  const SizeUnattainableOutcome({required this.bestBytes, required this.floor});

  final int bestBytes;
  final int floor;
}

/// What the solver landed on. [raster] may be a downscaled copy of the
/// input; the caller encodes it at [quality].
final class SizeSolution {
  const SizeSolution({
    required this.raster,
    required this.quality,
    required this.bytes,
    required this.outcome,
    required this.qualityFloorReached,
    required this.downscaleRounds,
    required this.probes,
    this.minBytesMissed = false,
  });

  final PreparedRaster raster;
  final int quality;

  /// The measured size at [quality], or `null` when nothing constrained
  /// the size and no probe was spent (the caller's encode is the only
  /// encode).
  final int? bytes;
  final SizeOutcome outcome;
  final bool qualityFloorReached;
  final int downscaleRounds;

  /// Encode-to-count probes spent, for tests and telemetry.
  final int probes;

  /// `QualitySpec.minBytes` was set and, even at the highest quality the
  /// grow phase could honestly reach (under `maxBytes`, at or below 100,
  /// never touching an explicit `quality`), [bytes] still came in under
  /// it. Independent of [outcome], which is about `targetBytes`/
  /// `maxBytes` only — a request can miss one floor/ceiling and meet the
  /// other.
  final bool minBytesMissed;
}

final class SizeSolver {
  const SizeSolver({
    this.defaultQuality = 85,
    this.maxProbes = 7,
    this.maxDownscaleRounds = 8,
    this.tolerance = 0.10,
  });

  final int defaultQuality;

  /// Binary-search budget per downscale round.
  final int maxProbes;

  /// Each round removes ~ half the pixels, so eight of them are three
  /// orders of magnitude: enough that a cap is met by shrinking rather
  /// than by failing, while still terminating.
  final int maxDownscaleRounds;

  /// ±fraction of `targetBytes` that still counts as met.
  final double tolerance;

  /// Solves the ceiling side (`targetBytes`/`maxBytes`, shrinking as
  /// needed) exactly as before, then — only when [QualitySpec.minBytes]
  /// is set — grows quality upward on top of that result to try to
  /// reach it (§11.4).
  Future<SizeSolution> solve(
    PreparedRaster input, {
    required OutputFormat format,
    required QualitySpec spec,
    CancellationToken? cancel,
  }) async {
    final base = await _solveCeiling(
      input,
      format: format,
      spec: spec,
      cancel: cancel,
    );
    if (spec.minBytes == null || base.outcome is SizeUnattainableOutcome) {
      return base;
    }
    return _growToMinimum(base, format: format, spec: spec, cancel: cancel);
  }

  Future<SizeSolution> _solveCeiling(
    PreparedRaster input, {
    required OutputFormat format,
    required QualitySpec spec,
    CancellationToken? cancel,
  }) async {
    final target = spec.targetBytes;
    final max = spec.maxBytes;
    // The byte count we aim to stay under: the target if there is one,
    // otherwise the cap; null = no constraint at all.
    final limit = target ?? max;
    final lossy = format != OutputFormat.png;
    final floor = lossy ? spec.minQualityFloor : 100;
    final requested = spec.quality ?? defaultQuality;
    var probes = 0;

    Future<int> measure(PreparedRaster raster, int quality) {
      cancel?.throwIfCancelled();
      probes++;
      return raster.measure(format, lossy ? quality : 100);
    }

    if (limit == null) {
      if (spec.minBytes == null) {
        // Nothing to search for: the caller's encode is the only encode.
        // Probing here would cost a full extra pass over the bitmap.
        return SizeSolution(
          raster: input,
          quality: lossy ? requested : 100,
          bytes: null,
          outcome: const SizeMet(null),
          qualityFloorReached: false,
          downscaleRounds: 0,
          probes: 0,
        );
      }
      // Only a floor was asked for: one seed measurement so the grow
      // phase (called by `solve`) has a starting point to compare and
      // possibly raise quality from.
      final seedQuality = lossy ? requested : 100;
      final seedBytes = await measure(input, seedQuality);
      return SizeSolution(
        raster: input,
        quality: seedQuality,
        bytes: seedBytes,
        outcome: SizeMet(seedBytes),
        qualityFloorReached: false,
        downscaleRounds: 0,
        probes: probes,
      );
    }

    var raster = input;
    var rounds = 0;
    while (true) {
      // ── Probe the requested quality first (§11.4 step 1). ──────────
      final first = await measure(raster, requested);
      if (_withinTarget(first, target) || (target == null && first <= max!)) {
        return _solution(raster, requested, first, spec, floor, rounds, probes);
      }

      // ── Binary search quality (step 2), lossy formats only. ────────
      var bestQ = requested;
      var bestBytes = first;
      var haveUnder = first <= limit;
      if (lossy) {
        int lo;
        int hi;
        if (first > limit) {
          lo = floor;
          hi = requested - 1;
        } else {
          // Under target by more than the tolerance and the caller left
          // quality to us: approach the target from below.
          lo = requested + 1;
          hi = spec.quality == null ? 100 : requested;
        }
        var budget = maxProbes - 1;
        while (lo <= hi && budget > 0) {
          final mid = (lo + hi) ~/ 2;
          final bytes = await measure(raster, mid);
          budget--;
          if (bytes <= limit) {
            if (!haveUnder || bytes > bestBytes) {
              bestQ = mid;
              bestBytes = bytes;
              haveUnder = true;
            }
            if (_withinTarget(bytes, target)) {
              break;
            }
            lo = mid + 1;
          } else {
            if (!haveUnder && bytes < bestBytes) {
              bestQ = mid;
              bestBytes = bytes;
            }
            hi = mid - 1;
          }
        }
        if (!haveUnder && bestQ != floor) {
          // The search may have skipped the floor itself.
          final atFloor = await measure(raster, floor);
          if (atFloor < bestBytes) {
            bestQ = floor;
            bestBytes = atFloor;
          }
          haveUnder = atFloor <= limit;
        }
      }
      if (haveUnder) {
        return _solution(raster, bestQ, bestBytes, spec, floor, rounds, probes);
      }

      // ── Floor reached and still over: shrink or give up (step 3). ──
      if (!spec.allowDownscale || rounds >= maxDownscaleRounds) {
        if (max == null || bestBytes <= max) {
          // The cap (if any) holds; only the target was missed. Best
          // effort: return the floor result with a warning.
          return _solution(
            raster,
            bestQ,
            bestBytes,
            spec,
            floor,
            rounds,
            probes,
          );
        }
        return SizeSolution(
          raster: raster,
          quality: bestQ,
          bytes: bestBytes,
          outcome: SizeUnattainableOutcome(bestBytes: bestBytes, floor: floor),
          qualityFloorReached: lossy,
          downscaleRounds: rounds,
          probes: probes,
        );
      }
      final factor = (math.sqrt(limit / bestBytes) * 0.95).clamp(0.05, 0.95);
      final smaller = await raster.downscale(factor);
      if (!identical(raster, input)) {
        // An intermediate round's bitmap: nobody else holds it.
        raster.dispose();
      }
      raster = smaller;
      rounds++;
    }
  }

  bool _withinTarget(int bytes, int? target) {
    if (target == null) {
      return false;
    }
    return (bytes - target).abs() <= target * tolerance && bytes <= target;
  }

  SizeSolution _solution(
    PreparedRaster raster,
    int quality,
    int bytes,
    QualitySpec spec,
    int floor,
    int rounds,
    int probes,
  ) {
    final target = spec.targetBytes;
    final max = spec.maxBytes;
    // Under the target with nothing left to give: when the caller left
    // quality to us and even the encoder's ceiling comes in under, the
    // target is met — a JPEG cannot be made larger than its best, and
    // "≈200 KB" was never a request to pad the file (§11.4).
    final ceilingUnder =
        target != null &&
        bytes <= target &&
        spec.quality == null &&
        quality >= 100;
    final SizeOutcome outcome;
    if (max != null && bytes > max) {
      outcome = SizeUnattainableOutcome(bestBytes: bytes, floor: floor);
    } else if (target != null &&
        !ceilingUnder &&
        !_withinTarget(bytes, target)) {
      outcome = SizeApproximate(bytes: bytes, target: target);
    } else {
      outcome = SizeMet(bytes);
    }
    return SizeSolution(
      raster: raster,
      quality: quality,
      bytes: bytes,
      outcome: outcome,
      qualityFloorReached:
          floor < 100 && quality <= floor && (target != null || max != null),
      downscaleRounds: rounds,
      probes: probes,
    );
  }

  /// §11.4 the other direction: [base] undershoots `spec.minBytes` —
  /// search upward in quality (never dimensions; shrinking only ever
  /// moves the wrong way) for the smallest quality that clears it
  /// without stepping past `spec.maxBytes`. Assumes size increases
  /// monotonically with quality, same as every search above.
  ///
  /// Skipped — the floor is reported as missed, not chased — when
  /// [QualitySpec.quality] is pinned (the same promise `targetBytes`
  /// already keeps: an explicit quality is never overridden) or the
  /// format is PNG (lossless; there is no quality to raise).
  Future<SizeSolution> _growToMinimum(
    SizeSolution base, {
    required OutputFormat format,
    required QualitySpec spec,
    CancellationToken? cancel,
  }) async {
    final min = spec.minBytes!;
    final bytes = base.bytes;
    if (bytes == null || bytes >= min) {
      return base;
    }
    if (spec.quality != null || format == OutputFormat.png) {
      return _withMinBytesMissed(base);
    }

    var bestQuality = base.quality;
    var bestBytes = bytes;
    var probes = base.probes;
    var lo = base.quality + 1;
    var hi = 100;
    var budget = maxProbes;
    while (lo <= hi && budget > 0) {
      cancel?.throwIfCancelled();
      final mid = (lo + hi) ~/ 2;
      final candidate = await base.raster.measure(format, mid);
      probes++;
      budget--;
      if (spec.maxBytes != null && candidate > spec.maxBytes!) {
        // Too big: every quality above this one is too, by monotonicity.
        hi = mid - 1;
        continue;
      }
      final candidateMeets = candidate >= min;
      final bestMeets = bestBytes >= min;
      // Clearing the floor always beats not clearing it; among two that
      // both clear it, the smaller (tighter, less wasteful) wins; among
      // two that both fall short, the larger (closer) wins.
      final better = candidateMeets != bestMeets
          ? candidateMeets
          : (candidateMeets ? candidate < bestBytes : candidate > bestBytes);
      if (better) {
        bestQuality = mid;
        bestBytes = candidate;
      }
      if (candidateMeets) {
        hi = mid - 1;
      } else {
        lo = mid + 1;
      }
    }

    final floor = format != OutputFormat.png ? spec.minQualityFloor : 100;
    final recomputed = _solution(
      base.raster,
      bestQuality,
      bestBytes,
      spec,
      floor,
      base.downscaleRounds,
      probes,
    );
    return bestBytes >= min ? recomputed : _withMinBytesMissed(recomputed);
  }

  SizeSolution _withMinBytesMissed(SizeSolution s) => SizeSolution(
    raster: s.raster,
    quality: s.quality,
    bytes: s.bytes,
    outcome: s.outcome,
    qualityFloorReached: s.qualityFloorReached,
    downscaleRounds: s.downscaleRounds,
    probes: s.probes,
    minBytesMissed: true,
  );
}
