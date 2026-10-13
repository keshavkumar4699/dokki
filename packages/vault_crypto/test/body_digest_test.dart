/// `EnvelopeBodyDigest`: `ciphertext_sha256` covers the body, not the
/// header — so a header-only rewrite (key rotation, §8.6) leaves it
/// unchanged, whatever chunking the bytes arrive in.
library;

import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:test/test.dart';
import 'package:vault_crypto/vault_crypto.dart';

Uint8List _envelope({required int dekLen, required int bodyLen, int fill = 7}) {
  final header = Uint8List(15 + dekLen + 32)
    ..setAll(0, 'DOKKI'.codeUnits)
    ..[5] = 1
    ..[6] = 2;
  ByteData.sublistView(header).setUint16(13, dekLen);
  for (var i = 15; i < header.length; i++) {
    header[i] = fill;
  }
  final body = Uint8List(bodyLen);
  for (var i = 0; i < bodyLen; i++) {
    body[i] = (i * 31 + 5) & 0xFF;
  }
  return Uint8List.fromList([...header, ...body]);
}

void main() {
  test('equals sha256 of the bytes after the header', () {
    final env = _envelope(dekLen: 44, bodyLen: 1000);
    final expected = sha256.convert(env.sublist(15 + 44 + 32)).toString();
    expect(EnvelopeBodyDigest.of(env), expected);
  });

  test('a rewritten header does not change it', () {
    final a = _envelope(dekLen: 44, bodyLen: 777, fill: 1);
    // A longer wrapped DEK and a different tag: the header rotation writes.
    final b = _envelope(dekLen: 60, bodyLen: 777, fill: 9);
    expect(EnvelopeBodyDigest.of(a), EnvelopeBodyDigest.of(b));
  });

  test('chunking does not matter, even mid-prefix', () {
    final env = _envelope(dekLen: 44, bodyLen: 5000);
    final whole = EnvelopeBodyDigest.of(env);
    for (final sizes in [
      [1],
      [7, 8, 100],
      [14, 1, 76, 3],
      [15 + 44 + 32],
      [2000],
    ]) {
      final d = EnvelopeBodyDigest();
      var at = 0;
      var i = 0;
      while (at < env.length) {
        final n = sizes[i % sizes.length];
        d.add(env.sublist(at, (at + n).clamp(0, env.length)));
        at += n;
        i++;
      }
      expect(d.hexDigest(), whole, reason: 'chunks $sizes');
    }
  });

  test('an empty body digests to sha256 of nothing', () {
    final env = _envelope(dekLen: 44, bodyLen: 0);
    expect(EnvelopeBodyDigest.of(env), sha256.convert(const []).toString());
  });
}
