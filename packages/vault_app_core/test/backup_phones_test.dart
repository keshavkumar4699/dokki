/// `BackupPhones` (§9.8): which other phones a deletion waits for, and
/// removing one that is gone for good.
library;

import 'package:test/test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'support/fakes.dart';

final class _Devices implements SyncStateRepository {
  _Devices(this.devices);

  List<DeviceRecord> devices;
  bool fail = false;

  @override
  Future<Result<List<DeviceRecord>, VaultFailure>> listDevices() async =>
      Ok(devices);

  @override
  Future<Result<void, VaultFailure>> forgetDevice(
    DeviceId id, {
    required DateTime now,
  }) async {
    if (fail) {
      return const Err(DatabaseFailure('forgetDevice'));
    }
    devices = [
      for (final d in devices)
        if (d.id == id)
          DeviceRecord(
            id: d.id,
            label: d.label,
            isSelf: d.isSelf,
            createdAt: d.createdAt,
            lastSyncedAt: d.lastSyncedAt,
            forgottenAt: now,
          )
        else
          d,
    ];
    return const Ok(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

final class _Queue implements SyncQueuePort {
  int kicks = 0;

  @override
  Future<Result<void, VaultFailure>> kick() async {
    kicks++;
    return const Ok(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  final heardFrom = DateTime.utc(2026, 3);
  late _Devices devices;
  late _Queue queue;
  late BackupPhones phones;

  setUp(() {
    devices = _Devices([
      DeviceRecord(
        id: 'self',
        label: '',
        isSelf: true,
        createdAt: DateTime.utc(2026),
        lastSyncedAt: DateTime.utc(2026, 6),
      ),
      DeviceRecord(
        id: 'never-synced',
        label: '',
        isSelf: false,
        createdAt: DateTime.utc(2026, 2),
      ),
      DeviceRecord(
        id: 'tablet',
        label: '',
        isSelf: false,
        createdAt: DateTime.utc(2026),
        lastSyncedAt: heardFrom,
      ),
      DeviceRecord(
        id: 'gone',
        label: '',
        isSelf: false,
        createdAt: DateTime.utc(2026),
        forgottenAt: DateTime.utc(2026, 5),
      ),
    ]);
    queue = _Queue();
    phones = BackupPhones(
      context: testContext(),
      syncState: devices,
      queue: queue,
    );
  });

  Future<List<DeviceId>> listed() async => [
    for (final phone in (await phones.others()).okOrNull!) phone.id,
  ];

  test(
    'lists the others that have a say, the one heard from last first',
    () async {
      expect(await listed(), ['tablet', 'never-synced']);
      final tablet = (await phones.others()).okOrNull!.first;
      expect(BackupPhones.lastSeen(tablet), heardFrom);
    },
  );

  test('removing one takes it off the list and wakes the sync', () async {
    expect((await phones.remove('tablet')).isOk, isTrue);
    expect(await listed(), ['never-synced']);
    expect(queue.kicks, 1);
  });

  test('a removal that fails says so and changes nothing', () async {
    devices.fail = true;
    expect((await phones.remove('tablet')).errOrNull, isA<DatabaseFailure>());
    expect(await listed(), hasLength(2));
    expect(queue.kicks, 0);
  });
}
