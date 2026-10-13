"""Play Store phone screenshots and feature graphic from real app captures.

  python tool/store/compose.py <shots dir> <docs dir>

Shots are 1080 × 2400 emulator captures (`adb exec-out screencap -p`);
Play caps the aspect ratio at 2:1, so each is framed on a 1080 × 1920
canvas with a caption. Output goes to the fastlane layout:
fastlane/metadata/android/en-US/images/{phoneScreenshots,featureGraphic.png}.
"""
import math
import pathlib
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / "fastlane" / "metadata" / "android" / "en-US" / "images"
F = r"C:\Windows\Fonts"

INK = (21, 23, 27)
PAPER = (246, 245, 242)
MUTED = (107, 112, 121)
BRASS = (184, 134, 43)


def font(name, size):
    return ImageFont.truetype(f"{F}\\{name}", size)


HEAD = lambda s: font("segoeuib.ttf", s)  # noqa: E731
# Nirmala UI carries Latin and every Indic script the subtitles use.
BODY = lambda s: font("Nirmala.ttc", s)  # noqa: E731


def wrap(draw, text, f, width):
    words, lines, cur = text.split(), [], ""
    for w in words:
        t = (cur + " " + w).strip()
        if draw.textlength(t, font=f) > width and cur:
            lines.append(cur)
            cur = w
        else:
            cur = t
    lines.append(cur)
    return lines


def clean_status_bar(shot):
    """Paints a neutral 9:41 status bar over the capture's own."""
    shot = shot.convert("RGB")
    # The emulator sometimes draws a thin coloured border; trim it away.
    trim = 6
    shot = shot.crop((trim, 0, shot.width - trim, shot.height - trim)).resize(
        (shot.width, shot.height), Image.LANCZOS
    )
    bar_h = 84
    bg = shot.getpixel((540, bar_h + 6))
    d = ImageDraw.Draw(shot)
    d.rectangle([0, 0, shot.width, bar_h], fill=bg)
    fg = (20, 20, 22) if sum(bg) > 380 else (240, 240, 240)
    d.text((58, 18), "9:41", font=HEAD(40), fill=fg)
    # signal bars, wifi arc, battery
    x = shot.width - 210
    for i in range(4):
        h = 10 + i * 7
        d.rectangle([x + i * 12, 58 - h, x + i * 12 + 7, 58], fill=fg)
    cx, cy = shot.width - 128, 60
    for r in (30, 20, 10):
        d.pieslice([cx - r, cy - r, cx + r, cy + r], 225, 315, fill=fg)
        if r > 10:
            d.pieslice([cx - r + 5, cy - r + 5, cx + r - 5, cy + r - 5], 225, 315, fill=bg)
    d.rounded_rectangle([shot.width - 92, 34, shot.width - 46, 58], radius=5, outline=fg, width=3)
    d.rectangle([shot.width - 88, 38, shot.width - 50, 54], fill=fg)
    d.rectangle([shot.width - 44, 41, shot.width - 40, 51], fill=fg)
    return shot


def phone(shot, width, bezel_colour=INK):
    """The capture in a rounded frame, with a soft shadow."""
    scale = width / shot.width
    inner = shot.resize((width, int(shot.height * scale)), Image.LANCZOS)
    bezel = 18
    W, H = inner.width + bezel * 2, inner.height + bezel * 2
    radius = 64
    frame = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(frame)
    d.rounded_rectangle([0, 0, W - 1, H - 1], radius=radius, fill=bezel_colour)
    mask = Image.new("L", inner.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, inner.width - 1, inner.height - 1], radius=radius - bezel, fill=255)
    frame.paste(inner, (bezel, bezel), mask)
    return frame


def shadowed(canvas, layer, xy, blur=28, alpha=70, dy=18):
    sh = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    a = layer.split()[-1].point(lambda v: alpha if v else 0)
    sh.paste((0, 0, 0, 255), (xy[0], xy[1] + dy), a)
    sh = sh.filter(ImageFilter.GaussianBlur(blur))
    canvas.alpha_composite(sh)
    canvas.alpha_composite(layer, xy)


