/// The backup end to end on the real database, with real encryption and
/// files (§9): what one phone puts in Drive another one brings back, and
/// what the user deletes goes from Drive too — but never while another
/// phone could still need it (§9.8).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'support/fakes.dart' show FixedClock;
import 'support/real_phone.dart';

void main() {
  late MemoryDrive drive;
  late FixedClock clock;
  final phones = <RealPhone>[];

  setUp(() {
    drive = MemoryDrive();
    clock = FixedClock();
  });

  tearDown(() async {
    for (final phone in phones) {
      await phone.dispose();
    }
    phones.clear();
  });

  Future<RealPhone> firstPhone() async {
    final phone = await RealPhone.fresh('aaaaaaaa', drive: drive, clock: clock);
    phones.add(phone);
    return phone;
  }

  Future<RealPhone> newPhone(String name) async {
    final phone = await RealPhone.restored(name, drive: drive, clock: clock);
    phones.add(phone);
    return phone;
  }

  /// Longer than a deleted item stays on a phone.
  void waitForPurge() => clock.advance(tombstoneTtl + const Duration(days: 1));

  test('a new phone gets everything back as it was', () async {
    final old = await firstPhone();
    final mother = must(await old.folders.create(name: 'Asha')).id;
    final passport = await old.add(
      'Passport',
      note: 'renew in May',
      tags: ['travel'],
      pages: ['front', 'visa', 'stamp', 'back'],
    );
    must(await old.folders.moveEntry(passport, mother));
    await old.sync();
    await old.deletePage(passport, 1);
    await old.reorder(passport, [2, 0, 1]);
    // More edits than versions are kept for (§10.2): the oldest ones go.
    for (var i = 0; i < 6; i++) {
      await old.turn(passport, 0);
    }
    await old.revert(passport, 0);
    await old.turn(passport, 0);
    await old.sync();
    await old.addPage(passport, 'Passport, loose slip');
    await old.turn(passport, 1);
    await old.revert(passport, 1);
    await old.rename(passport, 'Passport 2026');
    await old.add('Lease');
    await old.sync();

    final before = await old.vault();
    expect(before['Passport 2026'], {
      'note': 'renew in May',
      'tags': ['travel'],
      'folder': 'Asha',
      'pages': [
        'Passport, back + rotate',
        'Passport, front',
        'Passport, stamp',
        'Passport, loose slip',
      ],
    });
    expect(await old.backup(), upToDate);

    final phone = await newPhone('bbbbbbbb');
    await phone.sync();
    expect(await phone.vault(), before);
    expect(await phone.backup(), upToDate);

    // And from there on the two keep each other up to date.
    await phone.rename(passport, 'Passport, new');
    await phone.sync();
    await old.sync();
    expect(await old.vault(), await phone.vault());
    expect((await old.vault()).keys, contains('Passport, new'));
    expect(await old.backup(), upToDate);
  });

  test('the form kit comes back too, each place with what the user put '
      'there', () async {
    final old = await firstPhone();
    final asha = must(await old.folders.create(name: 'Asha')).id;
    Future<EntryId> put(String title, KitSlot slot, {FolderId? person}) =>
        old.add(
          title,
          tags: [KitMark(slot: slot, at: clock.now(), person: person).tag],
        );
    await put('Photo, May', KitSlot.photo);
    await put('Photo, June', KitSlot.photo);
    await put('Signature', KitSlot.signature);
    await put('Photo of Asha', KitSlot.photo, person: asha);
    await old.add('Holiday photo');
    await old.sync();

    final phone = await newPhone('bbbbbbbb');
    await phone.sync();
    final kits = FormKit.everyones(must(await phone.entries.listEntries()));
    Map<KitSlot, String?> titles(FolderId? person) => {
      for (final MapEntry(key: slot, value: item)
          in kits[person]!.items.entries)
        slot: item.title,
    };
    expect(titles(null), {
      KitSlot.photo: 'Photo, June',
      KitSlot.signature: 'Signature',
    });
    expect(titles(asha), {KitSlot.photo: 'Photo of Asha'});
  });

  test('a deleted document leaves Drive when its wait is over, and a phone '
      'restored after that sees nothing wrong', () async {
    final old = await firstPhone();
    final secret = await old.add('Divorce papers', pages: ['one', 'two']);
    await old.turn(secret, 0);
    await old.add('Lease');
    await old.sync();
    expect(drive.files, hasLength(4));

    await old.delete(secret);
    await old.sync();
    expect(drive.files, hasLength(4), reason: 'the wait has just begun');

    waitForPurge();
    expect(await old.openApp(), 1);
    await old.sync();
    expect(drive.files, hasLength(1), reason: "only the lease's file is left");
    expect(await old.backup(), upToDate);

    // The log still tells the whole story, files that are gone included.
    final phone = await newPhone('bbbbbbbb');
    await phone.sync();
    expect((await phone.vault()).keys, ['Lease']);
    expect(await phone.pictures((await _only(phone)).id), ['Lease, page 1']);
    expect(await phone.backup(), upToDate);

    // It stays that way: nothing is asked for again, not even in a year.
    for (var month = 0; month < 12; month++) {
      clock.advance(const Duration(days: 30));
      await phone.openApp();
      await phone.sync();
      expect(await phone.backup(), upToDate);
    }
    expect((await phone.vault()).keys, ['Lease']);
    expect(drive.files, hasLength(1));
  });

  test('a deletion Drive refuses is tried again', () async {
    final phone = await firstPhone();
    await phone.delete(await phone.add('Old bill'));
    await phone.sync();
    waitForPurge();
    await phone.openApp();
    drive.failingDeletes = 3;
    await phone.sync();
    expect(drive.files, hasLength(1));
    expect(
      await phone.backup(),
      upToDate,
      reason: 'nothing the user has waits',
    );
    for (var i = 0; i < 4; i++) {
      clock.advance(const Duration(hours: 1));
      await phone.sync();
    }
    expect(drive.files, isEmpty);
  });

  test('while another phone has not heard of the deletion, the copy '
      'stays', () async {
    final a = await firstPhone();
    final bill = await a.add('Bill');
    await a.sync();
    final b = await newPhone('bbbbbbbb');
    await b.sync();
    await a.sync();

    await a.delete(bill);
    await a.sync();
    waitForPurge(); // B lies in a drawer all that time
    await a.openApp();
    await a.sync();
    expect(drive.files, hasLength(1));
    expect((await b.vault()).keys, ['Bill'], reason: 'B can still show it');

    // B is switched on again and learns of it.
    await b.sync();
    expect(await b.vault(), isEmpty);
    await a.sync();
    expect(drive.files, isEmpty);

    // Its own copy goes after the same wait, with nothing left to do in
    // Drive.
    waitForPurge();
    expect(await b.openApp(), 1);
    await b.sync();
    expect(await b.backup(), upToDate);
  });

  test('a phone that is gone for good holds deletions until the user removes '
      'it', () async {
    final lost = await firstPhone();
    final bill = await lost.add('Bill');
    await lost.add('Lease');
    await lost.sync();

    // The usual case: a new phone takes over, the old one is never seen
    // again.
    final phone = await newPhone('bbbbbbbb');
    await phone.sync();
    await phone.delete(bill);
    await phone.sync();
    waitForPurge();
    await phone.openApp();
    await phone.sync();
    expect(drive.files, hasLength(2));

    final [other] = must(await phone.others.others());
    expect(other.id, lost.id);
    must(await phone.others.remove(other.id));
    await phone.sync();
    expect(drive.files, hasLength(1));
    expect(must(await phone.others.others()), isEmpty);
    expect(await phone.backup(), upToDate);
    expect(await phone.pictures((await _only(phone)).id), ['Lease, page 1']);
  });

  test('a phone the user removed too early is back as soon as it writes, and '
      'no further file goes without it', () async {
    final a = await firstPhone();
    final bill = await a.add('Bill');
    await a.sync();
    final b = await newPhone('bbbbbbbb');
    await b.sync();
    await a.sync();
    must(await a.others.remove(b.id));

    await b.add('Lease');
    await b.sync();
    await a.sync();
    expect([for (final p in must(await a.others.others())) p.id], [b.id]);

    await a.delete(bill);
    await a.sync();
    waitForPurge();
    await a.openApp();
    await a.sync();
    expect(drive.files, hasLength(2));
  });

  test('a document changed on one phone after another deleted it stays, on '
      'every phone that has not deleted it itself, and so do its '
      'files', () async {
    final a = await firstPhone();
    final contract = await a.add('Contract');
    await a.sync();
    final b = await newPhone('bbbbbbbb');
    await b.sync();
    await a.sync();

    await b.delete(contract);
    await b.sync();
    await a.rename(contract, 'Contract, signed'); // A has not heard of it
    await a.sync();
    expect((await a.vault()).keys, ['Contract, signed']);

    waitForPurge();
    await b.openApp();
    await b.sync();
    await a.openApp();
    await a.sync();
    await b.sync();
    expect(drive.files, hasLength(1));

    // A is lost. Whoever takes over sees what A showed.
    final c = await newPhone('cccccccc');
    await c.sync();
    expect((await c.vault()).keys, ['Contract, signed']);
    expect(await c.pictures(contract), ['Contract, page 1']);
  });

  test('a third phone keeps it too, whichever of the two it hears of '
      'first', () async {
    final a = await firstPhone();
    final contract = await a.add('Contract', pages: ['one', 'two']);
    final lease = await a.add('Lease', pages: ['one', 'two']);
    await a.sync();
    final b = await newPhone('bbbbbbbb');
    await b.sync();
    final c = await newPhone('cccccccc');
    await c.sync();

    // Of the contract, C sees first that B went on with a page of it, and
    // only then that it had been deleted on A.
    await a.delete(contract);
    await b.turn(contract, 0);
    await b.sync();
    await c.sync();
    await a.sync();
    await c.sync();
    // Of the lease it hears both at once.
    await a.delete(lease);
    await a.sync();
    await b.turn(lease, 0);
    await b.sync();
    await c.sync();

    expect((await b.vault()).keys, unorderedEquals(['Contract', 'Lease']));
    expect(await c.vault(), await b.vault());
    expect(await a.vault(), isEmpty);
  });

  test('a long history comes back whole', () async {
    final old = await firstPhone();
    // Far more than one pass moves, and a log far larger than one segment
    // is meant to be.
    final note = 'A long note. ' * 150;
    for (var i = 0; i < 150; i++) {
      await old.add('Document $i', note: note);
    }
    await old.sync();
    final phone = await newPhone('bbbbbbbb');
    await phone.sync();
    final vault = await phone.vault();
    expect(vault, hasLength(150));
    expect(vault, await old.vault());
    expect(await phone.backup(), upToDate);
  });
}

Future<VaultEntrySummary> _only(RealPhone phone) async =>
    must(await phone.entries.listEntries()).single;
