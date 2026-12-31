/// What is printed on the papers, for the screens that show them
/// (2026-12-28): read on this phone when a screen asks, and gone when the
/// vault locks. It is written down nowhere.
library;

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/clipboard.dart';

/// What page [VersionId] says. It takes a second or two, once: kept while
/// the vault is open, like the page's preview. Watch it only while the
/// vault is, or the lock could not let go of it.
final paperTextProvider = FutureProvider.autoDispose
    .family<PaperText, VersionId>((ref, id) async {
      final read = ref.watch(appGraphProvider).readPaper;
      final cancel = CancellationToken();
      ref.onDispose(cancel.cancel);
      KeepAliveLink? keep;
      ref.listen<bool>(vaultOpenProvider, (_, open) {
        if (!open) {
          keep?.close();
        }
      });
      final text = await read.page(id, cancel: cancel);
      if (cancel.isCancelled) {
        // The page was turned, or the vault locked: nobody waits for it.
        return PaperText.empty;
      }
      return text.fold((text) {
        keep = ref.keepAlive();
        return text;
      }, (failure) => throw VaultFailureException(failure));
    });

/// Puts [text] on the clipboard, on its way into a form.
Future<void> copyForForm(WidgetRef ref, String text) {
  unawaited(HapticFeedback.selectionClick());
  return ref
      .read(appBootProvider)
      .clipboard
      .copy(text, clearAfter: ClipboardFuse.forForms);
}
