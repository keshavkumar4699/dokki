/// A copy, before it leaves (2026-12-28): one paper or several in the
/// user's order, one photo with a name on it — shown exactly as the file
/// will be, with the marks on it, and one tap from Downloads or the share
/// sheet.
///
/// Everything here is about the copy. What is in the vault is not touched,
/// and nothing on this page is kept but the user's habits: the words under
/// their signature, whose signature it is, what a copy was for last.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/copy_marks.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/insets.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/action_button.dart';
import '../../core_ui/widgets/action_dock.dart';
import '../../core_ui/widgets/close_up.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/tight_label.dart';
import '../../core_ui/widgets/tool_button.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import '../capture_import/capture_flow.dart';
import '../entry_detail/corner_editor.dart' show CornerEditor;
import '../exporting/deliver.dart';
import '../kit/kit_choose_sheet.dart';
import '../kit/kit_copy.dart';
import '../kit/kit_providers.dart';
import '../kit/kit_size_sheet.dart';
import 'choose_items.dart';
import 'copy_page.dart';
import 'copy_providers.dart';
import 'copy_sheets.dart';
import 'copy_strip.dart';
import 'copy_tools.dart';
import 'cover_editor.dart';

class CopyScreen extends ConsumerStatefulWidget {
  const CopyScreen({required this.items, this.start, super.key});

  /// What it is a copy of, in order.
  final List<EntryId> items;

  /// What the user came for; it is open when the page is.
  final CopyTool? start;

  @override
  ConsumerState<CopyScreen> createState() => _CopyScreenState();
}

/// Where a stamp is on a picture, in shares of it.
typedef _Place = ({double left, double top, double width});

class _CopyScreenState extends ConsumerState<CopyScreen> {
  late List<EntryId> _ids = [...widget.items];
  final _pager = PageController();
  int _index = 0;

  final Set<CopyTool> _on = {};

  /// The tool whose choices are under the buttons.
  CopyTool? _open;
  bool _started = false;
  bool _busy = false;

  /// The signature on this copy, and its ink once that is there.
  EntryId? _signer;
  InkPicture? _ink;

  /// The ink is on its way: nothing leaves before it is there.
  bool _inking = false;

  /// Where the user put the stamp, and the pictures they took it off.
  final Map<VersionId, _Place> _moved = {};
  final Set<VersionId> _off = {};

  /// Where it goes by itself, once that was worked out.
  final Map<(VersionId, double, double), _Place> _found = {};

  Covers _covers = const {};

  /// The bars as they were when the file was last made: leaving does not
  /// ask about those.
  Covers _taken = const {};

  /// The file's name in the user's words, and the date on the photo.
  String? _title;
  DateTime? _photoDay;

  StampArt? _stamp;
  AcrossArt? _across;
  StripArt? _strip;
  Object? _stampOf;
  Object? _acrossOf;
  Object? _stripOf;

  @override
  void initState() {
    super.initState();
    // Decrypted ink goes with the keys, and comes back with them.
    ref.listenManual<bool>(vaultOpenProvider, (_, open) {
      if (open) {
        unawaited(_loadInk());
      } else {
        setState(() => _setInk(null));
      }
    });
  }

  @override
  void dispose() {
    _pager.dispose();
    _ink?.dispose();
    _stamp?.dispose();
    _across?.dispose();
    _strip?.dispose();
    super.dispose();
  }

  // ── What it is a copy of ────────────────────────────────────────────

  /// The one photo this is about: then it leaves as the picture a form
  /// wants, not as a page of a file.
  bool _isPhoto(List<VaultEntry> items) =>
      items.length == 1 &&
      items.single.type == EntryType.photo &&
      widget.start != CopyTool.add;

  /// Whose papers these are, as the kits have it.
  FolderId? _whoseIs(List<VaultEntry> items) => items.isEmpty
      ? null
      : ownerOf(items.first.folderId, ref.read(ownFoldersProvider));

  CopyHabits get _habits =>
      ref.read(copyHabitsProvider).valueOrNull ?? const CopyHabits();

  /// The name as it goes on papers: as the user wrote it for one, else as
  /// the person is called here.
  String? _nameOf(FolderId? person, CopyHabits habits) {
    final name =
        habits.names[CopyHabits.keyOf(person)] ??
        (person == null
            ? ref.read(ownFolderProvider)?.name
            : ref
                  .read(foldersProvider)
                  .valueOrNull
                  ?.where((folder) => folder.id == person)
                  .firstOrNull
                  ?.name);
    return name == null || name.trim().isEmpty ? null : name.trim();
  }

  KitSize _sizeOf(List<VaultEntry> items, {required bool watch}) {
    final only = items.length == 1 ? items.single : null;
    if (only == null ||
        !(_isPhoto(items) ||
            only.type == EntryType.document ||
            only.type == EntryType.id)) {
      final habits = watch
          ? ref.watch(copyHabitsProvider)
          : ref.read(copyHabitsProvider);
      return habits.valueOrNull?.size ?? CopyHabits.usualSize;
    }
    final slot = sizeSlotOf(only.type, only.title, only.tags);
    return watch ? ref.watchKitSize(slot) : ref.readKitSize(slot);
  }

