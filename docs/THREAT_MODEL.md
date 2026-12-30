# Threat Model

> Extracted from `docs/ARCHITECTURE.md` §8.7 (threat table), §1.3 (explicit non-goals), and §8.1 (key hierarchy). Wording is taken from the source document; where the app has changed since, the change is dated.

## 1. What the architecture explicitly does not try to do

(from ARCHITECTURE.md §1.3)

- It does not protect data on a rooted or malware-compromised device while the vault is unlocked.
- It does not prevent a hostile cloud from *withholding* updates (freshness/rollback by omission). It detects tampering and reordering, not silence. See §8.7.
- It does not guarantee exact export file sizes. It guarantees `maxBytes` as a hard constraint that may fail, and `targetBytes` as best effort.
- It does not attempt deduplication of identical documents across devices in v1 (a naive content-addressed scheme would leak the presence of known documents).

## 2. Key hierarchy summary

(from ARCHITECTURE.md §8.1 — **revised 2026-10-12**: there is no app PIN any more. The auth-bound Keystore key wraps MK directly (`KEYSTORE_AES_GCM_V2`), opened after the phone's own fingerprint / face / screen lock; the diagrams below show the original V1 design, kept for the record. **Revised 2026-12-22**: the "recovery passphrase" is a random 32-byte secret dokki makes itself and keeps in the same Drive file as the keys it opens, so the Google account opens the backup — ADR 0011.)

```
                    ┌───────────────────────────────────────┐
                    │   Android Keystore (TEE / StrongBox)  │
                    │   alias: vault.kek.<epoch>            │
                    │   AES-256-GCM, non-exportable,        │
                    │   setUserAuthenticationRequired(true)  │
                    └──────────────────┬────────────────────┘
                                       │ unwraps (requires biometric/credential)
   PIN ──Argon2id(m=64MiB,t=3,p=2)──┐  │
                                    ▼  ▼
                          KEK = HKDF-SHA256(
                              ikm  = keystore_unwrap_secret ,
                              salt = argon2id(pin, pin_salt) ,
                              info = "vault/kek/v1/<epoch>" )
                                       │
                                       ▼ AES-GCM unwrap
                    ┌──────────────────────────────────────┐
                    │      MASTER KEY  (MK, 256-bit)       │
                    │      random, never persisted raw     │
                    └──────────────────┬───────────────────┘
                                       │ HKDF-SHA256(MK, info=...)
        ┌──────────────┬───────────────┼───────────────┬──────────────┐
        ▼              ▼               ▼               ▼              ▼
     K_db          K_files          K_thumb         K_meta         K_cloud
  (SQLCipher     (wraps asset     (wraps thumb    (title/note   (wraps log +
   raw key)       DEKs)            DEKs)           columns)      keyring DEKs)
        │              │
        │              ▼  per-file random DEK, wrapped, stored in header + DB
        │         ┌──────────┐ ┌──────────┐ ┌──────────┐
        │         │  DEK_1   │ │  DEK_2   │ │  DEK_n   │
        │         └──────────┘ └──────────┘ └──────────┘

  RECOVERY PATH (independent, for device replacement):
     recovery passphrase ──Argon2id(m=256MiB,t=4,p=2, 16B salt)──▶ KEK_recovery
     KEK_recovery ──AES-GCM unwrap──▶ MK        (blob stored locally AND in Drive)
```

```mermaid
flowchart TD
    keystore["Android Keystore (TEE / StrongBox)<br/>alias vault.kek.&lt;epoch&gt;<br/>AES-256-GCM, non-exportable,<br/>user-auth required"] --> hkdf["KEK = HKDF-SHA256(keystore secret, Argon2id(PIN))"]
    pin["PIN"] --> argon["Argon2id m=64MiB t=3 p=2"] --> hkdf
    hkdf -->|"AES-GCM unwrap"| mk["MASTER KEY (MK, 256-bit)<br/>never persisted raw"]
    mk -->|HKDF-SHA256| kdb["K_db (SQLCipher raw key)"]
    mk -->|HKDF-SHA256| kfiles["K_files (wraps asset DEKs)"]
    mk -->|HKDF-SHA256| kthumb["K_thumb (wraps thumb DEKs)"]
    mk -->|HKDF-SHA256| kmeta["K_meta (title/note columns)"]
    mk -->|HKDF-SHA256| kcloud["K_cloud (wraps log + keyring DEKs)"]
    kfiles --> dek["per-file random DEK_n, wrapped in header + DB"]
    recovery["recovery passphrase"] -->|"Argon2id m=256MiB t=4 p=2"| kekr["KEK_recovery"]
    kekr -->|"AES-GCM unwrap"| mk
```

## 3. Threat table

(from ARCHITECTURE.md §8.7)

| # | Threat | Protected? | Mechanism / limitation |
|---|---|---|---|
| T1 | **Stolen phone, locked** | **Yes** | Blobs + DB encrypted; MK needs the auth-bound Keystore key, which opens only after the phone's own lock screen (hardware, rate-limited). No separate app PIN since 2026-10-12. Android FBE adds a second layer |
| T2 | **Stolen phone, unlocked and app open** | **No** | Nothing can protect an unlocked vault on an unlocked device. Mitigated by locking when the phone locks (since 2026-12-22; before, at screen-off), Lock now on Home, and `FLAG_SECURE` |
| T3 | **Malicious app, no root** | **Yes** | Android sandbox isolates `/data/data/<pkg>`. No content provider, no external storage, `allowBackup=false`. Share intents use a scoped `FileProvider` with per-URI grants. *(Revised 2026-12-28: beside the launcher one component is exported, `IntakeActivity`, for files shared to dokki. It shows nothing, answers nothing and takes only `content:` addresses that belong to another app; the user decides about every file.)* |
| T4 | **Malicious app with root / compromised OS** | **No** | Out of scope. Root can read our memory while unlocked. We do add root/emulator/debugger *detection* as a warning signal in Phase 9, not as a defence |
| T5 | **Stolen Google Drive files** | **Only without the keyring** | Every blob and log segment is AES-256-GCM sealed, with opaque names and no semantics in `appProperties`. Without `v1/keyring.bin` they are worthless. *(Revised 2026-12-22: the keyring carries the secret that opens it, ADR 0011, so whoever has the whole folder can read everything in it.)* Residual leak without it: object count, sizes, timestamps, activity pattern |
| T6 | **Compromised Google account** | **No** *(since 2026-12-22)* | The account opens the backup: an attacker who gets in can read every document in it, delete it, withhold newer segments, and forge valid blobs. The same holds for Google as the host. Product decision (ADR 0011); mitigated only by the account's own protection (2-Step Verification). The vault on the phone still needs the phone's lock. *(Since 2026-12-27 the files of deleted items leave the backup, 180 days later at the earliest and once every phone in it has deleted them too, ARCHITECTURE.md §9.8. Their names, notes and tags stay in the log)* |
| T7 | **Database extraction (adb, backup, forensics)** | **Yes** | SQLCipher full-file encryption; key not in the DB or in `SharedPreferences`. Leaks: row counts and file sizes, via the file's length |
| T8 | **Local blob file extraction** | **Yes** | Envelope v1 AEAD; header authenticated; no filename semantics |
| T9 | **Lost encryption key (Keystore wiped, biometric re-enrolled, app data cleared)** | **Yes, once backed up** | Continue with Google: the keyring in Drive opens with its own secret, and its keys are wrapped again under this phone's Keystore *(revised 2026-12-22; before, with the PIN or the six words)*. **A vault that was never backed up, or whose Google account is lost, is permanently unrecoverable, and we will not pretend otherwise** |
| T10 | **Device replacement** | **Yes** | New device: sign in to Google → download the keyring → open it with its own secret → rewrap under the new device's Keystore → replay log segments → lazily fetch blobs. Nothing is typed *(revised 2026-12-22)*; a backup made with a PIN or words still asks for them |
| T11 | **Sync conflict / concurrent edits** | **Yes** | Immutable blobs + HLC causality + `conflicts` table. Nothing is overwritten or discarded silently (§9.5) |
| T12 | **Maliciously modified cloud blob** | **Yes (detect)** | GCM tag fails → `DecryptionFailed`, object marked `TAMPERED`, never surfaced as content. Chunk counter + final flag block reorder and truncation. `ciphertext_sha256` cross-check before decrypt |
| T13 | **Rollback / freshness attack** (serving an older *valid* segment, or withholding a new one) | **Partial** | We store `last_applied_seq` per device locally and refuse to go backwards, so replaying old segments is rejected. We **cannot** detect pure withholding by a hostile cloud. Documented limitation; a signed monotonic head would need a server we do not have |
| T14 | **Shoulder surfing / screenshots by another app** | **Partial** | `FLAG_SECURE` blocks screenshots and most screen capture; an accessibility-service-abusing app or a physical camera is out of scope |
| T15 | **Supply-chain (malicious dependency)** | **Partial** | Pinned versions, `pubspec.lock` committed, a small allowlist of deps, license + provenance review per dep (§15), no dep with network access inside the crypto or storage packages |
| T16 | **Coercion / rubber-hose** | **No** | Explicitly out of scope. No duress PIN, no hidden volume, in v1 |
| T17 | **Hostile file** (a picture or PDF made to break its reader) *(added 2026-12-28)* | **Partial** | PDF pages are drawn in an isolated process with no files, network, permissions or keys; one that hangs is ended. Unlocking a PDF is dokki's own memory-safe code. Pictures, as before, are decoded by Android's decoder inside the app |

## 4. Residual risks accepted

The following limitations are explicitly accepted in this design (from §8.7):

- **T2 — unlocked device:** an unlocked vault on an unlocked device cannot be protected; mitigated only by locking with the phone and `FLAG_SECURE`. There is no background timer: someone handed an unlocked phone can open dokki if it was left open.
- **Locking with the phone, not with the screen or the app (2026-12-22, product decision).** The vault stays open across app switches, Back, and Android stopping the process, and locks when the phone's own lock comes on (`PhoneLockWatcher`). What that accepts:
  - **The screen going dark is not a lock.** With a lock delay ("lock after 30 seconds") or Smart Lock, the phone is still open after the screen turns off, and so is dokki. Whoever picks it up inside the delay passed the phone's own lock policy.
  - **A stopped process comes back open (`WarmSession`).** The master keys are written to `noBackupFilesDir`, sealed by the Keystore key `vault.warm`. The secure hardware opens that key only within 12 hours of the phone's last strong unlock, and on Android 15 and later never while the phone is locked (`setUnlockedDeviceRequired`; Google calls that flag unreliable on Android 12–14, so earlier versions rely on dokki's own checks). The file is used only in the same boot, with the phone unlocked now and no deep sleep since it was written; anything else deletes it, and every lock deletes it.
  - **A lock missed while dokki was stopped.** If the phone is locked and unlocked while dokki's process is dead and the phone never deep-sleeps (on a charger, say), the warm file is still used. Whoever unlocked the phone passed its lock.
  - **Frozen processes.** Android 14 and later can freeze a cached process with its broadcasts queued; dokki checks the phone's lock state again whenever it comes to the front.
  - **Plaintext metadata in memory while locked.** To return to the same screen, the widget tree stays alive under the lock screen, so titles, people's names and list order remain in the process's memory while locked. Decrypted pixels (thumbnails, previews) are dropped at lock. An attacker who can read process memory is T4, already out of scope.
  - **A wake lock.** For 16 seconds after the screen turns off, a partial wake lock keeps the first lock checks on time (new `WAKE_LOCK` permission). Later checks run whenever the CPU next wakes; `USER_PRESENT` and the next foreground check catch anything they miss.
