/// The form kits as the screens read them: what the user put in each, and
/// the size picked for each place.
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

/// The folders that are the user's own.
final ownFoldersProvider = Provider<Set<FolderId>>((ref) {
  final folders = ref.watch(foldersProvider).valueOrNull ?? const <Folder>[];
  return {
    for (final folder in folders)
      if (isOwnFolder(folder)) folder.id,
  };
});

/// Everybody's kit that has something in it; the user's own under `null`.
final kitsProvider = Provider<Map<FolderId?, FormKit>>(
  (ref) => FormKit.everyones(
    ref.watch(entriesProvider(null)).valueOrNull ?? const [],
    own: ref.watch(ownFoldersProvider),
  ),
);

/// One person's kit; the user's own for `null` and for their own folder.
final kitProvider = Provider.family<FormKit, FolderId?>(
  (ref, person) =>
      ref.watch(kitsProvider)[ownerOf(person, ref.watch(ownFoldersProvider))] ??
      FormKit.empty,
);

/// What of the vault could go in one place of one person's kit, for the
/// user to choose from.
final kitOfferProvider = Provider.autoDispose
    .family<KitOffer, (KitSlot, FolderId?)>(
      (ref, place) => FormKit.offerFor(
        place.$1,
        ref.watch(entriesProvider(null)).valueOrNull ?? const [],
        person: place.$2,
        own: ref.watch(ownFoldersProvider),
      ),
    );

/// The passport photo in each person's kit: the face shown for someone
/// with no picture of their own on their page. Only ever one the user put
/// there: the newest photo filed under somebody may show anyone.
final facesProvider = Provider<Map<FolderId, VersionId>>((ref) {
  final folders = ref.watch(foldersProvider).valueOrNull ?? const <Folder>[];
  return {
    for (final folder in folders)
      folder.id: ?ref
          .watch(kitProvider(folder.id))[KitSlot.photo]
          ?.coverVersionId,
  };
});

/// Which filled places have had their sound: a kit is on several screens,
/// and the same place fills on each of them as it comes into view.
final kitCheersProvider = Provider<KitCheers>((_) => KitCheers());

final class KitCheers {
  final Set<(KitSlot, EntryId)> _heard = {};

  /// Whether this is the first anyone sees of [place] being filled.
  bool isNews((KitSlot, EntryId) place) => _heard.add(place);
}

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

/// The place whose size an item uses: the one it is in or would suit, or —
/// for any other document — the certificates', since forms take both alike.
KitSlot sizeSlotOf(EntryType type, String? title, List<String> tags) =>
    KitSlot.ofItem(type, title, tags) ?? KitSlot.certificate;
