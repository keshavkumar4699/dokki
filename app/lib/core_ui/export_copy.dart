/// Export outcomes → user-facing copy (§11.2): warnings "do real work" —
/// the UI must say honestly what the engine produced.
library;

import 'package:vault_app_core/vault_app_core.dart' show PrintSize;
import 'package:vault_domain/vault_domain.dart';

import '../l10n/l10n.dart';

/// One line per warning, exhaustive so a new warning is a compile error.
String describeExportWarning(AppLocalizations l, ExportWarning warning) =>
    switch (warning) {
      ExportWarning.targetSizeMissed => l.warnTargetSizeMissed,
      ExportWarning.qualityFloorReached => l.warnQualityFloorReached,
      ExportWarning.upscaledBeyondSource => l.warnUpscaledBeyondSource,
      ExportWarning.sourceEvicted => l.warnSourceEvicted,
      ExportWarning.aspectRatioAdjusted => l.warnAspectRatioAdjusted,
      ExportWarning.sourceChanged => l.warnSourceChanged,
      ExportWarning.suboptimalDpi => l.warnSuboptimalDpi,
      ExportWarning.dimensionsReducedForSize => l.warnDimensionsReducedForSize,
      ExportWarning.belowMinimumSize => l.warnBelowMinimumSize,
      ExportWarning.paddedToMinimumSize => l.warnPaddedToMinimumSize,
    };

/// What a history row was for, from the denormalised columns alone:
/// the preset is not stored, but its shape is.
String describeExportPurpose(AppLocalizations l, ExportRecordSummary record) {
  final format = OutputFormat.fromDbValue(record.format);
  if (format == OutputFormat.pdf) {
    final paper = l.exportPaperName(record.paperSize ?? 'A4');
    final layout = LayoutMode.fromDbValue(record.layout ?? '');
    return l.exportPurposePdf(layout?.name ?? 'single', paper);
  }
  if (format == OutputFormat.png) {
    return l.exportPurposeLossless;
  }
  if (record.targetBytes != null) {
    return l.exportPurposeEmail(formatBytes(record.targetBytes!));
  }
  // A form's size: "Up to 50 KB", as on Home.
  if (record.maxBytes != null) {
    return l.kitUpTo(formatBytes(record.maxBytes!));
  }
  return l.presetFullQuality;
}

/// `kept for 6 more days`, `kept until tomorrow`, `kept until today`.
String describeKept(AppLocalizations l, DateTime? expiresAt, DateTime now) {
  if (expiresAt == null) {
    return '';
  }
  // Rounded up: a file kept "for 7 days" says 7 on the day it was made.
  final days = (expiresAt.difference(now).inHours + 23) ~/ 24;
  if (days <= 0) {
    return l.exportKeptUntilToday;
  }
  return days == 1 ? l.exportKeptUntilTomorrow : l.exportKeptForDays(days);
}

/// A print size's name in the current language ("Passport 35 × 45").
String describePrintSize(AppLocalizations l, PrintSize size) {
  final name = l.printSizeName(size.id);
  return name.isEmpty ? size.label : name;
}

/// Format names are the same in every language.
String formatLabel(OutputFormat format) => switch (format) {
  OutputFormat.jpeg => 'JPG',
  OutputFormat.png => 'PNG',
  OutputFormat.webp => 'WebP',
  OutputFormat.pdf => 'PDF',
};

/// `184 KB`, `2.4 MB`. Unit symbols are international, so not translated.
String formatBytes(int bytes) {
  if (bytes < 1024) {
    return '$bytes B';
  }
  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).round()} KB';
  }
  if (bytes < 1024 * 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
}