  Future<void> _changeSize(List<VaultEntry> items) async {
    final only = items.length == 1 ? items.single : null;
    final now = _sizeOf(items, watch: false);
    if (only != null &&
        (_isPhoto(items) ||
            only.type == EntryType.document ||
            only.type == EntryType.id)) {
      await showKitSizeSheet(
        context,
        sizeSlotOf(only.type, only.title, only.tags),
      );
      return;
    }
    final picked = await askSize(
      context,
      name: context.l10n.copySeveral,
      now: now,
      choices: CopyHabits.sizes,
    );
    if (picked != null) {
      await ref
          .read(copyHabitsProvider.notifier)
          .change((now) => now.copyWith(size: picked));
    }
  }

  // ── The marks ───────────────────────────────────────────────────────

  List<String> _stampLines(CopyHabits habits, FolderId? person) => [
    if (!habits.without.contains(StampLine.words)) habits.words ?? selfAttested,
    if (!habits.without.contains(StampLine.name)) ?_nameOf(person, habits),
    if (!habits.without.contains(StampLine.date)) dateOnPaper(_today),
  ];

  DateTime get _today => ref.read(appGraphProvider).context.now().toLocal();

  DateTime _photoDate(VaultEntry photo) =>
      _photoDay ?? photo.createdAt.toLocal();

  /// Name in capitals, as the notices show it, over the date.
  List<String> _stripLines(
    VaultEntry photo,
    CopyHabits habits,
    FolderId? person,
  ) => [
    if (!habits.without.contains(StampLine.name))
      ?_nameOf(person, habits)?.toUpperCase(),
    if (!habits.without.contains(StampLine.date))
      dateOnPaper(_photoDate(photo)),
  ];

  String? _purposeLine(CopyHabits habits) {
    final purpose = habits.purpose;
    return _on.contains(CopyTool.purpose) && purpose != null
        ? '$purpose · ${dateOnPaper(_today)}'
        : null;
  }

  /// What the marks are drawn with, made anew only when it changes. The
  /// old ones may still be on the screen for this frame.
  MarkArts _arts({
    required List<String> stamp,
    required String? across,
    required List<String> strip,
  }) {
    void later(void Function()? dispose) {
      if (dispose != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => dispose());
      }
    }

