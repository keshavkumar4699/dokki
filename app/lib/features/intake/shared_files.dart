/// What other apps share to dokki (2026-12-28): an Aadhaar from DigiLocker,
/// a marksheet somebody sent on WhatsApp. One tap says what it is; then
/// come the editor and the name, as for a picture from the camera.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../bootstrap/intake.dart';
import '../../bootstrap/providers.dart';
import '../../core_ui/feedback.dart';
import '../../l10n/l10n.dart';
import '../capture_import/capture_flow.dart';
import '../capture_import/scan_outcome.dart';
import '../entry_detail/edit_screen.dart';
import 'inbox.dart';
import 'take_in_sheet.dart';

/// Asks about shared files as soon as they are there, over whatever is on
/// the screen. Stands with the tabs: a vault that is locked, or not set up
/// yet, comes first, and the files wait for it.
class SharedFiles extends ConsumerStatefulWidget {
  const SharedFiles({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<SharedFiles> createState() => _SharedFilesState();
}

class _SharedFilesState extends ConsumerState<SharedFiles> {
  late final FileIntake _intake = ref.read(appBootProvider).intake;
  late final StreamSubscription<void> _arrivals;

  /// Files are being dealt with.
  bool _taking = false;

  @override
  void initState() {
    super.initState();
    _arrivals = _intake.arrivals.listen((_) => unawaited(_look(more: true)));
    ref.listenManual<bool>(vaultOpenProvider, (_, open) {
      if (open) {
        unawaited(_look());
      }
    });
    // dokki may have been opened by a share.
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_look()));
  }

  @override
  void dispose() {
    unawaited(_arrivals.cancel());
    super.dispose();
  }

  /// Deals with what is there. With [more], something has just come.
  Future<void> _look({bool more = false}) async {
    if (!mounted || !ref.read(vaultOpenProvider)) {
      return;
    }
    if (_taking) {
      if (more) {
        // The one before may be in the editor still, unsaved.
        showDone(
          ScaffoldMessenger.of(context),
          context.l10n.intakeNext,
          icon: Icons.move_to_inbox_rounded,
        );
      }
      return;
    }
    _taking = true;
    try {
      await takeShared(AddPlace.of(context), _intake);
    } finally {
      _taking = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Takes in what other apps shared, one item after the other, until
/// nothing is left; what comes meanwhile is next. Leaving the editor asks
/// again; closing the sheet leaves out all that came with it.
Future<void> takeShared(AddPlace place, FileIntake intake) async {
  var files = await intake.arrived();
  while (files.isNotEmpty && place.navigator.mounted) {
    final inbox = Inbox(files);
    final last = await _takeIn(place, inbox);
    await inbox.close();
    files = await intake.arrived();
    if (last != null) {
      // The page of what is saved opens when nothing else is to come: the
      // next question would be under it.
      files.isEmpty ? place.show(last) : place.tell(last);
    }
  }
}

/// Goes through [inbox]. What was saved last, unless the user ended it.
Future<EditorResult?> _takeIn(AddPlace place, Inbox inbox) async {
  while (place.navigator.mounted) {
    final taken = await showTakeInSheet(place.navigator, inbox);
    if (taken == null || !place.navigator.mounted) {
      break;
    }
    final saved = await showEntryEditor(
      place.navigator,
      EditNew(taken.type, ScanOutcome(shotsOf(taken.pages))),
    );
    if (saved == null) {
      continue;
    }
    inbox.saved(taken.pages);
    if (inbox.isEmpty) {
      return saved;
    }
    place.tell(saved);
  }
  return null;
}
