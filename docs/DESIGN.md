# dokki design document

As of 2026-12-22. This file is a copy of the shared design document; change both together.

## Summary

This release makes dokki a three-tab app that locks with the phone and shares any item in three taps from any tab. The table lists what changed for the person using it.

| Area | Before this release | After |
| --- | --- | --- |
| Navigation | One long Home screen holding shortcuts, people and recents | Home, People and Files tabs, with Add beside them on every tab |
| Adding | Pick one of five kinds, then Camera or Gallery | The camera opens at once; Photo, ID or Document sits above the shutter |
| Editing | Straighten, Crop and Rotate were three separate tools | One Crop tool holds crop, straighten and rotate; tool buttons are 60 dp |
| Export | PNG images; a separate Save to Downloads step | JPG images, saved to Downloads by themselves; Share in one tap from the item |
| Locking | Locked when the screen turned off or dokki closed; the open screen was lost | Locks when the phone locks; dokki reopens on the screen it was on |

The third tab is Files: every item in one grid, filtered by kind and sorted by newest or name. It answers "where is the thing I added last month" without a person in mind.

The visual design is new throughout, described under Visual design and Motion. Three decisions shape the rest: signatures and thumb impressions are kinds of Photo, sized in Crop or at Export; dokki trusts the phone's own lock; and it leaves out streaks, feeds and tracking.

## Who it is for

dokki is for people who keep identity papers, photos and signatures on their phone and keep uploading them to forms. A typical user is applying for an exam, a bank account or a passport. Each portal wants a different photo size, a signature in a box, and a file under a size limit.

Many users look after papers for a whole family. One phone often holds a parent's ID, a child's photo and their own signature.

What they need, in order of importance:

1. Find the right document for the right person in a few seconds.
2. Get it out in the exact size and format the form asks for, without a separate resize app.
3. Trust that nobody else can open it, without being asked for a fingerprint every few minutes.

**Value proposition:** every document your family needs, ready in the size the form wants, locked whenever your phone is.

Every screen in this document is judged against that sentence. A feature that does not serve one of the three needs above does not ship.

## What the best apps do

The apps people already trust with documents share a few habits. dokki copies the habits, not the looks.

