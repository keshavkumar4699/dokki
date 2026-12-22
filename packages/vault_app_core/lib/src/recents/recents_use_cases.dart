/// What this phone opened lately (2026-10-16): entries and people's
/// folders, for the home screen's Recent section. Device-local and never
/// synced; a failure to record a visit is never the user's problem.
library;

import 'package:vault_domain/vault_domain.dart';

import '../context/vault_context.dart';
import '../error_boundary.dart';

final class RecentsUseCases {
  const RecentsUseCases({required this.context, required this.recents});

  final VaultContext context;
  final RecentsRepository recents;

  Stream<Result<List<RecentVisit>, VaultFailure>> watch() =>
      recents.watchRecents();

  Future<Result<void, VaultFailure>> openedEntry(EntryId id) =>
      _record(RecentKind.entry, id);

  Future<Result<void, VaultFailure>> openedFolder(FolderId id) =>
      _record(RecentKind.folder, id);

  Future<Result<void, VaultFailure>> clear() =>
      guardUseCase(recents.clearRecents);

  Future<Result<void, VaultFailure>> _record(RecentKind kind, String id) =>
      guardUseCase(
        () => recents.recordVisit(
          RecentVisit(kind: kind, id: id, at: context.now()),
        ),
      );
}
