/// `EnvelopeBodyDigest`: the SHA-256 that `ciphertext_sha256` means.
///
/// It covers the envelope BODY — every byte after the header — and not
/// the header. The header is exactly what key rotation rewrites (§8.6:
/// wrapped DEK, epoch, header tag), so a digest over the whole file
/// would change under rotation and a peer could no longer verify a
/// download against the digest the op log carried when the version was
/// committed. The body never changes for the life of a blob (bodies are
/// immutable, M2), and it is what a hostile cloud could substitute or
/// truncate (T12); the header is authenticated by its own GCM tag.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:convert/convert.dart';
import 'package:crypto/crypto.dart';

final class EnvelopeBodyDigest {
  EnvelopeBodyDigest() {
    _output = sha256.startChunkedConversion(_digest);
  }

  // Both close in [hexDigest]; the digest is only readable after that.
  // ignore: close_sinks
  final AccumulatorSink<Digest> _digest = AccumulatorSink<Digest>();
  late final ByteConversionSink _output;

  /// Bytes of the header still to skip; unknown (`null`) until the fixed
  /// 15-byte prefix has been seen, which carries the wrapped-DEK length.
  int? _headerRemaining;
  final BytesBuilder _prefix = BytesBuilder(copy: false);

  /// Fixed part of the header up to and including the wrapped-DEK length.
  static const _fixedPrefix = 15;

  /// Salt (16) + header tag (16) follow the wrapped DEK.
  static const _saltAndTag = 32;

  /// Header length for a file whose first bytes are [prefix] (at least
  /// the fixed 15).
  static int headerLength(Uint8List prefix) {
    final dekLen = ByteData.sublistView(prefix).getUint16(13);
    return _fixedPrefix + dekLen + _saltAndTag;
  }

  void add(List<int> chunk) {
    var data = chunk is Uint8List ? chunk : Uint8List.fromList(chunk);
    if (_headerRemaining == null) {
      _prefix.add(data);
      if (_prefix.length < _fixedPrefix) {
        return;
      }
      final buffered = _prefix.toBytes();
      _headerRemaining = headerLength(buffered);
      data = buffered;
    }
    final skip = _headerRemaining!;
    if (skip >= data.length) {
      _headerRemaining = skip - data.length;
      return;
    }
    _headerRemaining = 0;
    _output.add(skip == 0 ? data : Uint8List.sublistView(data, skip));
  }

  /// Closes the sink; hex digest of the body seen so far.
  String hexDigest() {
    _output.close();
    return _digest.events.single.toString();
  }

  /// One-shot over an in-memory envelope.
  static String of(List<int> envelope) =>
      (EnvelopeBodyDigest()..add(envelope)).hexDigest();
}