| App | What it does well | What dokki takes |
| --- | --- | --- |
| Google Drive | Bottom tabs with Home first; Home lists recent files; a camera button sits next to New; the app reopens on the last tab used ([source](https://9to5google.com/2023/11/10/google-drive-new-homepage-mobile/)) | Home tab of recent documents; Add next to the tabs; reopen where the user left |
| Adobe Scan | Auto-capture is the default; "Keep scanning" adds pages; ID card mode puts both sides in one file; crop handles with Auto-Detect ([source](https://www.adobe.com/devnet-docs/adobescan/android/en/scan.html)) | Camera opens straight from Add; auto-capture for pages; front and back of an ID in one item |
| Google Photos editor (2025 redesign) | Crop, aspect ratio, flip and rotate sit together; tool categories along the bottom; rounded rectangle buttons; pill sliders ([source](https://9to5google.com/2025/09/05/google-photos-editor-redesign-android/), [source](https://9to5google.com/2025/08/08/google-photos-editor-redesign-tips/)) | One Crop tool for crop, straighten and rotate; large labelled tool buttons |
| 1Password | On Android, "Lock when device locks" and "Unlock with device" are options ([source](https://support.1password.com/unlock-auto-lock/)) | Lock with the phone, not on every app switch |
| Bitwarden | Mobile offers timeouts such as "On app restart"; "On system lock" exists only on desktop and browser ([source](https://bitwarden.com/help/vault-timeout.md)) | Proof that locking with the phone is rare on Android, so dokki must explain it |

Google's Material 3 Expressive research ran 46 studies with over 18,000 people ([source](https://design.google/library/expressive-material-design-google-research)). Bolder size, colour and shape let people spot the key action up to four times faster. People over 45 did as well as younger people.

The same research warns that breaking familiar patterns and removing text labels hurt usability. Every main action in dokki therefore keeps a visible text label, and every icon in the top bar has a tooltip.

The user asked for an editor "similar to current Instagram". No public source describes Instagram's 2026 editor, so this design follows the documented Google Photos layout. Both use large labelled tool buttons in a bottom row.

### Advice from the four reference videos

- **Animation videos:** springs, layout transitions and a small bounce on landing make an app feel premium. Every motion returns to rest, and every animation is checked by eye on a device.
- **"Addictive app" video:** dokki uses the lazy thumb (the main action is the largest button, at the bottom), the paved path (a default for every choice), no dead ends, and value that grows with use. It does not use variable rewards, endless feeds or behaviour tracking. A vault should be calm, not compulsive.
- **App business playbook:** write the value proposition first, keep one design file, talk to users, and keep the store rating above 4.0.
- **Premium psychology:** the user always knows what happened, can undo it, and knows what comes next. The same state looks the same on every screen.

## Navigation

dokki has three tabs, Home, People and Files, in a floating bar with Add beside it. Add is the largest control and sits where the thumb rests.

| Tab | What it shows | The question it answers |
| --- | --- | --- |
| Home | Search, then Recently opened (up to 10 items) and Recently added (8 items, with See all) | "Where is the thing I used last week?" |
| People | Add person first, then one card per person; a person opens full screen, filtered by kind | "Where are Mum's papers?" |
| Files | Every item in one grid, filtered by kind, sorted by newest or by name | "Where is the thing I added last month?" |

The rules that keep it predictable:

- Add is a 68 dp square in the primary colour, right of the tabs, on every tab.
- Tapping the tab already in front scrolls it back to the top.
- Each tab keeps its scroll position, filter and sort while another tab is in front.
- An item, a person, Settings and Search open full screen above the tabs, and Back returns to the tab.
- If Android stops dokki in the background, it reopens on the same tab, item and edit. Swiping dokki away from Recents starts fresh on Home.

The bar is translucent with a blur, so content scrolls visibly beneath it. Each tab label stays visible, following the research on labels in What the best apps do.

## Tap counts

The jobs people repeat most now take two or three taps from any tab. Counts include the last tap and assume the item is on screen.

| Job | Before | After |
| --- | --- | --- |
| Come back to dokki after another app | Fingerprint, then find the screen again | No taps: same screen, still open |
| Share an item as it is | 5: item, Export, Export, Share, app | 3: item, Share, app |
| Save an item in a form size | 8 or more: item, Export, pixel and KB fields, Export, Save to Downloads | 3: item, Export, size tile; the file lands in Downloads |
| Add a document page | 2 from Home's shortcut tiles; 4 elsewhere | 2: Add, Save, as the page captures itself; 3 if another kind was added last |
| Add an ID or a photo | 3 from Home's shortcut tiles; 4 or 5 elsewhere | 3 when it was the last kind added; 4 otherwise |
| Rotate a sideways page | 4: item, Edit, Rotate, Save | 6: item, Edit, Crop, Rotate, Done, Save |
| Open a person's document | 2: the person in Home's strip, then the item | 3: People, person, item; 1 from Recently opened |

Two jobs got longer. Rotating moved inside Crop, as requested and as Google Photos does. People moved to their own tab, and Recently opened keeps the common case at one tap.

Three changes would cut taps further and are not built yet:

- Receive files shared from other apps, so a PDF from WhatsApp or email goes into dokki without opening it first.
- Long-press shortcuts on the app icon: Scan a document, Add a photo, Add an ID.
- Offer the size used last for that kind first among the export tiles.

## Adding

Add opens the camera at once, with Photo, ID and Document above the shutter. Adobe Scan works the same way: camera first, mode beside the shutter.

| Kind | Covers | What the camera does |
| --- | --- | --- |
| Photo | Passport photos, signatures, thumb impressions | A plain camera; tap the shutter |
| ID | Aadhaar, PAN, licence, a passport page | A plain camera; front and back become pages of one item |
| Document | Letters, certificates, forms of many pages | Traces the page edges and captures by itself once the outline holds still |

- dokki starts on the kind added last. Document is the default.
- Gallery, beside the shutter, picks existing pictures; Document picks several at once.
- Adding from a person's page files the item under that person. That person's Signatures filter starts the camera as a signature.
- Save stores the item and opens its page, which says where it went and offers the next step.

### Choosing a size

Signatures and thumb impressions are Photos until a size says otherwise. The size is picked at one of two points, whichever comes first:

1. **In Crop.** The shapes list the photo's own size first, then Signature 35 × 15 mm and Thumbprint 25 × 25 mm. Picking one on a new photo saves it as that kind.
2. **At Export.** Any photo, signature or thumb impression offers all three form sizes as one-tap tiles, listed under Export.

## Editing

The editor has four tools in a bottom row, and Crop now holds crop, straighten and rotate. Each tool is a 60 dp round button with a 28 dp icon and a text label.

| Tool | What it holds | Shown for |
| --- | --- | --- |
| Crop | Shapes and sizes, Rotate, Straighten, Reset, Done | Every kind |
| Filter | Magic color, Lighten, Grayscale, Black & white, Sharpen | Every kind |
| Adjust | Brightness, Contrast, Exposure, Highlights, Shadows, Color, Warmth, Sharpness, one slider each | Every kind |
| Backdrop | Paints a plain colour behind the person, on the phone | Photos |

Remove page joins the row for a page added during this edit, when there is more than one.

Crop opens the screen that suits the kind:

- **Photos** get a crop frame with shapes, from Free to the form sizes. Rotate turns the picture a quarter turn and refits the frame. Straighten hands over to the corner screen.
- **IDs and documents** get four draggable corners on the detected page edges, so straightening and cropping are one step. Auto finds the edges again; Rotate turns the picture and its corners together.

The tool's panel stays open while the person works, so trying two filters takes two taps. Save turns each edited page's changes into one new version, and History keeps the earlier ones.

## Export

Every image export is a JPG, and every export lands in Downloads by itself. The summary names the saved file and keeps Share one tap away.

Export opens on one-tap tiles chosen for the kind. Custom sizes, KB limits and paper sit below them for the rare case.

| Kind | Tiles, first to last |
| --- | --- |
| Photo, signature, thumb impression | The three form sizes (its own first), Original size, A4 PDF |
| ID | A4 PDF; then each side as its own image, or Original size for a one-sided card |
| Document | A4 PDF; then each page as its own image, or Original size for one page; then the Declaration size |

| Form size | Pixels | File size | Format |
| --- | --- | --- | --- |
| Photo for online forms | 200 × 230 | 20–50 KB | JPG |
| Signature for online forms | 140 × 60 | 10–20 KB | JPG |
| Thumb impression for online forms | 240 × 240 | 20–50 KB | JPG |
| Declaration for online forms | 800 × 400 | 50–100 KB | JPG |

Original size is a JPG at quality 92 at the picture's full resolution. A small signature can compress below a portal's minimum, such as 10 KB. dokki then pads the file with JPEG comment blocks, which every viewer skips, so the picture is unchanged.

Share on an item's page skips the sheet. It sends the item as it is, a JPG for photos and an A4 PDF for IDs and documents, and saves nothing to Downloads.

Saving needs no permission on Android 10 and later, which add files through MediaStore ([source](https://developer.android.com/training/data-storage/shared/media)). On Android 8 and 9, dokki asks once for storage access. Every export, shared or saved, is listed in the item's export history.

## Locking

dokki locks when the phone locks, and otherwise only when the person taps Lock now. Switching apps, pressing Back or Android stopping dokki keeps it open on the same screen.

| Event | Result |
| --- | --- |
| Switch to another app and back | Open, same screen |
| Press Back on Home | dokki goes to the background, still open |
| Android stops dokki to free memory | Reopens open, on the same screen and the same edit |
| Swipe dokki away in Recents | Reopens open, on Home |
| Screen turns off, phone not yet locked (a lock delay, Smart Lock) | Open; dokki keeps checking while the screen is dark |
| The phone locks | dokki locks; the phone's fingerprint, face or screen-lock PIN opens it on the same screen |
| Lock now on Home | Locks at once |

The lock screen says why it locked, for example "Locked when your phone locked." Settings states the rule too, because most Android vaults lock on every switch ([1Password](https://support.1password.com/unlock-auto-lock/), [Bitwarden](https://bitwarden.com/help/vault-timeout.md)).

### How it stays open safely

When Android stops dokki, its keys wait in a file sealed by a Keystore key of their own. The secure hardware opens that key only within 12 hours of the phone's last fingerprint or PIN unlock. On Android 15 and later it also refuses while the phone is locked.

dokki uses that file only in the same boot, with the phone unlocked and no deep sleep since. Anything else deletes it, and so does every lock.

### Known limits

- Item titles stay in memory while locked, so the same screen can return. Decrypted pictures do not.
- A lock and unlock while dokki is stopped and the phone never sleeps, on a charger say, goes unnoticed. Whoever unlocked passed the phone's own lock.
- A 16-second wake lock after the screen turns off keeps the first checks on time. It needs the WAKE_LOCK permission.
- After a phone lock dokki asks again, even straight after the phone's own unlock. The prompt opens by itself, so it costs one touch of the sensor.

## Visual design

dokki is calm blue with a brass accent, large rounded shapes and bold headings, on Material 3. Every value below is a named token in the code, so a screen never invents its own.

### Colour

| Token | Light | Dark | Used for |
| --- | --- | --- | --- |
| Primary, blue | #2B55E0 | #B7C6FF | Add, filled buttons, the selected tab |
| Tertiary, brass | #8F6310 | #F0BE62 | Trust signals, such as the secure-hardware card |
| Surfaces | From seed #2B59E8 | From seed #2B59E8 | Cards sit a step lighter than the page; in dark mode, a step darker |
| Photo | #E2603F | #E2603F | Its badge and filter |
| Signature | #D04578 | #D04578 | Its badge and filter |
| Thumbprint | #D7821A | #D7821A | Its badge and filter |
| ID | #7652DE | #7652DE | Its badge and filter |
| Document | #0F9480 | #0F9480 | Its badge and filter |

Light and dark themes follow the phone's setting.

### Type, shape and space

| Token | Value |
| --- | --- |
| Font | The phone's own, so every Indian script renders as the phone renders it |
| Headings | Bold (600 to 700), letter spacing tightened by 0.1 to 1.2 |
| Body | Line height 1.45, room for tall Indian-script letters |
| Spacing | 4, 8, 12, 16, 24, 32, 48 dp; screen edges 20 dp |
| Corners | Chips 14, tiles 20, Add 22, cards 26, tab bar and sheets 32 dp |

### Components

- **Tab bar:** floating, blurred and translucent, with a highlight that slides to the chosen tab.
- **Add:** a 68 dp primary square that shrinks to 90 % under the finger.
- **Item card:** the cover picture, then the title and one quiet line of kind and age.
- **Lists:** grouped inset lists in Settings, as in Pixel and iPhone settings.
- **Sheets:** 32 dp corners, a drag handle, the main action at the bottom.

## Motion

Motion in dokki shows where things went: it is short, can be interrupted, and never loops on an idle screen. Things that move or change size use springs; fades and colour changes use plain curves, matching Material 3's split between spatial and effects motion ([source](https://developer.android.com/reference/kotlin/androidx/compose/material3/MotionScheme)).

| What moves | How | Time |
| --- | --- | --- |
| Switching tabs | The old tab fades out; the new one fades in and grows from 96 % | 280 ms |
| Tab highlight | Slides to the chosen tab on a firm spring | 420 ms |
| Chosen tab icon | Grows 8 % on a bouncy spring | 280 ms |
| A pressed button | Shrinks to 90 % at once, springs back on release | 100 ms down, 420 ms back |
| Opening an item | Its cover flies from the card into the page | The page transition |
| Opening a screen | Android's predictive Back: the screen follows the Back gesture | The system's |
| Lists, docks and tiles arriving | Fade and rise, 40 ms apart, at most 10 steps | 420 ms each |
| Pictures loading | Fade in over a quiet placeholder | 420 ms |
| Scanner outline | Glides between detected page edges; a flash and a firm haptic on capture | Per frame |
| Tapping the tab in front | Scrolls back to the top | 420 ms |

The springs are named once in the code: gentle (damping 0.95), snappy (0.78) and bouncy (0.55). Bouncy is kept for small things, like an icon, so a large surface never wobbles.

Haptics stay light: a selection tick on tab, filter and kind changes, and a firmer tap for the shutter.

### When it stays still

The phone's Remove animations setting turns dokki's own animations into cuts: tab switches, entrances, presses, pictures and the lock. Scrolls to the top become jumps. Nothing animates while a screen waits, so the battery and the eye both rest.

## States, accessibility and languages

Every screen has a designed loading, empty, error and done state, and every control has a name TalkBack can read. All text ships in ten languages.

### States

| State | What the person sees |
| --- | --- |
| Loading | A spinner while a list loads; pictures fade in over a quiet placeholder |
| Empty | What belongs here and the one action that fills it: Home's Photo, ID and Document tiles, People's Add person, a person's Add for that kind |
| Error | What went wrong in plain words, and what to do next |
| Done | A short message naming the result; removals offer Undo for 6 seconds instead of asking first |

An error offers Retry when its own button has left the screen. In a sheet whose Save is still there, that button is the retry.

### Accessibility

- Every icon button has a tooltip, which TalkBack reads; tabs also say which one is selected.
- Touch targets meet Android's 48 dp minimum ([source](https://developer.android.com/guide/topics/ui/accessibility/apps)). Add is 68 dp and the editor's tools 60 dp.
- Remove animations is honoured, as described under Motion.
- Text sits on Material 3's paired colour roles. Checking each pair against 4.5:1, the same page's minimum for body text, is on the checklist.

### Languages

English, Hindi, Bengali, Gujarati, Kannada, Malayalam, Marathi, Punjabi, Tamil and Telugu each carry all 498 messages. A check script flags any message a language lacks, and Settings changes the language.

## Production checklist

dokki 1.1.0, version code 8, is ready for a closed test; production needs the open rows below. Google Play's rules are linked where they apply.

| Item | Status | Owner | Notes |
| --- | --- | --- | --- |
| Try it on a real phone: lock by power button, by lock delay and by Smart Lock; come back after Android stops dokki; export on Android 8 or 9 and on 15 or later; auto-capture | To do | Developer | Covered by automated tests, never on a device |
| Native-speaker review of the nine translations | To do | Developer | Written without a native speaker |
| Contrast of every text colour pair against 4.5:1, and every screen at the largest font size | To do | Developer | [Android accessibility guide](https://developer.android.com/guide/topics/ui/accessibility/apps) |
| Drive backup and sync on a real Google account | To do | Developer | Never run against a live account |
| Release bundle signed with the upload key | To do | Developer | Steps in docs/RELEASE.md; the build takes about 12 minutes |
| Closed test with 12 testers opted in for 14 days in a row | To do | Developer | For personal accounts made after 13 November 2023 ([source](https://support.google.com/googleplay/android-developer/answer/14151465)) |
| Data safety form and a privacy policy link | To do | Developer | Required even with no data collected ([source](https://support.google.com/googleplay/android-developer/answer/10787469)); drafts in docs/DATA_SAFETY.md and docs/PRIVACY.md |
| Store listing that leads with the value proposition, with screenshots of Home, Add and the export sizes | To do | Developer | |
| Target Android 16, API level 36 | Done | Claude Code | Required for new apps and updates from 31 August 2026 ([source](https://developer.android.com/google/play/requirements/target-sdk)) |
| Version 1.1.0, version code 8 | Done | Developer | The last bundle built was 1.0.2, version code 7 |
| Automated checks: 149 app tests, 553 package tests, 88 Kotlin tests, analysis, format, boundaries, translations | Done | Claude Code | All passing on 2026-12-22 |

### Risks to decide on

- **The vault PIN guards the Drive backup.** Someone holding the backup can try all 1,000,000 six-digit PINs offline in hours on a large server, as docs/THREAT_MODEL.md records. Offering a longer PIN or a passphrase would restore the margin.
- **The download is large.** The arm64 APK measured about 101 MiB, mostly the background model and OpenCV. Fetching the model on first use of Backdrop would shrink the install.
- **Ratings need asking.** Play's in-app review prompt after a successful export would support a rating above 4.0. It is not built.
