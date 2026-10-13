/// `RotationBlobStore`: the header-rewrite capability the key-rotation
/// job needs (§8.6 step 4). `FileBlobStore` implements it; the job lives
/// in `vault_app_core` and must not import `vault_storage` (§3).
library;

import 'dart:typed_data';

import '../failures/vault_failure.dart';
import '../ids.dart';
import '../result.dart';

/// What a rewrap left on disk: the DEK as now wrapped in the header, and
/// — only when the body had to be re-sealed (a legacy envelope whose
/// chunks were bound to the old header) — the new ciphertext digest and
/// size for the `blobs` row.
final class RewrappedBlob {
  const RewrappedBlob({
    required this.wrappedDek,
    this.ciphertextSha256,
    this.ciphertextSize,
  });

  final List<int> wrappedDek;
  final String? ciphertextSha256;
  final int? ciphertextSize;

  /// True when the file's body changed, not just its header.
  bool get bodyResealed => ciphertextSha256 != null;
}

/// Rewraps a DEK from [fromEpoch] — the epoch the FILE header carries,
/// which is the truth; the `blobs` row can lag a step behind it after a
/// crash between the rename and the row update — to the target epoch
/// under the same purpose key. A failure (the key backend refused, the
/// vault locked mid-job) is the rewrap's failure: the store leaves the
/// file untouched and reports it, typed.
typedef DekRewrapper =
    Future<Result<Uint8List, VaultFailure>> Function(
      Uint8List wrappedDek, {
      required int fromEpoch,
      required int purpose,
    });

abstract interface class RotationBlobStore {
  /// Moves [id] to [toEpoch]. For a current-format envelope this rewrites
  /// the header only: same DEK (rewrapped by [rewrapDek], never exposed),
  /// same salt and flags, fresh header tag. A legacy envelope (alg_id 1,
  /// chunks bound to the header tag) is re-sealed in full under a fresh
  /// DEK instead. Atomic either way (`.part` + rename); bodies are
  /// streamed, never loaded. Idempotent: a file already at [toEpoch]
  /// (the previous run died after the rename) is left alone and its
  /// header's wrapped DEK is reported so the row can catch up.
  Future<Result<RewrappedBlob, VaultFailure>> rewrapBlobHeader(
    BlobId id, {
    required int toEpoch,
    required DekRewrapper rewrapDek,
  });
}
