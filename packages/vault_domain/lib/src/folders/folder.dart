/// `Folder`: one person's place in the vault — their name, how they relate
/// to the owner, their date of birth and a photo to recognise them by —
/// holding all of their entries. One level only: a folder holds entries,
/// never other folders, and an entry sits in at most one folder.
library;

import 'dart:typed_data';

import '../ids.dart';
import '../sync/hlc.dart';

final class Folder {
  const Folder({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    required this.updatedHlc,
    required this.originDevice,
    this.relation,
    this.birthDate,
    this.photo,
    this.deletedAt,
  });

  final FolderId id;

  /// The person's name — what search matches. Plaintext at the domain
  /// layer; the persistence layer seals it under `K_meta` like a title.
  final String name;

  /// "Mother", "Self", "Son"… free text, optional.
  final String? relation;

  /// ISO `yyyy-mm-dd`, optional.
  final String? birthDate;

  /// A small JPEG (≤ 384 px) of the person, the folder's face. Sealed at
  /// rest and in the op log like every other metadata field.
  final Uint8List? photo;

  final DateTime createdAt;
  final DateTime updatedAt;
  final Hlc updatedHlc;
  final DeviceId originDevice;
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  /// Whether [query] (already trimmed) names this person: a
  /// case-insensitive substring of the name.
  bool matches(String query) =>
      query.isNotEmpty && name.toLowerCase().contains(query.toLowerCase());
}

/// Everything needed to create a folder.
final class NewFolder {
  const NewFolder({
    required this.id,
    required this.name,
    required this.hlc,
    required this.originDevice,
    required this.createdAt,
    this.relation,
    this.birthDate,
    this.photo,
  });

  final FolderId id;
  final String name;
  final String? relation;
  final String? birthDate;
  final Uint8List? photo;
  final Hlc hlc;
  final DeviceId originDevice;
  final DateTime createdAt;
}

/// A field-level change to a folder. `null` leaves a field as it is; an
/// empty string (or empty photo) clears it.
final class FolderUpdate {
  const FolderUpdate({
    required this.hlc,
    required this.updatedAt,
    this.name,
    this.relation,
    this.birthDate,
    this.photo,
  });

  final Hlc hlc;
  final DateTime updatedAt;
  final String? name;
  final String? relation;
  final String? birthDate;
  final Uint8List? photo;
}
