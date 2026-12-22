/// `FolderRepository` over Drift: people's folders, sealed like entry
/// titles, every change in the op log in the same transaction (§9.3).
library;

import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:vault_domain/vault_domain.dart';

import '../daos/sync_dao.dart';
import '../database/app_database.dart';
import '../error_boundary.dart';
import 'op_log_append.dart';

final class FolderRepositoryImpl implements FolderRepository {
  FolderRepositoryImpl(
    this._db, {
    required int Function() activeKeyEpoch,
    CryptoEngine? crypto,
    SyncQueuePort? queuePort,
  }) : _activeKeyEpoch = activeKeyEpoch,
       _crypto = crypto,
       _queuePort = queuePort;

  final AppDatabase _db;
  final int Function() _activeKeyEpoch;
  final CryptoEngine? _crypto;
  final SyncQueuePort? _queuePort;

  SyncDao get _sync => _db.syncDao;

  @override
  Stream<Result<List<Folder>, VaultFailure>> watchFolders() =>
      (_db.select(
        _db.folders,
      )..where((t) => t.deletedAt.isNull())).watch().asyncMap(
        (rows) => guardDb('watchFolders', () => _foldersFrom(rows)),
      );

  @override
  Future<Result<List<Folder>, VaultFailure>> listFolders() =>
      guardDb('listFolders', () async {
        final rows = await (_db.select(
          _db.folders,
        )..where((t) => t.deletedAt.isNull())).get();
        return _foldersFrom(rows);
      });

  @override
  Future<Result<Folder, VaultFailure>> findFolder(FolderId id) =>
      guardDb('findFolder', () async => _folderFrom(await _requireRow(id)));

  @override
  Future<Result<Folder, VaultFailure>> createFolder(NewFolder folder) =>
      guardDb('createFolder', () async {
        final name = await _sealText(folder.name);
        final relation = await _sealText(folder.relation);
        final birthDate = await _sealText(folder.birthDate);
        final photo = await _sealBytes(folder.photo);
        await _db.transaction(() async {
          await _db
              .into(_db.folders)
              .insert(
                FoldersCompanion.insert(
                  id: folder.id,
                  nameEnc: Value(name),
                  relationEnc: Value(relation),
                  birthDateEnc: Value(birthDate),
                  photoEnc: Value(photo),
                  createdAt: folder.createdAt,
                  updatedAt: folder.createdAt,
                  updatedHlc: folder.hlc.toSortableString(),
                  originDevice: folder.originDevice,
                ),
              );
          await _emit(
            UpsertFolderOp(
              hlc: folder.hlc,
              origin: folder.originDevice,
              id: folder.id,
              sealedNameBase64: _b64(name),
              sealedRelationBase64: _b64(relation),
              sealedBirthDateBase64: _b64(birthDate),
              sealedPhotoBase64: _b64(photo),
              createdAtMillis: folder.createdAt.millisecondsSinceEpoch,
              deletedAtMillis: null,
            ),
          );
        });
        _kick();
        return _folderFrom(await _requireRow(folder.id));
      });

  @override
  Future<Result<Folder, VaultFailure>> updateFolder(
    FolderId id,
    FolderUpdate update,
  ) => guardDb('updateFolder', () async {
    // An empty value clears the field: sealed as empty, read as absent.
    final name = update.name == null ? null : await _sealText(update.name);
    final relation = update.relation == null
        ? null
        : await _sealText(update.relation);
    final birthDate = update.birthDate == null
        ? null
        : await _sealText(update.birthDate);
    final photo = update.photo == null ? null : await _sealBytes(update.photo);
    await _db.transaction(() async {
      await _requireRow(id);
      Value<Uint8List?> field(Uint8List? sealed) =>
          sealed == null ? const Value.absent() : Value(sealed);
      await (_db.update(_db.folders)..where((t) => t.id.equals(id))).write(
        FoldersCompanion(
          nameEnc: field(name),
          relationEnc: field(relation),
          birthDateEnc: field(birthDate),
          photoEnc: field(photo),
          updatedAt: Value(update.updatedAt),
          updatedHlc: Value(update.hlc.toSortableString()),
        ),
      );
      await _emit(
        UpsertFolderOp(
          hlc: update.hlc,
          origin: update.hlc.deviceId,
          id: id,
          sealedNameBase64: _b64(name),
          sealedRelationBase64: _b64(relation),
          sealedBirthDateBase64: _b64(birthDate),
          sealedPhotoBase64: _b64(photo),
          createdAtMillis: update.updatedAt.millisecondsSinceEpoch,
          deletedAtMillis: null,
        ),
      );
    });
    _kick();
    return _folderFrom(await _requireRow(id));
  });

