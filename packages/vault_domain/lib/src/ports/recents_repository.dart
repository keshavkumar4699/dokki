import '../failures/vault_failure.dart';
import '../recents/recent_visit.dart';
import '../result.dart';

/// The device's recent visits, newest first, one per item (a second visit
/// moves the item to the front). Bounded: the oldest fall off.
abstract interface class RecentsRepository {
  Stream<Result<List<RecentVisit>, VaultFailure>> watchRecents();

  Future<Result<void, VaultFailure>> recordVisit(RecentVisit visit);

  Future<Result<void, VaultFailure>> clearRecents();
}
