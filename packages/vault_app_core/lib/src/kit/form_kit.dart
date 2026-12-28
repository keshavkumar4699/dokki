/// The form kit (2026-12-22): the seven things an application form asks
/// for, which of the vault's items each one is, and the size it leaves in.
///
/// This is what dokki is opened for. People filling an exam, bank or
/// government form need the same few files again and again — a passport
/// photo, a signature, the left thumb, an ID, the 10th and 12th
/// marksheets, a certificate — each at a size the form dictates.
///
/// Which item is which, only the user says (2026-12-28): the newest
/// passport photo in the vault may be anybody's. An item is in the kit
/// because it was scanned for it or chosen for it ([KitMark]) — never
/// because of its kind, its name or its age.
library;

import 'dart:convert';

import 'package:vault_domain/vault_domain.dart';

import '../exporting/form_sizes.dart';

/// One place in the kit, in the order forms ask.
enum KitSlot {
  photo(EntryType.photo),
  signature(EntryType.signature),
  thumb(EntryType.thumbprint),
  id(EntryType.id),
  marks10(EntryType.document, tag: '10th'),
  marks12(EntryType.document, tag: '12th'),
  certificate(EntryType.document, tag: 'certificate');

  const KitSlot(this.type, {this.tag});

  /// What an item added for this place is saved as.
  final EntryType type;

  /// What tells one document from another, whatever the app's language or
  /// the name the user gave it.
  final String? tag;

  List<String> get tags => tag == null ? const [] : [tag!];

  /// The place [entry] would suit, if any: what to offer it for, and the
  /// size it leaves in. A guess, never a choice — nothing is put into the
  /// kit by it. The type settles most; a document is told by its tag, or
  /// by a name that says it plainly. A signature or thumb impression that
  /// was added as a photo is told by its name. One the user did put in a
  /// place suits that one, whatever it looks like.
  static KitSlot? of(VaultEntrySummary entry) =>
      ofItem(entry.type, entry.title, entry.tags);

  /// [of], for an item that is not a list row.
  static KitSlot? ofItem(EntryType type, String? name, List<String> tags) {
    for (final mark in tags.map(KitMark.parse).nonNulls) {
      return mark.slot;
    }
    final title = name?.toLowerCase() ?? '';
    return switch (type) {
      EntryType.photo =>
        _signature.hasMatch(title)
            ? signature
            : _thumb.hasMatch(title)
            ? thumb
            : photo,
      EntryType.signature => signature,
      EntryType.thumbprint => thumb,
      EntryType.id => id,
      EntryType.document => _documentSlot(title, tags),
    };
  }

  static KitSlot? _documentSlot(String title, List<String> tags) {
    for (final slot in const [marks10, marks12, certificate]) {
      if (tags.contains(slot.tag)) {
        return slot;
      }
    }
    return _tenth.hasMatch(title)
        ? marks10
        : _twelfth.hasMatch(title)
        ? marks12
        : _certificate.hasMatch(title)
        ? certificate
        : null;
  }

  static final _signature = RegExp(r'\b(sign|signature)\b');
  static final _thumb = RegExp(r'\bthumb');
  static final _tenth = RegExp(r'\b(10th|class 10|matric)');
  static final _twelfth = RegExp(r'\b(12th|class 12|intermediate)');
  static final _certificate = RegExp(r'\b(certificate|degree|diploma)\b');
}

/// "This is the one": the user put an item in a place of a kit.
///
/// Kept among the item's own tags, so the choice is sealed, backed up and
/// restored with the item and needs no table of its own. Never shown as a
/// tag ([visibleTags]).
final class KitMark {
  const KitMark({
    required this.slot,
    required this.at,
    this.person,
    this.folder,
  });

  final KitSlot slot;

  /// When it was chosen. The latest choice for a place holds, so two
  /// phones that chose while apart end up with the same one.
  final DateTime at;

