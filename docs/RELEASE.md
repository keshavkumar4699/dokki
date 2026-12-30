# Shipping dokki on Google Play

Everything needed to get from this repository to an app a thousand people
a day can install and sign in to. Three tracks run in parallel and only
meet at the end: **the build**, **the Play listing**, and **the Google
Cloud project** that Drive sync authenticates against. The last one is
the long pole — OAuth verification is a review by humans and takes days
to weeks, so start it first.

> **Before 1.2.0 goes out (2026-12-29):** restoring a backup on a new phone
> fails in every version so far. Bring in the fix from the branch
> `claude/gracious-franklin-vk50rt` first, then restore once on a second
> phone.

---

## 1. The build

### 1.1 Upload key

Play signs what users install; you sign what you upload. Make the upload
key once and never lose it (Play Console can reset it, but only through a
support round trip):

```bash
keytool -genkey -v -keystore ~/keys/dokki-upload.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Keep the keystore **outside the repository** — `*.jks` is git-ignored, but
distance is better than an ignore rule. Point the build at it with
`app/android/key.properties` (also git-ignored):

```properties
storeFile=C:/Users/you/keys/dokki-upload.jks
storePassword=…
keyAlias=upload
keyPassword=…
```

Without that file the release build falls back to the debug key, so
`flutter run --release` still works on a contributor's checkout — the
bundle it produces just isn't publishable.

Record the upload key's SHA-1 now; §3.2 needs it:

```bash
keytool -list -v -keystore ~/keys/dokki-upload.jks -alias upload
```

### 1.2 Version numbers

`app/pubspec.yaml`'s `version: 1.0.0+1` is `versionName+versionCode`. Play
rejects a bundle whose `versionCode` it has seen, so bump the `+N` on
every upload, including a re-upload of the same code.

The "What's new" text for a version lives in
`fastlane/metadata/android/<locale>/changelogs/<versionCode>.txt`, at most
500 characters per language.

### 1.3 Build the bundle

```bash
cd app && flutter build appbundle --release
```

The artifact is `app/build/app/outputs/bundle/release/app-release.aab`.
R8 minification and resource shrinking are on; `android/app/proguard-rules.pro`
keeps the plugin's channel entry points, argon2kt's JNI classes,
SQLCipher's loader and Play Services' sign-in parcelables — all reached by
name, so R8 cannot see the references.

Sanity-check what the store will accept before uploading:

```bash
bundletool build-apks --bundle=app-release.aab --output=dokki.apks --local-testing
bundletool install-apks --apks=dokki.apks
```

CI builds the bundle on every tagged commit (`.github/workflows/ci.yml`,
job `release-bundle`) so a tag always has a matching artifact; it builds
unsigned — the upload key belongs on your machine, not in the runner.

---

## 2. The Play listing

1. **Play Console → Create app.** Package `com.sweatik2.dokki`, app, free.
2. **App content** — the questionnaires Play blocks release on:
   - *Privacy policy*: a public URL is mandatory because the app signs in
     with Google. It must say what leaves the device (the encrypted backup
     **and the key that opens it**, in the user's own hidden Drive folder;
     ADR 0011), and that dokki runs no server and has no access to
     content. The text is docs/PRIVACY.md; the public page must be updated
     with it before this version goes out.
   - *Data safety*: the answers are in docs/DATA_SAFETY.md. Since
     2026-12-22 the backup is declared as **collected, not shared**: its
     key lies beside it, so Play's exemption for end-to-end encrypted data
     no longer clearly applies. "Encrypted in transit" and "users can
     request deletion" both still hold.
   - *Ads*: none. *Content rating*: fill the IARC questionnaire. *Target
     audience*: 18+, no children's policy.
   - *Government apps / financial features*: no — dokki stores documents,
     it does not act on them.
3. **Store listing**: title, short and full description, feature graphic,
   at least two phone screenshots (the vault grid and the export sheet
   read well; avoid real identity documents in them).
4. **Release tracks**: internal testing first (up to 100 testers, no
   review wait), then closed → open or production. Production rollout can
   be staged at 5 % / 20 % / 100 %.

### 2.1 App signing

Opt in to **Play App Signing** (default for new apps). You upload with the
key from §1.1; Google re-signs with the app signing key. That means the
certificate users' devices see is *Google's*, and §3.2's OAuth client
needs that SHA-1 too — copy it from **Play Console → Release → Setup →
App integrity** once the first bundle is uploaded.

---

## 3. Google Cloud: making sign-in and Drive work for real users

Today sign-in fails on a developer build with `ApiException: 10`
(`DEVELOPER_ERROR`) because no OAuth client matches the package plus
signing certificate. This is the setup that fixes it and scales.

### 3.1 Project and API

1. Google Cloud Console → new project (or the existing one).
2. **APIs & Services → Library → Google Drive API → Enable.**

### 3.2 OAuth clients

Create an **Android** OAuth client for *every* certificate that will ever
run the app:

| Build | SHA-1 to register |
|---|---|
| Debug | `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android` |
| Internal/self-signed release | the upload key's SHA-1 (§1.1) |
| Play-distributed release | the **app signing** SHA-1 from Play Console (§2.1) |

Package name `com.sweatik2.dokki` for all of them. Android clients need no
`google-services.json`; the match is package + SHA-1.

### 3.3 Consent screen and verification — the 100-user cliff

The consent screen starts in **Testing**, which caps the app at **100 test
users, added by email, one at a time**. That cap is the reason a Play
release cannot quietly serve a thousand people a day: every user beyond
the hundredth gets "app is blocked" until the app is published and
verified.

To pass it:

1. **OAuth consent screen → Branding**: app name, support email, app
   logo, **the homepage and privacy-policy URLs on a domain you own and
   have verified** in Search Console. Unverified domains are the most
   common rejection.
2. **Scopes**: dokki requests exactly one —
   `https://www.googleapis.com/auth/drive.appdata` (see
   `GoogleDriveAuth.scope`). It only reaches the app's own hidden
   `appDataFolder`, never the user's visible Drive. The console states
   the tier it is in (sensitive vs restricted) and the evidence that tier
   needs when you submit; sensitive scopes need brand verification and a
   demo video, restricted ones add an independent security assessment.
   Check the tier in the console before promising a date.
