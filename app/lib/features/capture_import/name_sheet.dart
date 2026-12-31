/// "What is this?" — asked of every new item before it is saved
/// (2026-12-22), because the answer is also the file's name when it is
/// shared or downloaded. A name says what kind of thing it is; it never
/// puts anything in the form kit.
///
/// The names nearly everyone gives are one tap each, and the tap saves
/// the item too. Anything else is typed. Where the paper itself says which
/// it is, that name comes first and stands out (2026-12-28); tapping it is
/// still the user's to do.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/insets.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/item_cover.dart';
import '../../l10n/l10n.dart';
import '../folders/person_avatar.dart' show firstNameOf;

/// What the user called it, and what that says it is.
final class NamedItem {
  const NamedItem(this.title, this.type, {this.tags = const []});

  final String title;
  final EntryType type;
  final List<String> tags;
}

/// A name most people would give.
enum NameIdea {
  passportPhoto(EntryType.photo, KitSlot.photo),
  signature(EntryType.signature, KitSlot.signature),
  leftThumb(EntryType.thumbprint, KitSlot.thumb),
  rightThumb(EntryType.thumbprint, null),
  guardianSignature(EntryType.signature, null),
  aadhaar(EntryType.id, KitSlot.id),
  pan(EntryType.id, null),
  voterId(EntryType.id, null),
  drivingLicence(EntryType.id, null),
  passport(EntryType.id, null),
  studentId(EntryType.id, null),
  rationCard(EntryType.id, null),
  marks10(EntryType.document, KitSlot.marks10),
  marks12(EntryType.document, KitSlot.marks12),
  degree(EntryType.document, KitSlot.certificate),
  casteCertificate(EntryType.document, KitSlot.certificate),
  incomeCertificate(EntryType.document, KitSlot.certificate),
  domicile(EntryType.document, KitSlot.certificate),
  birthCertificate(EntryType.document, KitSlot.certificate),
  experience(EntryType.document, KitSlot.certificate),
  bankPassbook(EntryType.document, null),
  admitCard(EntryType.document, null),
  declaration(EntryType.document, null),
  resume(EntryType.document, null);

  const NameIdea(this.type, this.slot);

  final EntryType type;

  /// The place in the kit a thing of this name would suit.
  final KitSlot? slot;

  /// What the item is found by, whatever it is called later.
  List<String> get tags => slot?.tags ?? const [];

  String label(AppLocalizations l) => l.nameIdea(name);

  /// What to offer for a new [type]. A photo may be a signature or a thumb
  /// impression as well — they are shot the same way. Shot for a [slot] in
  /// the kit, it is one of the things that go there.
  static List<NameIdea> offeredFor(EntryType type, KitSlot? slot) =>
      switch (slot) {
        KitSlot.id => _of(EntryType.id),
        KitSlot.thumb => _of(EntryType.thumbprint),
        final slot? => [
          for (final idea in values)
            if (idea.slot == slot) idea,
        ],
        null when type == EntryType.photo => const [
          passportPhoto,
          signature,
          leftThumb,
        ],
        null => _of(type),
      };

  static List<NameIdea> _of(EntryType type) => [
    for (final idea in values)
      if (idea.type == type) idea,
  ];

  /// What a paper of [kind] is called here.
  static NameIdea? ofPaper(PaperKind? kind) => values.asNameMap()[kind?.name];
}

/// Asks what the new item is. `null`: the user went back to the editor.
///
/// [slot] is the place in the kit it was shot for; [folder] whose it is;
/// [fileName] what the picked file was called, if that says anything;
/// [pages] how many there are, and [paper] which paper it says it is, as
/// soon as that was read.
Future<NamedItem?> askItemName(
  BuildContext context, {
  required EntryType type,
  KitSlot? slot,
  Folder? folder,
  String? fileName,
  Uint8List? preview,
  int pages = 1,
  ValueListenable<PaperKind?>? paper,
}) => showModalBottomSheet<NamedItem>(
  context: context,
  sheetAnimationStyle: DokkiMotion.sheet,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _NameSheet(
    type: type,
    slot: slot,
    folder: folder,
    fileName: fileName,
    preview: preview,
    pages: pages,
    paper: paper,
  ),
);

