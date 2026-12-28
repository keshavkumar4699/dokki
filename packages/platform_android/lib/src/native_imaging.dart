/// Image pipeline channel: `dokki/vault_imaging` (§17 Phase 4).
///
/// Bitmaps and full-resolution plaintext stay in Kotlin (§8.4). Dart
/// hands over paths of sealed files and gets back sealed outputs plus
/// metadata; the only pixels that cross are export encodings, which are
/// bounded (a JPEG/PNG, never a decoded bitmap).
///
/// Protocol (all byte arrays base64 unless noted):
///   ping → true
///   inspect {inputPath, purpose} → {width, height, mime}
///   process {inputPath, purpose, outputPath, outputPurpose, epoch, opsJson,
///            decodeTargetPixels, maxDecodedPixels, maxEdge, preferredMime,
///            quality, jobId?}
///     → {width, height, mime, keyEpoch, wrappedDek, plaintextSize,
///        ciphertextSize, plaintextSha256, ciphertextSha256}
///   cancelJob {jobId} — answered on the platform thread, ahead of the
///            worker queue, so it reaches a running `process`; the job then
///            fails with CANCELLED at its next stage boundary
///   readText {inputPath, purpose, jobId}
///     → [{text, sure, rivals, rivalSure, at (one per sign of text),
///          place (8 shares)}]; on a thread of its own, so nothing waits
///          for it; cancelJob stops it
///   prepareRaster {inputPath, purpose, width?, height?, fit, grayscale,
///                  bw, background?, patches, maxDecodedPixels}
///     → {rasterId, width, height, sourceWidth, sourceHeight}
///   prepareSheet {width, height, cells: [{inputPath, purpose, left, top,
///                 right, bottom, fit}], grayscale, bw, background?,
///                 patches, maxDecodedPixels}
///     → (as prepareRaster)
///     patches: [{left, top, right, bottom (shares of the picture),
///                png (binary) | color}] — laid on the finished picture
///   measureRaster {rasterId, format, quality} → int
///   encodeRaster {rasterId, format, quality} → {bytes (binary), width, height}
///   downscaleRaster {rasterId, factor} → (as prepareRaster)
///   disposeRaster {rasterId}
library;

import 'dart:convert';

import 'package:flutter/services.dart';

import 'error_boundary.dart';

/// The imaging bridge as `vault_imaging` sees it, so a fake can stand in
/// for Kotlin in tests.
abstract interface class ImagingBridge {
  Future<bool> isAvailable();

  Future<InspectResult> inspect({
    required String inputPath,
    required int purpose,
  });

  /// Runs the document-quad detector (Phase 8). Returns a normalized quad
  /// or null when no confident edge is found — the caller falls back to
  /// manual corners (§5.3). [held] is the outline the scanner was holding
  /// (`[x0, y0, … x3, y3]`, normalised), if there was one.
  Future<DetectedQuad?> detectDocument({
    required String inputPath,
    required int purpose,
    List<double>? held,
  });

  Future<ProcessedImageResult> process({
    required String inputPath,
    required int purpose,
    required String outputPath,
    required int outputPurpose,
    required int keyEpoch,
    required String opsJson,
    required int decodeTargetPixels,
    required int maxDecodedPixels,
    int maxEdge = 0,
    String? preferredMime,
    int quality = 92,
    int? jobId,
  });

  /// What is printed on a paper, line by line (English letters and numbers).
  Future<List<ReadLineResult>> readText({
    required String inputPath,
    required int purpose,
    required int jobId,
  });

  /// Asks a running or queued [process] or [readText] job to stop at its
  /// next stage.
  Future<void> cancelJob(int jobId);

  Future<RasterHandleResult> prepareRaster({
    required String inputPath,
    required int purpose,
    int? width,
    int? height,
    String fit = 'contain',
    bool grayscale = false,
    bool bw = false,
    int? background,
    List<PatchInput> patches = const [],
    required int maxDecodedPixels,
  });

