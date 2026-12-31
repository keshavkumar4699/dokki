/// `CloudProvider` port (§9.1).
///
/// The domain knows about a cloud, not about Google. `vault_drive` is the
/// only package that has ever heard of `googleapis`. Adding Dropbox or S3
/// later is a new package implementing this same port.
///
/// Note that `put` takes a CIPHERTEXT stream — the type signature makes it
/// impossible to hand plaintext to a cloud provider (§9.1).
library;

import '../failures/vault_failure.dart';
import '../ids.dart';
import '../result.dart';
import 'blob_store.dart';

enum CloudAuthState { unknown, signedOut, signedIn, refreshRequired }

final class RemoteObject {
  const RemoteObject({
    required this.remoteId,
    required this.name,
    this.sizeBytes,
    this.checksum,
    this.modifiedAt,
  });

  /// Provider-side identifier (Drive fileId).
  final String remoteId;

  /// Opaque name (`b_<uuid>.bin`, `l_<dev>_<seq>.bin`).
  final String name;

  final int? sizeBytes;

  /// Provider-reported checksum — advisory only, ours is authoritative.
  final String? checksum;

  final DateTime? modifiedAt;
}

final class CloudQuota {
  const CloudQuota({this.usedBytes, this.limitBytes});

  final int? usedBytes;
  final int? limitBytes;
}

final class ByteRange {
  const ByteRange({this.start, this.end});

  final int? start;
  final int? end;

  bool get isOpenEnded => end == null;

  bool get isEmpty => end != null && start != null && end! <= start!;
}

/// The name a vault file has in the cloud (§9.2): opaque, and the same on
/// every phone.
String blobRemoteName(BlobId id) => 'b_$id.bin';

/// The name of a phone's [seq]-th log segment in the cloud (§9.2).
String segmentRemoteName(DeviceId deviceId, int seq) =>
    'l_${shortDeviceId(deviceId)}_${seq.toString().padLeft(7, '0')}.bin';

/// Thrown into a download's stream when the connection breaks off halfway:
/// it brings the failure to whoever reads the bytes.
final class TransferInterruptedException implements Exception {
  const TransferInterruptedException(this.failure);

  final VaultFailure failure;
}

abstract interface class CloudProvider {
  /// Stable identifier, e.g. `google_drive`.
  String get providerId;

  Future<Result<CloudAuthState, VaultFailure>> authState();

  /// Triggers sign-in if needed. Returns when authorised.
  Future<Result<void, VaultFailure>> ensureAuthorized();

  /// Uploads [ciphertext] under [opaqueName]. Idempotent by name: an
  /// object already there is left as it is, so a retry is a no-op. To
  /// change an object's content, see [replace].
  Future<Result<RemoteObject, VaultFailure>> put(
    String opaqueName,
    Stream<List<int>> ciphertext, {
    required int totalBytes,
    Map<String, String> routingProps = const {},
    String? resumeToken,
    ProgressSink? progress,
    CancellationToken? cancel,
  });

  /// Makes [bytes] the content of [opaqueName], whatever it held before —
  /// for the one object that changes under a fixed name, the keyring.
  /// (`put` leaves an existing object as it is.) The old content stays
  /// readable until the new one is complete.
  Future<Result<RemoteObject, VaultFailure>> replace(
    String opaqueName,
    List<int> bytes,
  );

  /// Downloads the object's bytes. A connection that is lost while they
  /// arrive ends the stream with a [TransferInterruptedException].
  Future<Result<Stream<List<int>>, VaultFailure>> get(
    String remoteId, {
    ByteRange? range,
  });

  /// Every object whose name starts with [namePrefix], however many there
  /// are. Never a part of them: what is missing here counts as gone.
  Future<Result<List<RemoteObject>, VaultFailure>> list({String? namePrefix});

  Future<Result<void, VaultFailure>> delete(String remoteId);

  Future<Result<CloudQuota, VaultFailure>> quota();
}
