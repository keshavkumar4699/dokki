"""Realistic-looking but entirely fictional sample documents for the Play
Store screenshots. No real person, organisation, government emblem or ID
format: names are invented, IDs say SPECIMEN, institutions are generic.

Everything is drawn at 2x and downsampled for clean edges."""
import math
import pathlib
import random

from PIL import Image, ImageDraw, ImageFilter, ImageFont

OUT = pathlib.Path(__file__).parent / "docs"
OUT.mkdir(exist_ok=True)
F = r"C:\Windows\Fonts"
rng = random.Random(11)


def font(name, size):
    return ImageFont.truetype(f"{F}\\{name}", size)


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(len(a)))


def vgrad(size, top, bottom):
    w, h = size
    im = Image.new("RGB", size)
    d = ImageDraw.Draw(im)
    for y in range(h):
        d.line([(0, y), (w, y)], fill=lerp(top, bottom, y / max(1, h - 1)))
    return im


def radial_shade(size, center, radius, inner, outer):
    """A soft radial gradient layer (RGBA)."""
    w, h = size
    im = Image.new("RGBA", size, (0, 0, 0, 0))
    px = im.load()
    cx, cy = center
    for y in range(h):
        for x in range(w):
            t = min(1.0, math.hypot(x - cx, y - cy) / radius)
            px[x, y] = lerp(inner, outer, t)
    return im


# ── The person ─────────────────────────────────────────────────────────
def person(scale=2, bg=None, w=1200, h=1600):
    """A shaded flat-illustration head and shoulders, centred."""
    W, H = w * scale, h * scale
    s = scale
    im = bg.resize((W, H)) if bg is not None else Image.new("RGB", (W, H), (230, 233, 238))
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    cx = W // 2
    skin = (205, 150, 112)
    skin_dark = (176, 120, 86)
    hair = (34, 24, 22)
    top = (118, 32, 52)       # maroon top
    top_dark = (92, 22, 40)

    # back hair falling to the shoulders
    d.rounded_rectangle([cx - 330 * s, 420 * s, cx + 330 * s, 1260 * s], radius=260 * s, fill=hair)
    # shoulders / top
    d.rounded_rectangle([cx - 560 * s, 1150 * s, cx + 560 * s, 1900 * s], radius=300 * s, fill=top)
    d.polygon([(cx - 150 * s, 1150 * s), (cx + 150 * s, 1150 * s), (cx, 1330 * s)], fill=top_dark)
    # neck
    d.rounded_rectangle([cx - 105 * s, 930 * s, cx + 105 * s, 1240 * s], radius=60 * s, fill=skin_dark)
    d.polygon([(cx - 120 * s, 1150 * s), (cx + 120 * s, 1150 * s), (cx, 1290 * s)], fill=skin)
    # face
    d.ellipse([cx - 245 * s, 360 * s, cx + 245 * s, 1030 * s], fill=skin)
    # jaw shadow
    d.chord([cx - 245 * s, 600 * s, cx + 245 * s, 1030 * s], 20, 160, fill=skin_dark)
    d.ellipse([cx - 230 * s, 560 * s, cx + 230 * s, 1005 * s], fill=skin)
    # ears
    for sx in (-1, 1):
        d.ellipse([cx + sx * 250 * s - 38 * s, 640 * s, cx + sx * 250 * s + 38 * s, 770 * s], fill=skin_dark)
    # front hair: side-parted fringe and side locks
    d.chord([cx - 265 * s, 300 * s, cx + 265 * s, 820 * s], 180, 360, fill=hair)
    d.polygon([(cx - 265 * s, 560 * s), (cx - 60 * s, 420 * s), (cx - 230 * s, 760 * s)], fill=hair)
    d.polygon([(cx + 265 * s, 560 * s), (cx + 40 * s, 400 * s), (cx + 235 * s, 800 * s)], fill=hair)
    d.rectangle([cx - 268 * s, 560 * s, cx - 225 * s, 1100 * s], fill=hair)
    d.rectangle([cx + 225 * s, 560 * s, cx + 268 * s, 1100 * s], fill=hair)
    # hair shine
    d.arc([cx - 200 * s, 340 * s, cx + 120 * s, 600 * s], 200, 260, fill=(70, 52, 46), width=10 * s)
    # eyebrows
    for sx in (-1, 1):
        x0 = cx + sx * 95 * s
        d.arc([x0 - 70 * s, 610 * s, x0 + 70 * s, 680 * s], 200, 340, fill=(40, 28, 24), width=13 * s)
    # eyes
    for sx in (-1, 1):
        x0 = cx + sx * 95 * s
        d.ellipse([x0 - 46 * s, 680 * s, x0 + 46 * s, 726 * s], fill=(248, 246, 244))
        d.ellipse([x0 - 22 * s, 680 * s, x0 + 22 * s, 724 * s], fill=(70, 44, 30))
        d.ellipse([x0 - 11 * s, 691 * s, x0 + 11 * s, 713 * s], fill=(20, 14, 12))
        d.ellipse([x0 + 4 * s, 688 * s, x0 + 12 * s, 696 * s], fill=(255, 255, 255))
        d.arc([x0 - 50 * s, 672 * s, x0 + 50 * s, 728 * s], 190, 350, fill=(30, 20, 18), width=6 * s)
    # nose
    d.line([(cx + 8 * s, 720 * s), (cx + 20 * s, 820 * s)], fill=skin_dark, width=8 * s)
    d.arc([cx - 40 * s, 800 * s, cx + 30 * s, 850 * s], 10, 170, fill=skin_dark, width=7 * s)
    # lips
    d.chord([cx - 70 * s, 880 * s, cx + 70 * s, 940 * s], 0, 180, fill=(160, 72, 78))
    d.chord([cx - 66 * s, 866 * s, cx + 66 * s, 906 * s], 180, 360, fill=(176, 84, 88))
    # small bindi-free earrings
    for sx in (-1, 1):
        d.ellipse([cx + sx * 252 * s - 9 * s, 776 * s, cx + sx * 252 * s + 9 * s, 794 * s], fill=(214, 176, 90))

    layer = layer.filter(ImageFilter.GaussianBlur(1.2 * s))
    im.paste(layer, (0, 0), layer)
    return im.resize((w, h), Image.LANCZOS)


