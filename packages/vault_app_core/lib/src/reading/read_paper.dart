/// Reading a paper that is in the vault, or one just scanned that is not
/// saved yet (2026-12-28).
///
/// What was read is handed to whoever asked and written down nowhere: not
/// in the database, not in the log, not in the backup.
library;

import 'package:vault_domain/vault_domain.dart';

import '../assets/asset_importer.dart';
import '../error_boundary.dart';
import 'paper_text.dart';

final class ReadPaperUseCase {
  const ReadPaperUseCase({
    required this.reader,
    required this.blobStore,
    required this.resolver,
  });

  /// `null` where nothing can read: the app then does without.
  final TextReader? reader;
  final BlobStore blobStore;

  /// Finds a version's bytes, as an export of it would.
  final ExportSourceResolver resolver;

  bool get canRead => reader != null;

  /// The page as version [id] shows it: cropped, turned, with its look on.
  /// Places on it are places on what the user sees.
  Future<Result<PaperText, VaultFailure>> page(
    VersionId id, {
    CancellationToken? cancel,
  }) => guardUseCase(() async {
    cancel?.throwIfCancelled();
    final found = await resolver.resolve(SingleVersionSource(id));
    return found.asyncFlatMap((sources) => _read(sources.first.blobId, cancel));
  });

  /// The picture as the camera took it.
  Future<Result<PaperText, VaultFailure>> capture(
    ImportedBlob capture, {
    CancellationToken? cancel,
  }) => guardUseCase(() => _read(capture.blob.id, cancel));

  Future<Result<PaperText, VaultFailure>> _read(
    BlobId id,
    CancellationToken? cancel,
  ) async {
    final reader = this.reader;
    if (reader == null) {
      return Ok(PaperText.empty);
    }
    final opened = await blobStore.openRead(id);
    return opened.asyncFlatMap((handle) async {
      cancel?.throwIfCancelled();
      final lines = await reader.read(handle, cancel: cancel);
      return lines.map(PaperText.new);
    });
  }
}
