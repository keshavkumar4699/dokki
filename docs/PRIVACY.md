# Privacy Policy — dokki

_Last updated: 2026-12-22 · Applies to the dokki Android application._

## The short version

**dokki is designed so that we cannot read your documents, and neither can
anyone who hosts your backups.** Your documents are encrypted on your
device with keys that never leave it. We run no servers, collect no
analytics, and show no ads.

## What dokki stores on your device

- Documents you import (photos, IDs, signatures, thumbprints, document
  pages), stored encrypted with AES-256-GCM.
- A SQLCipher-encrypted database of document metadata (titles, notes,
  tags — themselves additionally encrypted inside it).
- Encryption keys, held by the Android Keystore (hardware-backed on
  supported devices; opened only after your phone's own fingerprint, face
  or screen lock) and by your vault PIN.

## What leaves your device, and when

**Only if you explicitly enable Google Drive sync**, dokki stores a backup
in your own Google Drive, in the hidden `appDataFolder`:

- Encrypted blobs (AES-256-GCM). Google sees ciphertext, never content.
- Encrypted operation logs describing your edits. Also ciphertext.
- An encrypted keyring, openable only with your vault PIN.
- Opaque random filenames. No titles, types, or semantics in file names,
  properties, or MIME types.

Residual information Google necessarily sees as the storage provider:
file counts, sizes, and timestamps — never contents or metadata.

**If you export or share a document**, an unencrypted copy (JPEG or PDF)
leaves the vault. Export saves that copy to your phone's Downloads folder,
where it stays until you delete it and where other apps you allow to read
your files can see it. Share hands the copy to the app you choose through
Android's share sheet. These are the only ways document content leaves the
vault in the clear, and they happen only when you ask for them.

## What dokki never collects

- No analytics, telemetry, or crash reporting SDKs.
- No advertising identifiers.
- No accounts other than your own Google sign-in for Drive sync.
- No location, contacts, or clipboard contents (clipboard values are
  cleared after 30 seconds).

## Permissions

- **Camera / Photos** — to capture and import documents you choose. dokki
  has its own camera screen: pictures go straight into the encrypted vault
  and are never saved to the phone's gallery.
- **Storage (Android 8 and 9 only)** — to save your exports to Downloads.
- **Keep the phone awake** — for a few seconds after the screen turns off,
  so dokki can lock when the phone does.
- **Google account (drive.appdata scope)** — only if you enable sync;
  grants access solely to the hidden app folder in your Drive.

## Deletion

Deleting an entry removes it locally (after a safety delay) and from
Drive when your other devices have caught up. Removing the app deletes
all local data. Your vault PIN is the only way to restore a
Drive backup onto a new device; if you lose it, the backup is
unrecoverable by anyone, including us.

## Contact

This policy covers the dokki application only, not Google Drive's own
policies. Questions: open an issue on the project repository.
