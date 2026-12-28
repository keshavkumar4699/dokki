/// Saving the editor (2026-10-15): nothing reaches the vault until the
/// user taps Save. The editor holds a list of pages — pages already in
/// the entry, and fresh captures (scans, picks) not yet in it — each with
/// an optional [EditSession] holding its pending ops.
///
/// - A **new entry** is made only here: every capture's ops are baked
///   into the capture itself, and that edited image is the page's
///   ORIGINAL — the raw shot is not kept (the user approved the result
///   before the first save; half the storage and upload).
/// - On an **existing entry**, a kept page's edits become one derived
///   version (the old one stays in history, as ever); a new page is
///   baked and added; a document's pages then take the editor's order.
library;

import 'package:vault_domain/vault_domain.dart';

import '../assets/asset_importer.dart';
import '../context/vault_context.dart';
import '../entries/create_entry.dart' show firstRoleFor;
import '../error_boundary.dart';
import 'edit_session.dart';

/// One page in the editor.
final class EditorPage {
  /// A page already in the entry.
  EditorPage.existing(Asset this.asset) : capture = null, role = asset.role;

  /// A fresh capture to become a page with [role].
  EditorPage.capture(ImportedBlob this.capture, {required this.role})
    : asset = null;

  final Asset? asset;
  final ImportedBlob? capture;
  final AssetRole role;

  /// Opened when the page is first shown or edited; `null` before.
  EditSession? session;

  bool get isNew => capture != null;

  /// A new page is a change by itself; a kept page only with edits.
  bool get isDirty => isNew || (session?.isDirty ?? false);
}

/// What saving an existing entry did: the entry as it now stands, and
/// which pages (by editor index) did not take their change.
final class EditorSaved {
  const EditorSaved({required this.entry, this.failed = const {}});

  final VaultEntry entry;
  final Map<int, VaultFailure> failed;
}

final class SaveEditorUseCase {
  const SaveEditorUseCase({
    required this.context,
    required this.entries,
    required this.importer,
    required this.blobStore,
    required this.images,
  });

  final VaultContext context;
  final EntryRepository entries;
  final AssetImporter importer;
  final BlobStore blobStore;
  final ImageProcessor images;

  /// What page [i] is in a new item of [type]. It was shot as a page or as
  /// a card's side; named, it may turn out to be the other.
  static AssetRole _roleIn(EntryType type, List<EditorPage> pages, int i) {
    final spec = specFor(type);
    return pages.every((page) => spec.allowsRole(page.role))
        ? pages[i].role
        : type == EntryType.id && i > 0
        ? AssetRole.idBack
        : firstRoleFor(type);
  }

  /// Makes a new entry of [type] from [pages] (all captures), in order.
  /// A page that fails after the first leaves the entry with the pages
  /// before it and is reported in [EditorSaved.failed]; the captures not
  /// reached are purged.
  Future<Result<EditorSaved, VaultFailure>> createEntry({
    required EntryType type,
    required List<EditorPage> pages,
    String? title,
    List<String> tags = const [],
    FolderId? folderId,
    ProgressSink? progress,
    CancellationToken? cancel,
  }) => guardUseCase(() async {
    if (pages.isEmpty || pages.any((p) => !p.isNew)) {
      return const Err(InvalidAsset('a new entry is made of captures only'));
    }
    final total = pages.length;
    final first = await _bake(pages.first, cancel: cancel);
    if (first case Err(:final error)) {
      await discard(pages.skip(1).toList());
      return Err(error);
    }
    final entryId = context.ids.newEntityId();
    final created = await entries.createEntry(
      NewEntry(
        id: entryId,
        type: type,
        title: title,
        note: null,
        tags: tags,
        hlc: context.nextHlc(),
        originDevice: context.deviceId,
        createdAt: context.now(),
        folderId: folderId,
        asset: importer.describe(
          first.okOrNull!,
          entryId: entryId,
          role: _roleIn(type, pages, 0),
          ordinal: 0,
        ),
      ),
    );
    if (created case Err(:final error)) {
      await blobStore.purge(first.okOrNull!.blob.id);
      await discard(pages.skip(1).toList());
      return Err(error);
    }
    progress?.call(1, total);
    final failed = <int, VaultFailure>{};
    var ordinal = 1;
    for (var i = 1; i < pages.length; i++) {
      final added = await _addBaked(
        entryId,
        pages[i],
        ordinal,
        role: _roleIn(type, pages, i),
        cancel: cancel,
      );
      added.fold((_) => ordinal++, (failure) => failed[i] = failure);
      progress?.call(i + 1, total);
    }
    final entry = await entries.findEntry(entryId);
    return entry.map((e) => EditorSaved(entry: e, failed: failed));
  });

