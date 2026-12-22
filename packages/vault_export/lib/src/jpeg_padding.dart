/// Padding a JPEG up to a file-size floor without touching its pixels
/// (`exportPadToMinimumBytes`, 2026-12-22).
library;

import 'dart:typed_data';

/// The largest payload one JPEG comment (COM, `FF FE`) segment can hold:
/// its two length bytes count themselves, and the length is 16-bit.
const _maxCommentPayload = 0xFFFF - 2;

/// [jpeg] with comment segments inserted right after its start-of-image
/// marker until it is at least [minBytes] long. Every decoder skips COM
/// segments, so the image is byte-for-byte the same picture. Returns
/// [jpeg] unchanged when it is already long enough or is not a JPEG.
List<int> padJpegTo(List<int> jpeg, int minBytes) {
  if (jpeg.length >= minBytes ||
      jpeg.length < 2 ||
      jpeg[0] != 0xFF ||
      jpeg[1] != 0xD8) {
    return jpeg;
  }
  final out = BytesBuilder(copy: false)..add(jpeg.sublist(0, 2));
  var missing = minBytes - jpeg.length;
  while (missing > 0) {
    // A segment costs 4 bytes of marker and length on top of its payload;
    // one that would be too small to carry them still adds 4.
    final payload = (missing - 4).clamp(0, _maxCommentPayload);
    final length = payload + 2;
    out
      ..addByte(0xFF)
      ..addByte(0xFE)
      ..addByte(length >> 8)
      ..addByte(length & 0xFF)
      ..add(Uint8List(payload)..fillRange(0, payload, 0x20));
    missing -= payload + 4;
  }
  out.add(jpeg.sublist(2));
  return out.takeBytes();
}
