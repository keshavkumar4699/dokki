# dokki design document

As of 2026-12-27. This file is a copy of the shared design document; change both together.

## Summary

dokki keeps the few things every Indian application form asks for, and hands each one over in the size that form wants. This redesign puts that job first: a passport photo is now one tap away from the moment dokki opens.

| Area | Before | Now |
| --- | --- | --- |
| Home | Recently used documents | The form kit: photo, signature, thumb impression, ID and marksheets, each with Download and Share on its card |
| Sizes | Four form sizes inside the Export sheet | Sizes from exam, bank, PAN and visa rules, or any size of your own; dokki remembers the one you picked |
| Names | "Untitled", and files called dokki-1a2b3c4d.jpg | Every item is named as it is added, and its files carry that name |
| Sharing | The file alone | The file with a line of text and dokki's Play Store link |
| Sign-in and backup | Google, then a 6-digit backup PIN | Google alone; the phone's own lock opens the app |
| Look | Blue Material, light and dark | Charcoal and cream after the reference picture, the same day and night |
| Feel | Short fades and springs | Motion on everything you touch, four soft sounds, and bars that fill as the kit grows |

One decision changes how safe the backup is: whoever opens the Google account can now open the backup. The section Backup and sign-in says why, and what it costs.

## Who it is for

dokki is for people who fill in forms again and again: government exams, recruitment, bank accounts, passports, admissions. Each form wants a passport photo, a signature, often a thumb impression, an ID and marksheets, and each has its own size limit. The form is usually open in another app while they look for the file.

Many users look after papers for a whole family. One phone often holds a parent's ID, a child's photo and their own signature.

What they need, in order of importance:

1. The right file for the right person, in a few seconds.
2. That file in the exact size and format the form asks for, without a separate resize app.
3. Trust that nobody else can open it, without being asked for a fingerprint every few minutes.

**Value proposition:** every form, ready in one tap.

Every screen in this document is judged against that sentence. A feature that serves none of the three needs does not ship.

## What the best apps do

The apps people already trust with documents share a few habits. dokki copies the habits; the look comes from the reference picture.

