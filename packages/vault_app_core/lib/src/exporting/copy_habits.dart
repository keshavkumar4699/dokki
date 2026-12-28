/// How the user marks their copies (2026-12-28), kept on this phone so that
/// it is asked once: the full name that goes under a signature, whose
/// signature that is, what a copy was for last, the size of a file of
/// several papers.
library;

import 'dart:convert';

import 'package:vault_domain/vault_domain.dart';

import '../kit/form_kit.dart';

/// The lines under a signature.
enum StampLine { words, name, date }

final class CopyHabits {
  const CopyHabits({
    this.size = usualSize,
    this.purpose,
    this.words,
    this.without = const {},
    this.names = const {},
    this.signatures = const {},
  });

  /// What a file of several papers leaves as.
  final KitSize size;

  /// Portals take 1 to 10 MB for papers in one file.
  static const usualSize = KitSize.pdf(2048);

  /// The usual choices, the commonest first.
  static const sizes = [usualSize, KitSize.pdf(500), KitSize.images(200)];

  /// What the last copy was for, as it was written on it.
  final String? purpose;

  /// What stands under a signature instead of "Self attested".
  final String? words;

  /// The lines the user does not want.
  final Set<StampLine> without;

  /// The name as it goes on papers, by person ([keyOf]).
  final Map<String, String> names;

  /// The signature chosen for each person's papers, by person.
  final Map<String, EntryId> signatures;

  /// The user themselves for `null`.
  static String keyOf(FolderId? person) => person ?? 'me';

  CopyHabits copyWith({
    KitSize? size,
    String? purpose,
    String? words,
    Set<StampLine>? without,
    Map<String, String>? names,
    Map<String, EntryId>? signatures,
  }) => CopyHabits(
    size: size ?? this.size,
    purpose: purpose ?? this.purpose,
    words: words ?? this.words,
    without: without ?? this.without,
    names: names ?? this.names,
    signatures: signatures ?? this.signatures,
  );

  String encode() => jsonEncode({
    if (size != usualSize) 'size': size.encode(),
    'purpose': ?purpose,
    'words': ?words,
    if (without.isNotEmpty) 'without': [for (final line in without) line.name],
    if (names.isNotEmpty) 'names': names,
    if (signatures.isNotEmpty) 'signatures': signatures,
  });

  /// What cannot be read is as if it was never chosen.
  static CopyHabits decode(String? text) {
    final Object? decoded;
    try {
      decoded = text == null ? null : jsonDecode(text);
    } on FormatException {
      return const CopyHabits();
    }
    if (decoded is! Map<String, Object?>) {
      return const CopyHabits();
    }
    Map<String, String> words(Object? map) => {
      if (map is Map<String, Object?>)
        for (final MapEntry(:key, :value) in map.entries)
          if (value is String) key: value,
    };
    return CopyHabits(
      size: switch (decoded['size']) {
        final String size => KitSize.decode(size) ?? usualSize,
        _ => usualSize,
      },
      purpose: switch (decoded['purpose']) {
        final String purpose => purpose,
        _ => null,
      },
      words: switch (decoded['words']) {
        final String words => words,
        _ => null,
      },
      without: {
        for (final line in StampLine.values)
          if (decoded['without'] case final List<Object?> off
              when off.contains(line.name))
            line,
      },
      names: words(decoded['names']),
      signatures: words(decoded['signatures']),
    );
  }
}

/// Keeps [CopyHabits] on this phone.
final class CopyMemory {
  const CopyMemory({required this.choices});

  final DeviceChoicesRepository choices;

  static const _key = 'copies';

  Future<CopyHabits> load() async {
    final saved = (await choices.loadChoices()).okOrNull ?? const {};
    return CopyHabits.decode(saved[_key]);
  }

  Future<Result<void, VaultFailure>> keep(CopyHabits habits) =>
      choices.saveChoice(_key, habits.encode());
}