class _NameSheet extends ConsumerStatefulWidget {
  const _NameSheet({
    required this.type,
    required this.slot,
    required this.folder,
    required this.fileName,
    required this.preview,
    required this.pages,
    required this.paper,
  });

  final EntryType type;
  final KitSlot? slot;
  final Folder? folder;
  final String? fileName;
  final Uint8List? preview;
  final int pages;
  final ValueListenable<PaperKind?>? paper;

  @override
  ConsumerState<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends ConsumerState<_NameSheet> {
  final _name = TextEditingController();
  late List<NameIdea> _ideas = NameIdea.offeredFor(widget.type, widget.slot);

  /// What the paper says it is, and whether that was known in time.
  NameIdea? _read;
  bool _inTime = false;

  /// The idea the field was filled with, while it still says that.
  NameIdea? _filled;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    // Known before the sheet is up, it comes first. Later nothing may move
    // under a finger that is on its way.
    if (_readable case final idea?) {
      _read = idea;
      _inTime = true;
      _ideas = [idea, ..._ideas.where((other) => other != idea)];
    } else {
      widget.paper?.addListener(_readLate);
    }
    // A kind, or a place in the kit, with one obvious name: the field
    // already says it, and Save is all that is left. Which ID or which
    // certificate it is, only the user knows.
    final obvious =
        _ideas.length == 1 ||
        widget.type == EntryType.photo ||
        widget.type == EntryType.signature ||
        widget.type == EntryType.thumbprint;
    if (widget.slot == null && widget.fileName != null) {
      _name.text = widget.fileName!;
    } else if (obvious && _ideas.isNotEmpty) {
      _filled = _ideas.first;
      _name.text = _titleFor(_ideas.first);
    }
  }

  @override
  void dispose() {
    widget.paper?.removeListener(_readLate);
    _name.dispose();
    super.dispose();
  }

  /// The name for what was read, if this can be one: shot for a place in
  /// the kit it is one of the things that go there, and a card has no more
  /// than two sides.
  NameIdea? get _readable {
    final idea = NameIdea.ofPaper(widget.paper?.value);
    return idea == null ||
            (widget.slot != null && !_ideas.contains(idea)) ||
            (idea.type == EntryType.id && widget.pages > 2)
        ? null
        : idea;
  }

  void _readLate() {
    if (_readable case final idea?) {
      setState(() {
        _read = idea;
        if (!_ideas.contains(idea)) {
          _ideas = [..._ideas, idea];
        }
      });
    }
  }

  /// "Passport photo", "Asha Passport photo" for somebody else's, "Passport
  /// photo 2" when there is one already.
  String _titleFor(NameIdea idea) {
    final label = idea.label(context.l10n);
    final folder = widget.folder;
    final first = folder == null ? null : firstNameOf(folder);
    final taken =
        ref.read(entriesProvider(null)).valueOrNull ??
        const <VaultEntrySummary>[];
    return nextUntitledTitle(
      first == null || first.isEmpty ? label : '$first $label',
      taken.map((entry) => entry.title),
    );
  }

  void _use(NameIdea idea) {
    unawaited(HapticFeedback.selectionClick());
    Navigator.of(
      context,
    ).pop(NamedItem(_titleFor(idea), idea.type, tags: idea.tags));
  }