def room_background(w=1200, h=1600, s=2):
    """A lived-in room: window light, shelves, a plant, a lamp. Blurred."""
    W, H = w * s, h * s
    im = vgrad((W, H), (214, 200, 182), (186, 170, 150))
    d = ImageDraw.Draw(im)
    # window with daylight
    d.rectangle([90 * s, 140 * s, 520 * s, 760 * s], fill=(196, 222, 240))
    d.rectangle([90 * s, 140 * s, 520 * s, 760 * s], outline=(240, 236, 228), width=22 * s)
    d.line([(305 * s, 140 * s), (305 * s, 760 * s)], fill=(240, 236, 228), width=16 * s)
    d.line([(90 * s, 450 * s), (520 * s, 450 * s)], fill=(240, 236, 228), width=16 * s)
    # curtain
    d.rectangle([40 * s, 110 * s, 120 * s, 900 * s], fill=(168, 96, 72))
    # shelf with books
    d.rectangle([700 * s, 520 * s, 1180 * s, 545 * s], fill=(112, 78, 52))
    x = 712 * s
    for _ in range(12):
        bw = rng.randint(24, 48) * s
        bh = rng.randint(120, 210) * s
        col = rng.choice([(150, 52, 48), (52, 86, 140), (198, 160, 70), (72, 124, 88), (120, 82, 140), (60, 60, 64)])
        d.rectangle([x, 520 * s - bh, x + bw, 520 * s], fill=col)
        x += bw + 4 * s
        if x > 1170 * s:
            break
    # framed picture
    d.rectangle([760 * s, 130 * s, 1080 * s, 380 * s], fill=(120, 84, 52))
    d.rectangle([780 * s, 150 * s, 1060 * s, 360 * s], fill=(222, 206, 170))
    d.polygon([(800 * s, 340 * s), (900 * s, 220 * s), (980 * s, 300 * s), (1040 * s, 250 * s), (1040 * s, 340 * s)], fill=(110, 140, 110))
    # plant
    d.rectangle([980 * s, 1250 * s, 1120 * s, 1450 * s], fill=(176, 104, 70))
    for i in range(9):
        a = -math.pi / 2 + (i - 4) * 0.33
        x0, y0 = 1050 * s, 1250 * s
        x1, y1 = x0 + math.cos(a) * 300 * s, y0 + math.sin(a) * 300 * s
        d.ellipse([x1 - 60 * s, y1 - 26 * s, x1 + 60 * s, y1 + 26 * s], fill=(58, 110, 64))
        d.line([(x0, y0), (x1, y1)], fill=(52, 96, 56), width=8 * s)
    # floor lamp glow
    d.ellipse([60 * s, 980 * s, 300 * s, 1120 * s], fill=(244, 222, 170))
    d.rectangle([170 * s, 1100 * s, 186 * s, 1600 * s], fill=(70, 62, 56))
    im = im.filter(ImageFilter.GaussianBlur(9 * s))
    return im.resize((w, h), Image.LANCZOS)


