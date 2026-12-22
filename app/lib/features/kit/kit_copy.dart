/// Words for the form kit.
library;

import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../l10n/l10n.dart';

extension KitSlotCopy on KitSlot {
  /// "10th marksheet".
  String label(AppLocalizations l) => l.kitSlotName(name);

  /// "10th": what fits on a bar.
  String shortLabel(AppLocalizations l) => l.kitSlotShort(name);

  /// How to get a good one, while the place is empty.
  String tip(AppLocalizations l) => l.kitSlotTip(name);
}

extension FormSizeCopy on FormSize {
  /// "20–50 KB", or "Up to 20 KB" for a form that names no minimum.
  String limitLabel(AppLocalizations l) =>
      minKB == 0 ? l.kitUpTo(KitSize.kbLabel(maxKB)) : sizeLabel;
}

extension KitSizeCopy on KitSize {
  /// "Photo for most forms", "A4 PDF".
  String label(AppLocalizations l) => switch (format) {
    KitFormat.image => l.formSizeName(form!.id),
    KitFormat.pdf => l.exportQuickPdf,
    KitFormat.images => l.kitSizeImages,
  };

  /// "3.5 × 4.5 cm", or what kind of file it is.
  String shape(AppLocalizations l) => switch (format) {
    KitFormat.image => form!.shapeLabel,
    KitFormat.pdf => l.exportQuickPdf,
    KitFormat.images => l.kitSizeImagesShort,
  };

  /// "20–50 KB", "Up to 300 KB".
  String limitLabel(AppLocalizations l) =>
      form?.limitLabel(l) ?? l.kitUpTo(KitSize.kbLabel(maxKB));
}

/// What an item is called: its own name, or "Untitled photo".
String titleOf(AppLocalizations l, VaultEntrySummary entry) =>
    entry.title?.isNotEmpty ?? false
    ? entry.title!
    : l.entryUntitled(entry.type.name);
