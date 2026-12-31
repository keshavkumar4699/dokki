# ADR 0011: The Google account opens the backup

- **Date:** 2026-12-22
- **Status:** Accepted (product decision)
- **Source:** the owner's request of 2026-12-22; docs/ARCHITECTURE.md §8.1, §8.2, §9.9; supersedes the update of 2026-10-16 in ADR 0005

## Context

dokki is opened in the middle of filling a form. Everything between the user and the file is in the way, and the 6-digit vault PIN of 2026-10-16 was asked at the two worst moments: at the first start, before the app had done anything for them, and on a new phone, long after they had forgotten it. A forgotten PIN lost the whole backup. It did not buy much either: whoever holds the Drive folder can try all 10⁶ PINs offline (ADR 0005).

The product decision is: the phone's own lock opens the vault, and Google sign-in is the only other thing dokki ever asks for. The backup comes back with the same account and nothing else.

## Decision

dokki makes the recovery secret itself: 32 bytes from the secure random source, written as 64 hex characters. Nobody sees, chooses or types it. It wraps every epoch's master key exactly where the PIN did (Argon2id, then AES-256-GCM), and it is kept in two places:

- in the account's hidden Drive folder, in `v1/keyring.bin`, **next to the wrapped master keys it opens**;
- on the phone, inside the encrypted database only (`app_meta`, `recovery_secret.v1`), so that later epochs can be wrapped with it. It never enters the op log.

Restoring is therefore: sign in, read the keyring, open it with its own secret, wrap the keys again under this phone's Keystore key, behind the phone's own lock. The same path sets a phone up again whose Keystore key is gone (screen lock removed).

The rules that keep it safe to run on several phones (`SyncSetup`):

- **Read before write.** Another vault's keyring is never written over (`AccountSwitchRefused`). Epochs another phone added are taken in first. The secret already in Drive is the one that stays, so whichever phone publishes last, the others can still use it.
- **Written down before it is used.** The secret is stored as "not applied yet" before the first wrap changes. Cut short anywhere, the next backup does it again with the same secret.
- **Replace, not add.** The keyring is one file that is replaced (`CloudProvider.replace`). Until now `put` skipped a name that was already there, so a rotated key never reached Drive.

Backups made before this date hold no secret. They open with the PIN or the six words they were made with. The first backup from an updated phone then gives the vault its own secret and replaces the keyring; the old PIN means nothing from then on.

## Consequences

- **The Google account is the key to the backup.** Whoever can read the account's Drive folder — someone who has taken over the account, Google itself, or anyone Google must hand the data to — can open every document in it. The backup is as safe as the account, no safer. The app says so where it matters ("keep that account safe"), and the store text and the privacy policy no longer claim that Google sees only ciphertext.
- The backup is encrypted, but it is **not end-to-end encrypted** any more. The answers in Play's Data safety form change with that (docs/DATA_SAFETY.md).
- The encrypted blobs without the keyring are still worthless, tampering is still detected, and names and kinds are still not visible in Drive.
- The vault **on the phone** is unchanged: its key is in the secure hardware, behind the phone's own lock.
- There is no secret to forget. What can still be lost: a vault that was never backed up, if its phone is lost or its screen lock is removed; and a backup whose account is lost.
- Rotating the keys does not shut out someone who can still read the Drive folder. Secure the Google account first, then rotate.
- A stronger option can be added later without re-encrypting a single document: take the secret out of `keyring.bin` and wrap the keys with something only the user has.

## Alternatives rejected

- **Keep the 6-digit PIN:** ruled out by the product decision, and searchable offline in hours anyway.
- **An optional passphrase beside Google sign-in:** the only way to keep Google out as well. It is one more question at the first start, and one more thing to lose. The format leaves room for it.
- **The secret in Android's own backup (Block Store, Restore Credentials) instead of Drive:** sealed by the old phone's screen lock, so Google could not read it. It comes back while Android sets up a new phone from the old one's backup, and only if the user had that backup turned on. A phone set up any other way would find a dokki backup it cannot open.
- **A dokki server that holds the secret:** there is no server, by design (A7).
