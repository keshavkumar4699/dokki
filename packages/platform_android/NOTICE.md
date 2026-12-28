# Third-party files in this package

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

## Page corners — `android/src/main/assets/doc_corners.tflite`

The network that says where a page's four corners are (DocCornerNet "lean",
1.8 MB), used by `PageNet`.

- Taken from the npm package `scanic-ml` 0.2.0
  (`dist/doccornernet_lean.ort`, SHA-256 `732eb8d0…1a80c8b3`). Project:
  <https://github.com/marquaye/scanic>; the network's design is from
  <https://github.com/mapo80/DocCornerNet-CoordClass>.
- Changed here: only the file format, from ONNX Runtime's to LiteRT's
  (`tool/models/corners.py`). The weights are as published.
- Licence: MIT.

  > MIT License
  >
  > Copyright (c) 2025 marquaye
  >
  > Permission is hereby granted, free of charge, to any person obtaining a copy
  > of this software and associated documentation files (the "Software"), to deal
  > in the Software without restriction, including without limitation the rights
  > to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
  > copies of the Software, and to permit persons to whom the Software is
  > furnished to do so, subject to the following conditions:
  >
  > The above copyright notice and this permission notice shall be included in all
  > copies or substantial portions of the Software.
  >
  > THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
  > IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
  > FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
  > AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
  > LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
  > OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
  > SOFTWARE.
