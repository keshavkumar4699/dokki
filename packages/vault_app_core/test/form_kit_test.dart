/// The form kit: which item fills which place, and the size remembered
/// for each.
library;

import 'package:test/test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

VaultEntrySummary item(
  String id,
  EntryType type, {
  String? title,
  List<String> tags = const [],
  int day = 1,
}) => VaultEntrySummary(
  id: id,
  type: type,
  title: title,
  tags: tags,
  createdAt: DateTime.utc(2026, 12, day),
  updatedAt: DateTime.utc(2026, 12, day),
  assetCount: 1,
  hasOpenConflict: false,
  coverVersionId: 'v-$id',
);

final class _Choices implements DeviceChoicesRepository {
  final Map<String, String> all = {};
  bool broken = false;

  @override
  Future<Result<Map<String, String>, VaultFailure>> loadChoices() async =>
      broken ? const Err(StorageIoFailure('read')) : Ok(all);

  @override
  Future<Result<void, VaultFailure>> saveChoice(
    String key,
    String? value,
  ) async {
    value == null ? all.remove(key) : all[key] = value;
    return const Ok(null);
  }
}

void main() {
  group('FormKit', () {
    test('the type settles photo, signature, thumb and ID', () {
      final kit = FormKit.of([
        item('p', EntryType.photo),
        item('s', EntryType.signature),
        item('t', EntryType.thumbprint),
        item('i', EntryType.id),
      ]);
      expect(kit[KitSlot.photo]!.id, 'p');
      expect(kit[KitSlot.signature]!.id, 's');
      expect(kit[KitSlot.thumb]!.id, 't');
      expect(kit[KitSlot.id]!.id, 'i');
      expect(kit.ready, 4);
      expect(kit.next, KitSlot.marks10);
      expect(kit.isComplete, isFalse);
    });

    test('a document by its tag, whatever it is called', () {
      final kit = FormKit.of([
        item('a', EntryType.document, title: 'दसवीं', tags: ['10th']),
        item('b', EntryType.document, title: 'Marks', tags: ['x', '12th']),
      ]);
      expect(kit[KitSlot.marks10]!.id, 'a');
      expect(kit[KitSlot.marks12]!.id, 'b');
    });

    test('or by a name that says it plainly', () {
      KitSlot? of(String title) =>
          KitSlot.of(item('d', EntryType.document, title: title));
      expect(of('10th marksheet'), KitSlot.marks10);
      expect(of('Matric result'), KitSlot.marks10);
      expect(of('Class 12 marksheet'), KitSlot.marks12);
      expect(of('Caste certificate'), KitSlot.certificate);
      expect(of('B.A. degree'), KitSlot.certificate);
      // A date or an amount is not a marksheet.
      expect(of('Fee receipt 10-12-2025'), isNull);
      expect(of('Rent, 12 months'), isNull);
    });

    test('a signature added as a photo is still the signature', () {
      KitSlot? of(String title) =>
          KitSlot.of(item('d', EntryType.photo, title: title));
      expect(of('My sign'), KitSlot.signature);
      expect(of('Signature'), KitSlot.signature);
      expect(of('Left thumb'), KitSlot.thumb);
      expect(of('Passport photo'), KitSlot.photo);
      expect(of('Signpost'), KitSlot.photo);
    });

    test('the newest one counts: forms want a recent photo', () {
      final kit = FormKit.of([
        item('new', EntryType.photo, day: 20),
        item('old', EntryType.photo, day: 2),
      ]);
      expect(kit[KitSlot.photo]!.id, 'new');
      expect(kit.ready, 1);
    });
  });

  group('KitSize', () {
    test('the usual size comes first, and the thumb box is wide', () {
      final photo = KitSize.defaultFor(KitSlot.photo).form!;
      expect(photo.shapeLabel, '3.5 × 4.5 cm');
      expect((photo.widthPx, photo.heightPx), (413, 531));
      final thumb = KitSize.defaultFor(KitSlot.thumb).form!;
      expect(thumb.shapeLabel, '3.5 × 1.5 cm');
      expect(thumb.widthPx, greaterThan(thumb.heightPx));
      expect(KitSize.defaultFor(KitSlot.id).format, KitFormat.pdf);
    });

    test('centimetres are 300 dots an inch', () {
      final size = FormSize.centimetres(3.5, 4.5, maxKB: 50);
      expect((size.widthPx, size.heightPx), (413, 531));
      expect(size.shapeLabel, '3.5 × 4.5 cm');
      expect(size.sizeLabel, '≤ 50 KB');
    });

    test('every catalogue size is on the slider or between its stops', () {
      for (final slot in KitSlot.values) {
        for (final size in KitSize.choicesFor(slot)) {
          expect(size.maxKB, greaterThanOrEqualTo(size.steps.first));
          expect(size.maxKB, lessThanOrEqualTo(size.steps.last));
        }
      }
    });

    test('a lower limit moves the minimum out of its way', () {
      const size = KitSize.image(formPhoto);
      expect(size.withMaxKB(100).form!.sizeLabel, '20–100 KB');
      expect(size.withMaxKB(20).form!.sizeLabel, '10–20 KB');
      expect(size.withMaxKB(20).form!.shapeLabel, '3.5 × 4.5 cm');
      expect(const KitSize.pdf(300).withMaxKB(1024), const KitSize.pdf(1024));
    });

    test('labels', () {
      expect(KitSize.kbLabel(50), '50 KB');
      expect(KitSize.kbLabel(2048), '2 MB');
    });

    test('survives being written down', () {
      for (final slot in KitSlot.values) {
        for (final size in KitSize.choicesFor(slot)) {
          expect(KitSize.decode(size.encode()), size);
        }
      }
      final typed = KitSize.image(FormSize.centimetres(4, 2.5, maxKB: 30));
      expect(KitSize.decode(typed.encode()), typed);
      expect(KitSize.decode(null), isNull);
      expect(KitSize.decode('{"format":'), isNull);
      expect(KitSize.decode('{"format":"image","max":0}'), isNull);
      expect(KitSize.decode('{"format":"later","max":10}'), isNull);
    });
  });

  group('KitSizes', () {
    late _Choices choices;
    late KitSizes sizes;

    setUp(() {
      choices = _Choices();
      sizes = KitSizes(choices: choices);
    });

    test('remembers a place’s size; the usual one is not written', () async {
      await sizes.choose(KitSlot.photo, const KitSize.image(formPhotoBank));
      final all = await sizes.load();
      expect(all[KitSlot.photo]!.form, formPhotoBank);
      expect(all[KitSlot.signature], KitSize.defaultFor(KitSlot.signature));
      await sizes.choose(KitSlot.photo, KitSize.defaultFor(KitSlot.photo));
      expect(choices.all, isEmpty);
    });

    test('an unreadable list falls back to the usual sizes', () async {
      choices.broken = true;
      final all = await sizes.load();
      expect(all.keys, KitSlot.values);
      expect(all[KitSlot.id], KitSize.defaultFor(KitSlot.id));
    });
  });
}