    final stampOf = _on.contains(CopyTool.sign)
        ? (stamp.join('\n'), _ink)
        : null;
    if (stampOf != _stampOf) {
      later(_stamp?.dispose);
      _stampOf = stampOf;
      _stamp = stampOf == null ? null : StampArt(lines: stamp, ink: _ink);
    }
    if (across != _acrossOf) {
      later(_across?.dispose);
      _acrossOf = across;
      _across = across == null ? null : AcrossArt(across);
    }
    final stripOf = _on.contains(CopyTool.named) ? strip.join('\n') : null;
    if (stripOf != _stripOf) {
      later(_strip?.dispose);
      _stripOf = stripOf;
      _strip = stripOf == null ? null : StripArt(strip);
    }
    return MarkArts(stamp: _stamp, across: _across, strip: _strip);
  }

  /// A signature is about this wide on paper, in millimetres.
  static const _stampMm = 46.0;

  /// Where the stamp is on [picture]; `null` where there is none, or as
  /// long as the page has not been looked at for room.
  _Place? _placeOn(
    CopyPicture picture,
    EntryType type,
    StampArt art, {
    required bool watch,
  }) {
    final key = picture.key;
    if (_off.contains(key) || art.isEmpty) {
      return null;
    }
    if (_moved[key] case final moved?) {
      return moved;
    }
    // Nobody attests a photo or a signature: those only on request.
    if (type != EntryType.document && type != EntryType.id) {
      return null;
    }
    final room = picture.room;
    final high = art.ratio * picture.aspect;
    final width = math.min(
      math.min(_stampMm / picture.widthMm, StampHandle.most),
      (room == null ? 0.9 : (room.bottom - room.top) * 0.96) / high,
    );
    final height = width * high;
    if (room != null) {
      return (
        left: 1 - width - 0.03,
        top: room.top + (room.bottom - room.top - height) / 2,
        width: width,
      );
    }
    final looked = pageLumaProvider(key);
    final luma = watch ? ref.watch(looked) : ref.read(looked);
    if (luma.isLoading && !luma.hasValue) {
      return null;
    }
    return _found[(key, width, height)] ??= switch (luma.valueOrNull) {
      final luma? => () {
        final spot = quietSpot(
          luma.bytes,
          width: luma.width,
          height: luma.height,
          boxWidth: width,
          boxHeight: height,
        );
        return (left: spot.left, top: spot.top, width: width);
      }(),
      null => (left: 0.96 - width, top: 0.96 - height, width: width),
    };
  }

  /// Everything on picture [i], in the order it is drawn: a bar never
  /// covers the signature, and nothing is under a bar.
  List<CopyMark> _marksOn(
    int i,
    CopyPicture picture,
    EntryType type, {
    required MarkArts arts,
    required List<String> stamp,
    required String? across,
    required List<String> strip,
    bool watch = false,
  }) {
    final place = arts.stamp == null
        ? null
        : _placeOn(picture, type, arts.stamp!, watch: watch);
    // A bar's place is that on the paper alone; with room for a signature
    // under it, the paper is a share of the picture.
    final share = picture.room?.top ?? 1;
    return [
      for (final bar in _covers[picture.key] ?? const <RectN>[])
        CoverMark(
          RectN(bar.left, bar.top * share, bar.right, bar.bottom * share),
          on: i,
        ),
      if (arts.strip != null && !arts.strip!.isEmpty)
        StripMark(strip, foot: _photoShare(picture), on: i),
      if (across != null) AcrossMark(across, on: i),
      if (place != null)
        StampMark(
          left: place.left,
          top: place.top,
          width: place.width,
          signature: _signature,
          lines: stamp,
          on: i,
        ),
    ];
  }

  /// How far down the photo itself goes on a picture with a signature
  /// under it.
  static double _photoShare(CopyPicture picture) {
    final sheet = picture.sheet;
    return sheet == null ? 1 : sheet.cells.first.frame.height / sheet.heightMm;
  }

  // ── The signature ───────────────────────────────────────────────────

  VaultEntrySummary? _summary(EntryId? id) => id == null
      ? null
      : (ref.read(entriesProvider(null)).valueOrNull ?? const [])
            .where((entry) => entry.id == id)
            .firstOrNull;

  VersionId? get _signature => _summary(_signer)?.coverVersionId;

  /// The one the user signs [person]'s papers with: chosen for them before,
  /// or in their form kit. Nothing else is taken for theirs.
  EntryId? _usualSigner(FolderId? person) {
    final chosen = _habits.signatures[CopyHabits.keyOf(person)];
    return _summary(chosen)?.id ??
        ref.read(kitProvider(person))[KitSlot.signature]?.id;
  }

  /// Asks for a signature: the one on this copy from here on. `false`:
  /// they went back.
  Future<bool> _askSignature(FolderId? person) async {
    final picked = await askForItem(
      context,
      KitSlot.signature,
      person: person,
      now: _signer,
      question: context.l10n.copyWhichSignature,
    );
    if (!mounted) {
      return false;
    }
    final id = switch (picked) {
      final AddFrom from => await addAnything(
        context,
        folderId: person,
        kind: EntryType.signature,
        from: from,
        open: false,
      ),
      final EntryId id => id,
      _ => null,
    };
    if (id == null || !mounted) {
      return false;
    }
    setState(() => _signer = id);
    unawaited(
      ref
          .read(copyHabitsProvider.notifier)
          .change(
            (now) => now.copyWith(
              signatures: {...now.signatures, CopyHabits.keyOf(person): id},
            ),
          ),
    );
    return true;
  }

  /// Another signature for [tool], which is on from here on.
  Future<void> _changeSigner(FolderId? person, CopyTool tool) async {
    if (await _askSignature(person)) {
      setState(() {
        _on.add(tool);
        _open = tool;
      });
      await _loadInk();
    }
  }

  void _setInk(InkPicture? ink) {
    final old = _ink;
    _ink = ink;
    if (old != null) {
      // It may still be on the screen for this frame.
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
  }

  /// Gets the ink of the signature on this copy, if it is signed. Without
  /// ink it is not: the tool goes off again, and why has been said.
  Future<void> _loadInk() async {
    final id = _signer;
    if (id == null || !_on.contains(CopyTool.sign)) {
      return;
    }
    // The old one is not this one's.
    setState(() {
      _inking = true;
      _setInk(null);
    });
    // One just added reaches the list a moment later.
    for (var i = 0; _signature == null && i < 50; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 40));
      if (!mounted || id != _signer) {
        return;
      }
    }
    final version = _signature;
    final got = version == null
        ? const Err<Uint8List, VaultFailure>(CorruptFile('signature'))
        : await ref.read(appGraphProvider).signatureInk.of(version);
    final ink = switch (got) {
      Ok(:final value) => await ref.read(inkDecoderProvider)(value),
      Err() => null,
    };
    if (!mounted || id != _signer || !ref.read(vaultOpenProvider)) {
      // Decrypted ink is not kept past the lock.
      ink?.dispose();
      return;
    }
    setState(() {
      _inking = false;
      _setInk(ink);
      if (ink == null) {
        _on.remove(CopyTool.sign);
        _open = _open == CopyTool.sign ? null : _open;
      }
    });
    if (ink == null) {
      showFailureSnack(
        context,
        switch (got) {
          Err(:final error) => error,
          // Nothing on it that could be laid on a paper.
          Ok() => const CorruptFile('signature'),
        },
        onRetry: () => unawaited(_turnOn(CopyTool.sign)),
        onFix: () => unawaited(_changeSigner(_whoseIs(_items), CopyTool.sign)),
      );
    }
  }

  // ── The tools ───────────────────────────────────────────────────────

  List<VaultEntry> get _items =>
      _there([for (final id in _ids) ref.read(entryProvider(id))]);

  /// Those of the papers that are in the vault: one may have been deleted
  /// meanwhile, on another phone.
  static List<VaultEntry> _there(List<AsyncValue<VaultEntry?>> loaded) => [
    for (final entry in loaded)
      if (entry.valueOrNull case final entry? when !entry.isDeleted) entry,
  ];

  /// A tap on a tool: on, and its choices open; open again; off.
  void _tap(CopyTool tool) {
    unawaited(HapticFeedback.selectionClick());
    if (tool == CopyTool.hide) {
      unawaited(_hide());
    } else if (tool == CopyTool.add) {
      unawaited(_addPapers());
    } else if (!_on.contains(tool)) {
      unawaited(_turnOn(tool));
    } else if (_open != tool) {
      setState(() => _open = tool);
    } else {
      setState(() {
        _on.remove(tool);
        _open = null;
      });
    }
  }

  Future<void> _turnOn(CopyTool tool) async {
    final person = _whoseIs(_items);
    if (tool == CopyTool.sign || tool == CopyTool.under) {
      _signer = _summary(_signer)?.id ?? _usualSigner(person);
      if (_signer == null && (!await _askSignature(person) || !mounted)) {
        return;
      }
    }
    if (tool == CopyTool.named && _nameOf(person, _habits) == null) {
      final name = await askWords(
        context,
        title: context.l10n.copyNameTitle,
        label: context.l10n.copyNameField,
        words: '',
        names: true,
      );
      if (!mounted) {
        return;
      }
      if (name != null) {
        await _keepName(person, name);
      }
    }
    setState(() {
      _on.add(tool);
      _open = tool;
    });
    if (tool == CopyTool.sign && _ink == null) {
      await _loadInk();
    }
  }

  Future<void> _keepName(FolderId? person, String name) => ref
      .read(copyHabitsProvider.notifier)
      .change(
        (now) =>
            now.copyWith(names: {...now.names, CopyHabits.keyOf(person): name}),
      );

  Future<void> _hide() async {
    final items = _items;
    final plan = CopyPlan.of(items);
    if (plan.isEmpty) {
      return;
    }
    final types = _typesOf(plan, items);
    final covers = await showCoverEditor(
      context,
      pictures: plan.pictures,
      types: types,
      covers: _covers,
      index: math.min(_index, plan.pictures.length - 1),
    );
    if (covers != null && mounted) {
      setState(() => _covers = covers);
    }
  }

  Future<void> _addPapers() async {
    final l = context.l10n;
    final picked = await pickItems(
      context,
      title: l.copyPickPapers,
      hint: l.copyPickOrder,
      chosen: [for (final item in _items) item.id],
    );
    if (picked != null && picked.isNotEmpty && mounted) {
      _setItems(picked);
    }
  }

  /// Other papers, or the same ones in another order. The picture in view
  /// stays in view.
  void _setItems(List<EntryId> ids) {
    final before = CopyPlan.of(_items).pictures;
    final inView = _index < before.length ? before[_index].key : null;
    setState(() => _ids = ids);
    final now = CopyPlan.of(_items).pictures;
    final at = now.indexWhere((picture) => picture.key == inView);
    _show(at < 0 ? 0 : at, jump: true);
  }

  void _show(int index, {bool jump = false}) {
    if (!_pager.hasClients) {
      return;
    }
    if (jump || reduceMotion(context)) {
      _pager.jumpToPage(index);
    } else {
      unawaited(
        _pager.animateToPage(
          index,
          duration: DokkiDuration.normal,
          curve: DokkiCurves.standard,
        ),
      );
    }
    setState(() => _index = index);
  }

  Future<void> _rename(String now) async {
    final l = context.l10n;
    final title = await askWords(
      context,
      title: l.copyFileName,
      label: l.nameField,
      words: now,
    );
    if (title != null && mounted) {
      setState(() => _title = title);
    }
  }

  // ── The file ────────────────────────────────────────────────────────

  static List<EntryType> _typesOf(CopyPlan plan, List<VaultEntry> items) {
    final types = {for (final item in items) item.id: item.type};
    return [
      for (final picture in plan.pictures)
        types[picture.entryId] ?? EntryType.document,
    ];
  }

  CopyPlan _planOf(List<VaultEntry> items, KitSize size, VaultEntry? under) =>
      _isPhoto(items) && size.form != null
      ? CopyPlan.photo(items.single, size.form!, signature: under)
      : CopyPlan.of(items, room: _on.contains(CopyTool.sign));

  VaultEntry? _under({required bool watch}) {
    final id = _signer;
    if (id == null || !_on.contains(CopyTool.under)) {
      return null;
    }
    final entry = entryProvider(id);
    return _there([
      if (watch) ref.watch(entry) else ref.read(entry),
    ]).firstOrNull;
  }

  /// What the copy is called: as the user wrote it, else after what it is
  /// of and what is on it.
  String _nameOfFile(List<VaultEntry> items, CopyHabits habits) {
    final title = _title;
    if (title != null) {
      return title;
    }
    final l = context.l10n;
    String called(VaultEntry entry) => entry.title?.trim().isNotEmpty ?? false
        ? entry.title!.trim()
        : l.entryUntitled(entry.type.name);
    final String base;
    if (items.length <= 2) {
      base = items.map(called).join(' and ');
    } else {
      final own = ref.read(ownFoldersProvider);
      final whose = {for (final item in items) ownerOf(item.folderId, own)};
      final name = whose.length == 1 ? _nameOf(whose.single, habits) : null;
      base = name == null
          ? '${called(items.first)} and ${items.length - 1} more'
          : '$name documents';
    }
    return copyTitle(
      base,
      signed: _on.contains(CopyTool.sign),
      purpose: _on.contains(CopyTool.purpose) ? habits.purpose : null,
      covered: _covers.values.any((bars) => bars.isNotEmpty),
      named: _on.contains(CopyTool.named),
      joined: _on.contains(CopyTool.under),
    );
  }

  /// Makes the copy, as it is on the screen. `null`: it did not work,
  /// which has been said.
  Future<List<ExportId>?> _make({required VoidCallback onRetry}) async {
    if (_on.contains(CopyTool.sign)) {
      // Every page has to be looked at for room first, also those the user
      // has not turned to.
      await Future.wait([
        for (final picture in CopyPlan.of(_items).pictures)
          ref
              .read(pageLumaProvider(picture.key).future)
              .then<void>((_) {}, onError: (_) {}),
      ]);
      if (mounted && _signature == null) {
        // Deleted meanwhile, on another phone: said, and the tool is off.
        await _loadInk();
      }
      // No copy says "Self attested" without the signature.
      if (!mounted || !_on.contains(CopyTool.sign) || _ink == null) {
        return null;
      }
    }
    final items = _items;
    final habits = _habits;
    final size = _sizeOf(items, watch: false);
    final plan = _planOf(items, size, _under(watch: false));
    final marks = _allMarks(plan, items, habits);
    final requests = switch (size.format) {
      KitFormat.image => [plan.asPhoto(size.form!, marks: marks)],
      KitFormat.pdf => [plan.asPdf(maxKB: size.maxKB, marks: marks)],
      KitFormat.images => plan.asImages(maxKB: size.maxKB, marks: marks),
    };
    final exports = ref.read(appGraphProvider).exports;
    final made = <ExportId>[];
    for (final request in requests) {
      switch (await exports.configured(request)) {
        case Ok(:final value):
          made.add(value.id);
        case Err(:final error):
          if (mounted) {
            showFailureSnack(context, error, onRetry: onRetry);
          }
          return null;
      }
    }
    if (!mounted) {
      return null;
    }
    for (final item in items) {
      ref.invalidate(exportHistoryProvider(item.id));
    }
    _taken = _covers;
    return made;
  }

  List<CopyMark> _allMarks(
    CopyPlan plan,
    List<VaultEntry> items,
    CopyHabits habits,
  ) {
    final person = _whoseIs(items);
    final stamp = _stampLines(habits, person);
    final across = _purposeLine(habits);
    final strip = _isPhoto(items)
        ? _stripLines(items.single, habits, person)
        : const <String>[];
    final arts = _arts(stamp: stamp, across: across, strip: strip);
    final types = _typesOf(plan, items);
    return [
      for (final (i, picture) in plan.pictures.indexed)
        ..._marksOn(
          i,
          picture,
          types[i],
          arts: arts,
          stamp: stamp,
          across: across,
          strip: strip,
        ),
    ];
  }

  Future<bool> _download() async {
    final title = _nameOfFile(_items, _habits);
    final made = await _make(onRetry: () => unawaited(_download()));
    return made != null &&
        mounted &&
        await saveExportToDownloads(context, ref, made, title: title);
  }

  Future<void> _share() async {
    setState(() => _busy = true);
    final title = _nameOfFile(_items, _habits);
    final made = await _make(onRetry: () => unawaited(_share()));
    if (made != null && mounted) {
      await shareExport(context, ref, made, title: title);
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  void _pop() => context.canPop() ? context.pop() : context.go(Routes.vault);

  /// Only bars that were never used are worth a question.
  Future<void> _leave() async {
    if (!identical(_covers, _taken) &&
        _covers.values.any((bars) => bars.isNotEmpty)) {
      final l = context.l10n;
      final discard = await showDialog<bool>(
        context: context,
        builder: (context) => QuestionDialog(
          title: l.copyLeaveTitle,
          message: l.copyHideDiscard,
          answers: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l.editKeepEditing),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l.editDiscard),
            ),
          ],
        ),
      );
      if (!(discard ?? false) || !mounted) {
        return;
      }
    }
    _pop();
  }

  /// Picks up what the user came for, once the papers are there.
  void _begin() {
    if (_started) {
      return;
    }
    _started = true;
    final start = widget.start;
    if (start == null || start == CopyTool.add) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // The signature and the name are among what is remembered.
      await ref
          .read(copyHabitsProvider.future)
          .then<void>((_) {}, onError: (_) {});
      if (mounted) {
        start == CopyTool.hide ? await _hide() : await _turnOn(start);
      }
    });
  }

  // ── The page ────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final loaded = [for (final id in _ids) ref.watch(entryProvider(id))];
    final items = _there(loaded);
    final waiting = loaded.any((entry) => entry.isLoading && !entry.hasValue);
    ref
      ..watch(entriesProvider(null))
      ..watch(foldersProvider);
    final habits =
        ref.watch(copyHabitsProvider).valueOrNull ?? const CopyHabits();
    if (waiting || items.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: waiting
              ? const CircularProgressIndicator()
              : EmptyState(
                  icon: Icons.delete_outline,
                  title: l.detailDeletedTitle,
                  message: l.detailDeletedMessage,
                ),
        ),
      );
    }
    _begin();
    final person = _whoseIs(items);
    final photo = _isPhoto(items);
    final size = _sizeOf(items, watch: true);
    final plan = _planOf(items, size, _under(watch: true));
    final types = _typesOf(plan, items);
    final total = plan.pictures.length;
    final index = math.min(_index, total - 1);
    final stamp = _stampLines(habits, person);
    final across = _purposeLine(habits);
    final strip = photo
        ? _stripLines(items.single, habits, person)
        : const <String>[];
    final arts = _arts(stamp: stamp, across: across, strip: strip);
    final marks = [
      for (final (i, picture) in plan.pictures.indexed)
        _marksOn(
          i,
          picture,
          types[i],
          arts: arts,
          stamp: stamp,
          across: across,
          strip: strip,
          watch: true,
        ),
    ];
    final name = _nameOfFile(items, habits);
    // As long as a tool is open, the picture gets the room of the strip.
    final showStrip = !photo && items.length > 1 && _open == null;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _leave();
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: DokkiColors.bar,
          body: Column(
            children: [
              Expanded(
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      _TopBar(
                        name: name,
                        onBack: _leave,
                        onRename: () => unawaited(_rename(name)),
                      ),
                      Expanded(
                        child: PageView.builder(
                          controller: _pager,
                          itemCount: total,
                          onPageChanged: (i) => setState(() => _index = i),
                          itemBuilder: (context, i) => _Canvas(
                            key: ValueKey(plan.pictures[i].key),
                            picture: plan.pictures[i],
                            type: types[i],
                            marks: marks[i],
                            arts: arts,
                            framed: _open == CopyTool.sign,
                            onTap: () => _open == null
                                ? unawaited(_lookCloser(plan, types, marks, i))
                                : setState(() => _open = null),
                            onStamp: (mark) => setState(
                              () => _moved[plan.pictures[i].key] = (
                                left: mark.left,
                                top: mark.top,
                                width: mark.width,
                              ),
                            ),
                            onStampTouched: () {
                              if (_open != CopyTool.sign) {
                                setState(() => _open = CopyTool.sign);
                              }
                            },
                            onStampOff: () => setState(() {
                              _off.add(plan.pictures[i].key);
                            }),
                          ),
                        ),
                      ),
                      if (total > 1)
                        PageTurner(
                          index: index,
                          total: total,
                          onTurn: (by) => _show(index + by),
                          color: Colors.white,
                        ),
                      AnimatedSize(
                        duration: DokkiDuration.normal,
                        curve: DokkiCurves.standard,
                        child: !showStrip
                            ? const SizedBox(width: double.infinity)
                            : ItemStrip(
                                items: items,
                                inView: plan.pictures[index].entryId,
                                onTap: (id) => _show(
                                  plan.pictures.indexWhere(
                                    (picture) => picture.entryId == id,
                                  ),
                                ),
                                onReorder: _setItems,
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              _panel(
                context,
                items: items,
                habits: habits,
                person: person,
                photo: photo,
                stamped: marks[index].any((mark) => mark is StampMark),
                pictureKey: plan.pictures[index].key,
              ),
            ],
          ),
          bottomNavigationBar: ActionDock(
            children: [
              Semantics(
                label: '${size.shape(l)}, ${size.limitLabel(l)}',
                button: true,
                excludeSemantics: true,
                onTap: () => unawaited(_changeSize(items)),
                child: DockButton(
                  icon: size.format == KitFormat.pdf
                      ? Icons.picture_as_pdf_rounded
                      : Icons.image_rounded,
                  label: KitSize.kbLabel(size.maxKB),
                  onTap: () => unawaited(_changeSize(items)),
                ),
              ),
              DockButton(
                icon: Icons.share_rounded,
                label: l.commonShare,
                onTap: _busy || _inking ? null : () => unawaited(_share()),
              ),
              const SizedBox(width: DokkiSpace.sm),
              Expanded(
                child: ActionButton(
                  label: l.kitDownload,
                  doneLabel: l.kitDownloaded,
                  icon: Icons.download_rounded,
                  onPressed: _busy || _inking ? null : _download,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The pages with everything on them, as near as two fingers bring them.
  Future<void> _lookCloser(
    CopyPlan plan,
    List<EntryType> types,
    List<List<CopyMark>> marks,
    int index,
  ) {
    final l = context.l10n;
    final total = plan.pictures.length;
    return showCloseUp(
      context,
      count: total,
      index: index,
      aspectOf: (i) => plan.pictures[i].aspect,
      labelOf: total == 1 ? null : (i) => l.slotPageOf(i + 1, total),
      // The marks' ink belongs to this page, which stays under that one.
      picture: (_, i) => CopyPage(
        picture: plan.pictures[i],
        type: types[i],
        marks: marks[i],
        arts: MarkArts(stamp: _stamp, across: _across, strip: _strip),
      ),
    );
  }

  /// The tools, and what the open one offers.
  Widget _panel(
    BuildContext context, {
    required List<VaultEntry> items,
    required CopyHabits habits,
    required FolderId? person,
    required bool photo,
    required bool stamped,
    required VersionId pictureKey,
  }) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final tools = photo
        ? const [CopyTool.named, CopyTool.under]
        : const [CopyTool.sign, CopyTool.purpose, CopyTool.hide, CopyTool.add];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(DokkiRadius.sheet),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: DokkiSpace.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final tool in tools)
                    Expanded(
                      child: ToolButton(
                        icon: tool.icon,
                        label: tool.label(l),
                        active: tool == CopyTool.hide
                            ? _covers.values.any((bars) => bars.isNotEmpty)
                            : _on.contains(tool),
                        onTap: () => _tap(tool),
                      ),
                    ),
                ],
              ),
            ),
            AnimatedSize(
              duration: DokkiDuration.normal,
              curve: DokkiCurves.standard,
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DokkiSpace.gutter,
                ),
                child: switch (_open) {
                  CopyTool.sign => _offers(
                    CopyTool.sign,
                    _signChips(l, habits, person, stamped, pictureKey),
                  ),
                  CopyTool.purpose => _offers(
                    CopyTool.purpose,
                    _purposeChips(l, habits),
                  ),
                  CopyTool.named => _offers(
                    CopyTool.named,
                    _nameChips(l, items.first, habits, person),
                  ),
                  CopyTool.under => _offers(CopyTool.under, [
                    _otherSignature(l, person, CopyTool.under),
                  ]),
                  _ => const SizedBox(width: double.infinity),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _offers(CopyTool tool, List<Widget> chips) => Padding(
    key: ValueKey(tool),
    padding: const EdgeInsets.only(top: DokkiSpace.md),
    child: ChipStrip(children: chips),
  );

  Widget _otherSignature(AppLocalizations l, FolderId? person, CopyTool tool) =>
      ActionChip(
        avatar: const Icon(Icons.draw_rounded),
        label: Text(l.copyOtherSignature),
        onPressed: () => unawaited(_changeSigner(person, tool)),
      );

  /// A line that is on or off.
  Widget _line(String words, StampLine line, CopyHabits habits) => FilterChip(
    label: Text(words),
    selected: !habits.without.contains(line),
    onSelected: (on) => unawaited(
      ref
          .read(copyHabitsProvider.notifier)
          .change(
            (now) => now.copyWith(
              without: on
                  ? ({...now.without}..remove(line))
                  : {...now.without, line},
            ),
          ),
    ),
  );

  List<Widget> _signChips(
    AppLocalizations l,
    CopyHabits habits,
    FolderId? person,
    bool stamped,
    VersionId pictureKey,
  ) {
    final name = _nameOf(person, habits);
    final words = habits.words ?? selfAttested;
    return [
      if (!stamped && !_inking)
        ActionChip(
          avatar: const Icon(Icons.add_rounded),
          label: Text(l.copyStampHere),
          onPressed: () => setState(() {
            _off.remove(pictureKey);
            // A photo has no place of its own for it.
            _moved.putIfAbsent(
              pictureKey,
              () => (left: 0.6, top: 0.7, width: 0.3),
            );
          }),
        ),
      _line(words, StampLine.words, habits),
      if (name != null) _line(name, StampLine.name, habits),
      _line(dateOnPaper(_today), StampLine.date, habits),
      ActionChip(
        avatar: const Icon(Icons.edit_rounded),
        label: Text(l.copyEditWords),
        onPressed: () async {
          final written = await askStampWords(
            context,
            words: words,
            name: name ?? '',
          );
          if (written != null && mounted) {
            await ref
                .read(copyHabitsProvider.notifier)
                .change(
                  (now) => now.copyWith(
                    words: written.words,
                    names: {
                      ...now.names,
                      if (written.name.isNotEmpty)
                        CopyHabits.keyOf(person): written.name,
                    },
                  ),
                );
          }
        },
      ),
      _otherSignature(l, person, CopyTool.sign),
    ];
  }

  List<Widget> _purposeChips(AppLocalizations l, CopyHabits habits) {
    final now = CopyPurpose.of(habits.purpose);
    final own = now == null ? habits.purpose : null;
    Future<void> write(String purpose) => ref
        .read(copyHabitsProvider.notifier)
        .change((now) => now.copyWith(purpose: purpose));
    return [
      for (final purpose in CopyPurpose.values)
        ChoiceChip(
          label: Text(purpose.label(l)),
          selected: purpose == now,
          onSelected: (_) => unawaited(write(purpose.written)),
        ),
      ChoiceChip(
        avatar: const Icon(Icons.edit_rounded),
        label: Text(own ?? l.copyPurposeOwn),
        selected: own != null,
        onSelected: (_) async {
          final words = await askWords(
            context,
            title: l.copyPurposeTitle,
            label: l.copyPurposeField,
            words: own ?? 'Only for ',
            most: 48,
          );
          if (words != null && mounted) {
            await write(words);
          }
        },
      ),
    ];
  }

  List<Widget> _nameChips(
    AppLocalizations l,
    VaultEntry photo,
    CopyHabits habits,
    FolderId? person,
  ) {
    final name = _nameOf(person, habits);
    final date = _photoDate(photo);
    return [
      if (name != null) _line(name.toUpperCase(), StampLine.name, habits),
      _line(dateOnPaper(date), StampLine.date, habits),
      ActionChip(
        avatar: const Icon(Icons.edit_rounded),
        label: Text(name == null ? l.copyNameAdd : l.copyNameChange),
        onPressed: () async {
          final written = await askWords(
            context,
            title: l.copyNameTitle,
            label: l.copyNameField,
            words: name ?? '',
            names: true,
          );
          if (written != null && mounted) {
            await _keepName(person, written);
          }
        },
      ),
      ActionChip(
        avatar: const Icon(Icons.event_rounded),
        label: Text(l.copyDateChange),
        onPressed: () async {
          final today = _today;
          final day = await showDatePicker(
            context: context,
            initialDate: date.isAfter(today) ? today : date,
            firstDate: DateTime(1950),
            lastDate: today,
          );
          if (day != null && mounted) {
            setState(() => _photoDay = day);
          }
        },
      ),
    ];
  }
}

/// The way back, and the name the file will have: a tap changes it.
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.name,
    required this.onBack,
    required this.onRename,
  });

  final String name;
  final VoidCallback onBack;
  final VoidCallback onRename;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    // Large words on a low screen: the paper needs the room more.
    final roomy =
        !largeText(MediaQuery.textScalerOf(context)) ||
        MediaQuery.sizeOf(context).height >= 700;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DokkiSpace.xs,
        DokkiSpace.xs,
        DokkiSpace.md,
        DokkiSpace.xs,
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: l.commonBack,
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
            color: Colors.white,
          ),
          const SizedBox(width: DokkiSpace.xs),
          Expanded(
            child: Semantics(
              button: true,
              label: '$name. ${l.copyFileName}',
              excludeSemantics: true,
              onTap: onRename,
              child: InkWell(
                onTap: onRename,
                borderRadius: BorderRadius.circular(DokkiRadius.chip),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DokkiSpace.sm,
                    vertical: DokkiSpace.xs,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: FittingText(
                              name,
                              style: text.titleMedium!.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: DokkiSpace.sm),
                          const Icon(
                            Icons.edit_rounded,
                            size: 16,
                            color: Colors.white70,
                          ),
                        ],
                      ),
                      if (roomy)
                        Text(
                          l.copyKept,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelMedium?.copyWith(
                            color: Colors.white60,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One picture in the middle of its page, with what is on it, and the
/// stamp under the finger.
class _Canvas extends StatelessWidget {
  const _Canvas({
    required this.picture,
    required this.type,
    required this.marks,
    required this.arts,
    required this.framed,
    required this.onTap,
    required this.onStamp,
    required this.onStampTouched,
    required this.onStampOff,
    super.key,
  });

  final CopyPicture picture;
  final EntryType type;
  final List<CopyMark> marks;
  final MarkArts arts;
  final bool framed;
  final VoidCallback onTap;
  final ValueChanged<StampMark> onStamp;
  final VoidCallback onStampTouched;
  final VoidCallback onStampOff;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final around = dragSurfacePadding(
        context,
      ).copyWith(top: DokkiSpace.sm, bottom: DokkiSpace.sm);
      final room = around.deflateRect(Offset.zero & box.biggest);
      final page = CornerEditor.imageRect(
        room.size,
        picture.aspect,
      ).shift(room.topLeft);
      final stamp = marks.whereType<StampMark>().firstOrNull;
      return Stack(
        children: [
          Positioned.fromRect(
            rect: page,
            child: Semantics(
              button: true,
              label: context.l10n.closeUpOpen,
              child: GestureDetector(
                onTap: onTap,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    boxShadow: [
                      BoxShadow(color: Color(0x80000000), blurRadius: 18),
                    ],
                  ),
                  child: CopyPage(
                    picture: picture,
                    type: type,
                    marks: marks,
                    arts: arts,
                  ),
                ),
              ),
            ),
          ),
          if (stamp != null && arts.stamp != null)
            Positioned.fill(
              child: StampHandle(
                page: page,
                mark: stamp,
                art: arts.stamp!,
                framed: framed,
                onChanged: onStamp,
                onTouched: onStampTouched,
                onRemove: onStampOff,
              ),
            ),
        ],
      );
    },
  );
}