  /// Several pictures put together on one of [width] × [height] px.
  Future<RasterHandleResult> prepareSheet({
    required int width,
    required int height,
    required List<SheetCellInput> cells,
    bool grayscale = false,
    bool bw = false,
    int? background,
    List<PatchInput> patches = const [],
    required int maxDecodedPixels,
  });

  Future<int> measureRaster({
    required int rasterId,
    required String mime,
    required int quality,
  });

  Future<EncodedRasterResult> encodeRaster({
    required int rasterId,
    required String mime,
    required int quality,
  });

  Future<RasterHandleResult> downscaleRaster({
    required int rasterId,
    required double factor,
  });

  Future<void> disposeRaster(int rasterId);
}

final class NativeImagingBridge implements ImagingBridge {
  const NativeImagingBridge();

  static const MethodChannel _channel = MethodChannel('dokki/vault_imaging');

  /// `true` when the Kotlin side answers; `false` on a host without the
  /// plugin (tests, desktop), where the Dart reference pipeline is used.
  @override
  Future<bool> isAvailable() async {
    try {
      return await _channel.invokeMethod<bool>('ping') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<InspectResult> inspect({
    required String inputPath,
    required int purpose,
  }) async {
    final result = await guardChannel(
      () => _channel.invokeMapMethod<String, Object?>('inspect', {
        'inputPath': inputPath,
        'purpose': purpose,
      }),
    );
    return InspectResult.fromJson(result!);
  }

  @override
  Future<DetectedQuad?> detectDocument({
    required String inputPath,
    required int purpose,
    List<double>? held,
  }) async {
    final result = await guardChannel(
      () => _channel.invokeMapMethod<String, Object?>('detectDocument', {
        'inputPath': inputPath,
        'purpose': purpose,
        'held': ?held,
      }),
    );
    if (result == null || result['found'] != true) {
      return null;
    }
    final quad = (result['quad']! as Map).cast<String, Object?>();
    double px(String key, String axis) =>
        ((quad[key]! as Map)[axis]! as num).toDouble();
    return DetectedQuad(
      x0: px('p0', 'x'),
      y0: px('p0', 'y'),
      x1: px('p1', 'x'),
      y1: px('p1', 'y'),
      x2: px('p2', 'x'),
      y2: px('p2', 'y'),
      x3: px('p3', 'x'),
      y3: px('p3', 'y'),
    );
  }

  @override
  Future<ProcessedImageResult> process({
    required String inputPath,
    required int purpose,
    required String outputPath,
    required int outputPurpose,
    required int keyEpoch,
    required String opsJson,
    required int decodeTargetPixels,
    required int maxDecodedPixels,
    int maxEdge = 0,
    String? preferredMime,
    int quality = 92,
    int? jobId,
  }) async {
    final result = await guardChannel(
      () => _channel.invokeMapMethod<String, Object?>('process', {
        'inputPath': inputPath,
        'purpose': purpose,
        'outputPath': outputPath,
        'outputPurpose': outputPurpose,
        'epoch': keyEpoch,
        'opsJson': opsJson,
        'decodeTargetPixels': decodeTargetPixels,
        'maxDecodedPixels': maxDecodedPixels,
        'maxEdge': maxEdge,
        'preferredMime': preferredMime,
        'quality': quality,
        'jobId': jobId,
      }),
    );
    return ProcessedImageResult.fromJson(result!);
  }

  @override
  Future<List<ReadLineResult>> readText({
    required String inputPath,
    required int purpose,
    required int jobId,
  }) async {
    final lines = await guardChannel(
      () => _channel.invokeListMethod<Object?>('readText', {
        'inputPath': inputPath,
        'purpose': purpose,
        'jobId': jobId,
      }),
    );
    return [
      for (final line in lines!)
        ReadLineResult.fromMap((line! as Map).cast<String, Object?>()),
    ];
  }

  @override
  Future<void> cancelJob(int jobId) => guardChannel(
    () => _channel.invokeMethod<void>('cancelJob', {'jobId': jobId}),
  );

  @override
  Future<RasterHandleResult> prepareRaster({
    required String inputPath,
    required int purpose,
    int? width,
    int? height,
    String fit = 'contain',
    bool grayscale = false,
    bool bw = false,
    int? background,
    List<PatchInput> patches = const [],
    required int maxDecodedPixels,
  }) async {
    final result = await guardChannel(
      () => _channel.invokeMapMethod<String, Object?>('prepareRaster', {
        'inputPath': inputPath,
        'purpose': purpose,
        'width': width,
        'height': height,
        'fit': fit,
        'grayscale': grayscale,
        'bw': bw,
        'background': background,
        'patches': [for (final patch in patches) patch.toMap()],
        'maxDecodedPixels': maxDecodedPixels,
      }),
    );
    return RasterHandleResult.fromJson(result!);
  }

  @override
  Future<RasterHandleResult> prepareSheet({
    required int width,
    required int height,
    required List<SheetCellInput> cells,
    bool grayscale = false,
    bool bw = false,
    int? background,
    List<PatchInput> patches = const [],
    required int maxDecodedPixels,
  }) async {
    final result = await guardChannel(
      () => _channel.invokeMapMethod<String, Object?>('prepareSheet', {
        'width': width,
        'height': height,
        'cells': [for (final cell in cells) cell.toMap()],
        'grayscale': grayscale,
        'bw': bw,
        'background': background,
        'patches': [for (final patch in patches) patch.toMap()],
        'maxDecodedPixels': maxDecodedPixels,
      }),
    );
    return RasterHandleResult.fromJson(result!);
  }

  @override
  Future<int> measureRaster({
    required int rasterId,
    required String mime,
    required int quality,
  }) async {
    final bytes = await guardChannel(
      () => _channel.invokeMethod<int>('measureRaster', {
        'rasterId': rasterId,
        'format': mime,
        'quality': quality,
      }),
    );
    return bytes!;
  }

  @override
  Future<EncodedRasterResult> encodeRaster({
    required int rasterId,
    required String mime,
    required int quality,
  }) async {
    final result = await guardChannel(
      () => _channel.invokeMapMethod<String, Object?>('encodeRaster', {
        'rasterId': rasterId,
        'format': mime,
        'quality': quality,
      }),
    );
    return EncodedRasterResult(
      bytes: result!['bytes']! as Uint8List,
      width: (result['width'] as num).toInt(),
      height: (result['height'] as num).toInt(),
    );
  }

  @override
  Future<RasterHandleResult> downscaleRaster({
    required int rasterId,
    required double factor,
  }) async {
    final result = await guardChannel(
      () => _channel.invokeMapMethod<String, Object?>('downscaleRaster', {
        'rasterId': rasterId,
        'factor': factor,
      }),
    );
    return RasterHandleResult.fromJson(result!);
  }

  @override
  Future<void> disposeRaster(int rasterId) => guardChannel(
    () => _channel.invokeMethod<void>('disposeRaster', {'rasterId': rasterId}),
  );
}

final class InspectResult {
  const InspectResult({
    required this.width,
    required this.height,
    required this.mime,
  });

  factory InspectResult.fromJson(Map<String, Object?> json) => InspectResult(
    width: (json['width'] as num).toInt(),
    height: (json['height'] as num).toInt(),
    mime: json['mime']! as String,
  );

  final int width;
  final int height;
  final String mime;
}

/// A sealed output written by Kotlin: everything the `blobs` row needs.
final class ProcessedImageResult {
  const ProcessedImageResult({
    required this.width,
    required this.height,
    required this.mime,
    required this.keyEpoch,
    required this.wrappedDek,
    required this.plaintextSize,
    required this.ciphertextSize,
    required this.plaintextSha256,
    required this.ciphertextSha256,
  });

  factory ProcessedImageResult.fromJson(Map<String, Object?> json) =>
      ProcessedImageResult(
        width: (json['width'] as num).toInt(),
        height: (json['height'] as num).toInt(),
        mime: json['mime']! as String,
        keyEpoch: (json['keyEpoch'] as num).toInt(),
        wrappedDek: base64Decode(json['wrappedDek']! as String),
        plaintextSize: (json['plaintextSize'] as num).toInt(),
        ciphertextSize: (json['ciphertextSize'] as num).toInt(),
        plaintextSha256: json['plaintextSha256']! as String,
        ciphertextSha256: json['ciphertextSha256']! as String,
      );

  final int width;
  final int height;
  final String mime;
  final int keyEpoch;
  final Uint8List wrappedDek;
  final int plaintextSize;
  final int ciphertextSize;
  final String plaintextSha256;
  final String ciphertextSha256;
}

/// Something laid on a finished picture: a PNG stretched over the area, or
/// the area filled with one colour (ARGB). Places are shares of the
/// picture, from its top-left corner.
final class PatchInput {
  const PatchInput({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
    this.png,
    this.color = 0,
  });

  final double left;
  final double top;
  final double right;
  final double bottom;
  final Uint8List? png;
  final int color;

  Map<String, Object?> toMap() => {
    'left': left,
    'top': top,
    'right': right,
    'bottom': bottom,
    if (png == null) 'color': color else 'png': png,
  };
}

/// One picture on a sheet and its place there, in the sheet's pixels.
final class SheetCellInput {
  const SheetCellInput({
    required this.inputPath,
    required this.purpose,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
    required this.fit,
  });

  final String inputPath;
  final int purpose;
  final int left;
  final int top;
  final int right;
  final int bottom;
  final String fit;

  Map<String, Object?> toMap() => {
    'inputPath': inputPath,
    'purpose': purpose,
    'left': left,
    'top': top,
    'right': right,
    'bottom': bottom,
    'fit': fit,
  };
}

final class RasterHandleResult {
  const RasterHandleResult({
    required this.rasterId,
    required this.width,
    required this.height,
    required this.sourceWidth,
    required this.sourceHeight,
  });

  factory RasterHandleResult.fromJson(Map<String, Object?> json) =>
      RasterHandleResult(
        rasterId: (json['rasterId'] as num).toInt(),
        width: (json['width'] as num).toInt(),
        height: (json['height'] as num).toInt(),
        sourceWidth: (json['sourceWidth'] as num).toInt(),
        sourceHeight: (json['sourceHeight'] as num).toInt(),
      );

  final int rasterId;
  final int width;
  final int height;
  final int sourceWidth;
  final int sourceHeight;
}

final class EncodedRasterResult {
  const EncodedRasterResult({
    required this.bytes,
    required this.width,
    required this.height,
  });

  final Uint8List bytes;
  final int width;
  final int height;
}

/// One line read off a paper: how sure of each sign, its second choice for
/// it, and where along the line it lies; [place] is the line's four corners
/// as shares of the picture, in the direction it is read.
final class ReadLineResult {
  const ReadLineResult({
    required this.text,
    required this.sure,
    required this.rivals,
    required this.rivalSure,
    required this.at,
    required this.place,
  });

  factory ReadLineResult.fromMap(Map<String, Object?> map) => ReadLineResult(
    text: map['text']! as String,
    sure: map['sure']! as List<double>,
    rivals: map['rivals']! as String,
    rivalSure: map['rivalSure']! as List<double>,
    at: map['at']! as List<double>,
    place: map['place']! as List<double>,
  );

  final String text;
  final List<double> sure;
  final String rivals;
  final List<double> rivalSure;
  final List<double> at;
  final List<double> place;
}

/// A detected document quad, normalised 0..1, corners clockwise from the
/// top-left (p0=TL, p1=TR, p2=BR, p3=BL).
final class DetectedQuad {
  const DetectedQuad({
    required this.x0,
    required this.y0,
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.x3,
    required this.y3,
  });

  final double x0;
  final double y0;
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final double x3;
  final double y3;
}
