/// Pictures on their way into the editor, from the camera, the gallery or
/// a file.
library;

import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'shot_frame.dart';

/// Where a new item comes from. The camera has the gallery and the phone's
/// files on it as well; these are the ways straight there.
enum AddFrom { camera, gallery, files }

/// One picture from the camera, the gallery or a PDF.
final class ScanShot {
  const ScanShot(
    this.source, {
    this.sealed,
    this.outline,
    this.frame,
    this.whole = false,
  });

  final ImportSource source;

  /// Already in the vault's own storage: pictures taken while the camera
  /// goes on to the next do not wait for it as plain files.
  final ImportedBlob? sealed;

  /// The corners of the page or card as the camera traced them when the
  /// shot was taken (`[x0, y0, … x3, y3]`, 0–1, upright); `null` when it
  /// saw none.
  final List<double>? outline;

  /// The frame that was over the picture: the shot is cut to it. `null`
  /// for a traced page, a picked file, or no frame.
  final ShotFrame? frame;

  /// The picture is the page itself, edge to edge, drawn from a PDF: there
  /// is no desk around it to cut away.
  final bool whole;
}

/// What the scanner hands back.
final class ScanOutcome {
  const ScanOutcome(this.shots, {this.type, this.discard});

  final List<ScanShot> shots;

  /// The kind chosen in the camera (the Add button's); `null` when the
  /// kind was fixed by the caller.
  final EntryType? type;

  /// Drops the plaintext files behind the shots once they are sealed.
  final Future<void> Function()? discard;

  ScanOutcome withType(EntryType type) =>
      ScanOutcome(shots, type: type, discard: discard);
}

/// How many pictures one item of [type] is made of at most: any number for
/// a document's pages, two for a card.
int? mostPicturesOf(EntryType type) => switch (type) {
  EntryType.document => null,
  EntryType.id => 2,
  _ => 1,
};
