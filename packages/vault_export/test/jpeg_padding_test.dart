import 'package:test/test.dart';
import 'package:vault_export/vault_export.dart';

void main() {
  // SOI, a stand-in body, EOI.
  final jpeg = [0xFF, 0xD8, 1, 2, 3, 4, 0xFF, 0xD9];

  test('pads to exactly the floor, comments right after the SOI', () {
    final padded = padJpegTo(jpeg, 100);
    expect(padded.length, 100);
    expect(padded.sublist(0, 4), [0xFF, 0xD8, 0xFF, 0xFE]);
    final length = (padded[4] << 8) | padded[5];
    expect(length, 100 - jpeg.length - 2);
    expect(padded.sublist(padded.length - 6), jpeg.sublist(2));
  });

  test('a floor beyond one segment spreads over several', () {
    final padded = padJpegTo(jpeg, 200000);
    expect(padded.length, greaterThanOrEqualTo(200000));
    expect(padded.length, lessThan(200000 + 4));
    expect(padded.sublist(padded.length - 6), jpeg.sublist(2));
  });

  test('leaves big enough files and non-JPEGs alone', () {
    expect(padJpegTo(jpeg, 4), same(jpeg));
    final png = [0x89, 0x50, 0x4E, 0x47];
    expect(padJpegTo(png, 100), same(png));
  });
}