- **Phone lock = vault lock:** anyone who knows the phone's screen-lock PIN / pattern can open dokki on that phone. There is no app-specific secret.
- **T4 — root / compromised OS:** out of scope. Phase 9 adds root/emulator/debugger detection as a warning signal, not a defence.
- **T13 — freshness limitation:** replay of older valid segments is rejected, but pure withholding of newer segments by a hostile cloud is undetectable without a server-side signed monotonic head, which this design does not have (no server component, A7).
- **T16 — coercion:** out of scope; no duress PIN or hidden volume in v1.
- **T5/T6 — the Google account opens the backup (2026-12-22, product decision, ADR 0011).** Google sign-in is the only thing a backup needs, so the secret that opens the keyring lies in the same hidden Drive folder. The backup is as safe as the Google account, and Google as the host could read it. The phone itself is unaffected: the device key is in the Keystore.
  - Before, a 6-digit vault PIN (2026-10-16) wrapped the keyring. It could be searched offline in hours on a large server, so the step down is from "hours" to "at once".
  - Rotating the keys does not shut out someone who can still read the folder: the new keyring carries its secret too. Secure the Google account first.
  - The app says it where the backup is set up ("keep that account safe"); the store text and the privacy policy say it too.
- **Names leave with files (2026-12-22, product decision).** A shared or downloaded file is called what the user called the item ("Ravi Aadhaar.jpg"), where it used to be `dokki-<id8>.jpg`. The receiving app, and whoever gets the file, sees that name. The sheet that asks for the name says so.
- **Files from other apps (2026-12-28).** Pictures and PDFs can be shared to dokki. A copy lies unencrypted in dokki's own cache from the moment the user is asked about it until it is sealed or turned down; the next start deletes what a crash left there.
- **Numbers on the clipboard (2026-12-28).** A number copied off a paper stays on the clipboard for up to two minutes, marked sensitive. The app in front can read it there, which is the point. When dokki is in the background as the time runs out, it can only be cleared once the user comes back.
- **What the reader reads (2026-12-28).** Numbers, names and addresses found on a page are held in memory while the page is open, and dropped at the lock. They are written nowhere.
- **A masked copy hides what the user covered, and no more.** The bar is in the pixels. A QR code on the same card may repeat the hidden number; dokki does not read or cover it by itself.

## 5. Cryptographic stance

(from ARCHITECTURE.md §8.7)

**We do not invent cryptography.** Primitives: AES-256-GCM, HKDF-SHA256, Argon2id, SHA-256, `SecureRandom`. Constructions: Tink's `StreamingAead`, SQLCipher, Android Keystore. Every one is a published, reviewed, widely deployed design.
