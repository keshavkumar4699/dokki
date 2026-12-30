# dokki design document

As of 2026-12-30. This file is a copy of the shared design document; change both together.

## Summary

dokki keeps the few things every Indian application form asks for, and hands each one over in the size that form wants. A passport photo is one tap away from the moment dokki opens.

| Area | Before (1.1.0) | Now (1.2.0) |
| --- | --- | --- |
| Home | Recently used documents | The form kit: photo, signature, thumb impression, ID and marksheets, each with Download and Share on its card, and four tools for copies below |
| Sizes | Four form sizes inside the Export sheet | Sizes from exam, bank, PAN and visa rules, or any size of your own; dokki remembers the one you picked |
| Scanning | A fresh guess at the page's edges, ten times a second | One outline that finds the page and stays on it; the camera says in large letters what it is about to take |
| Editing | Four filters by name and five backdrops | Every look shown on the page itself, a clean cut-out on busy photos, and an eraser for stains, fingers and stray lines |
| Copies for a form | One item, as it is | Several papers in one PDF, self-attested, marked "Only for KYC", or with a number hidden |
| What can be added | Pictures | Pictures and PDFs, also locked ones, and whatever another app shares to dokki |
| What is printed on a paper | To be typed off the picture | One tap copies the number, the date or the address |
| Names | "Untitled", and files called dokki-1a2b3c4d.jpg | Every item is named as it is added, and its files carry that name |
| Sharing | The file alone | The file with a line of text and dokki's Play Store link |
| Sign-in and backup | Google, then a 6-digit backup PIN | Google alone; the phone's own lock opens the app |
| Look | Blue Material, light and dark | Charcoal and cream after the reference picture, the same day and night |
| Feel | Short fades and springs | Motion on everything you touch, four soft sounds, and bars that fill as the kit grows |

One decision changes how safe the backup is: whoever opens the Google account can now open the backup. The section Backup and sign-in says why, and what it costs.

### What the owner's own use showed

The owner used the redesign on a phone and reported eight problems on 2026-12-28. This is what dokki does about each; the sections below have the details.