def photo_grain(im, amount=6):
    px = im.load()
    w, h = im.size
    for y in range(0, h, 1):
        for x in range(0, w, 2):
            n = rng.randint(-amount, amount)
            r, g, b = px[x, y]
            px[x, y] = (max(0, min(255, r + n)), max(0, min(255, g + n)), max(0, min(255, b + n)))
    return im


portrait_raw = photo_grain(person(bg=room_background()))
portrait_raw.save(OUT / "passport_raw.jpg", quality=92)
portrait_clean = person(bg=Image.new("RGB", (10, 10), (205, 226, 244))).resize((600, 800), Image.LANCZOS)
portrait_clean.save(OUT / "_portrait_blue.png")

# ── ID card (front / back) ────────────────────────────────────────────
def id_front():
    s = 2
    W, H = 1700 * s, 1072 * s
    card = vgrad((W, H), (236, 244, 250), (214, 230, 242))
    d = ImageDraw.Draw(card)
    # guilloche-ish waves
    for k in range(0, 18):
        pts = [(x, int(H * 0.55 + math.sin(x / (60 * s) + k * 0.5) * 70 * s + k * 18 * s)) for x in range(0, W, 8)]
        d.line(pts, fill=(200, 220, 236), width=2 * s)
    d.rectangle([0, 0, W, 190 * s], fill=(28, 74, 128))
    d.text((70 * s, 46 * s), "IDENTITY CARD", font=font("arialbd.ttf", 86 * s), fill=(255, 255, 255))
    d.text((1180 * s, 70 * s), "SPECIMEN", font=font("arialbd.ttf", 54 * s), fill=(250, 210, 120))
    photo = portrait_clean.resize((420 * s, 560 * s))
    card.paste(photo, (90 * s, 260 * s))
    d.rectangle([90 * s, 260 * s, 510 * s, 820 * s], outline=(28, 74, 128), width=4 * s)
    lab, val = font("arial.ttf", 40 * s), font("arialbd.ttf", 58 * s)
    rows = [("Name", "RIYA MEHTA"), ("Date of birth", "14 / 08 / 1998"), ("Sex", "F"), ("ID number", "XXXX XXXX 4821")]
    y = 270 * s
    for k, v in rows:
        d.text((580 * s, y), k, font=lab, fill=(90, 104, 120))
        d.text((580 * s, y + 46 * s), v, font=val, fill=(22, 30, 44))
        y += 140 * s
    # signature strip
    d.text((580 * s, 820 * s), "Riya Mehta", font=font("segoesc.ttf", 64 * s), fill=(24, 40, 96))
    d.text((90 * s, 960 * s), "Not a valid document — sample for illustration", font=font("ariali.ttf", 34 * s), fill=(110, 120, 132))
    card = card.resize((1700, 1072), Image.LANCZOS)
    return rounded(card, 60)


