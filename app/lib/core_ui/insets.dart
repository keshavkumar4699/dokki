/// The system's own strips around the app — the navigation bar at the
/// foot (three buttons, or the gesture handle) and the back-gesture
/// edges on the sides — and how much room the UI leaves them.
///
/// Android draws the app edge to edge, so anything pinned to the bottom
/// of a sheet or screen sits under a three-button bar unless it steps
/// above it, and anything a finger must start dragging near a side edge
/// is taken by the back gesture first.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'tokens.dart';

/// What the foot of a bottom sheet must clear: the navigation bar, or
/// the keyboard while it is up (padding already drops to 0 under it).
double sheetBottomInset(BuildContext context) =>
    MediaQuery.paddingOf(context).bottom +
    MediaQuery.viewInsetsOf(context).bottom;

/// Padding around a surface whose handles are dragged (crop corners,
/// straighten corners): at least [DokkiSpace.lg], and on the sides wide
/// enough that every handle sits inside the app's own touch area rather
/// than the system back-gesture strip, plus a margin for the grab radius.
EdgeInsets dragSurfacePadding(BuildContext context) {
  final gestures = MediaQuery.systemGestureInsetsOf(context);
  return EdgeInsets.fromLTRB(
    math.max(DokkiSpace.lg, gestures.left + DokkiSpace.lg),
    DokkiSpace.lg,
    math.max(DokkiSpace.lg, gestures.right + DokkiSpace.lg),
    DokkiSpace.lg,
  );
}
