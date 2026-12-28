/// Files from outside, as the features see them: shared to dokki by
/// another app, or picked among the phone's own files. A picture is one
/// page, a PDF has as many as it has. The plugin behind it lives in the
/// composition root; nothing here names it.
library;

import 'dart:typed_data';

import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

/// Why a file is not taken in.
enum IntakeProblem {
  /// A PDF that needs its password.
  locked,

  /// Not that password.
  wrongPassword,

  /// No password opens it: a certificate would, or its maker's own app.
  otherLock,

  /// Neither a picture nor a PDF.
  unsupported,

  /// Damaged, or too much for this phone.
  unreadable,
  tooLarge,

  /// The other app kept it to itself, or it is deleted.
  gone,

  /// Anything else; trying again may help.
  failed,
}

/// A file that was handed to dokki. Nothing of it is read before [open],
/// and it is only kept once its pages are saved: [drop] ends it.
abstract interface class IncomingFile {
  /// What it is called where it comes from, if that is known.
  String? get name;

  /// Finds out what it is. A locked PDF needs its [password]; it can be
  /// asked for as often as it takes.
  Future<Result<OpenedFile, IntakeProblem>> open({String? password});

  /// Deletes what was copied of it. Its pages cannot be read afterwards.
  Future<void> drop();
}

/// What a file turned out to hold.
final class OpenedFile {
  const OpenedFile({
    required this.pages,
    required this.isPdf,
    required this.glance,
  });

  /// One picture, or a PDF's pages in their order. A page is drawn when it
  /// is read, so a long PDF costs nothing until then.
  final List<ImportSource> pages;
  final bool isPdf;

  /// Page [index] as a small picture, or `null` when it cannot be drawn.
  final Future<Uint8List?> Function(int index) glance;
}

abstract interface class FileIntake {
  /// Another app shared something: it is in [arrived].
  Stream<void> get arrivals;

  /// What was shared and not asked for yet; every file is named once.
  Future<List<IncomingFile>> arrived();

  /// The phone's file picker, on pictures and PDFs. Empty when the user
  /// thought better of it.
  Future<Result<List<IncomingFile>, IntakeProblem>> pick({
    required bool several,
  });
}

/// Hosts without the plugin (desktop runs, tests): nothing comes in.
final class NoIntake implements FileIntake {
  const NoIntake();

  @override
  Stream<void> get arrivals => const Stream.empty();

  @override
  Future<List<IncomingFile>> arrived() async => const [];

  @override
  Future<Result<List<IncomingFile>, IntakeProblem>> pick({
    required bool several,
  }) async => const Err(IntakeProblem.failed);
}
