import 'package:test/test.dart';
import 'package:vault_app_core/vault_app_core.dart';

void main() {
  test('the first one takes the plain name', () {
    expect(nextUntitledTitle('Untitled photo', const []), 'Untitled photo');
    expect(
      nextUntitledTitle('Untitled photo', const ['Untitled ID', null, '']),
      'Untitled photo',
    );
  });

  test('the next one is numbered from 2', () {
    expect(
      nextUntitledTitle('Untitled photo', const ['Untitled photo']),
      'Untitled photo 2',
    );
    expect(
      nextUntitledTitle('Untitled photo', const [
        'Untitled photo',
        'Untitled photo 2',
      ]),
      'Untitled photo 3',
    );
  });

  test('a gap is reused and case and spacing do not matter', () {
    expect(
      nextUntitledTitle('Untitled photo', const [
        ' untitled PHOTO ',
        'Untitled photo 3',
      ]),
      'Untitled photo 2',
    );
  });
}
