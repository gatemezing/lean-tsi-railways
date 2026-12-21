"""A minimal PDF, written byte by byte, for the tests of struck-through text (not a legal text).

Each word is drawn as its own text object at a given position, in Helvetica 12 pt, so that the
tests know where it is; a strike is a filled rectangle 0.5 pt high through the middle of a word,
an underline the same rectangle under its baseline, as a word processor draws them.
"""

from __future__ import annotations

from pathlib import Path

#: Width (pt) given to one character when placing a strike over a word (Helvetica 12 pt is
#: narrower on average, so the rectangle covers the whole word).
CHAR = 7.0
#: Space (pt) between words, wide enough that a rectangle over one word misses the next.
GAP = 24.0


def make_pdf(path: Path, pages: list[list[tuple[str, set[int], set[int]]]]) -> None:
    """Write a PDF of A4 pages.  Each page is a list of lines (text, struck word indexes,
    underlined word indexes); lines are 20 pt apart from the top."""
    contents = []
    for lines in pages:
        ops = []
        for row, (text, struck, underlined) in enumerate(lines):
            y = 780 - 20 * row
            x = 72.0
            for i, word in enumerate(text.split()):
                ops.append(f"BT /F1 12 Tf 1 0 0 1 {x:.2f} {y} Tm ({word}) Tj ET")
                width = CHAR * len(word)
                if i in struck:
                    ops.append(f"{x - 1:.2f} {y + 3.5} {width + 2:.2f} 0.5 re f*")
                if i in underlined:
                    ops.append(f"{x - 1:.2f} {y - 2} {width + 2:.2f} 0.5 re f*")
                x += width + GAP
        contents.append("\n".join(ops).encode("latin-1"))
    n = len(pages)
    # Objects: 1 catalog, 2 pages, 3 font, then per page: page object, content stream.
    objs: list[bytes] = [
        b"<< /Type /Catalog /Pages 2 0 R >>",
        ("<< /Type /Pages /Kids [" + " ".join(f"{4 + 2 * i} 0 R" for i in range(n)) +
         f"] /Count {n} >>").encode(),
        b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>",
    ]
    for i, c in enumerate(contents):
        objs.append(f"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources "
                    f"<< /Font << /F1 3 0 R >> >> /Contents {5 + 2 * i} 0 R >>".encode())
        objs.append(f"<< /Length {len(c)} >>\nstream\n".encode() + c + b"\nendstream")
    out = bytearray(b"%PDF-1.4\n")
    offsets = []
    for k, body in enumerate(objs, start=1):
        offsets.append(len(out))
        out += f"{k} 0 obj\n".encode() + body + b"\nendobj\n"
    xref = len(out)
    out += f"xref\n0 {len(objs) + 1}\n0000000000 65535 f \n".encode()
    for off in offsets:
        out += f"{off:010d} 00000 n \n".encode()
    out += f"trailer\n<< /Size {len(objs) + 1} /Root 1 0 R >>\nstartxref\n{xref}\n%%EOF\n".encode()
    path.write_bytes(bytes(out))
