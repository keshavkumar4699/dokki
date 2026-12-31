/// The ONE translation boundary of `vault_drive` (§12.3, §9.7 error
/// classification).
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart' show PlatformException;
import 'package:googleapis/drive/v3.dart' show DetailedApiRequestError;
import 'package:googleapis_auth/googleapis_auth.dart'
    show AccessDeniedException;
import 'package:http/http.dart' as http;
import 'package:vault_domain/vault_domain.dart';

/// Raised when no signed-in account can produce a client without user
/// interaction (§9.7: surface, stop).
final class DriveNotAuthorized implements Exception {
  const DriveNotAuthorized();
}

/// The user dismissed the account chooser.
final class SignInCancelled implements Exception {
  const SignInCancelled();
}

/// Runs a `google_sign_in` call. The plugin reports everything as a
/// `PlatformException`; the codes that matter are `sign_in_canceled`
/// (the user backed out) and `sign_in_failed` (Play Services could not
/// complete it — most often `ApiException: 10`, DEVELOPER_ERROR: no OAuth
/// client registered for this package name and signing certificate).
Future<Result<T, VaultFailure>> guardSignIn<T>(
  Future<T> Function() body,
) async {
  try {
    return Ok(await body());
  } on SignInCancelled catch (e, s) {
    return Err(OperationCancelled(cause: e, trace: s));
  } on PlatformException catch (e, s) {
    if (e.code == 'sign_in_canceled') {
      return Err(OperationCancelled(cause: e, trace: s));
    }
    if (e.code == 'network_error') {
      return Err(SyncTransportFailure(cause: e, trace: s));
    }
    return Err(SyncAuthRequired(cause: e, trace: s));
  }
}

/// Runs a Drive call, classifying failures per §9.7:
///
/// | condition                    | class        | meaning upstream |
/// |---|---|---|
/// | 403 rate limit / 429         | throttled    | back off, pause queue |
/// | 5xx / socket errors          | transient    | retry with jitter |
/// | 401 / access denied          | auth         | surface, stop |
/// | 403 storageQuotaExceeded     | terminal-ish | stop uploads |
/// | 404                          | remote gone  | mark MISSING |
Future<Result<T, VaultFailure>> guardDrive<T>(Future<T> Function() body) async {
  try {
    return Ok(await body());
  } on DriveNotAuthorized catch (e, s) {
    return Err(SyncAuthRequired(cause: e, trace: s));
  } on DetailedApiRequestError catch (e, s) {
    return Err(_classify(e, s));
  } on AccessDeniedException catch (e, s) {
    return Err(CloudRateLimited(cause: e, trace: s));
  } on SocketException catch (e, s) {
    return Err(SyncTransportFailure(cause: e, trace: s));
  } on http.ClientException catch (e, s) {
    return Err(SyncTransportFailure(cause: e, trace: s));
  } on TimeoutException catch (e, s) {
    return Err(SyncTransportFailure(cause: e, trace: s));
  } on OperationCancelledException catch (e, s) {
    return Err(OperationCancelled(cause: e, trace: s));
  }
}

/// A download goes on after the call has returned, so a connection that is
/// lost by then reports through the stream. Its reader gets the failure
/// [guardDrive] would have returned.
Stream<List<int>> guardDriveStream(Stream<List<int>> bytes) =>
    bytes.handleError(
      (Object e, StackTrace s) => throw TransferInterruptedException(
        SyncTransportFailure(cause: e, trace: s),
      ),
      test: (e) =>
          e is IOException ||
          e is http.ClientException ||
          e is TimeoutException,
    );

VaultFailure _classify(DetailedApiRequestError e, StackTrace s) {
  final status = e.status;
  final reason = e.errors.firstOrNull?.reason ?? '';
  if (status == 401) {
    return SyncAuthRequired(cause: e, trace: s);
  }
  if (status == 403 && reason == 'storageQuotaExceeded') {
    return CloudQuotaExceeded(cause: e, trace: s);
  }
  if (status == 429 || (status == 403 && reason.contains('ateLimit'))) {
    // userRateLimitExceeded / rateLimitExceeded / plain 429.
    return CloudRateLimited(cause: e, trace: s);
  }
  if (status == 403) {
    // insufficientPermissions / appNotAuthorizedToFile / forbidden: the
    // grant is wrong, not the pace. Backing off would never fix it.
    return SyncAuthRequired(cause: e, trace: s);
  }
  if (status == 404) {
    return RemoteObjectMissing('', cause: e, trace: s);
  }
  if (status != null && status >= 500) {
    return SyncTransportFailure(httpStatus: status, cause: e, trace: s);
  }
  return SyncTransportFailure(httpStatus: status, cause: e, trace: s);
}
