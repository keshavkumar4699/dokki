# Play Store listing

Everything the Play Console's **Main store listing** asks for, in the layout
`fastlane supply` uploads from (`fastlane supply --skip_upload_apk
--skip_upload_aab` from the repo root), or to copy in by hand.

| Locale (Play) | Language | title | short | full | images |
|---|---|---|---|---|---|
| `en-US` (default) | English | ✓ | ✓ | ✓ | feature graphic + 8 phone screenshots |
| `hi-IN` | Hindi | ✓ | ✓ | ✓ | falls back to en-US |
| `bn-BD` | Bengali | ✓ | ✓ | ✓ | " |
| `mr-IN` | Marathi | ✓ | ✓ | ✓ | " |
| `te-IN` | Telugu | ✓ | ✓ | ✓ | " |
| `ta-IN` | Tamil | ✓ | ✓ | ✓ | " |
| `gu` | Gujarati | ✓ | ✓ | ✓ | " |
| `kn-IN` | Kannada | ✓ | ✓ | ✓ | " |
| `ml-IN` | Malayalam | ✓ | ✓ | ✓ | " |
| `pa` | Punjabi | ✓ | ✓ | ✓ | " |

The non-English text is machine-assisted: have a native speaker read each
one before publishing.

## Regenerating

- Listing translations: `python tool/store/listing_translations.py`
  (refuses anything over Play's 30 / 80 / 4000-character limits).
- Sample documents (all fictional — invented names, "SPECIMEN" IDs, a
  "Sample University"): `python tool/store/make_docs.py`.
- Screenshots: captured from a profile build on the emulator
  (`adb exec-out screencap -p`, `dokki_allow_capture` on), then framed with
  `python tool/store/compose.py <shots dir> <docs dir>`, which also draws
  `featureGraphic.png` (1024 × 500). Phone screenshots are 1080 × 1920
  (9:16, inside Play's 2:1 limit); raw 1080 × 2400 captures are not.
- `tool/store/ui.py`, `add_entry.sh`, `details.sh` drive the emulator to
  fill a demo vault.

## Policy notes

- No real person, government emblem, ID format or brand appears; the ID card
  says SPECIMEN and "Not a valid document".
- The description makes no "best/#1" claims and names no third-party
  documents; it states what the app does not do (issue, verify or submit
  documents).
