/// What stops the app before a vault can be offered at all.
///
/// `composeBoot` throws one of these only where carrying on would be worse
/// than stopping: a vault without hardware-backed keys looks identical to a
/// real one from the outside, so the honest move is to refuse and say why.
library;

enum BootFailureReason {
  /// The Keystore bridge did not answer on a release build: this device
  /// cannot hold a master key the way the app promises.
  keystoreUnavailable,

  /// A vault on this device was made by a development build (software
  /// keys). A release build will not open it.
  developmentVault,

  /// Anything else that went wrong while starting up.
  unexpected,
}

final class BootFailure implements Exception {
  const BootFailure(this.reason, [this.cause]);

  final BootFailureReason reason;
  final Object? cause;

  @override
  String toString() =>
      'BootFailure(${reason.name}${cause == null ? '' : ': $cause'})';
}
