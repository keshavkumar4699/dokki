/// A signature's ink, to be laid on a paper (2026-12-28): the signature as
/// it is kept, small, on paper made pure white — so that all of it that is
/// not white is ink.
library;

import 'dart:typed_data';

import 'package:vault_domain/vault_domain.dart';

import '../error_boundary.dart';
import '../versions/document_filter.dart';
import '../versions/edit_session.dart';

final class SignatureInk {
  const SignatureInk({
    required this.resolver,
    required this.blobStore,
    required this.images,
  });

  /// Finds the picture's bytes, as an export of it would.
  final ExportSourceResolver resolver;
  final BlobStore blobStore;
  final ImageProcessor images;

  /// Picture [id] as described above. Its copies in the vault's storage are
  /// gone again when this returns.
  Future<Result<Uint8List, VaultFailure>> of(VersionId id) =>
      guardUseCase(() async {
        final found = await resolver.resolve(SingleVersionSource(id));
        return found.asyncFlatMap((sources) async {
          final opened = await blobStore.openRead(sources.first.blobId);
          return opened.asyncFlatMap((whole) async {
            final small = await images.preview(whole);
            return small.asyncFlatMap((view) => _clean(view.blobRef.id));
          });
        });
      });

  Future<Result<Uint8List, VaultFailure>> _clean(BlobId small) async {
    try {
      final opened = await blobStore.openRead(small);
      return await opened.asyncFlatMap((handle) async {
        final cleaned = await images.apply(
          handle,
          ops: DocumentFilter.cleanInk.ops,
        );
        return cleaned.asyncFlatMap((image) async {
          try {
            return await blobStore
                .readSmall(
                  image.blobRef.id,
                  maxBytes: EditSession.previewReadCapBytes,
                )
                .map(Uint8List.fromList);
          } finally {
            await blobStore.purge(image.blobRef.id);
          }
        });
      });
    } finally {
      await blobStore.purge(small);
    }
  }
}
