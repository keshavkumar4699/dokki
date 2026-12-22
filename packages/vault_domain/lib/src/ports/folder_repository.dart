/// `FolderRepository` port: the people the vault is organised by, and
/// which entry belongs to whom. Implemented by `vault_persistence`; every
/// mutation appends its sync op in the same transaction, like entries.
library;

import '../failures/vault_failure.dart';
import '../folders/folder.dart';
import '../ids.dart';
import '../result.dart';
import '../sync/hlc.dart';

abstract interface class FolderRepository {
  /// Live folders, by name. Re-emits on every folder change.
  Stream<Result<List<Folder>, VaultFailure>> watchFolders();

  Future<Result<List<Folder>, VaultFailure>> listFolders();

  Future<Result<Folder, VaultFailure>> findFolder(FolderId id);

  Future<Result<Folder, VaultFailure>> createFolder(NewFolder folder);

  Future<Result<Folder, VaultFailure>> updateFolder(
    FolderId id,
    FolderUpdate update,
  );

  /// Soft-deletes the folder. Its entries stay in the vault, outside any
  /// folder.
  Future<Result<void, VaultFailure>> deleteFolder(
    FolderId id, {
    required Hlc hlc,
    required DateTime now,
  });

  /// Puts [entryId] in [folderId], or takes it out of any folder (`null`).
  Future<Result<void, VaultFailure>> setEntryFolder(
    EntryId entryId,
    FolderId? folderId, {
    required Hlc hlc,
    required DateTime now,
  });
}
