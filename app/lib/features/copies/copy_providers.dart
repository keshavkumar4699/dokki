/// What the screens of a copy read besides the vault itself.
library;

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/copy_marks.dart';

/// How the user marks their copies, remembered on this phone.
final copyHabitsProvider = AsyncNotifierProvider<CopyHabitsKeeper, CopyHabits>(
  CopyHabitsKeeper.new,
);

final class CopyHabitsKeeper extends AsyncNotifier<CopyHabits> {
  @override
  Future<CopyHabits> build() => ref.watch(appGraphProvider).copyMemory.load();

  /// Changes something about them. If the phone refuses to write it, it
  /// still holds until dokki is closed.
  Future<void> change(CopyHabits Function(CopyHabits now) how) async {
    // What was kept has to be there first, or it would be written over.
    final next = how(await future);
    state = AsyncData(next);
    await ref.read(appGraphProvider).copyMemory.keep(next);
  }
}

/// How light every place of a picture is, small: a byte a pixel.
typedef Luma = ({Uint8List bytes, int width, int height});

/// [Luma] of a page, to find room on it for a signature. `null`: it could
/// not be read, and the signature goes where it usually does.
final pageLumaProvider = FutureProvider.autoDispose.family<Luma?, VersionId>((
  ref,
  id,
) async {
  final bytes = await ref.watch(
    thumbnailBytesProvider((versionId: id, size: ThumbnailSizeClass.m)).future,
  );
  final codec = await ui.instantiateImageCodec(bytes, targetWidth: 200);
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  final (width, height) = (image.width, image.height);
  final raw = await image.toByteData();
  image.dispose();
  if (raw == null) {
    return null;
  }
  final luma = Uint8List(width * height);
  for (var i = 0; i < luma.length; i++) {
    luma[i] =
        (raw.getUint8(i * 4) * 77 +
            raw.getUint8(i * 4 + 1) * 150 +
            raw.getUint8(i * 4 + 2) * 29) >>
        8;
  }
  return (bytes: luma, width: width, height: height);
});

/// Makes a signature's ink out of its bytes; the tests have their own.
final inkDecoderProvider =
    Provider<Future<InkPicture?> Function(Uint8List bytes)>(
      (_) => InkPicture.decode,
    );