def inset_card(img, width, label):
    """A small white card holding [img], with a label chip."""
    pad = 16
    im = img.convert("RGB")
    im = im.resize((width, int(im.height * width / im.width)), Image.LANCZOS)
    W, H = width + pad * 2, im.height + pad * 2 + 56
    card = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(card)
    d.rounded_rectangle([0, 0, W - 1, H - 1], radius=28, fill=(255, 255, 255))
    m = Image.new("L", im.size, 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, im.width - 1, im.height - 1], radius=16, fill=255)
    card.paste(im, (pad, pad), m)
    f = HEAD(30)
    tw = d.textlength(label, font=f)
    d.text(((W - tw) / 2, im.height + pad + 8), label, font=f, fill=INK)
    return card


def a4_with_ids(front, back):
    """The A4 page the ID export produces: both sides side by side at
    card size (85.6 × 54 mm) from the top-left margin (10 mm), the
    geometry the PDF composer uses."""
    px = 4  # px per mm
    page = Image.new("RGB", (210 * px, 297 * px), (255, 255, 255))
    def card(img):
        c = img.convert("RGB").crop((80, 80, img.width - 80, img.height - 80))
        return c.resize((int(85.6 * px), 54 * px), Image.LANCZOS)
    page.paste(card(front), (10 * px, 10 * px))
    page.paste(card(back), (int(103.6 * px), 10 * px))
    d = ImageDraw.Draw(page)
    d.rectangle([0, 0, page.width - 1, page.height - 1], outline=(220, 220, 220), width=2)
    return page


