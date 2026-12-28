/// What can be put on a copy before it leaves (2026-12-28), and the words
/// that go on it.
///
/// The buttons speak the user's language. What is written on the paper is
/// English to begin with, because the office that gets it asked for "Self
/// attested" — and every word of it can be changed.
library;

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

enum CopyTool {
  /// The user's signature with "Self attested" under it.
  sign(Icons.draw_rounded),

  /// What the copy may be used for, across the whole of it.
  purpose(Icons.approval_rounded),

  /// Bars over what nobody needs to see.
  hide(Icons.visibility_off_rounded),

  /// The name and the date along the foot of a photo.
  named(Icons.badge_rounded),

  /// The signature in a box below the photo, both in one picture.
  under(Icons.draw_rounded),

  /// More papers in the same file.
  add(Icons.note_add_rounded);

  const CopyTool(this.icon);

  final IconData icon;

  /// "Sign": on the button under the picture.
  String label(AppLocalizations l) => l.copyTool(name);
}

/// What a copy is asked for most.
enum CopyPurpose {
  kyc('KYC'),
  bank('bank account'),
  sim('SIM card'),
  exam('exam form'),
  job('job application'),
  loan('loan');

  const CopyPurpose(this._what);

  final String _what;

  /// "SIM card", in the user's language.
  String label(AppLocalizations l) => l.copyPurpose(name);

  /// What is written on the copy.
  String get written => 'Only for $_what';

  /// The one that writes [text], if any does.
  static CopyPurpose? of(String? text) =>
      values.where((purpose) => purpose.written == text).firstOrNull;
}

/// Under a signature, unless the user has other words for it.
const selfAttested = 'Self attested';

/// "28-12-2026", the way Indian forms write a date.
String dateOnPaper(DateTime day) =>
    '${'${day.day}'.padLeft(2, '0')}-'
    '${'${day.month}'.padLeft(2, '0')}-${day.year}';

/// What a file is called after what was put on it: "Aadhaar card masked
/// only for KYC". Portals refuse names in other scripts more often than
/// not, so this is not translated.
String copyTitle(
  String title, {
  bool signed = false,
  String? purpose,
  bool covered = false,
  bool named = false,
  bool joined = false,
}) => [
  title,
  if (covered) 'masked',
  if (named && joined)
    'with name and signature'
  else if (named)
    'with name and date'
  else if (joined)
    'with signature',
  if (signed) 'self attested',
  // "Only for KYC" goes on as "only for KYC".
  if (purpose != null && purpose.isNotEmpty)
    purpose[0].toLowerCase() + purpose.substring(1),
].join(' ');
