/// The name a new entry is saved under: "Untitled photo", "Untitled photo
/// 2"… — numbered past the titles the vault already holds.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../l10n/l10n.dart';

/// If the list cannot be read, the plain name still beats none.
Future<String> untitledTitleFor(
  WidgetRef ref,
  AppLocalizations l,
  EntryType type,
) async {
  final base = l.untitledEntry(type.name);
  final listed = await ref.read(appGraphProvider).queries.watchEntries().first;
  final titles = listed.okOrNull?.map((e) => e.title) ?? const <String?>[];
  return nextUntitledTitle(base, titles);
}
