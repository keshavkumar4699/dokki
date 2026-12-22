import '../failures/vault_failure.dart';
import '../result.dart';

/// Small choices kept on this phone, inside the encrypted database: the
/// size last picked for a signature, say. Never synced — another phone may
/// be used for other forms.
abstract interface class DeviceChoicesRepository {
  /// Everything chosen so far, by key.
  Future<Result<Map<String, String>, VaultFailure>> loadChoices();

  /// Keeps [value] under [key]; `null` forgets it.
  Future<Result<void, VaultFailure>> saveChoice(String key, String? value);
}
