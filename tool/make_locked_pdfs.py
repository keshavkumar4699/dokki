#!/usr/bin/env python3
"""Makes the locked PDFs that PdfUnlockerTest.kt opens.

    pip install pikepdf && python3 tool/make_locked_pdfs.py

One small page with words and a picture, locked by qpdf in each way a PDF
can be: the lock's revision is in the file's name. The two called `tight`
have their strings written the way many other programs do, with no byte to
spare, so that an opened string can need more room than there is.
"""

import io
import re
from pathlib import Path

import pikepdf
from pikepdf import Array, Dictionary, Name, String

OUT = Path(__file__).parent.parent / (
    "packages/platform_android/android/src/test/resources/pdf"
)
OPENS, OWNS = "RAVI1990", "owner-7"

# The colours of the picture: signs that a string must write with care.
PALETTE = bytes([0x28, 0x29, 0x5C, 0x0D, 0x0A, 0x28] * 8)


def paper() -> pikepdf.Pdf:
    pdf = pikepdf.new()
    page = pdf.add_blank_page(page_size=(200, 100))
    picture = pdf.make_stream(bytes(range(16)) * 2)
    picture.Type, picture.Subtype = Name.XObject, Name.Image
    picture.Width, picture.Height, picture.BitsPerComponent = 8, 4, 8
    picture.ColorSpace = Array([Name.Indexed, Name.DeviceRGB, 15, String(PALETTE)])
    page.Resources = Dictionary(
        Font=Dictionary(
            F=Dictionary(Type=Name.Font, Subtype=Name.Type1, BaseFont=Name.Helvetica)
        ),
        XObject=Dictionary(P=picture),
    )
    page.Contents = pdf.make_stream(
        b"BT /F 14 Tf 20 60 Td (SPECIMEN PAPER) Tj ET q 40 0 0 20 20 20 cm /P Do Q"
    )
    pdf.docinfo[Name.Title] = String("Marks (2024) \\ copy")
    return pdf


def tight(data: bytes) -> bytes:
    """Hexadecimal strings, but for the lock's own, as raw ones of the least length."""
    lock = data.index(b"/Standard")
    lock = (data.rindex(b" obj", 0, lock), data.index(b"endobj", lock))

    def raw(found: re.Match) -> bytes:
        if lock[0] < found.start() < lock[1]:
            return found[0]
        text = bytes.fromhex(found[1].decode())
        for sign in (b"\\", b"(", b")"):
            text = text.replace(sign, b"\\" + sign)
        return (b"(" + text.replace(b"\r", b"\\r") + b")").ljust(len(found[0]))

    return re.sub(rb"(?<!<)<([0-9a-f]{20,})>(?!>)", raw, data)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    tables = dict(object_stream_mode=pikepdf.ObjectStreamMode.disable)
    streams = dict(object_stream_mode=pikepdf.ObjectStreamMode.generate)
    for name, layout, lock in (
        ("r2", tables, dict(R=2, aes=False, metadata=False)),
        ("r3-tight", tables, dict(R=3, aes=False, metadata=False)),
        ("r3-tight-streams", streams, dict(R=3, aes=False, metadata=False)),
        ("r4", tables, dict(R=4, aes=True)),
        ("r5", tables, dict(R=5, aes=True)),
        ("r6", streams, dict(R=6, aes=True)),
    ):
        made = io.BytesIO()
        paper().save(
            made,
            compress_streams=False,
            encryption=pikepdf.Encryption(user=OPENS, owner=OWNS, **lock),
            **layout,
        )
        data = made.getvalue()
        (OUT / f"{name}.pdf").write_bytes(tight(data) if "tight" in name else data)
        print(name, len(data), "bytes")


if __name__ == "__main__":
    main()
