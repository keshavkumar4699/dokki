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
  FolderId? folderId,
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
  folderId: folderId,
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
    /// [slot] of [person]'s kit, chosen on [day] for an item in [folder].
    String chosen(
      KitSlot slot, {
      int day = 1,
      FolderId? person,
      FolderId? folder,
    }) => KitMark(
      slot: slot,
      at: DateTime.utc(2026, 12, day),
      person: person,
      folder: folder,
    ).tag;

    test('dokki never fills a place by itself: not by kind, name, tag or '
        'age', () {
      final kit = FormKit.of([
        item('p', EntryType.photo, title: 'Passport photo', day: 20),
        item('s', EntryType.signature),
        item('t', EntryType.thumbprint),
        item('i', EntryType.id, title: 'Aadhaar'),
        item('d', EntryType.document, title: 'Marks', tags: ['10th']),
      ]);
      expect(kit.items, isEmpty);
      expect(kit.ready, 0);
      expect(kit.next, KitSlot.photo);
    });

    test('a place holds what was chosen for it, whatever it is', () {
      final kit = FormKit.of([
        item('newer', EntryType.photo, day: 20),
        item('mine', EntryType.photo, tags: [chosen(KitSlot.photo)]),
        // A signature that was saved as a photo.
        item('s', EntryType.photo, tags: ['ink', chosen(KitSlot.signature)]),
      ]);
      expect(kit[KitSlot.photo]!.id, 'mine');
      expect(kit[KitSlot.signature]!.id, 's');
      expect(kit.ready, 2);
      expect(kit.next, KitSlot.thumb);
      expect(kit.nextAfter(KitSlot.thumb), KitSlot.id);
      expect(kit.isComplete, isFalse);
      expect(kit.placesOf('s'), [KitSlot.signature]);
      expect(kit.placesOf('newer'), isEmpty);
    });

    test('two phones that chose while apart end up with the same one', () {
      final older = item(
        'a',
        EntryType.photo,
        day: 28,
        tags: [chosen(KitSlot.photo, day: 3)],
      );
      final later = item(
        'b',
        EntryType.photo,
        tags: [chosen(KitSlot.photo, day: 5)],
      );
      final same = item(
        'c',
        EntryType.photo,
        tags: [chosen(KitSlot.photo, day: 5)],
      );
      for (final order in [
        [older, later],
        [later, older],
      ]) {
        expect(FormKit.of(order)[KitSlot.photo]!.id, 'b');
      }
      for (final order in [
        [later, same],
        [same, later],
      ]) {
        expect(FormKit.of(order)[KitSlot.photo]!.id, 'c');
      }
    });

    test('everybody has their own kit', () {
      final entries = [
        item('me', EntryType.photo, tags: [chosen(KitSlot.photo)]),
        item(
          'asha',
          EntryType.photo,
          folderId: 'f-asha',
          tags: [chosen(KitSlot.photo, person: 'f-asha', folder: 'f-asha')],
        ),
        // Hers, but the one I picked for a form of mine.
        item(
          'id',
          EntryType.id,
          folderId: 'f-asha',
          tags: [chosen(KitSlot.id, folder: 'f-asha')],
        ),
      ];
      final mine = FormKit.of(entries);
      expect(mine[KitSlot.photo]!.id, 'me');
      expect(mine[KitSlot.id]!.id, 'id');
      final hers = FormKit.of(entries, person: 'f-asha');
      expect(hers.items.keys, [KitSlot.photo]);
      expect(hers[KitSlot.photo]!.id, 'asha');
    });

    test('my own folder and no folder are both me', () {
      final entries = [
        // Chosen before I had a folder, and filed in it since.
        item(
          'photo',
          EntryType.photo,
          folderId: 'f-me',
          tags: [chosen(KitSlot.photo)],
        ),
        item(
          'sign',
          EntryType.signature,
          tags: [chosen(KitSlot.signature, person: 'f-me', folder: 'f-me')],
        ),
      ];
      for (final person in [null, 'f-me']) {
        final kit = FormKit.of(entries, person: person, own: {'f-me'});
        expect(kit.items.map((slot, e) => MapEntry(slot, e.id)), {
          KitSlot.photo: 'photo',
          KitSlot.signature: 'sign',
        });
      }
    });

    test('moved to somebody else, an item is in nobody’s kit; moved back, '
        'it is in mine again', () {
      final mine = [chosen(KitSlot.photo)];
      final moved = item('p', EntryType.photo, folderId: 'f-asha', tags: mine);
      expect(FormKit.of([moved]).ready, 0);
      expect(FormKit.of([moved], person: 'f-asha').ready, 0);
      final back = item('p', EntryType.photo, tags: mine);
      expect(FormKit.of([back])[KitSlot.photo]!.id, 'p');
    });

    test('an item chosen for somebody stays in their kit when it is filed '
        'under them', () {
      final mine = item(
        'p',
        EntryType.id,
        folderId: 'f-asha',
        tags: [chosen(KitSlot.id, person: 'f-asha')],
      );
      expect(FormKit.of([mine], person: 'f-asha')[KitSlot.id]!.id, 'p');
    });

    test('everybody’s in one go: only those with something in them', () {
      final kits = FormKit.everyones([
        item('a', EntryType.photo, tags: [chosen(KitSlot.photo)]),
        item(
          'b',
          EntryType.id,
          folderId: 'f-asha',
          tags: [chosen(KitSlot.id, person: 'f-asha', folder: 'f-asha')],
        ),
        item('c', EntryType.id, folderId: 'f-ravi'),
      ]);
      expect(kits.keys, unorderedEquals([null, 'f-asha']));
      expect(kits[null]![KitSlot.photo]!.id, 'a');
      expect(kits['f-asha']![KitSlot.id]!.id, 'b');
    });

    test('a person who is gone leaves nothing in my kit', () {
      final hers = [chosen(KitSlot.photo, person: 'f-1', folder: 'f-1')];
      expect(FormKit.of([item('p', EntryType.photo, tags: hers)]).ready, 0);
    });
  });

  group('KitMark', () {
    test('survives being written down, and is never shown as a tag', () {
      for (final person in [null, 'f-asha']) {
        for (final folder in [null, 'f-asha']) {
          final mark = KitMark(
            slot: KitSlot.marks12,
            at: DateTime.utc(2026, 12, 28, 9, 30),
            person: person,
            folder: folder,
          );
          final read = KitMark.parse(mark.tag)!;
          expect(read.slot, mark.slot);
          expect(read.at, mark.at);
          expect(read.person, person);
          expect(read.folder, folder);
          expect(visibleTags(['10th', mark.tag, 'bank']), ['10th', 'bank']);
        }
      }
    });

    test('a tag of the user’s, or of a later dokki, is no mark', () {
      for (final tag in [
        '10th',
        'kit',
        'kit:photo:5::',
        'dokki:kit:',
        'dokki:kit:photo',
        'dokki:kit:photo:soon::',
        'dokki:kit:selfie:5::',
        'dokki:kit:photo:5:::',
      ]) {
        expect(KitMark.parse(tag), isNull, reason: tag);
      }
    });
  });

  group('the place an item would suit', () {
    test('its kind settles photo, signature, thumb and ID', () {
      KitSlot? of(EntryType type) => KitSlot.of(item('x', type));
      expect(of(EntryType.photo), KitSlot.photo);
      expect(of(EntryType.signature), KitSlot.signature);
      expect(of(EntryType.thumbprint), KitSlot.thumb);
      expect(of(EntryType.id), KitSlot.id);
      expect(of(EntryType.document), isNull);
    });

    test('a document by its tag, whatever it is called', () {
      KitSlot? of(String title, List<String> tags) =>
          KitSlot.of(item('d', EntryType.document, title: title, tags: tags));
      expect(of('दसवीं', ['10th']), KitSlot.marks10);
      expect(of('Marks', ['x', '12th']), KitSlot.marks12);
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

    test('the one the user gave it, before anything it looks like', () {
      final mark = KitMark(slot: KitSlot.signature, at: DateTime.utc(2026));
      expect(
        KitSlot.of(
          item('p', EntryType.photo, title: 'Passport', tags: [mark.tag]),
        ),
        KitSlot.signature,
      );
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
  });

  group('what the user is offered for a place', () {
    List<EntryId> ids(List<VaultEntrySummary> of) => [
      for (final entry in of) entry.id,
    ];

    test('the kind it is for first, everything else apart', () {
      final offer = FormKit.offerFor(KitSlot.photo, [
        item('sign', EntryType.signature),
        item('old', EntryType.photo, day: 2),
        item('new', EntryType.photo, day: 9),
        item('page', EntryType.document),
      ]);
      expect(ids(offer.suiting), ['new', 'old']);
      expect(ids(offer.others), ['page', 'sign']);
    });

    test('mine before anybody else’s, however old', () {
      final all = [
        item('mothers', EntryType.photo, day: 20, folderId: 'mother'),
        item('mine', EntryType.photo, folderId: 'me'),
        item('loose', EntryType.photo, day: 5),
      ];
      expect(ids(FormKit.offerFor(KitSlot.photo, all, own: {'me'}).suiting), [
        'loose',
        'mine',
        'mothers',
      ]);
      expect(
        ids(
          FormKit.offerFor(
            KitSlot.photo,
            all,
            person: 'mother',
            own: {'me'},
          ).suiting,
        ),
        ['mothers', 'loose', 'mine'],
      );
    });

    test('a photo that is called a signature is one; any other is not', () {
      final offer = FormKit.offerFor(KitSlot.signature, [
        item('photo', EntryType.photo, day: 9),
        item('named', EntryType.photo, title: 'My signature', day: 2),
        item('sign', EntryType.signature),
        item('id', EntryType.id),
      ]);
      expect(ids(offer.suiting), ['named', 'sign']);
      expect(ids(offer.others), ['photo', 'id']);
    });

    test('a document that says what it is goes nowhere else', () {
      final offer = FormKit.offerFor(KitSlot.marks10, [
        item('twelfth', EntryType.document, tags: ['12th'], day: 9),
        item('paper', EntryType.document, title: 'Scan', day: 9),
        item('tenth', EntryType.document, title: 'Class 10 marks'),
        item('photo', EntryType.photo, day: 9),
      ]);
      expect(ids(offer.suiting), ['tenth', 'paper']);
      expect(ids(offer.others), ['photo', 'twelfth']);
    });

    test('an empty vault offers nothing', () {
      final offer = FormKit.offerFor(KitSlot.id, const []);
      expect(offer.suiting, isEmpty);
      expect(offer.others, isEmpty);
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