  /// Whose kit: a person's, or the user's own for `null`.
  final FolderId? person;

  /// Whose the item was then. Once it is moved to somebody else the
  /// choice no longer counts: it is their paper now.
  final FolderId? folder;

  static const _prefix = 'dokki:kit:';

  String get tag =>
      '$_prefix${slot.name}:${at.millisecondsSinceEpoch}'
      ':${person ?? ''}:${folder ?? ''}';

  /// `null` for a tag of the user's, or one a later dokki wrote.
  static KitMark? parse(String tag) {
    if (!isMark(tag)) {
      return null;
    }
    final parts = tag.substring(_prefix.length).split(':');
    if (parts.length != 4) {
      return null;
    }
    final [name, time, person, folder] = parts;
    final slot = KitSlot.values.where((slot) => slot.name == name).firstOrNull;
    final at = int.tryParse(time);
    if (slot == null || at == null) {
      return null;
    }
    return KitMark(
      slot: slot,
      at: DateTime.fromMillisecondsSinceEpoch(at, isUtc: true),
      person: person.isEmpty ? null : person,
      folder: folder.isEmpty ? null : folder,
    );
  }

  static bool isMark(String tag) => tag.startsWith(_prefix);
}

/// [tags] as the user knows them: without dokki's own marks.
List<String> visibleTags(Iterable<String> tags) => [
  for (final tag in tags)
    if (!KitMark.isMark(tag)) tag,
];

/// Whose papers are in [folder]: that person's, or the user's (`null`) for
/// one of their [own] folders and for none at all.
FolderId? ownerOf(FolderId? folder, Set<FolderId> own) =>
    own.contains(folder) ? null : folder;

/// What the vault has for one place in a kit, for the user to choose from.
typedef KitOffer = ({
  /// The kind of thing the place is for, the likeliest first.
  List<VaultEntrySummary> suiting,

  /// Everything else: nobody but the user knows what is on a picture.
  List<VaultEntrySummary> others,
});

/// Which of the vault's items are in one person's kit.
final class FormKit {
  const FormKit(this.items);

  /// The kit of [person] — the user's own for `null` — out of [entries].
  factory FormKit.of(
    Iterable<VaultEntrySummary> entries, {
    FolderId? person,
    Set<FolderId> own = const {},
  }) => everyones(entries, own: own)[ownerOf(person, own)] ?? empty;

  /// Everybody's kit that has something in it — the user's own under
  /// `null` — out of [entries]: what the user put there, and nothing else.
  /// [own] are the folders that are the user's; what is in one of them, or
  /// in none, is theirs.
  static Map<FolderId?, FormKit> everyones(
    Iterable<VaultEntrySummary> entries, {
    Set<FolderId> own = const {},
  }) {
    final kits = <FolderId?, Map<KitSlot, VaultEntrySummary>>{};
    final chosen = <(FolderId?, KitSlot), DateTime>{};
    for (final entry in entries) {
      final holder = ownerOf(entry.folderId, own);
      for (final mark in entry.tags.map(KitMark.parse).nonNulls) {
        final whose = ownerOf(mark.person, own);
        // Moved to somebody else since — and not to the one whose kit it
        // is in.
        if (holder != ownerOf(mark.folder, own) && holder != whose) {
          continue;
        }
        final kit = kits[whose] ??= {};
        final before = chosen[(whose, mark.slot)];
        final later = before == null ? 1 : mark.at.compareTo(before);
        if (later > 0 ||
            // Chosen in the same instant on two phones: both must agree.
            later == 0 && entry.id.compareTo(kit[mark.slot]!.id) > 0) {
          chosen[(whose, mark.slot)] = mark.at;
          kit[mark.slot] = entry;
        }
      }
    }
    return kits.map((whose, items) => MapEntry(whose, FormKit(items)));
  }

  static const empty = FormKit({});

