/// A person's face: their folder photo in a circle; without one, the
/// newest photo filed under them (a passport photo, usually); failing
/// both, their initials on a soft tint picked from the name, so two people
/// never look alike.
library;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/thumbnail_image.dart';
import '../../l10n/l10n.dart';

/// Per person, the cover of the newest photo filed under them — the face
/// shown for someone with no photo of their own.
Map<FolderId, VersionId> facesFor(List<VaultEntrySummary> entries) {
  final newest = <FolderId, VaultEntrySummary>{};
  for (final e in entries) {
    final folder = e.folderId;
    if (folder == null ||
        e.type != EntryType.photo ||
        e.coverVersionId == null) {
      continue;
    }
    final seen = newest[folder];
    if (seen == null || e.updatedAt.isAfter(seen.updatedAt)) {
      newest[folder] = e;
    }
  }
  return {
    for (final MapEntry(:key, :value) in newest.entries)
      key: value.coverVersionId!,
  };
}

/// The hero tag a person's avatar flies under between screens.
String personHeroTag(FolderId id) => 'person-$id';

class PersonAvatar extends StatelessWidget {
  const PersonAvatar({
    required this.folder,
    this.size = 56,
    this.fallback,
    super.key,
  });

  final Folder folder;
  final double size;

  /// A photo entry's cover to show when the person has no photo of
  /// their own.
  final VersionId? fallback;

  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = [
      for (final part in parts.take(2)) String.fromCharCode(part.runes.first),
    ];
    return letters.join().toUpperCase();
  }

  /// A colour of the person's own, picked from the name: a soft pastel
  /// that ink reads on.
  static Color colorFor(String name) => HSLColor.fromAHSL(
    1,
    (name.hashCode % 360).abs().toDouble(),
    0.62,
    0.82,
  ).toColor();

  @override
  Widget build(BuildContext context) {
    final photo = folder.photo;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colorFor(folder.name),
        border: Border.all(color: DokkiColors.cream, width: size / 24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: size / 6,
            offset: Offset(0, size / 20),
          ),
        ],
      ),
      alignment: Alignment.center,
      // A picture is cut to the circle inside the ring: cut to the outer
      // one, its straight sides would show on top of the ring.
      child: photo != null
          ? ClipOval(
              child: Image.memory(
                photo,
                width: size,
                height: size,
                fit: BoxFit.cover,
                gaplessPlayback: true,
              ),
            )
          : fallback != null
          ? ClipOval(
              child: SizedBox.square(
                dimension: size,
                child: ThumbnailImage(
                  versionId: fallback!,
                  size: size > 48 ? ThumbnailSizeClass.m : ThumbnailSizeClass.s,
                  type: EntryType.photo,
                ),
              ),
            )
          : Text(
              initials(folder.name),
              style: TextStyle(
                fontSize: size * 0.36,
                fontWeight: FontWeight.w600,
                color: DokkiColors.ink,
              ),
            ),
    );
  }
}

/// "Mother · born 12 Apr 1962" — whatever is known, in the app's
/// language; `null` when neither is.
String? personDetails(BuildContext context, Folder folder) {
  final l = context.l10n;
  final parts = <String>[
    if (folder.relation case final relation?) relation,
    if (folder.birthDate case final date?)
      if (DateTime.tryParse(date) case final parsed?)
        l.folderBorn(
          DateFormat.yMMMd(
            Localizations.localeOf(context).toLanguageTag(),
          ).format(parsed),
        ),
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}
