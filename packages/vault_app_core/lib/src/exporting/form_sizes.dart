/// The sizes application forms ask for (2026-12-22): exact pixels, a
/// file-size window, JPG. Where each figure comes from — exam and bank
/// notices, PAN, visas — is in docs/DESIGN.md, "Form sizes".
///
/// The common standard comes first: a photo of 3.5 × 4.5 cm, a signature
/// and a left-thumb impression in a wide 3.5 × 1.5 cm box, in a file of a
/// size nearly every form takes. The rest are the exceptions people meet
/// most, and any size can be typed in instead ([FormSize.custom]).
///
/// The pixel size is what the form calls "preferred" and the file size
/// is what it enforces, so an export at one of these sizes keeps the
/// exact pixels and, if the best-quality JPEG is still too small, pads
/// the file up to the minimum (`exportPadToMinimumBytes`).
library;

import 'package:vault_domain/vault_domain.dart';

final class FormSize {
  const FormSize({
    required this.id,
    required this.widthPx,
    required this.heightPx,
    required this.maxKB,
    this.minKB = 0,
    this.widthCm,
    this.heightCm,
    this.fit = FitMode.pad,
  });

  /// A size the user typed in, in pixels.
  const FormSize.custom({
    required this.widthPx,
    required this.heightPx,
    required this.maxKB,
    this.minKB = 0,
    this.fit = FitMode.pad,
  }) : id = customId,
       widthCm = null,
       heightCm = null;

  /// A size the user typed in, in centimetres: print resolution, which is
  /// what "3.5 × 4.5 cm" means to a form that names no pixels.
  FormSize.centimetres(
    double this.widthCm,
    double this.heightCm, {
    required this.maxKB,
    this.minKB = 0,
    this.fit = FitMode.pad,
  }) : id = customId,
       widthPx = pixelsFor(widthCm),
       heightPx = pixelsFor(heightCm);

  /// The [id] of a size the user typed in.
  static const customId = 'custom';

  /// [cm] at 300 dots per inch.
  static int pixelsFor(double cm) => (cm / 2.54 * 300).round();

  /// Key for the size's name in the translations ("photoPassport").
  final String id;
  final int widthPx;
  final int heightPx;

  /// What the notice prints, when it gives centimetres.
  final double? widthCm;
  final double? heightCm;

  /// 0: no minimum.
  final int minKB;
  final int maxKB;

  /// What happens when the picture has another shape: a photo is cut to
  /// fill the frame; a signature or a thumb impression is never cut — it
  /// gets white paper around it.
  final FitMode fit;

  /// width ÷ height, for a crop frame of the same shape.
  double get aspectRatio => widthPx / heightPx;

  /// Exactly these pixels, whatever the picture's own shape ([fit]).
  RasterSpec get raster =>
      RasterSpec(width: widthPx, height: heightPx, fit: fit);

  /// The window, enforced at the top; the pixels never shrink to meet it.
  QualitySpec get quality => QualitySpec(
    minBytes: minKB == 0 ? null : minKB * 1024,
    maxBytes: maxKB * 1024,
    allowDownscale: false,
  );

  Map<String, Object?> get extensions =>
      minKB == 0 ? const {} : const {exportPadToMinimumBytes: true};

  /// `200 × 230 px`.
  String get pixelLabel => '$widthPx × $heightPx px';

  /// `3.5 × 4.5 cm`, or the pixels when the form gives those.
  String get shapeLabel => widthCm == null || heightCm == null
      ? pixelLabel
      : '${_cm(widthCm!)} × ${_cm(heightCm!)} cm';

  /// `20–50 KB`, or `≤ 20 KB` without a minimum (the app has words for
  /// that).
  String get sizeLabel => minKB == 0 ? '≤ $maxKB KB' : '$minKB–$maxKB KB';

  /// The same picture in a file of at most [kb]: the minimum steps out of
  /// the way when the two would leave no room between them.
  FormSize withMaxKB(int kb) => FormSize(
    id: id,
    widthPx: widthPx,
    heightPx: heightPx,
    widthCm: widthCm,
    heightCm: heightCm,
    minKB: minKB <= kb ~/ 2 ? minKB : kb ~/ 2,
    maxKB: kb,
    fit: fit,
  );

  @override
  bool operator ==(Object other) =>
      other is FormSize &&
      other.id == id &&
      other.widthPx == widthPx &&
      other.heightPx == heightPx &&
      other.widthCm == widthCm &&
      other.heightCm == heightCm &&
      other.minKB == minKB &&
      other.maxKB == maxKB &&
      other.fit == fit;