  void _save() {
    final title = _name.text.trim();
    if (title.isEmpty) {
      unawaited(HapticFeedback.heavyImpact());
      return;
    }
    final filled = _filled;
    final asFilled = filled != null && title == _titleFor(filled);
    Navigator.of(context).pop(
      NamedItem(
        title,
        asFilled ? filled.type : widget.type,
        // Whatever it is called, it was shot for that place.
        tags: asFilled ? filled.tags : widget.slot?.tags ?? const [],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final preview = widget.preview;
    final ideas = Padding(
      padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (preview != null) ...[
                PopIn(
                  child: Transform.rotate(
                    angle: -coverTilt,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(DokkiRadius.chip),
                      child: SizedBox(
                        width: 62,
                        height: 62 * coverRatio,
                        child: Image.memory(
                          preview,
                          fit: BoxFit.cover,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: DokkiSpace.lg),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.nameTitle, style: text.headlineSmall),
                    const SizedBox(height: 2),
                    Text(
                      l.nameBody,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // A single one is in the field already.
          if (_ideas.length > 1) ...[
            const SizedBox(height: DokkiSpace.lg),
            ChipRows(
              children: [
                for (final (i, idea) in _ideas.indexed)
                  FadeSlideIn.staggered(
                    i,
                    offset: const Offset(0, 0.4),
                    curve: DokkiSprings.snappy,
                    child: PressScale(
                      child: _NameChip(
                        idea: idea,
                        read: idea == _read,
                        star: _inTime,
                        showType: idea.type != widget.type,
                        onTap: () => _use(idea),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
    final own = Padding(
      padding: EdgeInsets.fromLTRB(
        DokkiSpace.gutter,
        DokkiSpace.lg,
        DokkiSpace.gutter,
        DokkiSpace.lg + sheetBottomInset(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            maxLength: 60,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              labelText: l.nameField,
              counterText: '',
              suffixIcon: _name.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l.commonClear,
                      onPressed: () => setState(_name.clear),
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
          const SizedBox(height: DokkiSpace.md),
          FilledButton(
            onPressed: _name.text.trim().isEmpty ? null : _save,
            child: Text(l.commonSave),
          ),
        ],
      ),
    );
    // The field and Save stay in sight under however many names there
    // are, also above the keyboard. A phone on its side, or very large
    // text, has no room for that: there everything scrolls.
    final tall =
        MediaQuery.sizeOf(context).height >=
        560 * math.max(1, MediaQuery.textScalerOf(context).scale(1));
    return tall
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: _FadingScroll(child: ideas)),
              own,
            ],
          )
        : SingleChildScrollView(child: Column(children: [ideas, own]));
  }
}

/// One tap: the name, and saved. [read] off the paper it stands out.
class _NameChip extends StatelessWidget {
  const _NameChip({
    required this.idea,
    required this.read,
    required this.star,
    required this.showType,
    required this.onTap,
  });

  final NameIdea idea;
  final bool read;

  /// It has its star from the start. Later that would make it wider, and
  /// push the ones after it along.
  final bool star;

  /// It would be another kind of thing than what it was shot as.
  final bool showType;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final color = read ? DokkiColors.ink : null;
    return ActionChip(
      tooltip: read ? l.nameRead : null,
      avatar: read && star
          ? Icon(Icons.auto_awesome_rounded, color: color)
          : showType
          ? Icon(EntryTypeStyle.of(idea.type).icon, color: color)
          : null,
      color: read ? const WidgetStatePropertyAll(DokkiColors.sky) : null,
      labelStyle: read
          ? Theme.of(context).textTheme.labelLarge?.copyWith(color: color)
          : null,
      // With a mark before it, a long name is wider than the phone.
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(idea.label(l), maxLines: 1),
      ),
      onPressed: onTap,
    );
  }
}

/// Scrolls, and fades out at the foot while there is more below: the last
/// row in sight may look like the last there is.
class _FadingScroll extends StatefulWidget {
  const _FadingScroll({required this.child});

  final Widget child;

  @override
  State<_FadingScroll> createState() => _FadingScrollState();
}

class _FadingScrollState extends State<_FadingScroll> {
  static const _fade = 36.0;

  bool _more = false;

  bool _onMetrics(ScrollMetrics metrics) {
    final more = metrics.extentAfter > 1;
    if (more != _more) {
      setState(() => _more = more);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (note) => _onMetrics(note.metrics),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (note) => _onMetrics(note.metrics),
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white,
                Colors.white,
                Colors.white.withValues(alpha: _more ? 0 : 1),
              ],
              stops: [0, 1 - math.min(1, _fade / rect.height), 1],
            ).createShader(rect),
            child: SingleChildScrollView(child: widget.child),
          ),
        ),
      );
}
