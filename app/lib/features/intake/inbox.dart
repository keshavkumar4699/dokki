/// What came in at one go (2026-12-28), and what of it is still to be
/// dealt with: pictures and PDFs that another app shared, or that were
/// picked among the phone's files.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/intake.dart';
import '../capture_import/scan_outcome.dart';

/// How many pages one item takes at most. A PDF has as many as it likes,
/// and each that is taken becomes a picture that is kept and backed up.
const mostPages = 100;

/// A picture that came in, or one page of a PDF.
final class InPage {
  const InPage(this.file, this.index);

  final OpenedFile file;
  final int index;

  ImportSource get source => file.pages[index];

  /// It was drawn from a PDF: the page is the picture, edge to edge.
  bool get drawn => file.isPdf;

  Future<Uint8List?> glance() => file.glance(index);
}

/// [pages] as what the camera would have taken.
List<ScanShot> shotsOf(List<InPage> pages) => [
  for (final page in pages) ScanShot(page.source, whole: page.drawn),
];

/// What is to be dealt with next.
sealed class Lot {
  const Lot();
}

/// Pages to choose from: all the pictures, or one PDF's pages.
final class PagesLot extends Lot {
  const PagesLot(this.pages, {this.name});

  final List<InPage> pages;

  /// What the PDF is called.
  final String? name;

  /// Whether they simply all go into an item that takes [most]: there is
  /// room for them, and no PDF among them has pages one may not want.
  bool asksNothing(int? most) =>
      pages.length <= math.min(most ?? mostPages, mostPages) &&
      pages.every((page) => page.file.pages.length == 1);
}

/// A PDF that wants its password.
final class LockedLot extends Lot {
  const LockedLot(this.file, {required this.wrong});

  final IncomingFile file;

  String? get name => file.name;

  /// The password that was tried last is not the one.
  final bool wrong;
}

/// A file that is not taken in.
final class RefusedLot extends Lot {
  const RefusedLot(this.name, this.problem);

  final String? name;
  final IntakeProblem problem;
}

final class Inbox {
  /// With [together], all of it is for one item and comes as one lot.
  /// Without, every PDF is a lot of its own, and so are the pictures.
  Inbox(List<IncomingFile> files, {this.together = false})
    : _all = files,
      _waiting = [for (final file in files) _In(file)];

  final bool together;
  final List<IncomingFile> _all;
  final List<_In> _waiting;

  late final Future<void> _opened = () async {
    for (final file in [..._waiting]) {
      file.take(await file.file.open());
    }
  }();

  /// Finds out what the files are. Asked again, it is the same answer.
  Future<void> open() => _opened;

  /// Whether that is known of all of them.
  bool get isOpen =>
      _waiting.every((file) => file.opened != null || file.problem != null);

  /// What is next once they are [open], or `null` when all is dealt with.
  Lot? get next {
    if (_waiting.isEmpty) {
      return null;
    }
    // One item can only be made once every file for it is open.
    final first = (together ? _stuck : null) ?? _waiting.first;
    final IncomingFile(:name) = first.file;
    if (first.problem case final problem?) {
      return first.isLocked
          ? LockedLot(first.file, wrong: problem == IntakeProblem.wrongPassword)
          : RefusedLot(name, problem);
    }
    final pdf = first.opened!.isPdf;
    final files = together
        ? _waiting
        : pdf
        ? [first]
        : [
            for (final file in _waiting)
              if (file.opened?.isPdf == false) file,
          ];
    return PagesLot([
      for (final file in files) ...file.pages,
    ], name: pdf && files.length == 1 ? name : null);
  }

  /// Everything is dealt with.
  bool get isEmpty => _waiting.isEmpty;

  /// Nothing comes after the one that is [next].
  bool get isLast => _waiting.length == 1;

  /// The first that did not open.
  _In? get _stuck => _waiting.where((file) => file.problem != null).firstOrNull;

  /// Tries the one that did not open again, with [password] if it asked
  /// for one.
  Future<void> retry([String? password]) async {
    final stuck = _stuck!;
    stuck.take(await stuck.file.open(password: password));
  }

  /// Goes on without the one that did not open.
  void leaveOut() => _waiting.remove(_stuck);

  /// [pages] are in the vault. With one of its pages a PDF is done; a
  /// picture that was left out is asked about again.
  void saved(List<InPage> pages) =>
      _waiting.removeWhere((file) => file.pages.any(pages.contains));

  /// Deletes what was copied of all this.
  Future<void> close() async {
    for (final file in _all) {
      await file.drop();
    }
  }
}

/// A file in the inbox, and what is known of it.
final class _In {
  _In(this.file);

  final IncomingFile file;
  OpenedFile? opened;
  IntakeProblem? problem;
  List<InPage> pages = const [];

  bool get isLocked =>
      problem == IntakeProblem.locked || problem == IntakeProblem.wrongPassword;

  void take(Result<OpenedFile, IntakeProblem> result) {
    problem = result.errOrNull;
    opened = result.okOrNull;
    pages = [
      for (var i = 0; i < (opened?.pages.length ?? 0); i++) InPage(opened!, i),
    ];
  }
}
