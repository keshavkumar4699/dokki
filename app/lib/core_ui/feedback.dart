/// What the app says after the user does something (2026-12-02): one
/// pattern everywhere, so the user always knows what just happened, can
/// take it back, and knows what to do next.
///
/// - [showDone]: it worked — and, where there is an obvious next step,
///   that step as the snackbar's one action.
/// - [showRemoved]: it is gone — with Undo. The removal itself waits for
///   the snackbar to go ([PendingRemovals]), so Undo is exact.
/// - [showFailure] / [showFailureSnack]: it did not work — what happened,
///   what is still safe, and the way out as one button (Retry, Open
///   settings, Free up space, …).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_domain/vault_domain.dart';

import '../bootstrap/app_boot.dart';
import '../bootstrap/pending_removals.dart';
import '../bootstrap/providers.dart';
import '../l10n/l10n.dart';
import 'failure_messages.dart';
import 'tokens.dart';
import 'widgets/common.dart';

/// How long a message with a way back (Undo, a next step) stays up.
const undoWindow = Duration(seconds: 6);

/// Opens a phone settings page; [AppBoot.openSystemSettings].
typedef OpenSettings = Future<bool> Function(SystemSettingsPage page);

/// A snackbar with an action stays up forever unless told otherwise
/// (Flutter's `persist` default): ours time out, so an Undo window ends
/// and the removal happens — except for someone navigating with
/// accessibility services, who gets as long as they need.
bool _persist(ScaffoldMessengerState messenger) =>
    MediaQuery.maybeAccessibleNavigationOf(messenger.context) ?? false;

/// A message with at most one button. The button stands beside the words;
/// with large text it goes under them, or neither would have room.
SnackBar _snack(
  ScaffoldMessengerState messenger, {
  required Widget content,
  required Duration duration,
  String? label,
  VoidCallback? onPressed,
}) {
  final act = label != null && onPressed != null;
  final under = largeText(
    MediaQuery.maybeTextScalerOf(messenger.context) ?? TextScaler.noScaling,
  );
  return SnackBar(
    content: act && under
        ? _Stacked(label: label, onPressed: onPressed, child: content)
        : content,
    action: act && !under
        ? SnackBarAction(label: label, onPressed: onPressed)
        : null,
    duration: duration,
    persist: _persist(messenger),
  );
}

/// It worked: [message], and the next step as the one action when there
/// is an obvious one ([nextLabel] + [onNext]).
void showDone(
  ScaffoldMessengerState messenger,
  String message, {
  IconData icon = Icons.check_circle_outline_rounded,
  String? nextLabel,
  VoidCallback? onNext,
}) {
  final next = nextLabel != null && onNext != null;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      _snack(
        messenger,
        content: _Line(icon: icon, text: message),
        label: next ? nextLabel : null,
        onPressed: onNext,
        duration: next ? undoWindow : const Duration(seconds: 4),
      ),
    );
}

/// It is gone — with Undo. [id] (an entry, page or person) disappears
/// from every list at once; [commit] removes it for real when the
/// snackbar goes any way but Undo (timed out, swiped, replaced by the
/// next message) or the app leaves the foreground. [onUndo] runs after
/// it is back, for a screen that wants to show it again.
void showRemoved({
  required ScaffoldMessengerState messenger,
  required AppLocalizations l,
  required PendingRemovals removals,
  required String id,
  required RemovalCommit commit,
  required String message,
  OpenSettings? openSettings,
  VoidCallback? onUndo,
}) {
  removals.hold(id, commit);
  // The removal showing now (if any) settles as this one replaces it.
  messenger.hideCurrentSnackBar();
  final shown = messenger.showSnackBar(
    _snack(
      messenger,
      content: _Line(icon: Icons.delete_outline_rounded, text: message),
      label: l.commonUndo,
      onPressed: () {
        removals.restore(id);
        onUndo?.call();
      },
      duration: undoWindow,
    ),
  );
  unawaited(
    shown.closed.then((reason) async {
      if (reason == SnackBarClosedReason.action) {
        return;
      }
      final done = await removals.commit(id);
      if (done case Err(:final error)) {
        // Nothing was removed (the item is back in its lists); Retry is
        // the same removal, Undo and all.
        showFailure(
          messenger,
          l,
          error,
          openSettings: openSettings,
          onRetry: () => showRemoved(
            messenger: messenger,
            l: l,
            removals: removals,
            id: id,
            commit: commit,
            message: message,
            openSettings: openSettings,
            onUndo: onUndo,
          ),
        );
      }
    }),
  );
}

/// The button that gets the user out of [copy]'s failure, or `null` when
/// there is none here: Retry needs [onRetry]; the phone-settings fixes
/// need [openSettings]; the rest are the caller's ([onFix]).
VoidCallback? failureAction(
  FailureCopy copy, {
  VoidCallback? onRetry,
  VoidCallback? onFix,
  OpenSettings? openSettings,
}) => switch (copy.fix) {
  null => null,
  FailureFix.retry => onRetry,
  FailureFix.openSecuritySettings =>
    openSettings == null
        ? null
        : () => unawaited(openSettings(SystemSettingsPage.security)),
  FailureFix.freeUpSpace =>
    openSettings == null
        ? null
        : () => unawaited(openSettings(SystemSettingsPage.storage)),
  _ => onFix,
};

