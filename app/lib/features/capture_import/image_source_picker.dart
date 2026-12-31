/// Camera / gallery capture, adapted to the application layer's
/// `ImportSource`. The picked file is streamed straight into the sealed
/// blob store; no `Uint8List` of the whole image is ever held here.
library;

import 'package:image_picker/image_picker.dart';
import 'package:vault_app_core/vault_app_core.dart';

enum CaptureSource { camera, gallery }

final class ImageSourcePicker {
  ImageSourcePicker({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Returns `null` when the user backs out of the picker.
  Future<ImportSource?> pick(CaptureSource source) async {
    final file = await _picker.pickImage(
      source: switch (source) {
        CaptureSource.camera => ImageSource.camera,
        CaptureSource.gallery => ImageSource.gallery,
      },
      // The image processor bakes EXIF orientation; keep the original
      // pixels — no picker-side re-encode that would alter the bytes.
      requestFullMetadata: false,
    );
    return file == null ? null : await toImportSource(file);
  }

  /// Several at once: a document's pages, or [most] (two or more) such as
  /// a card's two sides. Older phones let more be picked; the first ones
  /// count then.
  Future<List<ImportSource>> pickMany({int? most}) async {
    final files = await _picker.pickMultiImage(
      limit: most,
      requestFullMetadata: false,
    );
    return [
      for (final file in files.take(most ?? files.length))
        await toImportSource(file),
    ];
  }

  static Future<ImportSource> toImportSource(XFile file) async => ImportSource(
    open: file.openRead,
    byteSize: await file.length(),
    mimeHint: file.mimeType,
    displayName: titleFromFileName(file.name),
  );
}