  @override
  Future<Result<void, VaultFailure>> deleteFolder(
    FolderId id, {
    required Hlc hlc,
    required DateTime now,
  }) => guardDb('deleteFolder', () async {
    await _db.transaction(() async {
      await _requireRow(id);
      await (_db.update(_db.folders)..where((t) => t.id.equals(id))).write(
        FoldersCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          updatedHlc: Value(hlc.toSortableString()),
        ),
      );
      await _emit(
        UpsertFolderOp(
          hlc: hlc,
          origin: hlc.deviceId,
          id: id,
          sealedNameBase64: null,
          sealedRelationBase64: null,
          sealedBirthDateBase64: null,
          sealedPhotoBase64: null,
          createdAtMillis: now.millisecondsSinceEpoch,
          deletedAtMillis: now.millisecondsSinceEpoch,
        ),
      );
    });
    _kick();
  });

  @override
  Future<Result<void, VaultFailure>> setEntryFolder(
    EntryId entryId,
    FolderId? folderId, {
    required Hlc hlc,
    required DateTime now,
  }) => guardDb('setEntryFolder', () async {
    await _db.transaction(() async {
      final entry = await _db.entriesDao.entryById(entryId);
      if (entry == null) {
        throw PersistenceException(InvalidAsset('no entry $entryId'));
      }
      if (folderId != null) {
        await _requireRow(folderId);
      }
      await _db.entriesDao.updateEntryRow(
        entryId,
        VaultEntriesCompanion(
          folderId: Value(folderId),
          updatedAt: Value(now),
          updatedHlc: Value(hlc.toSortableString()),
        ),
      );
      // Only the folder travels; the sealed fields stay as they are.
      await _emit(
        UpsertEntryOp(
          hlc: hlc,
          origin: hlc.deviceId,
          id: entryId,
          type: entry.type,
          sealedTitleBase64: null,
          sealedNoteBase64: null,
          sealedTagsBase64: null,
          createdAtMillis: now.millisecondsSinceEpoch,
          deletedAtMillis: null,
          folderId: folderId ?? UpsertEntryOp.noFolder,
        ),
      );
    });
    _kick();
  });

  // ── Rows → folders ─────────────────────────────────────────────────────

  Future<FolderData> _requireRow(FolderId id) async {
    final row = await (_db.select(
      _db.folders,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null || row.deletedAt != null) {
      throw PersistenceException(InvalidAsset('no folder $id'));
    }
    return row;
  }

  Future<List<Folder>> _foldersFrom(List<FolderData> rows) async {
    return [for (final row in rows) await _folderFrom(row)]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  Future<Folder> _folderFrom(FolderData row) async => Folder(
    id: row.id,
    name: await _openText(row.nameEnc) ?? '',
    relation: _nonEmpty(await _openText(row.relationEnc)),
    birthDate: _nonEmpty(await _openText(row.birthDateEnc)),
    photo: await _openBytes(row.photoEnc),
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
    updatedHlc: Hlc.parse(row.updatedHlc),
    originDevice: row.originDevice,
    deletedAt: row.deletedAt,
  );

  static String? _nonEmpty(String? value) =>
      value == null || value.trim().isEmpty ? null : value;

  // ── Sealing (same rules as entry metadata, §6) ─────────────────────────

  Future<Uint8List?> _sealText(String? plaintext) =>
      _sealBytes(plaintext == null ? null : utf8.encode(plaintext));

  Future<Uint8List?> _sealBytes(List<int>? plaintext) async {
    if (plaintext == null) {
      return null;
    }
    final crypto = _crypto;
    if (crypto == null) {
      return Uint8List.fromList(plaintext);
    }
    final sealed = await crypto.sealSmall(
      plaintext,
      keyEpoch: _activeKeyEpoch(),
      purpose: EnvelopePurpose.meta,
    );
    return sealed.fold(
      Uint8List.fromList,
      (failure) => throw PersistenceException(failure),
    );
  }

  Future<String?> _openText(Uint8List? stored) async {
    final bytes = await _openBytes(stored);
    return bytes == null ? null : utf8.decode(bytes);
  }

  /// `null` for an absent field and for a cleared one (sealed empty).
  Future<Uint8List?> _openBytes(Uint8List? stored) async {
    if (stored == null) {
      return null;
    }
    final crypto = _crypto;
    final Uint8List plain;
    if (crypto == null) {
      plain = stored;
    } else {
      final opened = await crypto.openSmall(
        stored,
        expectedPurpose: EnvelopePurpose.meta,
      );
      plain = opened.fold(
        Uint8List.fromList,
        (failure) => throw PersistenceException(failure),
      );
    }
    return plain.isEmpty ? null : plain;
  }

  static String? _b64(Uint8List? bytes) =>
      bytes == null ? null : base64Encode(bytes);

  Future<void> _emit(SyncOp op) => appendOpRows(_sync, op);

  /// Wakes sync AFTER the transaction committed (§3 rule 3).
  void _kick() {
    unawaited(_queuePort?.kick());
  }
}