  /// What of [entries] could go in [slot] of [person]'s kit. What is that
  /// person's comes before what is somebody else's, and the newest first;
  /// the order is all dokki has to say about it.
  static KitOffer offerFor(
    KitSlot slot,
    Iterable<VaultEntrySummary> entries, {
    FolderId? person,
    Set<FolderId> own = const {},
  }) {
    final whose = ownerOf(person, own);
    int rank(VaultEntrySummary entry) {
      final suits = KitSlot.of(entry);
      return suits == slot
          ? 0
          : switch (slot) {
              // A document that does not say which one it is.
              KitSlot.id ||
              KitSlot.marks10 ||
              KitSlot.marks12 ||
              KitSlot.certificate
                  when entry.type == EntryType.document && suits == null =>
                1,
              _ => 2,
            };
    }

    final all =
        [
          for (final entry in entries)
            (
              entry: entry,
              rank: rank(entry),
              theirs: ownerOf(entry.folderId, own) == whose,
            ),
        ]..sort((a, b) {
          if (a.rank != b.rank) {
            return a.rank.compareTo(b.rank);
          }
          if (a.theirs != b.theirs) {
            return a.theirs ? -1 : 1;
          }
          final newer = b.entry.updatedAt.compareTo(a.entry.updatedAt);
          return newer != 0 ? newer : a.entry.id.compareTo(b.entry.id);
        });
    return (
      suiting: [
        for (final (:entry, :rank, theirs: _) in all)
          if (rank < 2) entry,
      ],
      others: [
        for (final (:entry, :rank, theirs: _) in all)
          if (rank == 2) entry,
      ],
    );
  }

  final Map<KitSlot, VaultEntrySummary> items;

  VaultEntrySummary? operator [](KitSlot slot) => items[slot];

  int get ready => items.length;
  int get total => KitSlot.values.length;
  bool get isComplete => ready == total;

  /// The first place still empty, in the order forms ask.
  KitSlot? get next => nextAfter(null);

  /// The first empty place other than [slot], which is being filled.
  KitSlot? nextAfter(KitSlot? slot) => KitSlot.values
      .where((other) => other != slot && !items.containsKey(other))
      .firstOrNull;

  /// The places [id] is in.
  Iterable<KitSlot> placesOf(EntryId id) => [
    for (final slot in KitSlot.values)
      if (items[slot]?.id == id) slot,
  ];
}

/// How a kit item leaves the vault.
enum KitFormat {
  /// One picture at an exact size: photo, signature, thumb impression.
  image,

  /// Everything on A4: an ID's two sides on one page, a document's pages.
  pdf,

  /// Each side or page as a JPG of its own.
  images,
}

/// The size a kit item leaves in: a picture's exact shape, or a file's
/// limit. Immutable; the choice is remembered per place ([KitSizes]).
final class KitSize {
  const KitSize.image(FormSize this.form)
    : format = KitFormat.image,
      _maxKB = 0;

  /// An A4 PDF of at most [maxKB].
  const KitSize.pdf(int maxKB)
    : format = KitFormat.pdf,
      form = null,
      _maxKB = maxKB;

  /// A JPG of at most [maxKB] for every side or page.
  const KitSize.images(int maxKB)
    : format = KitFormat.images,
      form = null,
      _maxKB = maxKB;

  final KitFormat format;

  /// The exact picture, for [KitFormat.image] only.
  final FormSize? form;
  final int _maxKB;

  int get maxKB => form?.maxKB ?? _maxKB;

  /// What a place starts with.
  static KitSize defaultFor(KitSlot slot) => choicesFor(slot).first;

  /// The usual choices for [slot], the commonest first.
  static List<KitSize> choicesFor(KitSlot slot) => switch (slot) {
    KitSlot.photo || KitSlot.signature || KitSlot.thumb => [
      for (final size in formSizesFor(slot.type)) KitSize.image(size),
    ],
    // PAN takes 300 KB a page and most portals take more.
    KitSlot.id => const [KitSize.pdf(300), KitSize.images(100)],
    KitSlot.marks10 ||
    KitSlot.marks12 ||
    KitSlot.certificate => const [KitSize.pdf(300), KitSize.images(200)],
  };

