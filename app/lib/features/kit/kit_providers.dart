/// The form kit as the screens read it: whose items fill it, and the size
/// picked for each place.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../l10n/l10n.dart';

/// "Me", in every language dokki speaks: a relation is kept as the words
/// it was picked in, and the app's language may have changed since.
final Set<String> _selfWords = {
  for (final locale in appSupportedLocales)
    lookupAppLocalizations(locale).personRelationName('self').toLowerCase(),
  'me',
  'self',
  'myself',
};

/// Whether [folder] is the user's own.
bool isOwnFolder(Folder folder) =>
    _selfWords.contains(folder.relation?.trim().toLowerCase());

/// The user's own folder, if they made one.
final ownFolderProvider = Provider<Folder?>((ref) {
  final folders = ref.watch(foldersProvider).valueOrNull ?? const <Folder>[];
  return folders.where(isOwnFolder).firstOrNull;
});

/// The user's own kit: what is in no one's folder, or in theirs.
final ownKitProvider = Provider<FormKit>((ref) {
  final entries =
      ref.watch(entriesProvider(null)).valueOrNull ??
      const <VaultEntrySummary>[];
  final folders = ref.watch(foldersProvider).valueOrNull ?? const <Folder>[];
  final own = {
    for (final folder in folders)
      if (isOwnFolder(folder)) folder.id,
  };
  return FormKit.of([
    for (final entry in entries)
      if (entry.folderId == null || own.contains(entry.folderId)) entry,
  ]);
});

/// One person's kit.
final personKitProvider = Provider.family<FormKit, FolderId>((ref, id) {
  final entries =
      ref.watch(entriesProvider(null)).valueOrNull ??
      const <VaultEntrySummary>[];
  return FormKit.of(entries.where((e) => e.folderId == id));
});

/// The place whose card is in front on Home. For this run only: dokki
/// opens on the photo.
final kitFrontProvider = StateProvider<KitSlot>((_) => KitSlot.photo);

/// The size picked for each place, remembered on this phone.
final kitSizesProvider =
    AsyncNotifierProvider<KitSizeChoices, Map<KitSlot, KitSize>>(
      KitSizeChoices.new,
    );

final class KitSizeChoices extends AsyncNotifier<Map<KitSlot, KitSize>> {
  @override
  Future<Map<KitSlot, KitSize>> build() =>
      ref.watch(appGraphProvider).kitSizes.load();

  /// Shows [size] without keeping it: the slider is still moving.
  void show(KitSlot slot, KitSize size) =>
      state = AsyncData({...?state.valueOrNull, slot: size});

  /// Shows [size] and remembers it. If the phone refuses to write it, it
  /// still holds until dokki is closed.
  Future<void> choose(KitSlot slot, KitSize size) async {
    show(slot, size);
    await ref.read(appGraphProvider).kitSizes.choose(slot, size);
  }
}

extension KitSizeReader on WidgetRef {
  /// The size [slot] leaves in; rebuilds when it changes.
  KitSize watchKitSize(KitSlot slot) =>
      watch(kitSizesProvider.select((sizes) => sizes.valueOrNull?[slot])) ??
      KitSize.defaultFor(slot);

  KitSize readKitSize(KitSlot slot) =>
      read(kitSizesProvider).valueOrNull?[slot] ?? KitSize.defaultFor(slot);
}

/// The place whose size an item uses: its own, or — for a document that is
/// no part of the kit — the certificates', since forms take both alike.
KitSlot sizeSlotOf(EntryType type, String? title, List<String> tags) =>
    KitSlot.ofItem(type, title, tags) ?? KitSlot.certificate;