def id_back():
    s = 2
    W, H = 1700 * s, 1072 * s
    card = vgrad((W, H), (232, 240, 248), (216, 228, 240))
    d = ImageDraw.Draw(card)
    d.rectangle([0, 0, W, 120 * s], fill=(28, 74, 128))
    lab, val = font("arial.ttf", 40 * s), font("arialbd.ttf", 50 * s)
    d.text((80 * s, 180 * s), "Address", font=lab, fill=(90, 104, 120))
    for i, line in enumerate(["Flat 12B, Green Park Residency", "MG Road, Sector 4", "Pune 411001"]):
        d.text((80 * s, (240 + i * 70) * s), line, font=val, fill=(22, 30, 44))
    d.text((80 * s, 520 * s), "Issued", font=lab, fill=(90, 104, 120))
    d.text((80 * s, 570 * s), "02 / 01 / 2024", font=val, fill=(22, 30, 44))
    # QR-like block
    qx, qy, cell = 1150 * s, 200 * s, 22 * s
    for i in range(18):
        for j in range(18):
            if rng.random() < 0.5 or (i < 5 and j < 5) or (i < 5 and j > 12) or (i > 12 and j < 5):
                d.rectangle([qx + i * cell, qy + j * cell, qx + (i + 1) * cell - 1, qy + (j + 1) * cell - 1], fill=(20, 24, 32))
    # barcode
    x = 80 * s
    while x < 1600 * s:
        bw = rng.choice([3, 5, 8]) * s
        d.rectangle([x, 820 * s, x + bw, 960 * s], fill=(20, 24, 32))
        x += bw + rng.choice([4, 6, 9]) * s
    d.text((80 * s, 975 * s), "SPECIMEN · NOT VALID", font=font("arialbd.ttf", 38 * s), fill=(150, 40, 40))
    card = card.resize((1700, 1072), Image.LANCZOS)
    return rounded(card, 60)


def rounded(im, r):
    mask = Image.new("L", im.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, im.size[0] - 1, im.size[1] - 1], radius=r, fill=255)
    bg = Image.new("RGB", (im.size[0] + 160, im.size[1] + 160), (238, 236, 232))
    shadow = Image.new("L", bg.size, 0)
    ImageDraw.Draw(shadow).rounded_rectangle([80, 92, 80 + im.size[0], 92 + im.size[1]], radius=r, fill=90)
    shadow = shadow.filter(ImageFilter.GaussianBlur(18))
    bg.paste((150, 146, 140), (0, 0), shadow)
    bg.paste(im, (80, 80), mask)
    return bg


id_front().save(OUT / "id_front.jpg", quality=93)
id_back().save(OUT / "id_back.jpg", quality=93)

# ── Signature on paper ─────────────────────────────────────────────────
def signature():
    s = 2
    W, H = 1600 * s, 700 * s
    im = vgrad((W, H), (252, 251, 248), (240, 238, 232))
    d = ImageDraw.Draw(im)
    d.text((150 * s, 150 * s), "Riya Mehta", font=font("segoescb.ttf", 190 * s), fill=(18, 34, 98))
    d.line([(220 * s, 520 * s), (1340 * s, 500 * s)], fill=(18, 34, 98), width=7 * s)
    return im.resize((1600, 700), Image.LANCZOS)


signature().save(OUT / "signature.jpg", quality=94)