3. **Publishing status → Publish app**, then **Prepare for verification**
   and submit. Expect questions; answer in the console thread.
4. The demo video must show: install → the consent screen → what the app
   does with the granted scope → the data staying in appdata. A screen
   recording of onboarding and one sync is enough.

Until verification completes, use **Testing** with your testers' emails,
which lines up with Play's internal-testing track.

### 3.4 Quota for ~1000 users a day

Drive API quota lives in **APIs & Services → Google Drive API → Quotas**.
Read the exact numbers there rather than trusting any written down here —
Google changes them. What matters is their *shape*: the limits are
per-minute (a project-wide queries/minute in the thousands, plus a much
smaller per-user queries/minute), and there is **no cap on how many
distinct users a verified app may serve**.

What a thousand daily users actually cost:

- One sync cycle is a handful of calls: a `files.list` of the appdata
  folder, one upload per sealed segment, one download per missing blob.
- dokki syncs on app open, after a commit (debounced) and on demand — not
  on a timer — so the load is bursty around open, not continuous.
- 1000 users × ~10 cycles/day × ~6 calls ≈ 60 000 calls/day ≈ **42
  calls/minute** averaged — orders of magnitude under a project ceiling
  measured in thousands per minute. Peaks matter more than the average,
  and the per-user limit is the one that bites first: it protects the
  project from a single device in a retry loop, which is why the sync
  engine backs off rather than hammering.

So no increase should be needed at this size. Watch the **Quotas** page's
error-rate graph after each rollout step; if `RATE_LIMIT_EXCEEDED` ever
appears, request an increase there with the usage graph attached rather
than raising limits speculatively.

There is no user cap to configure once the app is verified — the cap that
exists is the 100-test-user one in §3.3, and verification is what removes
it.

### 3.5 If you later want a hard cap

dokki has no server, so nothing in the app can count users across
devices; a client-side gate would be a suggestion, not a limit. If a real
cap ever matters (cost control, staged rollout), the honest lever is
Play's **staged rollout percentage**, which throttles installs, not the
app's own code.

---

## 4. Release checklist

- [ ] `versionCode` bumped in `app/pubspec.yaml`, with a matching
      `changelogs/<versionCode>.txt` in every listing language
- [ ] `dart format --output=none --set-exit-if-changed .`
- [ ] `flutter analyze --fatal-infos` and `dart run tool/check_boundaries.dart`
- [ ] every package's tests green (CI's matrix, or the loop in `ci.yml`)
- [ ] `flutter build appbundle --release`, installed once via bundletool
- [ ] OAuth client registered for the certificate this build carries (§3.2)
- [ ] screenshots and descriptions free of real documents
- [ ] internal testing track first; production only after the OAuth app
      is verified (§3.3), otherwise the 101st user is locked out