/// It did not work: what happened, what is still safe, and the way out.
void showFailure(
  ScaffoldMessengerState messenger,
  AppLocalizations l,
  VaultFailure failure, {
  VoidCallback? onRetry,
  VoidCallback? onFix,
  OpenSettings? openSettings,
}) {
  final copy = describeFailure(l, failure);
  final act = failureAction(
    copy,
    onRetry: onRetry,
    onFix: onFix,
    openSettings: openSettings,
  );
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      _snack(
        messenger,
        content: FailureMessage(copy),
        label: copy.action,
        onPressed: act,
        // Long enough to read three lines, longer with a button to reach.
        duration: Duration(seconds: act == null ? 6 : 8),
      ),
    );
}

/// [showFailure] from a widget: messenger, words and the phone's settings
/// come from [context].
void showFailureSnack(
  BuildContext context,
  VaultFailure failure, {
  VoidCallback? onRetry,
  VoidCallback? onFix,
}) => showFailure(
  ScaffoldMessenger.of(context),
  context.l10n,
  failure,
  onRetry: onRetry,
  onFix: onFix,
  openSettings: openSettingsFrom(context),
);

/// The phone-settings opener, reachable from any widget under the app.
OpenSettings openSettingsFrom(BuildContext context) =>
    ProviderScope.containerOf(
      context,
      listen: false,
    ).read(appBootProvider).openSystemSettings;

/// A failure as three lines: the title, what happened, and — with a
/// shield — what is still safe. Colours follow the surrounding text, so it
/// reads on a snackbar and on a page alike.
class FailureMessage extends StatelessWidget {
  const FailureMessage(this.copy, {this.center = false, super.key});

  final FailureCopy copy;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style;
    final align = center ? TextAlign.center : TextAlign.start;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          copy.title,
          textAlign: align,
          style: base.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(copy.detail, textAlign: align),
        if (copy.safe case final safe?) ...[
          const SizedBox(height: DokkiSpace.xs),
          Row(
            mainAxisSize: center ? MainAxisSize.min : MainAxisSize.max,
            children: [
              Icon(
                Icons.verified_user_outlined,
                size: 16,
                color: base.color?.withValues(alpha: 0.85),
              ),
              const SizedBox(width: DokkiSpace.xs),
              Flexible(
                child: Text(
                  safe,
                  textAlign: align,
                  style: base.copyWith(
                    color: base.color?.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// A message with its button on a line of its own.
class _Stacked extends StatefulWidget {
  const _Stacked({
    required this.child,
    required this.label,
    required this.onPressed,
  });

  final Widget child;
  final String label;
  final VoidCallback onPressed;

  @override
  State<_Stacked> createState() => _StackedState();
}

class _StackedState extends State<_Stacked> {
  bool _pressed = false;

  /// Once, and the message goes, as with a [SnackBarAction].
  void _act() {
    if (_pressed) {
      return;
    }
    _pressed = true;
    widget.onPressed();
    ScaffoldMessenger.of(
      context,
    ).hideCurrentSnackBar(reason: SnackBarClosedReason.action);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      widget.child,
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: TextButton(
          onPressed: _act,
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.inversePrimary,
          ),
          child: Text(widget.label),
        ),
      ),
    ],
  );
}

/// An icon and a line, in the snackbar's own colours.
class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style;
    return Row(
      children: [
        Icon(icon, size: 20, color: style.color),
        const SizedBox(width: DokkiSpace.md),
        Expanded(child: Text(text)),
      ],
    );
  }
}

/// A failure filling a page (an item that would not load, a vault that
/// would not open): what happened, what is still safe, the way out, and
/// — never a dead end — the way back.
class FailureState extends StatelessWidget {
  const FailureState({
    required this.copy,
    this.onRetry,
    this.onFix,
    this.onBack,
    this.icon = Icons.error_outline_rounded,
    super.key,
  });

  final FailureCopy copy;
  final VoidCallback? onRetry;
  final VoidCallback? onFix;
  final VoidCallback? onBack;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final act = failureAction(
      copy,
      onRetry: onRetry,
      onFix: onFix,
      openSettings: openSettingsFrom(context),
    );
    return EmptyState(
      icon: icon,
      title: copy.title,
      message: copy.detail,
      action: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (copy.safe case final safe?)
            Padding(
              padding: const EdgeInsets.only(bottom: DokkiSpace.lg),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    size: 18,
                    color: scheme.tertiary,
                  ),
                  const SizedBox(width: DokkiSpace.sm),
                  Flexible(
                    child: Text(
                      safe,
                      style: Theme.of(
                        context,
                      ).textTheme.labelLarge?.copyWith(color: scheme.tertiary),
                    ),
                  ),
                ],
              ),
            ),
          if (act != null && copy.action != null)
            FilledButton(onPressed: act, child: Text(copy.action!)),
          if (onBack != null) ...[
            const SizedBox(height: DokkiSpace.sm),
            TextButton(onPressed: onBack, child: Text(context.l10n.commonBack)),
          ],
        ],
      ),
    );
  }
}
