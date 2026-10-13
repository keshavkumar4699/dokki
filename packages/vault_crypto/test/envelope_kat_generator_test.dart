/// Writes the cross-language envelope known-answer file the Kotlin JVM
/// test `EnvelopeTest` opens: a payload sealed by the Dart framing
/// (`EnvelopeCipher`) under a fixed master key, so the two envelope
/// implementations are proven byte-compatible in CI, not on a device.
///
/// Skipped by default (the DEK is random, so every run would change the
/// file). Regenerate after a format change with:
///
///   DOKKI_GEN_KAT=1 flutter test test/envelope_kat_generator_test.dart
///
/// Fixed inputs (mirrored in the Kotlin test): MK[1] = 0x00..0x1f,
/// epoch 1, purpose ASSET (1), plaintext = 300 000 bytes of `i * 7 % 251`
/// (spans a full 256 KiB chunk plus a shorter final one).
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:test/test.dart';
import 'package:vault_crypto/vault_crypto.dart';
import 'package:vault_domain/vault_domain.dart';

final class _Fixed implements RandomSource {
  int _n = 0;

  @override
  void fillBytes(List<int> out) {
    for (var i = 0; i < out.length; i++) {
      out[i] = (_n++ * 31 + 7) & 0xFF;
    }
  }

  @override
  int nextInt(int max) => (_n++ * 31 + 7) % max;
}

void main() {
  test(
    'generate envelope_kat.bin for the Kotlin EnvelopeTest',
    () async {
      final primitive = DartEnvelopePrimitive()
        ..bindMasterKey(1, SecretKey(List<int>.generate(32, (i) => i)));
      final cipher = EnvelopeCipher(primitive: primitive, random: _Fixed());
      final plaintext = Uint8List.fromList(
        List<int>.generate(300000, (i) => i * 7 % 251),
      );
      const dir = '../platform_android/android/src/test/resources';
      await Directory(dir).create(recursive: true);
      // One file per format the reader must accept: the current salt-
      // anchored envelope and the legacy tag-anchored one (Phase 1–8).
      for (final (name, alg) in [
        ('envelope_kat.bin', algIdCurrent),
        ('envelope_kat_legacy.bin', algIdLegacy),
      ]) {
        final sealed = <int>[];
        await cipher
            .sealStream(
              Stream.value(plaintext),
              keyEpoch: 1,
              purpose: EnvelopePurpose.asset,
              algorithmId: alg,
            )
            .forEach(sealed.addAll);
        await File('$dir/$name').writeAsBytes(sealed);
        expect(sealed.length, 300139);
        expect(sealed[6], alg);
      }
    },
    skip: Platform.environment['DOKKI_GEN_KAT'] == null
        ? 'set DOKKI_GEN_KAT=1 to regenerate the fixture'
        : false,
  );
}
