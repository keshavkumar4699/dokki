/// The ONE translation boundary of `vault_app_core` (§12.3).
///
/// Use cases compose `Result`s; the only exceptions they need to translate
/// are cooperative cancellation, which unwinds through native/storage code
/// as [OperationCancelledException], and a download that breaks off while
/// its bytes are being read ([TransferInterruptedException]).
library;

import 'package:vault_domain/vault_domain.dart';

/// Runs [body] and turns those two into the `Err` they stand for. Any other
/// exception is a programmer error and propagates (§12.4).
Future<Result<T, VaultFailure>> guardUseCase<T>(
  Future<Result<T, VaultFailure>> Function() body,
) async {
  try {
    return await body();
  } on OperationCancelledException catch (e, s) {
    return Err(OperationCancelled(cause: e, trace: s));
  } on TransferInterruptedException catch (e) {
    return Err(e.failure);
  }
}