  /// The stops of the size slider, in KB.
  List<int> get steps => format == KitFormat.image ? _imageSteps : _fileSteps;

  static const _imageSteps = [
    5, 10, 15, 20, 30, 40, 50, 80, 100, 150, 200, 300, 500, //
  ];
  static const _fileSteps = [50, 100, 200, 300, 500, 1024, 2048, 5120];

  /// Where [maxKB] sits among [steps] (the nearest one).
  int get step {
    final all = steps;
    var best = 0;
    for (var i = 1; i < all.length; i++) {
      if ((all[i] - maxKB).abs() < (all[best] - maxKB).abs()) {
        best = i;
      }
    }
    return best;
  }

  KitSize withMaxKB(int kb) => switch (format) {
    KitFormat.image => KitSize.image(form!.withMaxKB(kb)),
    KitFormat.pdf => KitSize.pdf(kb),
    KitFormat.images => KitSize.images(kb),
  };

  /// `50 KB`, `2 MB`.
  static String kbLabel(int kb) =>
      kb >= 1024 ? '${(kb / 1024).round()} MB' : '$kb KB';

  String encode() {
    final form = this.form;
    return jsonEncode({
      'format': format.name,
      'max': maxKB,
      if (form != null) ...{
        'id': form.id,
        'w': form.widthPx,
        'h': form.heightPx,
        'min': form.minKB,
        if (form.widthCm != null) 'wcm': form.widthCm,
        if (form.heightCm != null) 'hcm': form.heightCm,
        'fit': form.fit.name,
      },
    });
  }

  /// `null` for anything this build cannot read: the default stands.
  static KitSize? decode(String? text) {
    if (text == null) {
      return null;
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(text);
    } on FormatException {
      return null;
    }
    return switch (decoded) {
      {
        'format': 'image',
        'max': final int max,
        'id': final String id,
        'w': final int w,
        'h': final int h,
        'min': final int min,
      }
          when w > 0 && h > 0 && max > 0 =>
        KitSize.image(
          FormSize(
            id: id,
            widthPx: w,
            heightPx: h,
            minKB: min,
            maxKB: max,
            widthCm: (decoded['wcm'] as num?)?.toDouble(),
            heightCm: (decoded['hcm'] as num?)?.toDouble(),
            fit: decoded['fit'] == FitMode.cover.name
                ? FitMode.cover
                : FitMode.pad,
          ),
        ),
      {'format': 'pdf', 'max': final int max} when max > 0 => KitSize.pdf(max),
      {'format': 'images', 'max': final int max} when max > 0 => KitSize.images(
        max,
      ),
      _ => null,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is KitSize &&
      other.format == format &&
      other.form == form &&
      other._maxKB == _maxKB;

  @override
  int get hashCode => Object.hash(format, form, _maxKB);
}

/// The sizes picked on this phone, one per place in the kit.
final class KitSizes {
  const KitSizes({required this.choices});

  final DeviceChoicesRepository choices;

  static String _key(KitSlot slot) => 'kit.size.${slot.name}';

  /// Every place's size: the one picked last, or the usual one.
  Future<Map<KitSlot, KitSize>> load() async {
    final saved = (await choices.loadChoices()).okOrNull ?? const {};
    return {
      for (final slot in KitSlot.values)
        slot: KitSize.decode(saved[_key(slot)]) ?? KitSize.defaultFor(slot),
    };
  }

  Future<Result<void, VaultFailure>> choose(KitSlot slot, KitSize size) =>
      choices.saveChoice(
        _key(slot),
        size == KitSize.defaultFor(slot) ? null : size.encode(),
      );
}