# ── Thumb impression ───────────────────────────────────────────────────
def thumb():
    W, H = 900, 1100
    im = Image.new("RGB", (W, H), (250, 249, 246))
    d = ImageDraw.Draw(im)
    cx, cy = W / 2, H / 2 + 40
    for r in range(14, 420, 15):
        pts = []
        for k in range(0, 361, 3):
            a = math.radians(k)
            wob = 1 + 0.035 * math.sin(a * 5 + r * 0.07) + 0.02 * math.sin(a * 11)
            x = cx + math.cos(a) * r * 0.78 * wob
            y = cy + math.sin(a) * r * 1.02 * wob - r * 0.18 * max(0.0, -math.sin(a))
            pts.append((x, y))
        d.line(pts, fill=(48, 52, 120), width=7)
    mask = Image.new("L", (W, H), 0)
    ImageDraw.Draw(mask).ellipse([cx - 300, cy - 420, cx + 300, cy + 380], fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(30))
    out = Image.new("RGB", (W, H), (250, 249, 246))
    out.paste(im, (0, 0), mask)
    return out.filter(ImageFilter.GaussianBlur(0.8))


thumb().save(OUT / "thumbprint.jpg", quality=94)

# ── Degree certificate ────────────────────────────────────────────────
def certificate():
    s = 2
    W, H = 1754 * s, 1240 * s
    im = vgrad((W, H), (253, 250, 240), (245, 238, 220))
    d = ImageDraw.Draw(im)
    d.rectangle([40 * s, 40 * s, W - 40 * s, H - 40 * s], outline=(130, 96, 40), width=10 * s)
    d.rectangle([66 * s, 66 * s, W - 66 * s, H - 66 * s], outline=(170, 134, 70), width=3 * s)

    def centre(text, y, f, fill=(40, 34, 28)):
        w = d.textlength(text, font=f)
        d.text(((W - w) / 2, y), text, font=f, fill=fill)

    centre("SAMPLE UNIVERSITY", 160 * s, font("georgiab.ttf", 92 * s), (60, 44, 20))
    centre("Certificate of Graduation", 300 * s, font("georgiai.ttf", 70 * s))
    centre("This is to certify that", 450 * s, font("georgia.ttf", 44 * s))
    centre("Riya Mehta", 520 * s, font("segoescb.ttf", 110 * s), (24, 38, 92))
    centre("has been awarded the degree of", 700 * s, font("georgia.ttf", 44 * s))
    centre("Bachelor of Science (Computer Science)", 770 * s, font("georgiab.ttf", 60 * s))
    centre("with First Class, in the year 2020", 870 * s, font("georgia.ttf", 44 * s))
    # seal
    d.ellipse([200 * s, 930 * s, 420 * s, 1150 * s], fill=(176, 40, 44))
    d.ellipse([224 * s, 954 * s, 396 * s, 1126 * s], outline=(240, 200, 190), width=4 * s)
    d.text((262 * s, 1010 * s), "SEAL", font=font("georgiab.ttf", 46 * s), fill=(250, 230, 220))
    d.text((1260 * s, 990 * s), "A. Rao", font=font("segoesc.ttf", 64 * s), fill=(24, 38, 92))
    d.line([(1200 * s, 1090 * s), (1560 * s, 1090 * s)], fill=(60, 50, 40), width=3 * s)
    d.text((1250 * s, 1105 * s), "Registrar", font=font("georgia.ttf", 38 * s), fill=(60, 50, 40))
    return im.resize((1754, 1240), Image.LANCZOS)


certificate().save(OUT / "certificate.jpg", quality=93)

