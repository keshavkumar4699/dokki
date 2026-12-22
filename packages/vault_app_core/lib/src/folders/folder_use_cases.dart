/// People's folders (2026-10-15): create, rename, re-photograph and
/// delete a person, and move entries in and out. One level only — a
/// folder holds entries, never folders — so a move is just a field.
library;

import 'dart:typed_data';

import 'package:vault_domain/vault_domain.dart';

import '../assets/asset_importer.dart';
import '../assets/import_source.dart';
import '../context/vault_context.dart';
import '../error_boundary.dart';

final class FolderUseCases {
  const FolderUseCases({
    required this.context,
    required this.folders,
    required this.importer,
    required this.blobStore,
    required this.images,
  });

  final VaultContext context;
  final FolderRepository folders;
  final AssetImporter importer;
  final BlobStore blobStore;
  final ImageProcessor images;

  /// A folder's face: at most this many pixels on the long edge — a
  /// sharp avatar, a few tens of KB inside the op log.
  static const photoEdge = 384;
  static const photoQuality = 82;

  Stream<Result<List<Folder>, VaultFailure>> watch() => folders.watchFolders();

  Future<Result<Folder, VaultFailure>> create({
    required String name,
    String? relation,
    String? birthDate,
    Uint8List? photo,
  }) => guardUseCase(() async {
    final cleanName = name.trim();
    final invalid = _invalid(cleanName, birthDate);
    if (invalid != null) {
      return Err(invalid);
    }
    return folders.createFolder(
      NewFolder(
        id: context.ids.newEntityId(),
        name: cleanName,
        relation: _orNull(relation),
        birthDate: _orNull(birthDate),
        photo: photo == null || photo.isEmpty ? null : photo,
        hlc: context.nextHlc(),
        originDevice: context.deviceId,
        createdAt: context.now(),
      ),
    );
  });

  /// `null` leaves a field as it is; an empty string or photo clears it.
  Future<Result<Folder, VaultFailure>> update(
    FolderId id, {
    String? name,
    String? relation,
    String? birthDate,
    Uint8List? photo,
  }) => guardUseCase(() async {
    final cleanName = name?.trim();
    final invalid = cleanName == null
        ? _invalidDate(birthDate)
        : _invalid(cleanName, birthDate);
    if (invalid != null) {
      return Err(invalid);
    }
    return folders.updateFolder(
      id,
      FolderUpdate(
        hlc: context.nextHlc(),
        updatedAt: context.now(),
        name: cleanName,
        relation: relation?.trim(),
        birthDate: birthDate?.trim(),
        photo: photo,
      ),
    );
  });

  /// The person goes; their entries stay in the vault, in no folder.
  Future<Result<void, VaultFailure>> delete(FolderId id) => guardUseCase(
    () => folders.deleteFolder(id, hlc: context.nextHlc(), now: context.now()),
  );

  /// Puts an entry in a person's folder, or takes it out (`null`).
  Future<Result<void, VaultFailure>> moveEntry(
    EntryId entryId,
    FolderId? folderId,
  ) => guardUseCase(
    () => folders.setEntryFolder(
      entryId,
      folderId,
      hlc: context.nextHlc(),
      now: context.now(),
    ),
  );

  /// A picked or captured photo, made into a folder's face: decoded and
  /// re-encoded small on the native side, then read back as bytes. Every
  /// blob made on the way is purged — the photo lives in the folder row.
  Future<Result<Uint8List, VaultFailure>> photoFrom(ImportSource source) =>
      guardUseCase(() async {
        final sealed = await importer.seal(source);
        return sealed.asyncFlatMap((imported) async {
          try {
            final opened = await blobStore.openRead(imported.blob.id);
            return await opened.asyncFlatMap((handle) async {
              final small = await images.preview(
                handle,
                maxEdge: photoEdge,
                quality: photoQuality,
              );
              return small.asyncFlatMap((image) async {
                try {
                  return await blobStore
                      .readSmall(image.blobRef.id, maxBytes: 1024 * 1024)
                      .map(Uint8List.fromList);
                } finally {
                  await blobStore.purge(image.blobRef.id);
                }
              });
            });
          } finally {
            await blobStore.purge(imported.blob.id);
          }
        });
      });

  static String? _orNull(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  static VaultFailure? _invalid(String name, String? birthDate) {
    if (name.isEmpty) {
      return const EntryInvariantViolated('a person needs a name');
    }
    if (name.length > 80) {
      return const EntryInvariantViolated('name longer than 80 characters');
    }
    return _invalidDate(birthDate);
  }

  static final _isoDate = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  static VaultFailure? _invalidDate(String? birthDate) {
    final date = birthDate?.trim();
    if (date == null || date.isEmpty) {
      return null;
    }
    if (!_isoDate.hasMatch(date) || DateTime.tryParse(date) == null) {
      return EntryInvariantViolated('birth date $date is not yyyy-mm-dd');
    }
    return null;
  }
}
