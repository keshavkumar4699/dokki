/// `TextReader` port (2026-12-28).
///
/// Reads what is printed on a paper, on the phone itself. What it finds is
/// only ever offered to the user; it changes nothing about the paper and
/// is kept nowhere.
library;

import '../failures/vault_failure.dart';
import '../imaging/paper_line.dart';
import '../result.dart';
import 'blob_store.dart';

abstract interface class TextReader {
  /// The lines on [source], in the order they are read; none when it is a
  /// picture without writing.
  Future<Result<List<PaperLine>, VaultFailure>> read(
    BlobHandle source, {
    CancellationToken? cancel,
  });
}