  /// Saves [pages] — the editor's view of [entry], in its order: kept
  /// pages commit their edits, new pages are added, and a document's
  /// pages are put in this order.
  Future<Result<EditorSaved, VaultFailure>> saveEntry(
    VaultEntry entry,
    List<EditorPage> pages, {
    ProgressSink? progress,
    CancellationToken? cancel,
  }) => guardUseCase(() async {
    final total = pages.length;
    final failed = <int, VaultFailure>{};
    final order = <AssetId>[];
    var ordinal = _nextOrdinal(entry);
    for (final (i, page) in pages.indexed) {
      cancel?.throwIfCancelled();
      final asset = page.asset;
      if (asset != null) {
        order.add(asset.id);
        final session = page.session;
        if (session != null && session.isDirty && !session.isClosed) {
          final saved = await session.save(cancel: cancel);
          if (saved case Err(:final error)) {
            failed[i] = error;
          }
        } else {
          await session?.discard();
        }
      } else {
        final added = await _addBaked(entry.id, page, ordinal, cancel: cancel);
        switch (added) {
          case Ok(:final value):
            order.add(value.id);
            ordinal++;
          case Err(:final error):
            failed[i] = error;
        }
      }
      progress?.call(i + 1, total);
    }
    // A document's pages take the editor's order; an ID's sides are
    // placed by their roles, a single image has nothing to order.
    if (specFor(entry.type).ordinalIsMeaningful) {
      final reload = await entries.findEntry(entry.id);
      if (reload case Ok(:final value)) {
        final current = [
          for (final a in value.liveAssets)
            if (a.role == AssetRole.page) a.id,
        ];
        final wanted = [
          for (final id in order)
            if (current.contains(id)) id,
        ];
        if (wanted.length == current.length && !_sameOrder(wanted, current)) {
          final reordered = await entries.reorderPages(
            entry.id,
            wanted,
            hlc: context.nextHlc(),
            now: context.now(),
          );
          if (reordered case Err(:final error)) {
            return Err(error);
          }
        }
      }
    }
    final saved = await entries.findEntry(entry.id);
    return saved.map((e) => EditorSaved(entry: e, failed: failed));
  });

  /// Closes every session and purges every capture that was never saved.
  Future<void> discard(List<EditorPage> pages) async {
    for (final page in pages) {
      await page.session?.discard();
      page.session = null;
      final capture = page.capture;
      if (capture != null) {
        await blobStore.purge(capture.blob.id);
      }
    }
  }

  // ── Internals ──────────────────────────────────────────────────────────

  static bool _sameOrder(List<AssetId> a, List<AssetId> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) {
        return false;
      }
    }
    return true;
  }

  static int _nextOrdinal(VaultEntry entry) {
    var next = 0;
    for (final asset in entry.liveAssets) {
      if (asset.ordinal >= next) {
        next = asset.ordinal + 1;
      }
    }
    return next;
  }

  Future<Result<Asset, VaultFailure>> _addBaked(
    EntryId entryId,
    EditorPage page,
    int ordinal, {
    AssetRole? role,
    CancellationToken? cancel,
  }) async {
    final as = role ?? page.role;
    final baked = await _bake(page, cancel: cancel);
    return baked.asyncFlatMap((imported) async {
      final added = await entries.addAsset(
        importer.describe(
          imported,
          entryId: entryId,
          role: as,
          ordinal: as == AssetRole.page ? ordinal : 0,
        ),
      );
      if (added.isErr) {
        await blobStore.purge(imported.blob.id);
      }
      return added;
    });
  }

  /// The capture with its pending ops applied at full resolution, the raw
  /// shot and the session's scratch purged. No ops: the capture as is.
  Future<Result<ImportedBlob, VaultFailure>> _bake(
    EditorPage page, {
    CancellationToken? cancel,
  }) async {
    final capture = page.capture!;
    final session = page.session;
    final ops = session == null || session.isClosed
        ? const <ImageOp>[]
        : session.ops;
    await session?.discard();
    page.session = null;
    if (ops.isEmpty) {
      return Ok(capture);
    }
    final opened = await blobStore.openRead(capture.blob.id);
    return opened.asyncFlatMap((handle) async {
      final applied = await images.apply(handle, ops: ops, cancel: cancel);
      return applied.asyncMap((image) async {
        await blobStore.purge(capture.blob.id);
        return ImportedBlob(
          blob: image.blobRef,
          info: ImageInfo(
            width: image.meta.width,
            height: image.meta.height,
            mime: image.meta.mime,
          ),
        );
      });
    });
  }
}
