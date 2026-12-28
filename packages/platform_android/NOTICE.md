# Third-party files in this package

[LICENSE](LICENSE) holds the licence texts. Flutter puts them into every
build of the app, in `flutter_assets/NOTICES.Z`.

## Sounds — `android/src/main/res/raw/dokki_*.ogg`

Four files of the UI SFX library's "soft" set, unchanged except for their
names:

| File | Original | When it plays |
|---|---|---|
| `dokki_open.ogg` | `unlock` | the vault opens |
| `dokki_snap.ogg` | `snap` | a shot is taken |
| `dokki_done.ogg` | `success` | something was saved, downloaded or shared |
| `dokki_ready.ogg` | `achievement` | a place in the form kit is filled |

- Project: <https://github.com/romainsimon/uisfx>, commit
  `2001f3dac2d1cf86ad99cbad5cef222c3a8b9082`, taken from the npm package
  `@wubbleai/community-sfx` 0.1.0, which redistributes it unmodified.
- Licence: CC0 1.0 (public domain dedication); no attribution required.
  <https://creativecommons.org/publicdomain/zero/1.0/legalcode>

## Cutting a person out — `android/src/main/assets/birefnet_lite.tflite`

The network that draws the line round a person for the backdrop (BiRefNet
Lite, 48 MB), used by `CutoutNet`.

- By Peng Zheng and others: <https://github.com/ZhengPeng7/BiRefNet>, paper
  <https://arxiv.org/abs/2401.03407>. The version for pictures of 512 × 512 is
  Studio Ludens': <https://huggingface.co/studioludens/birefnet-lite-512>,
  revision `962e67969ec6acec9c19fab76acee4f5e22e990c`.
- Taken from the npm package `icun-pin-birefnet-lite` 1.0.0, which carries that
  file unmodified in twelve parts (joined: SHA-256 `eff9216b…44ffc516`).
- Changed here: written anew for LiteRT with weights in 8 bits, and two wide
  kernels evaluated at every second place (`tool/models/birefnet.py` says what
  and why). The result is `36625d11…7916c8d5`.
- Licence: MIT, Copyright (c) 2024 ZhengPeng, Copyright (c) 2026 Studio Ludens
  V.O.F. The text is in [LICENSE](LICENSE).

## Finding the person — `android/src/main/assets/selfie_segmenter.tflite`

The small network that says where in a photo people are (250 KB), used by
`CutoutNet` to know where to look, and to check the answer.

- MediaPipe's selfie segmenter (Google), unchanged:
  <https://ai.google.dev/edge/mediapipe/solutions/vision/image_segmenter>, from
  `storage.googleapis.com/mediapipe-models/image_segmenter/selfie_segmenter/float16/latest/`,
  SHA-256 `191ac952…6658b`.
- Licence: Apache License 2.0. The text is in [LICENSE](LICENSE).

## Page corners — `android/src/main/assets/doc_corners.tflite`

The network that says where a page's four corners are (DocCornerNet "lean",
1.8 MB), used by `PageNet`.

- Taken from the npm package `scanic-ml` 0.2.0
  (`dist/doccornernet_lean.ort`, SHA-256 `732eb8d0…1a80c8b3`). Project:
  <https://github.com/marquaye/scanic>; the network's design is from
  <https://github.com/mapo80/DocCornerNet-CoordClass>.
- Changed here: only the file format, from ONNX Runtime's to LiteRT's
  (`tool/models/corners.py`). The weights are as published.
- Licence: MIT, Copyright (c) 2025 marquaye. The text is in
  [LICENSE](LICENSE).

## Reading a paper — `android/src/main/assets/text_lines.tflite`, `text_signs.tflite`

The two networks that say where the lines on a paper are (0.9 MB) and what
each of them reads (1.1 MB), used by `TextReader`.

- PP-OCRv6 "tiny", detection and recognition, by the PaddleOCR authors:
  <https://github.com/PaddlePaddle/PaddleOCR>, model cards
  <https://huggingface.co/PaddlePaddle/PP-OCRv6_tiny_det> and
  <https://huggingface.co/PaddlePaddle/PP-OCRv6_tiny_rec>.
- Taken from the PyPI package `onnxocr` 4.0.0
  (`onnxocr-4.0.0-py3-none-any.whl`, SHA-256 `71c570a3…75c5845b`), directory
  `onnxocr/models/ppocrv6`: `tiny/det/det.onnx` (`193bab7a…afb19f8`),
  `tiny/rec/rec.onnx` (`9ef676d6…1563e6`), `ppocrv6_tiny_dict.txt`
  (`2af150ba…a747bc`).
- Changed here: written anew for LiteRT with weights as 16 bit floats; the
  second one knows only the 112 signs an Indian form in English can have, and
  not the Chinese, Japanese and other signs of the original
  (`tool/models/text.py` says what and why). The results are
  `f296a7a6…b16711` and `2c755224…d02c2`.
- Licence: Apache License 2.0. The text is in [LICENSE](LICENSE).
