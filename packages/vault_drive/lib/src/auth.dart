/// Google sign-in for the `drive.appdata` scope (§9.2, §15.4).
///
/// The scope is the sensitive one: production use needs Google's OAuth
/// app verification (R4) — started in Phase 0, not here. Tokens come from
/// `google_sign_in` per call, so expiry is Google's problem, not ours.
///
/// Every entry point answers with a [Result]: a sign-in the user backed
/// out of is [OperationCancelled]; a build whose OAuth client is not
/// registered for its package and signing key (Play Services'
/// `DEVELOPER_ERROR`, code 10), a revoked grant, or a network failure is
/// [SyncAuthRequired] with the cause kept for the log — the UI must never
/// see a raw `PlatformException`.
library;

import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/googleapis_auth.dart';
import 'package:vault_domain/vault_domain.dart';

import 'error_boundary.dart';
import 'pinned_client.dart';

final class GoogleDriveAuth implements AccountAuth {
  GoogleDriveAuth({required Clock clock, GoogleSignIn? signIn})
    : _clock = clock,
      _signIn =
          signIn ??
          GoogleSignIn(
            scopes: const ['https://www.googleapis.com/auth/drive.appdata'],
          );

  static const scope = 'https://www.googleapis.com/auth/drive.appdata';

  final GoogleSignIn _signIn;

  /// Only for the pin-set expiry check (§13.2: no wall clock here).
  final Clock _clock;

  @override
  AccountKind get kind => AccountKind.google;

  /// The current account, or null when signed out (no interaction).
  @override
  Future<Result<CloudAccount?, VaultFailure>> currentAccount() =>
      guardSignIn(() async => _toAccount(await _signIn.signInSilently()));

  /// Interactive sign-in. `Ok(null)` never happens: backing out is
  /// [OperationCancelled].
  @override
  Future<Result<CloudAccount, VaultFailure>> signIn() => guardSignIn(() async {
    final account = _toAccount(await _signIn.signIn());
    if (account == null) {
      throw const SignInCancelled();
    }
    return account;
  });

  @override
  Future<Result<void, VaultFailure>> signOut() => guardSignIn(_signIn.signOut);

  static CloudAccount? _toAccount(GoogleSignInAccount? a) => a == null
      ? null
      : CloudAccount(
          email: a.email,
          displayName: a.displayName,
          kind: AccountKind.google,
        );

  /// A Drive API client for the signed-in account, or null when no
  /// account is available without interaction.
  Future<drive.DriveApi?> api({bool interactive = false}) async {
    final account =
        await _signIn.signInSilently() ??
        (interactive ? await _signIn.signIn() : null);
    if (account == null) {
      return null;
    }
    final auth = await account.authentication;
    final token = auth.accessToken;
    if (token == null) {
      return null;
    }
    final credentials = AccessCredentials(
      AccessToken(
        'Bearer',
        token,
        // A far-future placeholder: the real refresh path is
        // google_sign_in's `authentication` per call (§13.2: no wall
        // clock outside the composition root).
        DateTime.utc(2099),
      ),
      null, // google_sign_in refreshes on demand; no refresh token here
      const [scope],
    );
    // Every API call rides a client that trusts only the GTS roots.
    return drive.DriveApi(
      authenticatedClient(pinnedGoogleClient(now: _clock.now()), credentials),
    );
  }
}
