# Play Store Data Safety — draft answers

_Source: the implementation itself (docs/ARCHITECTURE.md §8.7, §15.9;
PRIVACY.md; ADR 0011). Every answer below can be checked in the code. Read
the form's own wording before you submit: Google changes it, and the
developer answers for it._

## Changed on 2026-12-22: the backup now counts as collected data

Until now every answer was "not collected", because the backup was
end-to-end encrypted, which Play exempts. That exemption holds only when
nobody but the user has the key. Since ADR 0011 the key lies in the same
Google Drive folder as the backup, so Google could read it, and **the
careful answer is to declare the backup**: photos, files and the details
typed about them leave the phone, to the user's own Drive.

dokki's developer still receives nothing. Play's guidance does not say how a
backup to the user's own Drive counts; if in doubt, ask Play's policy
support, and keep the more open answer.

## Data collection and security

| Question | Answer | Grounding |
|---|---|---|
| Does the app collect or share any of the required user data types? | **Yes, collected** (the backup below). Nothing goes to the developer: there is no server, analytics, telemetry or crash reporting SDK (§15.9). | `AnalyticsPort` is a no-op; no Firebase/Amplitude/Mixpanel dependency exists. The only network code is Google sign-in and `vault_drive`. |
| Is data shared with third parties? | **No.** Files the user sends through Android's share sheet are the user's own action, which Play does not count as sharing. | `deliver.dart`; the share sheet is Android's. |
| Is the data encrypted in transit? | **Yes.** HTTPS with certificate pinning to the GTS roots, around content that is already encrypted. | `network_security_config.xml`, `pinned_client.dart`. |
| Is the data encrypted at rest? | **Yes.** SQLCipher database and AES-256-GCM files; the phone's key is hardware-bound where available. | Phase 2 (§8). |
| Can users ask for deletion? | **Yes, by themselves.** Uninstalling removes everything on the phone; Google Drive → Settings → Manage apps → dokki → Delete hidden app data removes the backup. Deleting one item removes its files from the phone after 180 days and then from the backup, once every phone that shares the backup has deleted it too (since 2026-12-27). Its name, note and tags stay in the backup's encrypted log until the whole backup is deleted. | §6.5 two-stage deletion, `TombstoneGc`; §9.8, `SharedLogView.mayDelete` (ADR 0012). |

## Data types (Play form)

For each type marked "collected": purpose **App functionality** (backup and
restore), **not** shared, **not** processed ephemerally, and **required**:
signing in with Google comes first, and there is no switch that turns the
backup off (product decision of 2026-10-12).

| Type | Collected? | What it is |
|---|---|---|
| Photos | Yes | Passport photos, IDs, signatures, thumb impressions |
| Files and docs | Yes | Marksheets, certificates and other document pages |
| Personal info → Name | Yes | Names of people and items the user types |
| Personal info → Other info | Yes | Notes and tags the user types |
| Email address | No | The Google account's address is shown on the phone (Settings) and never sent to the developer or a server of ours |
| App activity | No | — |
| Device or other IDs | No | The backup's device id is a random UUID, kept on the phone and inside the encrypted logs |

## Notes for review

- The Google sign-in (`drive.appdata`) is used only to write the user's own
  encrypted backup to their own hidden app folder and to read it back. The
  scope is the narrowest there is, and needs OAuth app verification before
  release (R4).
- The camera permission is used only by dokki's own scanner screen, while it
  is open; pictures go straight into the encrypted vault and never into the
  phone's gallery.
- Files leave the vault unencrypted only when the user asks: Download saves
  a copy to the phone's Downloads folder, and Share hands one to the app the
  user picks. The app says the copy is not encrypted (A8).
- Since 2026-12-22 those files carry the name the user gave the item, and a
  share comes with a line of text and dokki's Play Store link.
- Since 2026-12-28 dokki reads the words on IDs and documents, finds the
  person in a photo and the edges of a page. All of it runs on the phone,
  with models that come inside the app; nothing is sent. Play counts data as
  collected only when it leaves the device
  ([source](https://support.google.com/googleplay/android-developer/answer/10787469)),
  so this changes no answer above.
- Files shared to dokki from other apps, and the passwords of locked PDFs,
  stay on the phone. The password is not stored.