def compose(shot_path, head, sub, n, inset=None, dark=False):
    W, H = 1080, 1920
    bg = INK if dark else PAPER
    fg = (246, 245, 242) if dark else INK
    sub_c = (190, 192, 198) if dark else MUTED
    canvas = Image.new("RGBA", (W, H), bg + (255,))
    d = ImageDraw.Draw(canvas)
    # a soft brass glow behind the phone
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse([140, 760, 940, 1700], fill=BRASS + (60 if dark else 38,))
    canvas.alpha_composite(glow.filter(ImageFilter.GaussianBlur(120)))

    y = 108
    hf = HEAD(78)
    for line in wrap(d, head, hf, W - 150):
        tw = d.textlength(line, font=hf)
        d.text(((W - tw) / 2, y), line, font=hf, fill=fg)
        y += 92
    y += 14
    sf = BODY(40)
    for line in wrap(d, sub, sf, W - 190):
        tw = d.textlength(line, font=sf)
        d.text(((W - tw) / 2, y), line, font=sf, fill=sub_c)
        y += 54

    shot = clean_status_bar(Image.open(shot_path))
    # On the dark slide an ink bezel would vanish into the background.
    ph = phone(shot, 760, (64, 68, 76) if dark else INK)
    top = max(y + 46, 470)
    shadowed(canvas, ph, ((W - ph.width) // 2, top))
    if inset is not None:
        img, label, width, pos = inset
        card = inset_card(img, width, label)
        x = 40 if pos == "left" else W - card.width - 40
        shadowed(canvas, card, (x, H - card.height - 120), blur=22, alpha=90, dy=12)
    out = OUT / "phoneScreenshots"
    out.mkdir(parents=True, exist_ok=True)
    canvas.convert("RGB").save(out / f"{n}_en-US.png", optimize=True)
    print("wrote", out / f"{n}_en-US.png")


def feature_graphic(docs, shots):
    W, H = 1024, 500
    canvas = Image.new("RGBA", (W, H), INK + (255,))
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse([560, -120, 1160, 620], fill=BRASS + (70,))
    canvas.alpha_composite(glow.filter(ImageFilter.GaussianBlur(110)))
    d = ImageDraw.Draw(canvas)
    # mark
    d.rounded_rectangle([64, 92, 148, 176], radius=24, fill=PAPER)
    d.rounded_rectangle([90, 128, 122, 158], radius=5, fill=INK)
    d.arc([94, 106, 118, 138], 180, 360, fill=INK, width=6)
    d.text((168, 88), "dokki", font=HEAD(78), fill=PAPER)
    d.text((66, 210), "Your documents,", font=HEAD(46), fill=PAPER)
    d.text((66, 264), "ready for any form.", font=HEAD(46), fill=BRASS)
    d.text((66, 340), "Private vault · exact sizes & KB limits", font=BODY(26), fill=(200, 202, 208))
    d.text((66, 376), "Passport photos · ID to A4 PDF · offline", font=BODY(26), fill=(200, 202, 208))
    # documents fanned on the right
    def card(img, w, angle):
        im = img.convert("RGB")
        im = im.resize((w, int(im.height * w / im.width)), Image.LANCZOS)
        c = Image.new("RGBA", (im.width + 16, im.height + 16), (255, 255, 255, 255))
        c.paste(im, (8, 8))
        return c.rotate(angle, expand=True, resample=Image.BICUBIC)
    idc = Image.open(docs / "id_front.jpg")
    idc = idc.crop((80, 80, idc.width - 80, idc.height - 80))
    photo = Image.open(docs / "_portrait_blue.png").convert("RGB")
    photo = photo.crop((0, 0, photo.width, int(photo.width * 45 / 35)))
    sig = Image.open(docs / "signature.jpg")
    for img, w, ang, xy in [
        (sig, 280, 8, (610, 290)),
        (idc, 320, -7, (580, 70)),
        (photo, 140, 6, (820, 160)),
    ]:
        c = card(img, w, ang)
        shadowed(canvas, c, xy, blur=16, alpha=110, dy=10)
    # size chip
    d = ImageDraw.Draw(canvas)
    d.rounded_rectangle([800, 396, 952, 450], radius=27, fill=PAPER)
    d.text((822, 402), "≤ 20 KB", font=HEAD(32), fill=INK)
    out = OUT
    out.mkdir(parents=True, exist_ok=True)
    canvas.convert("RGB").save(out / "featureGraphic.png", optimize=True)
    print("wrote", out / "featureGraphic.png")


def main():
    shots = pathlib.Path(sys.argv[1])
    docs = pathlib.Path(sys.argv[2])
    a4 = a4_with_ids(Image.open(docs / "id_front.jpg"), Image.open(docs / "id_back.jpg"))
    plan = [
        ("s1_home.png", "Every document in one private vault",
         "Photos, IDs, signatures, certificates and agreements — encrypted on your phone.", None, False),
        ("s2_backdrop.png", "Passport photo in seconds",
         "Swap a cluttered room for a clean white or blue background — on your phone, nothing uploaded.",
         (Image.open(docs / "passport_raw.jpg"), "Before", 230, "left"), False),
        ("s3_export.png", "Fits any form's size limit",
         "Signature at 10–20 KB, 35 × 15 mm — exactly what exam and job portals ask for.", None, False),
        ("s4_id_export.png", "ID front & back on one A4 PDF",
         "Ready for KYC and verification, like a photocopy — 153 KB.",
         (a4, "Your A4 PDF", 300, "right"), False),
        ("s5_agreement.png", "Multi-page documents, one PDF",
         "Scan an agreement page by page, reorder, export.", None, False),
        ("s6_crop.png", "Exact print sizes",
         "Passport 35 × 45 mm, stamp, visa 2 × 2 in and more — print several on one sheet.", None, False),
        ("s7_lock.png", "Opens only for you",
         "Fingerprint, face or screen lock. Locks the moment your screen turns off.", None, True),
        ("s8_lang.png", "In 10 Indian languages",
         # Pillow here has no raqm, so only words that need no shaping
         # (no pre-base vowel signs or conjuncts): हिन्दी and తెలుగు break.
         "English, বাংলা, मराठी, தமிழ் and six more.", None, False),
    ]
    n = 1
    for name, head, sub, inset, dark in plan:
        if not (shots / name).exists():
            print("skip (no capture):", name)
            continue
        compose(shots / name, head, sub, n, inset, dark)
        n += 1
    feature_graphic(docs, shots)


if __name__ == "__main__":
    main()