| App | What it does well | What dokki takes |
| --- | --- | --- |
| Google Drive | Bottom tabs with Home first; a camera button sits next to New; the app reopens on the last tab used ([source](https://9to5google.com/2023/11/10/google-drive-new-homepage-mobile/)) | Home first; Add in the middle of the bar; reopen where the user left |
| Adobe Scan | Auto-capture is the default; "Keep scanning" adds pages; ID card mode puts both sides in one file; crop handles with Auto-Detect ([source](https://www.adobe.com/devnet-docs/adobescan/android/en/scan.html)) | The camera opens straight from Add; auto-capture for pages; front and back of an ID in one item |
| Google Photos editor (2025 redesign) | Crop, aspect ratio, flip and rotate sit together; tool categories along the bottom; rounded rectangle buttons; pill sliders ([source](https://9to5google.com/2025/09/05/google-photos-editor-redesign-android/), [source](https://9to5google.com/2025/08/08/google-photos-editor-redesign-tips/)) | One Crop tool for crop, straighten and rotate; large labelled tool buttons |
| 1Password | On Android, "Lock when device locks" and "Unlock with device" are options ([source](https://support.1password.com/unlock-auto-lock/)) | Lock with the phone, not on every app switch |
| Bitwarden | Mobile offers timeouts such as "On app restart"; "On system lock" exists only on desktop and browser ([source](https://bitwarden.com/help/vault-timeout.md)) | Proof that locking with the phone is rare on Android, so dokki must explain it |

Google's Material 3 Expressive research ran 46 studies with over 18,000 people ([source](https://design.google/library/expressive-material-design-google-research)). Bolder size, colour and shape let people spot the key action up to four times faster. People over 45 did as well as younger people.

The same research warns that breaking familiar patterns and removing text labels hurt usability. Every main action in dokki therefore keeps a visible text label, and every icon has a name that shows when it is held. The one exception is the bottom bar, described under Navigation.

### Advice from the five reference videos

| Video | Its advice | What dokki does |
| --- | --- | --- |
| How to design an app so addictive people can't stop using it | Answer one feeling; make one action very easy; pick the default for people; vary the rewards; leave no dead ends; let value build up | The feeling is "this form wants my photo". One tap answers it, in a size already picked. Every empty place leads to the camera, and the kit fills up with use |
| The Psychology of Premium Apps | People always know what just happened, can take it back and know what comes next; design failures as carefully as successes | A button shows its work, then a tick; removals can be undone; a saved item offers the next empty place; every error offers a way out |
| How to Build an App From Zero to $30K a Month | Write the value proposition first and show it within 3 seconds; keep one design file; keep the rating above 4.0 | The first screen says "Every form, ready in one tap" over the five things forms ask for; this file; asking for ratings is not built yet |
| AI App Animations is Hard Until You Learn This | Springs, layout changes and things that follow the finger; a sparkle on completion; an unhurried first screen; everything comes back to rest | See Motion |
| 0 Jobs to ₹4L/Month | Start with one small problem that many people share, and solve just that | The form kit |

Two pieces of the first video are left out on purpose: rewards that change at random, and pages that never end. They keep people inside an app, and dokki's users need to get back to their form. What brings them back is that the next form takes one tap. dokki counts what is ready, not days in a row, so nobody loses anything by staying away. It sends no notifications.

## Navigation

Three tabs, Home, Files and People, share the bottom bar with a large round Add and with Search.

| Place | What it shows | The question it answers |
| --- | --- | --- |
| Home | The form kit, then people, backup, progress and recent items | "The form wants my photo. Where is it?" |
| Files | Every item, as a grid or a list, by kind, newest first or by name | "Where is the thing I added last month?" |
| Add | The camera, at once | "I have a new paper." |
| Search | The kit and the people as shortcuts; then whatever matches the words typed | "Where is my voter ID?" |
| People | One card per person, with how much of their kit is ready | "Where are Mum's papers?" |

The rules that keep it predictable:

- Add is a 66 dp round button in the middle of the bar, on every tab, in reach of either thumb.
- Tapping the tab already in front scrolls it back to the top.
- Each tab keeps its scroll position, filter and sort while another tab is in front.
- An item, a person, Settings and Search open full screen above the tabs, and Back returns to the tab.
- If Android stops dokki in the background, it reopens on the same tab, item and edit. Swiping dokki away from Recents starts fresh on Home.

Only the tab in front shows its name, as in the reference picture. This gives up some clarity for a newcomer. To make up for it, holding an icon shows its name and TalkBack reads all of them.

### Home from top to bottom

1. The user's own face and a greeting, with Lock and Settings beside them. The face opens their own page.
2. Photos, IDs and Documents, which open Files on that kind.
3. The form kit, with its file-size slider.
4. People: up to four faces, each one tap from that person's page.
5. Backup: blue when everything is safe. Otherwise it says what is missing and fixes it in one tap.
6. Kit progress: seven bars, "3 of 7 ready", the next empty place, and one button that downloads everything that is ready.
7. Recent: the last six items used, each with Share on its card.

## Form kit

The form kit holds the seven things forms ask for, in the order they ask: passport photo, signature, thumb impression, ID card, 10th marksheet, 12th marksheet and certificate.

- **It fills itself.** The newest matching item takes each place, so nobody sorts anything. The kind decides; a document's name tells a 10th marksheet from a certificate.
- **One card is in front** and its neighbours peek in from both sides. A swipe or an arrow goes round all seven.
- **Download** makes the file in the size on the card, names it after the item and saves it to Downloads. **Share** makes the same file and opens Android's share sheet.
- **The slider** sets the file-size limit of the card in front, in the steps forms use: 5 to 500 KB for pictures, 50 KB to 5 MB for documents.
- **A tap on the size** opens the sizes listed below. dokki remembers the choice for each place, so it is made once.
- **An empty place** offers Scan now and opens the camera with the right frame.
- **Everyone has a kit.** Home shows the user's own: items in nobody's folder, or in the folder marked "Me". A person's page shows theirs.

## Form sizes

A picture one pixel or one kilobyte outside the limits gets a form rejected, so every size below comes from a published rule. The first size of each kind is the one most notices share, and dokki starts with it.

| For | Size in dokki | Picture | File | Who asks for it |
| --- | --- | --- | --- | --- |
| Photo | Passport size, most forms (first) | 3.5 × 4.5 cm, 413 × 531 px | 20–50 KB | [JKBOPEE](https://jkbopee.gov.in/html/ImageGuidelines.htm), [NBEMS](https://nbe.edu.in/IB/Image%20Upload%20Instructions%20FMGE%20June24.pdf) (NEET-PG, FMGE), [CTET](https://images.tv9telugu.com/wp-content/uploads/2024/09/ctet-dec2024-17-09-2024.pdf) |
| Photo | Bank exams | 200 × 230 px | 20–50 KB | [Bank recruitment](https://punjabandsind.bank.in/system/uploads/document/2150_2024083018282832730.pdf) |
| Photo | PAN card | 2.5 × 3.5 cm, 197 × 276 px | Up to 20 KB | [Protean](https://tin.tin.proteantech.in/pan/InstructionDSC.html) |
| Photo | Visa, 2 × 2 in | 600 × 600 px | Up to 240 KB | [US State Department](https://travel.state.gov/content/travel/en/us-visas/visa-information-resources/photos/digital-image-requirements.html) |
| Photo | Postcard, 4 × 6 in | 800 × 1200 px | 10–200 KB | [NEET](https://medicine.careers360.com/articles/neet-photo-requirements-2026), from a guide |
| Signature | Most forms (first) | 3.5 × 1.5 cm, 413 × 177 px | 10–20 KB | JKBOPEE, NBEMS, CTET |
| Signature | Bank exams | 140 × 60 px | 10–20 KB | Bank recruitment |
| Signature | SSC | 6 × 2 cm, 709 × 236 px | 10–20 KB | [SSC CGL 2026](https://ssc.gov.in/api/attachment/uploads/masterData/NoticeBoards/Notice_of_adv_cgl_2026.pdf) |
| Signature | PAN card | 4.5 × 2 cm, 354 × 157 px | Up to 10 KB | Protean |
| Thumb impression | Most forms (first) | 3.5 × 1.5 cm, 413 × 177 px | 20–50 KB | JKBOPEE, NBEMS |
| Thumb impression | Bank exams | 3 × 3 cm, 240 × 240 px | 20–50 KB | Bank recruitment |
| Document | Handwritten declaration | 800 × 400 px | 50–100 KB | Bank recruitment |

IDs, marksheets and certificates have no fixed picture size. They start as an A4 PDF of up to 300 KB, the limit PAN sets for each page. The other choice is a JPG for each side or page, up to 100 KB for an ID and 200 KB for the rest.

What dokki does with a size:

- **My own size** takes any width and height in centimetres or pixels, from 10 to 6000 px a side, and a file size from 2 KB to 20 MB with an optional minimum. Centimetres are turned into pixels at 300 dots per inch.
- **A photo is cut to fill the shape.** A signature or thumb impression is never cut; it gets white paper around it.
- **A thumb impression lies in a wide box**, as most forms print it. Banks ask for a square.
- **A file below the minimum is padded** with bytes that every viewer skips, so the picture stays the same.

These figures were read as excerpts of the linked notices on 2026-12-22; only the US visa page was opened. The limits of the first sizes are narrower than those of every notice beside them: JKBOPEE allows 10–50 KB, NBEMS up to 80 KB, and CTET 10–100 KB for the photo and 3–30 KB for the signature. Boards change their rules between years, and the notice always wins.

UPSC, the railways and NEET have no size of their own here. SSC and the railways now take the photo live, and the guides for the rest disagree with each other. The postcard size and My own size cover them.

## Tap counts

The job people open dokki for went from three taps to one. Counts start on Home and include the last tap.

| Job | Before | Now |
| --- | --- | --- |
| Come back to dokki after another app | 0: same screen, still open | 0 |
| Passport photo into Downloads, in a form's size | 3 | 1: Download |
| Signature into Downloads | 3 | 2: arrow, Download |
| Thumb impression into Downloads | 3 | 3: arrow, arrow, Download |
| Everything a form needs into Downloads | 3 for each item | 1, after a scroll |
| Share something from the kit | 3 | 2: Share, then the app |
| Share a recent item | 3 | 2: Share on its card, then the app |
| Use another size | 3 every time | 3 once, then 1, because it is remembered |
| Use another file-size limit | Typing in the Export sheet | Slide, Download |
| Open a person's document | 3 | 2: the face on Home, then the item |
| Add a document page | 2 | 3: Add, Save, name; the page captures itself |
| Fill an empty place in the kit | 3 or 4 | 4: Scan now, shutter, Save, name |
| Rotate a sideways page | 6 | 6: item, Edit, Crop, Rotate, Done, Save |

Adding got one tap longer, because dokki now asks what each new item is. That answer becomes the file's name, and it puts the item in its place in the kit, so it saves taps every time the item is used.

Two changes would cut taps further and are not built yet:

- Receive files shared from other apps, so a PDF from WhatsApp or email goes into dokki without opening it first.
- Long-press shortcuts on the app icon: Scan a document, Add a photo, Add an ID.

## Adding and naming

Add opens the camera at once, on the kind added last, with Photo, ID and Document above the shutter.

| Kind | Covers | What the camera does |
| --- | --- | --- |
| Photo | Passport photos, signatures, thumb impressions | Shows a frame in the shape forms want: a face, a signature line or a wide thumb box; tap the shutter |
| ID | Aadhaar, PAN, voter ID, licence, a passport page | Shows a card frame; front and back become pages of one item |
| Document | Marksheets, certificates, forms of many pages | Traces the page's edges and captures by itself once the outline holds still |

- Signature and Thumb are two more frames under Photo, so the row above the shutter keeps three choices.
- The picture is cut to its frame. Until it is saved, the editor can undo that cut; afterwards the picture is kept as cut.
- Gallery, beside the shutter, picks existing pictures; Document picks several at once.
- Without permission for the camera, the page says why dokki needs it and offers the phone's settings and the gallery.
- Adding from a person's page files the item under that person.

### What is this?

Save asks one question, "What is this?", and offers up to 24 ready names, such as Passport photo, Aadhaar and 10th marksheet. One tap names the item and saves it. Any other name can be typed, and nothing is saved without one.

- The likely name is filled in already, so Save is enough. Someone else's item starts with their name: "Asha Passport photo". A second one gets a number.
- The name is what the file is called when it is downloaded or shared.
- The item then opens and says how much of the kit is ready, for example "4 of 7 ready", with the next empty place one tap away.

## Editing

The editor has four tools in a row at the bottom, Undo at the top and one large Save. Each tool is a 60 dp round button with a text label.

| Tool | What it holds | Shown for |
| --- | --- | --- |
| Crop | Shapes and sizes, Rotate, Straighten, Reset, Done | Every kind |
| Filter | Magic color, Lighten, Grayscale, Black & white; a thumb impression has Sharpen in place of Magic color | Every kind |
| Adjust | Brightness, Contrast, Exposure, Highlights, Shadows, Color, Warmth, Sharpness, one slider each | Every kind |
| Backdrop | Five plain colours to paint behind the person, one tap each, on the phone | Photos |

Remove page joins the row for a page added during this edit, when there is more than one.

Crop opens the screen that suits the kind:

- **Photos** get a crop frame with shapes. The kind's own form size comes first, then the main size of the other two kinds, then the rest. Rotate turns the picture a quarter turn and refits the frame. Straighten hands over to the corner screen.
- **IDs and documents** get four draggable corners on the detected page edges, so straightening and cropping are one step. Auto finds the edges again; Rotate turns the picture and its corners together.

The tool's panel stays open while the person works, and the next filter or backdrop takes the last one's place, so trying two takes two taps. Save turns each edited page's changes into one new version, and History keeps the earlier ones.

No public source describes Instagram's 2026 editor, which was the user's example. This design follows the documented Google Photos layout; both use large labelled buttons in a bottom row.

## Item page, export and sharing

An item's page opens on its cover and name, with "Ready for forms" right below: the size it leaves in, and a file-size bar to slide. Edit, Share and Download stay at the bottom of the screen.

- **Download** saves the file to Downloads by itself. No screen asks where.
- **Share** sends the same file, named after the item, with a line of text: "Shared with dokki: photo, signature and documents ready for every form. Get the app:" and the Play Store link. The user can edit the line in most apps before sending. The link works once dokki is published.
- **After a download**, Share is offered on the message that says where the file went.
- **Settings has Share dokki**, which sends the link with a sentence and no file.
- **Export**, in the menu, has every other choice.

Export opens on one-tap tiles chosen for the kind. Custom sizes, KB limits and paper sit below them for the rare case.

| Kind | Tiles, first to last |
| --- | --- |
| Photo, signature, thumb impression | All its form sizes, Original size, A4 PDF |
| ID | A4 PDF; then each side as its own image, or Original size for a one-sided card |
| Document | A4 PDF; then each page as its own image, or Original size for one page; then the Declaration size |

Every image leaves as a JPG. A file made for a form size from this sheet carries the size in its name, such as "Passport photo 413x531". Original size is a JPG at quality 92 at the picture's full resolution.

Saving needs no permission on Android 10 and later, which add files through MediaStore ([source](https://developer.android.com/training/data-storage/shared/media)). On Android 8 and 9, dokki asks once for storage access. Every export, shared or saved, is listed on the item's page.

## Backup and sign-in

Signing in with Google is the only sign-in, and it is all a new phone needs to get everything back.

| Moment | What happens |
| --- | --- |
| First start | One button, Continue with Google. If that account holds a dokki backup, the same button brings it back |
| Opening dokki | The phone's own fingerprint, face or screen lock. dokki has no PIN |
| While it is used | Changes are encrypted and copied to a hidden folder in the user's own Google Drive |
| Another account | Settings moves the backup to another Google account. It cannot be turned off |
| Another phone in the same backup | Settings lists it with the date of its last change. Remove takes off one that is no longer used |
| A backup from an older dokki | Asks for its PIN or recovery words once, then needs only Google |
| The phone's screen lock is removed | Android destroys dokki's key. The lock screen then offers to bring everything back from the Google account |

**What this costs.** The key to the backup now lies in the same Drive folder as the backup itself. Anyone who gets into the Google account can open it, and so could Google. Until this release a 6-digit PIN stood in between. The app, the store text and the privacy policy all tell people to keep the account safe. The reasoning is in docs/adr/0011-google-account-opens-the-backup.md.

**What a deletion does.** The item leaves every list at once. Its files leave the phone after 180 days, and Google Drive right after that, but only when every phone in the backup has deleted the item too. A phone that is gone for good would hold them back for ever, so Settings can remove it. dokki never does that by itself, because a phone in a drawer looks the same. The reasoning is in docs/adr/0012-every-phone-confirms-a-deletion.md.

## Locking

dokki locks when the phone locks, and otherwise only when the person taps Lock on Home. The phone's own fingerprint, face or screen lock opens it; dokki has no PIN of its own. Switching apps, pressing Back or Android stopping dokki keeps it open on the same screen.

| Event | Result |
| --- | --- |
| Switch to another app and back | Open, same screen |
| Press Back on Home | dokki goes to the background, still open |
| Android stops dokki to free memory | Reopens open, on the same screen and the same edit |
| Swipe dokki away in Recents | Reopens open, on Home |
| Screen turns off, phone not yet locked (a lock delay, Smart Lock) | Open; dokki keeps checking while the screen is dark |
| The phone locks | dokki locks; the phone's fingerprint, face or screen-lock PIN opens it on the same screen |
| Lock, the padlock at the top of Home | Locks at once |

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

The look follows the reference picture, a book-tracking app: a near-black ground, cream buttons, tilted covers and one blue. Cream is what you can press. Blue is how far along something is, and Add.

| In the reference picture | In dokki |
| --- | --- |
| Tilted book covers | The items themselves, tilted the same way |
| The card of the current book, with its progress | The form kit, with the file-size slider |
| The blue goal card | The backup: how much is safe |
| The streak card | How much of the kit is ready |
| The bar with a large blue plus | The bar, with Add |

dokki has one look, day and night, instead of a light and a dark theme. Every value below is a named token in the code, so a screen never invents its own.

### Colour

| Token | Value | Used for |
| --- | --- | --- |
| Ground | #2E2D35 to #1B1B1C to #26252C, top to bottom | Every screen |
| Haze | #5E5C5F to #545255 | The panel a screen is about |
| Smoke | #454044 to #3D393D | Panels beside it |
| Cream | #FFFBF2 | Buttons, chips, and words on the ground |
| Stone | #DAD7D2 | Cards that hold items |
| Sky | #B5CFF7 | Progress, the backup, Add |
| Ink | #1B1B1C | Words and ticks on cream, stone and sky |
| Quiet text | #DAD6DB on dark, #5E595F on cream | Second lines |
| Photo, signature, thumb | #F9B9C6, #F4C98B, #CBB8F0 | A cover until there is a picture, and the kind's badge |
| ID, document | #9CC0F5, #C9D38A | The same |

The picture has white ticks on blue. dokki's are dark, because white on this blue cannot be read (1.6:1).

### Type, shape and space

| Token | Value |
| --- | --- |
| Font | Outfit, under the SIL Open Font License; Indian scripts come from the phone |
| Headings | 23 to 38, weight 400 to 500 |
| Body | 13 to 16, line height up to 1.45, room for tall Indian letters |
| Spacing | 4, 8, 12, 16, 24, 32, 48 dp; screen edges 24 dp |
| Corners | Chips 14, buttons and covers 18, cards 24, bar 28, sheets 30 dp |

### Components

- **Bottom bar:** near-black, 80 dp high, its two upper corners round.
- **Item card:** stone, with the cover tilted above it, the name, the person and Share.
- **Main button:** cream, a rounded rectangle, with an icon and a word.
- **Fills:** blue rising in a grey card always means how much: the backup on Home, the file size on an item's page, the kit's seven bars.
- **Sheets:** 30 dp corners, a drag handle, the main action at the bottom.

## Motion

Everything that is touched answers, and everything comes back to rest. Motion is short, can be interrupted, and never loops on an idle screen. Things that move or change size use springs; fades and colour changes use plain curves, matching Material 3's split between spatial and effects motion ([source](https://developer.android.com/reference/kotlin/androidx/compose/material3/MotionScheme)).

| What moves | How | Time |
| --- | --- | --- |
| The first screen | Five cards, one for each thing forms ask for, are dealt out like a hand. They lean with a finger, and a tap deals them again | 1.5 s |
| Switching tabs | The old tab fades out; the new one fades in and grows from 96 % | 280 ms |
| The tab in front | Its icon grows 12 % on a bouncy spring; its name comes in under it | 420 ms |
| Add | Pops in when the bar appears; turns 45° under the finger | 620 ms |
| A pressed button or card | Shrinks at once, small things more than large ones, and springs back on release | 100 ms down, 420 ms back |
| The kit's cards | Glide into place, the front one upright and in front | 480 ms |
| A place in the kit that has just been filled | Its bar fills, a tick lands with a bounce, and it sparkles | 700 ms, then 760 ms |
| The backup bar | Fills to how much is safe | 1.1 s |
| Download, Share and Save | The button shows its work, then a tick, then itself again | The work, then 1.8 s |
| Opening an item | Its cover flies from the card into the page | The page change, 480 ms |
| Opening a screen | Android's predictive Back: the screen follows the Back gesture | The system's |
| Sheets | Rise quickly and settle; drop away faster | 480 ms up, 260 ms down |
| Lists and tiles arriving | Fade and rise, 40 ms apart, at most 10 steps | 420 ms each |
| Scanner outline | Glides between detected page edges; a flash and a firm haptic on capture | Per frame |

The springs are named once in the code: gentle (damping 0.95), snappy (0.78) and bouncy (0.55). Bouncy is kept for small things, like a tick, so a large surface never wobbles.

Haptics stay light: a selection tick on tab, filter and size changes, and a firmer tap for the shutter.

### When it stays still

The phone's Remove animations setting turns dokki's own animations into cuts: tab switches, entrances, presses, pictures and the lock. Scrolls to the top become jumps.

## Sound

Four short, soft sounds mark the moments that matter. They come from UI SFX, in the public domain (CC0); packages/platform_android/NOTICE.md has the details.

| Sound | When |
| --- | --- |
| Open | The vault opens |
| Snap | The shutter |
| Done | A file is saved, downloaded or shared |
| Ready | A place in the kit is filled |

dokki is silent whenever the phone is, and Settings turns its sounds off for good. Buttons make no sound of their own: a sound on every tap would soon be a nuisance next to a form.

## States, accessibility and languages

Every screen has a designed loading, empty, error and done state, and every control has a name TalkBack can read. All text ships in ten languages.

### States

| State | What the person sees |
| --- | --- |
| Loading | A spinner while a list loads; pictures fade in over a quiet placeholder |
| Empty | What belongs here and the one action that fills it: the kit's empty places with Scan now, People's Add person, a person's Add for that kind |
| Error | What went wrong in plain words, and what to do next |
| Done | A tick, and a short message naming the result; removals offer Undo for 6 seconds instead of asking first |

An error offers Retry when its own button has left the screen. In a sheet whose Save is still there, that button is the retry.

### Accessibility

- Every icon button has a name that shows when it is held and that TalkBack reads; tabs also say which one is selected.
- Touch targets meet Android's 48 dp minimum ([source](https://developer.android.com/guide/topics/ui/accessibility/apps)). Add is 66 dp and the editor's tools 60 dp.
- Every text and surface colour pair reaches 4.5:1, the same page's minimum for body text. A test holds the lowest ones there.
- Every screen was checked with Android's largest text, twice the normal size, in the test harness: in English, and the main ones in Tamil, Malayalam, Telugu, Hindi and Gujarati.
- With large text, buttons go under the words beside them, and a label in a fixed place shrinks before it would be cut off. Words on the item and people cards stop growing at 1.6 times, so that "10th marksheet" stays whole; the item's own page has them full size.
- Remove animations is honoured, as described under Motion.

### Languages

English, Hindi, Bengali, Gujarati, Kannada, Malayalam, Marathi, Punjabi, Tamil and Telugu each carry all 545 messages. A check script flags any message a language lacks, and the first screen and Settings change the language.

## Production checklist

The redesign is ready for a test on a real phone; production needs the open rows below. Google Play's rules are linked where they apply.

| Item | Status | Owner | Notes |
| --- | --- | --- | --- |
| Try it on a real phone: sign in, back up and restore; update over 1.0.2 with a vault in it; lock by power button, by lock delay and by Smart Lock; download on Android 8 or 9 and on 15 or later; auto-capture; the four sounds | To do | Developer | Covered by automated tests, never on a device |
| Drive backup and sync on a real Google account | To do | Developer | Never run against a live account. Try it with two phones: restore, delete on one, edit on the other, remove one in Settings |
| New store screenshots | To do | Developer | The present ones show the old look; they need a phone or an emulator |
| Update the public privacy policy page and the Data safety form | To do | Developer | The careful answer is now that the backup collects data ([source](https://support.google.com/googleplay/android-developer/answer/10787469)); drafts in docs/DATA_SAFETY.md and docs/PRIVACY.md |
| Native-speaker review of the nine translations | To do | Developer | Written without a native speaker |
| Release bundle signed with the upload key | To do | Developer | Steps in docs/RELEASE.md; the build takes about 12 minutes |
| Closed test with 12 testers opted in for 14 days in a row | To do | Developer | For personal accounts made after 13 November 2023 ([source](https://support.google.com/googleplay/android-developer/answer/14151465)) |
| Raise the version to 1.2.0 with version code 9 | Done | Claude Code | The store's "What's new" text for 9 is written in all ten languages; every later upload needs a higher code |
| Contrast of every text colour pair against 4.5:1, and every screen at the largest font size | Done | Claude Code | [Android accessibility guide](https://developer.android.com/guide/topics/ui/accessibility/apps); checked in the test harness |
| Store text that leads with the value proposition | Done | Claude Code | In all ten languages |
| Target Android 16, API level 36 | Done | Claude Code | Required for new apps and updates from 31 August 2026 ([source](https://developer.android.com/google/play/requirements/target-sdk)) |
| Automated checks: 226 app tests, 676 package tests, 88 Kotlin tests, analysis, format, boundaries, translations | Done | Claude Code | All passing on 2026-12-27; the Kotlin tests last ran on 2026-12-22, and no Kotlin code has changed since |

### Risks to decide on

- **The Google account opens the backup.** This was chosen so that signing in is enough. Two-step verification on the account is the protection that is left. docs/adr/0011-google-account-opens-the-backup.md records the choice and how to go back.
- **Deleted files still wait 180 days before they leave Drive.** The wait was made for a phone that has been offline for a long time. Each phone now confirms a deletion itself, so that phone is safe whatever the wait is. dokki has no trash either: once Undo is gone, nothing brings an item back. So on a single phone the 180 days protect nothing, and for that long whoever gets into the Google account can still read the file.
  - Proposed: 30 days, on the phone and in Drive, as in Google Drive's own trash ([source](https://support.google.com/drive/answer/2375102)). It leaves room for a "Recently deleted" list later.
  - Or: keep 180 days and offer "Also delete from the backup now" with each deletion. It is quicker, but it adds a question where there is none today.
- **A replaced phone holds deleted files back.** After a move to a new phone, the old one is still part of the backup. What is then deleted on the new phone stays in Drive until the user removes the old one in Settings. dokki could ask once after a restore whether the old phone is still in use; it does not yet.
- **The names of deleted items stay in the Drive backup.** The encrypted record of changes keeps names, notes and tags, and the details and small photos of deleted people, until the user deletes the whole backup. Taking them out means rewriting that record, which is not built.
- **A vault that was never backed up can be lost.** If the phone's screen lock is removed, Android destroys dokki's key, and only a backup brings the files back.
- **The download is large.** The arm64 APK measures about 102 MiB, mostly the background model and OpenCV. Fetching the model on first use of Backdrop would shrink the install.
- **Ratings need asking.** Play's in-app review prompt after a successful download would support a rating above 4.0. It is not built.
