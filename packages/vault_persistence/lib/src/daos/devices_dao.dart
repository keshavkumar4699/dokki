/// DAO for `devices` and `app_meta`.
library;

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/tables.dart';

part 'devices_dao.g.dart';

@DriftAccessor(tables: [Devices, AppMeta])
class DevicesDao extends DatabaseAccessor<AppDatabase> with _$DevicesDaoMixin {
  DevicesDao(super.db);

  /// Inserts or refreshes a device row. [promoteToSelf] sets `is_self = 1`
  /// (guarded by the partial unique index `ux_devices_self`). An empty
  /// label never replaces a known one.
  Future<void> upsertDeviceRow(
    DevicesCompanion companion, {
    required bool promoteToSelf,
  }) => into(devices).insert(
    companion,
    onConflict: DoUpdate(
      (old) => DevicesCompanion.custom(
        label: (companion.label.value ?? '').isEmpty
            ? old.label
            : Variable(companion.label.value),
        // A peer upsert never demotes the self row; only a promotion
        // touches `is_self`.
        isSelf: promoteToSelf ? const Constant(true) : old.isSelf,
      ),
      target: [devices.id],
    ),
  );

  Future<DeviceData?> deviceById(String id) =>
      (select(devices)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<DeviceData>> allDevices() {
    final query = select(devices)
      ..orderBy([
        (t) => OrderingTerm.desc(t.isSelf),
        (t) => OrderingTerm.asc(t.createdAt),
      ]);
    return query.get();
  }

  /// Another phone wrote something new ([writtenAt], by the cloud's
  /// clock): it is known from now on, and if the user had removed it, it
  /// has a say again (§9.8).
  Future<void> noteDeviceActivity(
    String id, {
    required DateTime? writtenAt,
    required DateTime now,
  }) async {
    final known = await deviceById(id);
    if (known == null) {
      await into(devices).insert(
        DevicesCompanion.insert(
          id: id,
          createdAt: now,
          lastSyncedAt: Value(writtenAt),
        ),
      );
      return;
    }
    final last = known.lastSyncedAt;
    await (update(devices)..where((t) => t.id.equals(id))).write(
      DevicesCompanion(
        forgottenAt: const Value(null),
        lastSyncedAt:
            writtenAt != null && (last == null || writtenAt.isAfter(last))
            ? Value(writtenAt)
            : const Value.absent(),
      ),
    );
  }

  Future<void> forgetDeviceRow(String id, DateTime at) =>
      (update(devices)..where((t) => t.id.equals(id) & t.isSelf.equals(false)))
          .write(DevicesCompanion(forgottenAt: Value(at)));

  /// Write-through of the peer-cursor fields on the device row.
  Future<void> updateDeviceCursorRow(
    String id, {
    required String? lastSeenHlc,
    required DateTime? lastSyncedAt,
  }) => (update(devices)..where((t) => t.id.equals(id))).write(
    DevicesCompanion(
      lastSeenHlc: Value(lastSeenHlc),
      lastSyncedAt: Value(lastSyncedAt),
    ),
  );

  Future<AppMetaData?> appMetaGet(String key) =>
      (select(appMeta)..where((t) => t.key.equals(key))).getSingleOrNull();

  Future<void> appMetaSet(String key, Uint8List value) => into(appMeta).insert(
    AppMetaCompanion(key: Value(key), value: Value(value)),
    mode: InsertMode.insertOrReplace,
  );

  Future<List<AppMetaData>> appMetaAll() => select(appMeta).get();

  Future<void> appMetaDelete(String key) =>
      (delete(appMeta)..where((t) => t.key.equals(key))).go();
}