# ── Rent agreement (3 pages) ──────────────────────────────────────────
CLAUSES = [
    "This Rent Agreement is made on the 1st day of April 2026 between Mr. Arjun Kulkarni (the Owner) and Ms. Riya Mehta (the Tenant).",
    "1. The Owner agrees to let the residential flat at Flat 12B, Green Park Residency, MG Road, Pune, for a period of eleven months from 1 April 2026.",
    "2. The monthly rent is Rs. 18,500, payable on or before the 5th of every month by bank transfer.",
    "3. The Tenant has paid a refundable security deposit of Rs. 55,000, to be returned at the end of the tenancy after adjusting dues, if any.",
    "4. Electricity and water charges as per meter readings shall be paid by the Tenant directly to the service providers.",
    "5. The Tenant shall keep the premises in good condition and shall not make structural changes without written consent of the Owner.",
    "6. Either party may terminate this agreement by giving one month's notice in writing.",
    "7. The premises shall be used for residential purposes only.",
    "8. The Owner may inspect the premises at reasonable times with prior notice to the Tenant.",
    "9. Any dispute arising out of this agreement shall be resolved amicably, failing which it shall be subject to local jurisdiction.",
    "10. The Tenant shall hand over vacant and peaceful possession of the premises on expiry or earlier termination.",
    "11. This agreement is executed in duplicate; each party retains one original copy.",
    "12. Inventory: 2 fans, 4 lights, 1 geyser, kitchen cabinets, wardrobe in bedroom.",
    "IN WITNESS WHEREOF the parties have signed this agreement on the date first written above.",
]


def wrap(d, text, f, width):
    words, lines, cur = text.split(), [], ""
    for w in words:
        t = (cur + " " + w).strip()
        if d.textlength(t, font=f) > width:
            lines.append(cur)
            cur = w
        else:
            cur = t
    lines.append(cur)
    return lines


def agreement_pages():
    s = 2
    W, H = 1240 * s, 1754 * s
    body = font("georgia.ttf", 30 * s)
    pages, chunks = [], [CLAUSES[:5], CLAUSES[5:11], CLAUSES[11:]]
    for n, chunk in enumerate(chunks, 1):
        im = Image.new("RGB", (W, H), (252, 252, 249))
        d = ImageDraw.Draw(im)
        y = 140 * s
        if n == 1:
            # stamp-paper band
            d.rectangle([110 * s, 90 * s, W - 110 * s, 420 * s], fill=(236, 226, 244), outline=(150, 120, 170), width=3 * s)
            d.text((160 * s, 130 * s), "STAMP PAPER · SAMPLE", font=font("arialbd.ttf", 40 * s), fill=(110, 80, 140))
            d.text((160 * s, 200 * s), "Rs. 100", font=font("georgiab.ttf", 90 * s), fill=(110, 80, 140))
            y = 500 * s
            t = "RENT AGREEMENT"
            d.text(((W - d.textlength(t, font=font("georgiab.ttf", 64 * s))) / 2, y), t, font=font("georgiab.ttf", 64 * s), fill=(24, 24, 28))
            y += 130 * s
        for clause in chunk:
            for line in wrap(d, clause, body, W - 260 * s):
                d.text((130 * s, y), line, font=body, fill=(36, 36, 40))
                y += 48 * s
            y += 30 * s
        if n == 3:
            y += 120 * s
            for i, (who, nm) in enumerate([("Owner", "Arjun Kulkarni"), ("Tenant", "Riya Mehta")]):
                x = (130 + i * 560) * s
                d.text((x, y), nm, font=font("segoesc.ttf", 46 * s), fill=(24, 38, 92))
                d.line([(x, y + 110 * s), (x + 400 * s, y + 110 * s)], fill=(40, 40, 44), width=3 * s)
                d.text((x, y + 125 * s), who, font=font("georgia.ttf", 32 * s), fill=(60, 60, 64))
        d.text((W / 2 - 60 * s, H - 110 * s), f"Page {n} of 3", font=font("georgia.ttf", 26 * s), fill=(120, 120, 124))
        pages.append(im.resize((1240, 1754), Image.LANCZOS))
    return pages


for i, page in enumerate(agreement_pages(), 1):
    page.save(OUT / f"agreement_{i}.jpg", quality=92)

print(sorted(p.name for p in OUT.iterdir()))