  @override
  int get hashCode => Object.hash(id, widthPx, heightPx, minKB, maxKB);

  static String _cm(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);
}

// ── Photo ───────────────────────────────────────────────────────────────

/// 3.5 × 4.5 cm: exam bodies, recruitment boards, most online forms.
const formPhoto = FormSize(
  id: 'photoPassport',
  widthPx: 413,
  heightPx: 531,
  widthCm: 3.5,
  heightCm: 4.5,
  minKB: 20,
  maxKB: 50,
  fit: FitMode.cover,
);

/// Bank recruitment (IBPS, SBI and the banks' own forms): 200 × 230 px.
const formPhotoBank = FormSize(
  id: 'photoBank',
  widthPx: 200,
  heightPx: 230,
  minKB: 20,
  maxKB: 50,
  fit: FitMode.cover,
);

/// PAN card: 2.5 cm wide, 3.5 cm high at 200 dpi, at most 20 KB.
const formPhotoPan = FormSize(
  id: 'photoPan',
  widthPx: 197,
  heightPx: 276,
  widthCm: 2.5,
  heightCm: 3.5,
  maxKB: 20,
  fit: FitMode.cover,
);

/// A 2 × 2 in visa photo: 600 × 600 px, at most 240 KB.
const formPhotoVisa = FormSize(
  id: 'photoVisa',
  widthPx: 600,
  heightPx: 600,
  maxKB: 240,
  fit: FitMode.cover,
);

/// A 4 × 6 in postcard photo: 800 × 1200 px, 10–200 KB.
const formPhotoPostcard = FormSize(
  id: 'photoPostcard',
  widthPx: 800,
  heightPx: 1200,
  minKB: 10,
  maxKB: 200,
  fit: FitMode.cover,
);

// ── Signature ───────────────────────────────────────────────────────────

/// 3.5 × 1.5 cm: the usual signature box.
const formSignature = FormSize(
  id: 'signBox',
  widthPx: 413,
  heightPx: 177,
  widthCm: 3.5,
  heightCm: 1.5,
  minKB: 10,
  maxKB: 20,
);

/// Bank recruitment: 140 × 60 px.
const formSignatureBank = FormSize(
  id: 'signBank',
  widthPx: 140,
  heightPx: 60,
  minKB: 10,
  maxKB: 20,
);

/// SSC: 6 × 2 cm.
const formSignatureWide = FormSize(
  id: 'signWide',
  widthPx: 709,
  heightPx: 236,
  widthCm: 6,
  heightCm: 2,
  minKB: 10,
  maxKB: 20,
);

/// PAN card: 4.5 × 2 cm at 200 dpi, at most 10 KB.
const formSignaturePan = FormSize(
  id: 'signPan',
  widthPx: 354,
  heightPx: 157,
  widthCm: 4.5,
  heightCm: 2,
  maxKB: 10,
);

// ── Thumb impression ────────────────────────────────────────────────────

/// The left thumb across a wide 3.5 × 1.5 cm box, like the signature.
const formThumb = FormSize(
  id: 'thumbBox',
  widthPx: 413,
  heightPx: 177,
  widthCm: 3.5,
  heightCm: 1.5,
  minKB: 20,
  maxKB: 50,
);

/// Bank recruitment: a square 3 × 3 cm, 240 × 240 px.
const formThumbBank = FormSize(
  id: 'thumbBank',
  widthPx: 240,
  heightPx: 240,
  widthCm: 3,
  heightCm: 3,
  minKB: 20,
  maxKB: 50,
);

// ── Document ────────────────────────────────────────────────────────────

/// A handwritten declaration: 10 × 5 cm, 800 × 400 px, 50–100 KB.
const formDeclaration = FormSize(
  id: 'declaration',
  widthPx: 800,
  heightPx: 400,
  minKB: 50,
  maxKB: 100,
);

/// The form sizes offered for an entry of [type], the usual one first. An
/// ID leaves as a card on a page, so it has none.
List<FormSize> formSizesFor(EntryType type) => switch (type) {
  EntryType.photo => const [
    formPhoto,
    formPhotoBank,
    formPhotoPan,
    formPhotoVisa,
    formPhotoPostcard,
  ],
  EntryType.signature => const [
    formSignature,
    formSignatureBank,
    formSignatureWide,
    formSignaturePan,
  ],
  EntryType.thumbprint => const [formThumb, formThumbBank],
  EntryType.document => const [formDeclaration],
  EntryType.id => const [],
};
