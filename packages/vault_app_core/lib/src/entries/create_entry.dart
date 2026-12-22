/// `CreateEntry`: one sealed image becomes a new entry of any type — or,
/// for a document, several images become its pages in one go.
library;

import 'package:vault_domain/vault_domain.dart';

import '../assets/asset_importer.dart';
import '../assets/import_source.dart';
import '../context/vault_context.dart';
import '../error_boundary.dart';

final class CreateEntryCommand {
  const CreateEntryCommand({
    required this.type,
    required this.source,
    this.title,
    this.note,
    this.tags = const [],
    this.role,
    this.extraPages = const [],
    this.folderId,
  });

  final EntryType type;

  /// The person's folder the entry is created in, if any.
  final FolderId? folderId;
  final ImportSource source;

  /// Further `PAGE`s after [source], in order (§17 Phase 6 "multi-page
  /// documents"). Only a type whose first role repeats (a document)
  /// accepts them; anything else is an invariant violation up front.
  final List<ImportSource> extraPages;
  final String? title;
  final String? note;
  final List<String> tags;

  /// The role of the first asset. Defaults to the type's natural first
  /// role (`PRIMARY`, `ID_FRONT`, or `PAGE`).
  final AssetRole? role;
}

final class CreateEntryUseCase {
  const CreateEntryUseCase({
    required this.context,
    required this.entries,
    required this.importer,
  });

  final VaultContext context;
  final EntryRepository entries;
  final AssetImporter importer;

  Future<Result<VaultEntry, VaultFailure>> execute(
    CreateEntryCommand command, {
    ProgressSink? progress,
    CancellationToken? cancel,
  }) => guardUseCase(() async {
    final spec = specFor(command.type);
    final role = command.role ?? firstRoleFor(command.type);
    if (!spec.allowsRole(role)) {
      return Err(
        EntryInvariantViolated(
          'role ${role.dbValue} not allowed on ${command.type.dbValue}',
        ),
      );
    }
    final total = 1 + command.extraPages.length;
    final max = spec.cardinalityFor(role).max;
    if (max >= 0 && total > max) {
      return Err(
        EntryInvariantViolated(
          '${command.type.dbValue} takes at most $max ${role.dbValue}, '
          'got $total',
        ),
      );
    }
    // Progress over the whole import: each file is one slice of the bar.
    ProgressSink? slice(int index) => progress == null
        ? null
        : (done, of) {
            final fraction = of == null || of == 0 ? 0.0 : done / of;
            progress(((index + fraction) * 1000).round(), total * 1000);
          };
    final sealed = await importer.seal(
      command.source,
      progress: slice(0),
      cancel: cancel,
    );
    return sealed.asyncFlatMap((imported) async {
      final entryId = context.ids.newEntityId();
      final entry = NewEntry(
        id: entryId,
        type: command.type,
        title: _cleanTitle(command.title ?? command.source.displayName),
        note: _clean(command.note),
        tags: command.tags
            .map((t) => t.trim())
            .where((t) => t.isNotEmpty)
            .toList(growable: false),
        hlc: context.nextHlc(),
        originDevice: context.deviceId,
        createdAt: context.now(),
        folderId: command.folderId,
        asset: importer.describe(
          imported,
          entryId: entryId,
          role: role,
          ordinal: 0,
        ),
      );
      final created = await entries.createEntry(entry);
      if (created case Err(:final error)) {
        return importer.discard(imported.blob, error);
      }
      // The remaining pages, appended in order. A page that fails leaves
      // the entry with the pages before it — a partial document beats a
      // vanished one; the failure says which page (and the sheet says so).
      var current = created;
      for (var i = 0; i < command.extraPages.length; i++) {
        cancel?.throwIfCancelled();
        final page = await importer.seal(
          command.extraPages[i],
          progress: slice(i + 1),
          cancel: cancel,
        );
        if (page case Err(:final error)) {
          return Err(error);
        }
        final added = await entries.addAsset(
          importer.describe(
            page.okOrNull!,
            entryId: entryId,
            role: role,
            ordinal: i + 1,
          ),
        );
        if (added case Err(:final error)) {
          await importer.discard<void>(page.okOrNull!.blob, error);
          return Err(error);
        }
        current = await entries.findEntry(entryId);
      }
      return current;
    });
  });

  static String? _cleanTitle(String? raw) => _clean(raw);

  static String? _clean(String? raw) {
    final trimmed = raw?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}

/// The role a type's first asset naturally takes.
AssetRole firstRoleFor(EntryType type) => switch (type) {
  EntryType.id => AssetRole.idFront,
  EntryType.document => AssetRole.page,
  EntryType.photo ||
  EntryType.signature ||
  EntryType.thumbprint => AssetRole.primary,
};
