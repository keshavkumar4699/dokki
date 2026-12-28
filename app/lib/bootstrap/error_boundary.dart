/// The ONE translation boundary of the app layer (§12.3): the few native
/// calls the composition root makes directly (the share sheet) come back
/// as [VaultFailure]s like everything else.
library;

import 'dart:io' show File, FileSystemException;

import 'package:platform_android/platform_android.dart'
    show NativeFailure, NativeStorageIo, NativeUserCancelled;
import 'package:vault_domain/vault_domain.dart';

import 'boot_failure.dart';
import 'intake.dart' show IntakeProblem;
import 'scanner.dart' show ScannerProblem;

/// Reads a small settings file, or null if it is missing or unreadable.
/// For preferences whose absence is a valid answer (the language choice):
/// a corrupt file must never stop the app from starting.
Future<String?> readFileQuietly(File file) async {
  try {
    return file.existsSync() ? await file.readAsString() : null;
  } on FileSystemException {
    return null;
  } on FormatException {
    return null; // not UTF-8
  }
}

/// Writes (or, for null, deletes) a small settings file. False if the disk
/// refused; the setting still applies for this run, it just won't persist.
Future<bool> writeFileQuietly(File file, String? contents) async {
  try {
    if (contents == null) {
      if (file.existsSync()) {
        await file.delete();
      }
    } else {
      await file.writeAsString(contents, flush: true);
    }
    return true;
  } on FileSystemException {
    return false;
  }
}

/// Runs stage-1 boot. Anything it throws becomes a [BootFailure] the app
/// can show, instead of an uncaught exception before `runApp` — which on a
/// phone is a black screen and a crash dialog, with no word about why.
Future<({T? value, BootFailure? failure})> guardBoot<T>(
  Future<T> Function() body,
) async {
  try {
    return (value: await body(), failure: null);
  } on BootFailure catch (failure) {
    return (value: null, failure: failure);
  } on Object catch (e) {
    // Deliberately broad: this is the last line before `runApp`, and any
    // throwable here — Exception or Error — must become a screen.
    return (value: null, failure: BootFailure(BootFailureReason.unexpected, e));
  }
}

/// Runs a scanner call: the camera's refusals become [ScannerProblem]s.
Future<Result<T, ScannerProblem>> guardScanner<T>(
  Future<T> Function() body,
) async {
  try {
    return Ok(await body());
  } on NativeFailure catch (e) {
    return Err(switch (e.code) {
      'PERMISSION_DENIED' => ScannerProblem.permissionDenied,
      'NO_CAMERA' || 'MISSING_PLUGIN' => ScannerProblem.noCamera,
      _ => ScannerProblem.failed,
    });
  }
}

/// Takes a file in: what is wrong with it becomes an [IntakeProblem].
Future<Result<T, IntakeProblem>> guardIntake<T>(
  Future<T> Function() body,
) async {
  try {
    return Ok(await body());
  } on NativeFailure catch (e) {
    return Err(switch (e.code) {
      'PDF_LOCKED' => IntakeProblem.locked,
      'PDF_WRONG_PASSWORD' => IntakeProblem.wrongPassword,
      'PDF_OTHER_LOCK' => IntakeProblem.otherLock,
      'UNSUPPORTED_FORMAT' => IntakeProblem.unsupported,
      'UNREADABLE' ||
      'DECODE_TOO_LARGE' ||
      'OUT_OF_MEMORY' => IntakeProblem.unreadable,
      'TOO_LARGE' => IntakeProblem.tooLarge,
      'GONE' => IntakeProblem.gone,
      _ => IntakeProblem.failed,
    });
  }
}

/// Reads one page of a PDF from [draw], which makes a file of it. For who
/// reads it, a page that cannot be drawn is a file that is damaged.
Stream<List<int>> readDrawn(Future<File> Function() draw) async* {
  final File file;
  try {
    file = await draw();
  } on NativeFailure catch (e) {
    throw FormatException('page: ${e.code}');
  }
  try {
    yield* file.openRead();
  } finally {
    await deleteQuietly(file);
  }
}

/// Deletes a file the app wrote and no longer needs; already gone is fine.
Future<void> deleteQuietly(File file) async {
  try {
    if (file.existsSync()) {
      await file.delete();
    }
  } on FileSystemException {
    // A shot the scanner sweeps on its next start anyway.
  }
}

/// Runs a share-sheet call, translating the plugin's failures.
Future<Result<T, VaultFailure>> guardShare<T>(Future<T> Function() body) async {
  try {
    return Ok(await body());
  } on NativeUserCancelled catch (e, s) {
    // No activity to show a sheet on (backgrounded mid-tap).
    return Err(OperationCancelled(cause: e, trace: s));
  } on NativeStorageIo catch (e, s) {
    return Err(StorageIoFailure('share', cause: e, trace: s));
  } on NativeFailure catch (e, s) {
    return Err(StorageIoFailure('share: ${e.code}', cause: e, trace: s));
  }
}
