/// The user themselves: their face, and the way to their own page.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/thumbnail_image.dart';
import '../../routing/routes.dart';
import '../kit/kit_providers.dart';
import 'person_avatar.dart';
import 'person_sheet.dart';

/// Opens the user's own page — or, while dokki does not know them, the
/// sheet that asks who they are.
void openOwnPage(BuildContext context, WidgetRef ref) {
  final own = ref.read(ownFolderProvider);
  unawaited(
    own == null
        ? showPersonSheet(context, self: true)
        : context.push(Routes.folder(own.id)),
  );
}

/// The user's own face — the picture on their page, or the photo they put
/// in their kit; never one dokki picked.
class OwnFace extends ConsumerWidget {
  const OwnFace({super.key});

  static const size = 62.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final own = ref.watch(ownFolderProvider);
    final inKit = ref.watch(kitProvider(null))[KitSlot.photo]?.coverVersionId;
    final photo = own?.photo;
    return ClipRRect(
      borderRadius: BorderRadius.circular(DokkiRadius.tile),
      child: SizedBox.square(
        dimension: size,
        child: photo != null
            ? Image.memory(photo, fit: BoxFit.cover, gaplessPlayback: true)
            : inKit != null
            ? ThumbnailImage(
                versionId: inKit,
                size: ThumbnailSizeClass.s,
                type: EntryType.photo,
              )
            : ColoredBox(
                color: DokkiColors.sky,
                child: Center(
                  child: own == null
                      ? const Icon(
                          Icons.person_add_alt_1_rounded,
                          color: DokkiColors.ink,
                          size: 28,
                        )
                      : Text(
                          PersonAvatar.initials(own.name),
                          textScaler: TextScaler.noScaling,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(color: DokkiColors.ink),
                        ),
                ),
              ),
      ),
    );
  }
}
