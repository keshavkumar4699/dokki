/// PDFs and pictures from among the phone's files, for something that is
/// being added (2026-12-28): the way to an e-Aadhaar in the Downloads,
/// which the gallery does not show.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/feedback.dart';
import '../../l10n/l10n.dart';
import '../capture_import/scan_outcome.dart';
import 'inbox.dart';
import 'take_in_sheet.dart';

/// Lets the user pick files for one item of [type], which takes [most]
/// pictures at most, and gives them back as what the camera would have
/// taken. Asks for a PDF's password, and which of its pages, where that is
/// the question. `null`: nothing.
Future<ScanOutcome?> pickFromFiles(
  NavigatorState navigator, {
  required EntryType type,
  int? most,
}) async {
  final context = navigator.context;
  final l = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final intake = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(appBootProvider).intake;
  final picked = await intake.pick(several: most != 1);
  if (picked case Err(:final error)) {
    showDone(
      messenger,
      l.intakeProblem(error.name),
      icon: Icons.error_outline_rounded,
    );
    return null;
  }
  final files = picked.okOrNull!;
  if (files.isEmpty) {
    return null;
  }
  final inbox = Inbox(files, together: true);
  await _aMoment(inbox.open());
  final lot = inbox.isOpen ? inbox.next : null;
  final taken = lot is PagesLot && lot.asksNothing(most)
      ? (type: type, pages: lot.pages)
      : navigator.mounted
      ? await showTakeInSheet(navigator, inbox, type: type, most: most)
      : null;
  if (taken == null) {
    await inbox.close();
    return null;
  }
  return ScanOutcome(shotsOf(taken.pages), discard: inbox.close);
}

/// Waits for [job], but only as long as nobody minds: a sheet that is gone
/// again before it has come up would only flicker.
Future<void> _aMoment(Future<void> job) async {
  final over = Completer<void>();
  final timer = Timer(const Duration(milliseconds: 400), over.complete);
  await Future.any([job, over.future]);
  timer.cancel();
}
