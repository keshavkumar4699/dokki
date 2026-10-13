/// `AccountAuth` port: who the vault belongs to.
///
/// A vault is tied to one account at the identity provider whose cloud
/// holds its encrypted backup — Google (Drive) on Android today; Apple
/// (iCloud) is the reserved second kind for iOS. The account only says
/// *where* the ciphertext lives: it can never open the vault, which needs
/// this phone's key or the six recovery words.
library;

import '../failures/vault_failure.dart';
import '../result.dart';

/// The identity providers dokki can sign in with.
enum AccountKind {
  google,

  /// Reserved for the iOS build; no adapter yet.
  apple,
}

/// A signed-in account: the email the user recognises, and the name to
/// greet them by when the provider gave one.
final class CloudAccount {
  const CloudAccount({
    required this.email,
    required this.kind,
    this.displayName,
  });

  final String email;
  final AccountKind kind;
  final String? displayName;
}

abstract interface class AccountAuth {
  AccountKind get kind;

  /// Interactive sign-in (the provider's chooser opens). Backing out is
  /// `OperationCancelled`, never `Ok(null)`.
  Future<Result<CloudAccount, VaultFailure>> signIn();

  /// The account already signed in on this device, without interaction;
  /// `Ok(null)` when there is none.
  Future<Result<CloudAccount?, VaultFailure>> currentAccount();

  Future<Result<void, VaultFailure>> signOut();
}
