# Privacy Policy — dokki

_Last updated: 2026-12-30 · Applies to the dokki Android application._

## The short version

**We cannot see your documents.** dokki has no server, collects no
analytics and shows no ads. Your documents are encrypted on your phone and
open only with your phone's own lock. The backup is encrypted too and goes
to your own Google Drive, not to us.

**Your Google account opens that backup.** So that signing in is all you
need on a new phone, the key to the backup is kept in the same hidden Drive
folder. Anyone who gets into your Google account can open the backup, and
Google, who stores it, could. Protect the account with a strong password
and 2-Step Verification.

## What dokki stores on your phone

- Documents you import (photos, IDs, signatures, thumb impressions,
  document pages), stored encrypted with AES-256-GCM.
- A SQLCipher-encrypted database of document details (names, notes, tags,
  the people they belong to, what is in the form kit, and the sizes you
  last picked).
- Encryption keys, held by the Android Keystore (hardware-backed on
  supported phones; opened only after your phone's own fingerprint, face
  or screen lock).

## What dokki reads on your papers

dokki finds the edges of a page, the person in a photo and the words on an
ID or a document. **All of it happens on your phone.** The numbers, dates
and names it reads are shown to you and forgotten: they are not stored, not
backed up and not sent to anybody.

When you tap one, it is copied to the phone's clipboard, so that you can
paste it into a form. dokki marks it as sensitive and clears it after two
minutes, or as soon as you come back to dokki if that is later.

## Files you give to dokki

You can pick pictures and PDFs, or share them to dokki from another app. A
file you keep is encrypted like everything else, and dokki's working copy of
it is deleted. A file you turn down is deleted at once. The password of a
locked PDF is used to open it once and is not stored.

## What leaves your phone, and when

### The backup

dokki asks you to sign in with Google when you first start it. From then
on it keeps a backup in that account's Google Drive, in a hidden folder
that only dokki can open (`appDataFolder`):

- your documents and their details, encrypted with AES-256-GCM;
- a record of your changes, encrypted the same way, so that a second phone
  can follow them;
- the keys that open the two, together with the secret that unlocks those
  keys. This is what makes signing in enough to restore, and why the
  account needs protecting;
- random file names. No names or kinds of documents can be read from them.

Google, as the storage provider, sees file counts, sizes and times.

You can move the backup to another Google account in Settings. The backup
left in the old account stays there until you delete it (see Deletion).

### Files you download or share

When you tap Download or Share, an unencrypted copy (JPG or PDF) leaves the
vault:

- **Download** saves it to your phone's Downloads folder, where it stays
  until you delete it and where other apps you allow to read your files can
  see it.
- **Share** hands it to the app you choose.
- Whatever you hide on a copy is not in the copy. Your own paper in dokki
  stays as it is.
- The file carries **the name you gave the item**, so whoever gets it sees
  that name.
- A shared file comes with a line of text and a link to dokki in the Play
  Store. In most apps you can change or delete that line before you send.

These are the only ways a document leaves the vault unencrypted, and they
happen only when you ask for them.

## What dokki never collects

- No analytics, telemetry or crash reporting.
- No advertising identifiers.
- No account with us. Your Google sign-in is used for your backup only, and
  your email address is shown on your phone and never sent to us.
- No location or contacts.
- Nothing off your clipboard. dokki looks there only to see whether its own
  copy is still there, and clears nothing else.

## Permissions

- **Camera / Photos** — to take and import the documents you choose. dokki
  has its own camera screen: pictures go straight into the encrypted vault
  and are never saved to the phone's gallery.
- **Storage (Android 8 and 9 only)** — to save your files to Downloads.
- **Keep the phone awake** — for a few seconds after the screen turns off,
  so dokki can lock when the phone does.
- **Google account (drive.appdata scope)** — for the backup; it reaches only
  dokki's own hidden folder, never the rest of your Drive.

## Deletion

- Deleting an item takes it off every list at once. The first time you open
  dokki after 180 days, its encrypted files are removed from the phone, and
  with the next backup from Drive too.
- If other phones share the backup, the copies in Drive wait until every one
  of them has deleted the item as well. A phone you have replaced still
  counts, until you remove it from the list in Settings.
- **The record of your changes stays in the backup** until you delete all of
  it. It still holds, encrypted, the names, notes and tags of items you
  deleted, and the details and small photos of people you deleted.
- Removing the app deletes everything on the phone. The backup in Drive
  stays, so that you can come back to it.
- To delete the backup, open Google Drive on the web, then Settings →
  Manage apps → dokki → Options → Delete hidden app data. After that nobody
  can bring it back, including us.
- If you lose the Google account, the backup in it is lost with it.

## Contact

This policy covers the dokki application only, not Google Drive's own
policies. Questions: open an issue on the project repository.