| Problem | Now |
| --- | --- |
| A photo that had merely been added was taken for the user's own | The first start asks for the user's photo and papers. Every place can be skipped, and dokki never fills one by itself |
| The form kit should not come down as one bundle | Every place has its own Download, and "Download 5 files" saves separate files one after another. dokki makes no zip |
| The outline shook and jumped while scanning | A page is found once and then followed. On 24 test videos the outline is right 91 % of the time (25 % before) and jumps twice instead of 86 times |
| It was hard to see what is being scanned | A title in large letters, and Document, ID and Photo right under it |
| The order of the tabs, and a search of its own for each | Home, Files, Add, People, Settings, each with its search on top |
| The backdrop failed on complex photos | A new cut-out: of 124 test portraits, 8 have a person cut in half or left half-transparent (44 before). A brush corrects the rest |
| Too few filters, and no way to judge one first | Five to seven looks for each kind, each shown on the user's own picture before it is chosen |
| The tools other scanner apps have | One PDF, self-attest, "Only for…", hide details, name on photo, eraser, copy text, PDFs and shared files |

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
| CamScanner | Merge, reorder, compress, sign, watermark, extract text ([source](https://www.camscanner.com/)); Magic Color, No Shadow and black-and-white modes ([source](https://camscanner.medium.com/hidden-camscanner-features-you-need-to-know-about-4211dbf832a9)); a smart eraser ([source](https://www.g2.com/products/camscanner-camscanner/reviews)) | The tools a form needs, and none it does not. Nothing is locked behind a payment, and no file carries dokki's mark |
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

Home, Files, People and Settings share the bottom bar, with a large round Add in the middle. Each of the four has its own search on top.

| Place | What it shows | What its search finds | The question it answers |
| --- | --- | --- | --- |
| Home | The form kit, the tools, then people, backup, progress and recent items | Papers and people | "The form wants my photo. Where is it?" |
| Files | Every item, as a grid or a list, by kind, newest first or by name | Files, within the kind chosen | "Where is the thing I added last month?" |
| Add | The camera, at once | | "I have a new paper." |
| People | One card per person, with how much of their kit is ready | People, by name or relation | "Where are Mum's papers?" |
| Settings | The user and their form kit, then backup, language, sounds and security | Single settings | "How do I change the language?" |

The rules that keep it predictable:

- Add is a 66 dp round button in the middle of the bar, on every tab, in reach of either thumb.
- Tapping the tab already in front scrolls it back to the top.
- Each tab keeps its scroll position, filter and sort while another tab is in front.
- An item, a person and the form kit's own page open full screen above the tabs, and Back returns to the tab.
- Back ends a search first, then goes to Home, and leaves dokki only from there.
- If Android stops dokki in the background, it reopens on the same tab, item and edit. Swiping dokki away from Recents starts fresh on Home.

Only the tab in front shows its name, as in the reference picture. This gives up some clarity for a newcomer. To make up for it, holding an icon shows its name and TalkBack reads all of them.

### Search

- The bar is in the same place on every tab. It makes room while a page is read downwards and is back at the first move up.
- One round button stands beside it: Lock on Home, the order on Files, a new person on People.
- Answers take the page's place while the person types. The arrow, Back or the tab itself brings the page back where it was.
- Words count in any order ("asha pan"), usual misspellings are forgiven ("aadhar", "mark sheet"), and what is called most like it comes first.
- Settings also knows other words for what it holds ("password", "new phone", "lost phone"), and the English ones in every language.

### Home from top to bottom

1. Search, with Lock beside it.
2. The user's own face and a greeting. The face opens their own page.
3. Photos, IDs and Documents, which open Files on that kind.
4. The form kit, with its file-size slider.
5. Tools: One PDF, Self-attest, Hide details, Name on photo.
6. People: up to four faces, each one tap from that person's page.
7. Backup: blue when everything is safe. Otherwise it says what is missing and fixes it in one tap.
8. Kit progress: seven bars, "3 of 7 ready", the next empty place, and the way to the kit's own page.
9. Recent: the last six items used, each with Share on its card.

## Form kit

The form kit holds the seven things forms ask for, in the order they ask: passport photo, signature, thumb impression, ID card, 10th marksheet, 12th marksheet and certificate.

- **It holds only what the user put there.** dokki never guesses whose photo a picture is. Which item is in which place is kept with the item, encrypted like the rest, so the backup carries it.
- **It is asked for once, at the start.** After signing in, one page lists the seven places. Each can be scanned, picked from the gallery or skipped, and so can the whole page.
- **Later a place is filled by hand:** by scanning, by picking, or by choosing from what is already in dokki. An item's own page has "Use in my form kit".
- **Choosing another and taking out keep the file.** Both can be undone.
- **One card is in front** and its neighbours peek in from both sides. A swipe or an arrow goes round all seven.
- **Download** makes the file in the size on the card, names it after the item and saves it to Downloads. **Share** makes the same file and opens Android's share sheet.
- **The slider** sets the file-size limit of the card in front, in the steps forms use: 5 to 500 KB for pictures, 50 KB to 5 MB for documents.
- **A tap on the size** opens the sizes listed below. dokki remembers the choice for each place, so it is made once.
- **An empty place** offers Scan now, which opens the camera with the right frame, and the gallery or the items that would fit.
- **The kit has a page of its own,** where every place has its own Download. "Download 5 files" saves them one after another as separate files, stops at the first that fails, and goes on from there with Retry.
- **Everyone has a kit.** Home shows the user's own; a person's page shows theirs. A person's face is the photo in their kit, never just any photo of theirs.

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
| Everything a form needs into Downloads | 3 for each item | 2, after a scroll: See all, Download 5 files |
| Share something from the kit | 3 | 2: Share, then the app |
| Share a recent item | 3 | 2: Share on its card, then the app |
| Use another size | 3 every time | 3 once, then 1, because it is remembered |
| Use another file-size limit | Typing in the Export sheet | Slide, Download |
| Open a person's document | 3 | 2: the face on Home, then the item |
| Add a document page | 2 | 3: Add, Save, name; the page captures itself |
| Fill an empty place in the kit | 3 or 4 | 4: Scan now, shutter, Save, name |
| Rotate a sideways page | 6 | 6: item, Edit, Crop, Rotate, Done, Save |
| An Aadhaar number into a form | Typed off the picture | 2: the item, the number |
| A self-attested copy into Downloads | Not possible | 4: Self-attest, the paper, Continue, Download |
| A copy with the first eight Aadhaar digits hidden | Not possible | 5: Hide details, the card, Hide the first 8 digits, Done, Download |
| Three papers in one PDF | Not possible | 6: One PDF, the three papers, Continue, Download |
| A PDF from WhatsApp into dokki | Not possible | 3 once it is shared to dokki: Document, Save, name |

Adding got one tap longer, because dokki now asks what each new item is. That answer becomes the file's name, so it saves the renaming before every upload.

One change would cut taps further and is not built yet: long-press shortcuts on the app icon, such as Scan a document, Add a photo and Add an ID.

## Adding and naming

Add opens the camera at once, on the kind added last. The top of the screen says in large letters what is about to be taken, such as "Scan a document", with Document, ID and Photo right under it to change that.

| Kind | Covers | What the camera does |
| --- | --- | --- |
| Document | Marksheets, certificates, forms of many pages | Traces the page and captures by itself once the outline holds still; Many pages goes on to the next one |
| ID | Aadhaar, PAN, voter ID, licence, a passport page | Traces the card like a page, then asks for the back; Front only ends it there |
| Photo | Passport photos, signatures, thumb impressions | Shows a frame in the shape forms want: a face, a signature line or a wide thumb box; tap the shutter |

- **Signature and Thumb** are two more frames under Photo, so the row on top keeps three choices.
- **A photo is cut to its frame.** Until it is saved, the editor can undo that cut; afterwards the picture is kept as cut.
- **Gallery and PDF** stand beside the shutter. A document takes any number of pictures at once, an ID its two sides.
- **Without permission for the camera,** the page says why dokki needs it and offers the phone's settings and the gallery.
- **Adding from a person's page** files the item under that person.

### An outline that holds still

- A page is found once and then followed from picture to picture, so the outline moves with the page and not by itself.
- A page that seems to be somewhere else has to say so more than once before the outline goes there. A page that has gone takes its outline with it.
- The outline held at the shot leads the search in the full picture, and a slanted sheet comes out in its true shape.
- On 24 test videos the outline is right 91 % of the time (25 % before), wrong 5 % (61 %), and shakes a seventeenth as much.

### PDFs and files from other apps

- **Share to dokki** from WhatsApp, DigiLocker or Files: a sheet shows the file and asks what it is, then come the editor and the name, as for a picture from the camera.
- **Of a PDF** the user ticks the pages to keep. They come in as pictures, edge to edge, up to 100 for one item.
- **A locked PDF** asks for its password, with a hint for e-Aadhaar and e-PAN. The password is used once and kept nowhere.
- **Shared while dokki is locked,** a file waits for the unlock. What is not taken in is deleted.
- **What cannot be read says why.**

### What is this?

Save asks one question, "What is this?", and offers the usual names for that kind, such as Passport photo, Aadhaar or 10th marksheet. One tap names the item and saves it. Any other name can be typed, and nothing is saved without one.

- A paper that says what it is has that name first, in blue. It is offered, never filled in.
- For a photo, a signature and a thumb the likely name is filled in already, so Save is enough. Someone else's item starts with their name: "Asha Passport photo". A second one gets a number.
- The name is what the file is called when it is downloaded or shared. It never puts anything in the form kit.
- The item then opens and offers the next step: Use in form kit, or Add to a person.

## Editing

The editor has its tools in a row at the bottom, Undo at the top and one large Save. Each tool is a 60 dp round button with a text label.

| Tool | What it holds | Shown for |
| --- | --- | --- |
| Crop | Shapes and sizes, Rotate, Straighten, Reset, Done | Every kind |
| Filter | The looks below, each a small picture of the user's own page | Every kind |
| Adjust | Brightness, Contrast, Exposure, Highlights, Shadows, Color, Warmth, Sharpness, one slider each | Every kind |
| Erase | A brush that puts clean paper where the finger painted | Every kind but photos |
| Backdrop | Five plain colours or any other behind the person, and a brush to correct the cut-out | Photos |

Remove page joins the row for a page added during this edit, when there is more than one.

Crop opens the screen that suits the kind:

- **Photos** get a crop frame with shapes. The kind's own form size comes first, then the main size of the other two kinds, then the rest. Rotate turns the picture a quarter turn and refits the frame. Straighten hands over to the corner screen.
- **IDs and documents** get four draggable corners on the detected page edges, so straightening and cropping are one step. Auto finds the edges again; Rotate turns the picture and its corners together.

The tool's panel stays open while the person works, and the next look or backdrop takes the last one's place, so trying two takes two taps. Save turns each edited page's changes into one new version, and History keeps the earlier ones.

No public source describes Instagram's 2026 editor, which was the user's example. This design follows the documented Google Photos layout; both use large labelled buttons in a bottom row.

### Looks

A fresh scan opens with its looks up. Each is a small picture of the page in that look, the page as photographed first; one tap puts it on. dokki never puts one on by itself.

| Kind | Looks |
| --- | --- |
| Document | Magic color, No shadow, Lighten, Grayscale, Black & white, Bold print, Ink saver |
| ID | Magic color for cards, No shadow, Lighten, Grayscale, Black & white, Bold print |
| Photo | Auto, Bright, Vivid, Crisp, Warm, Cool, Black & white |
| Signature | Clean ink, Black ink, Blue ink, Grayscale, Black & white |
| Thumb impression | Sharpen, Clean ink, Black ink, Blue ink, Grayscale, Black & white, Lighten |

- **Hold Before, or the picture itself,** to see it without the look, the sliders and the backdrop, in the same place.
- **Use on all pages** takes the look over to every page. A page added later gets the look the others share.
- **The page's own light is measured first.** A shadow, a lamp on one side or a yellow bulb is taken out by dividing by it, so a portrait or a stamp on a certificate keeps its tones.
- **Faint print stays.** Pencil, a tired printer and thin table lines are made stronger, and the paper between them stays clean, also in poor light.
- **The saved page looks like its preview,** also from a dim room. A camera's noise only shows at full size, so it is told apart from print and left out.
- **Limits.** In Black & white a hatched security pattern can leave a few grey spots. Print that is hardly darker than its paper can lose parts.

### Backdrop

- One network finds the person, a second one cuts them out. What it lost or left half-transparent is looked at again closer up, and soft edges lose the old background's colour.
- On 124 portraits measured against hand-made masks, 8 come out with a person cut in half or half-transparent (44 before). Three in ten still miss more than a tenth of the outline (four in ten before): hair against leaves, a hand behind a chair. That is what the brush is for.
- **Erase or restore** is a brush over the cut-out, with zoom, a loupe and Undo. What was cut away shows faintly, so it can be painted back.
- A photo without anybody in it says so and stays as it is.

### Erase

- **Everything** wipes a thumb, a stray line or a punch hole. Clean paper takes its place, in the shade the paper has around the brush.
- **Only stains** takes coffee, tea or rust off and leaves the writing. Where there is no stain it changes nothing.
- It fills with the paper's own colour and adds nothing. Undo goes back one stroke at a time, and nothing is stored until Save.
- **Limits.** On a patterned card Everything leaves a plain patch. Where a hard shadow lies across a stain, a trace stays. Faint handwriting right under a stain can lose thin parts.

## Copies for a form

Forms often ask for more than the paper itself: signed by the applicant, several in one file, or without the Aadhaar number. dokki makes such a copy and leaves the paper in the vault as it is.

| Tool on Home | What it does |
| --- | --- |
| One PDF | Papers in the order they are tapped, dragged into another order, under one KB limit |
| Self-attest | The user's signature with "Self attested", name and date on every page, where the page is free. A finger moves it, a corner pulls it larger |
| Hide details | Bars drawn over anything. What is printed is framed, and a touch covers it; the first eight digits of an Aadhaar number go with one button, on both sides of the card |
| Name on photo | Name and date in a strip under the photo, or the signature in a box under it |

- **Only for…** writes a purpose across the copy, such as "Only for KYC", or the user's own words. It sits beside the other tools on the copy's screen.
- **Whose signature it is, is asked,** never assumed.
- **A bar goes into the pixels of the file.** Nothing of what it covers is in the copy.
- **A copy that cannot get its marks does not leave.** It never goes out saying "Self attested" without the signature, or without a bar that was drawn.
- **An item's page** leads to the same screen with "Sign or mark a copy", and Files has One PDF.

The masked Aadhaar follows UIDAI's own form: the first eight digits hidden, the last four visible ([source](https://www.uidai.gov.in/283-faqs/aadhaar-online-services/e-aadhaar/1887-what-is-masked-aadhaar.html)). Passport Seva asks for self-attested copies ([source](https://www.passportindia.gov.in/AppOnlineProject/pdf/Self_attestation_of_docs.pdf)). dokki says nothing about a card's QR code, which may hold more than the print; it can be covered by hand.

## Reading what is printed

dokki reads an ID or a document on the phone and offers what a form asks for. Nothing that was read is stored or sent anywhere.

- **An item's page** shows the number, the date of birth, the address and the like as chips. One tap copies one, in the form a field takes. The clipboard is cleared two minutes later.
- **All text** lights up every line on the page in the close-up. A tap copies a line, and on a number only the number.
- **What is doubtful is not offered.** Check digits, the pattern of each number and the reader's own second guess decide.
- **Limits.** It reads English letters and numbers, not Hindi or other scripts. An address can lose a word or a comma. It was measured on made-up papers, on real ones only by eye.

## Item page, export and sharing

An item's page opens on its cover and name. An ID or a document shows what is printed on it right there, one tap from the clipboard. "Ready for forms" follows: the size it leaves in, and a file-size bar to slide. Edit, Share and Download stay at the bottom of the screen.

- **A tap on the picture** opens it full screen. Two fingers or a double tap look closer.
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

**Restoring works from 1.2.0 on.** In every version before it, bringing a backup back on a new phone stopped with an error. Tests now run whole phones against a stand-in for Drive, with the app's own database, encryption and sync: restore, delete, and restore after a deletion. It is still to be tried on a real phone with a real Google account.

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
- **Search bar:** cream, on top of every tab, with one round button beside it.
- **Looks:** small pictures of the user's own page, each with its name; the one that is on has a cream frame and a tick.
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
| Scanner outline | Stays on the page and moves with the picture; a flash and a firm haptic on capture | Per frame |
| The search bar | Makes room while a page is read downwards, back at the first move up | 280 ms |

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
| Empty | What belongs here and the actions that fill it: the kit's empty places with Scan now and Gallery, People's Add person, a person's Add for that kind |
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

English, Hindi, Bengali, Gujarati, Kannada, Malayalam, Marathi, Punjabi, Tamil and Telugu each carry all 655 messages. A check script flags any message a language lacks, and the first screen and Settings change the language.

## Production checklist

The redesign is ready for a test on a real phone; production needs the open rows below. Google Play's rules are linked where they apply.

| Item | Status | Owner | Notes |
| --- | --- | --- | --- |
| Try it on a real phone: sign in, back up and restore; update over 1.0.2 with a vault in it; lock by power button, by lock delay and by Smart Lock; download on Android 8 or 9 and on 15 or later; the four sounds | To do | Developer | Covered by automated tests, never on a device |
| The new parts on a real phone: scan by hand on a patterned table and in poor light; Backdrop on your own photos; Erase; a locked e-Aadhaar PDF shared from another app; copy a number off your own cards; a self-attested PDF of three papers | To do | Developer | Measured on test pictures and videos here, never on a device |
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
| Bring in the fix for restoring on a new phone | Done | Claude Code | With it, the database moves to version 3 the first time dokki is opened. Every vault from an older version is carried over |
| Automated checks: 389 app tests, 865 package tests, 167 Kotlin tests, analysis, format, boundaries, translations | Done | Claude Code | All passing on 2026-12-30 |

### Risks to decide on

- **The Google account opens the backup.** This was chosen so that signing in is enough. Two-step verification on the account is the protection that is left. docs/adr/0011-google-account-opens-the-backup.md records the choice and how to go back.
- **Deleted files still wait 180 days before they leave Drive.** The wait was made for a phone that has been offline for a long time. Each phone now confirms a deletion itself, so that phone is safe whatever the wait is. dokki has no trash either: once Undo is gone, nothing brings an item back. So on a single phone the 180 days protect nothing, and for that long whoever gets into the Google account can still read the file.
  - Proposed: 30 days, on the phone and in Drive, as in Google Drive's own trash ([source](https://support.google.com/drive/answer/2375102)). It leaves room for a "Recently deleted" list later.
  - Or: keep 180 days and offer "Also delete from the backup now" with each deletion. It is quicker, but it adds a question where there is none today.
- **A replaced phone holds deleted files back.** After a move to a new phone, the old one is still part of the backup. What is then deleted on the new phone stays in Drive until the user removes the old one in Settings. dokki could ask once after a restore whether the old phone is still in use; it does not yet.
- **The names of deleted items stay in the Drive backup.** The encrypted record of changes keeps names, notes and tags, and the details and small photos of deleted people, until the user deletes the whole backup. Taking them out means rewriting that record, which is not built.
- **A vault that was never backed up can be lost.** If the phone's screen lock is removed, Android destroys dokki's key, and only a backup brings the files back.
- **The download is large.** The arm64 APK measures 110 MiB, mostly the background model (46 MiB) and OpenCV (24 MiB). The project's own limit is 111. Fetching the model on first use of Backdrop would shrink the install.
- **An eraser can take print off an official paper,** as in any scanner app. dokki wipes only where the finger paints and never adds anything. A fresh scan that was wiped has no untouched copy in dokki.
- **Ratings need asking.** Play's in-app review prompt after a successful download would support a rating above 4.0. It is not built.
