#!/usr/bin/env python3
"""Find the words of a PDF that are struck through.

A draft prepared with a word processor shows deletions as struck-through text.  ``pdftotext``
keeps the words and drops the strike, so a struck passage would be read as part of the text.
Word draws a strike as a thin filled rectangle (0.5 pt high) across the middle of the words; an
underline is the same kind of rectangle under the baseline.  This module reads those rectangles
from the page content streams and the word boxes from ``pdftotext -bbox-layout``, and marks a word
struck when a thin rectangle crosses the middle band of its box over most of its width.

Only what is needed for such drafts is read: unencrypted PDFs, content streams that are plain or
Flate-compressed, rectangles filled with ``re f`` / ``re f*`` in page coordinates.  A thin
rectangle drawn while the coordinate system is changed (``cm``, as for placing an image) is
refused, not guessed.
"""

from __future__ import annotations

import html
import re
import subprocess
import sys
import zlib
from dataclasses import dataclass
from pathlib import Path

#: Highest rectangle (pt) taken for a strike or underline.
THIN = 1.0
#: Part of the word box, from its top, in which a strike crosses the word.
BAND = (0.35, 0.8)
#: Part of the word's width the rectangle must cover.
COVER = 0.5


@dataclass
class Word:
    text: str
    x0: float
    top: float
    x1: float
    bottom: float
    struck: bool = False


def _objects(data: bytes) -> dict[int, bytes]:
    return {int(m.group(1)): m.group(2) for m in re.finditer(rb"(\d+) 0 obj(.*?)endobj", data, re.S)}


def _stream(body: bytes) -> bytes:
    m = re.search(rb"stream\r?\n(.*?)\r?\nendstream", body, re.S)
    if not m:
        return b""
    raw = m.group(1)
    head = body[: m.start()]
    if b"/Filter" in head and b"FlateDecode" not in head:
        raise ValueError("content stream with a filter other than FlateDecode")
    return zlib.decompress(raw) if b"FlateDecode" in head else raw


def _page_ids(objs: dict[int, bytes]) -> list[int]:
    """The page objects in document order, through the page tree."""
    root = next(b for b in objs.values() if re.search(rb"/Type\s*/Catalog\b", b))
    top = int(re.search(rb"/Pages\s+(\d+) 0 R", root).group(1))

    def walk(n: int) -> list[int]:
        b = objs[n]
        if re.search(rb"/Type\s*/Page\b", b):
            return [n]
        kids = re.search(rb"/Kids\s*\[(.*?)\]", b, re.S).group(1)
        return [p for k in re.findall(rb"(\d+) 0 R", kids) for p in walk(int(k))]

    return walk(top)


def thin_rects(pdf: Path) -> list[list[tuple[float, float, float, float]]]:
    """Per page, the thin filled rectangles as (x0, top, x1, bottom), top-left origin."""
    data = pdf.read_bytes()
    if b"/Encrypt" in data:
        raise ValueError(f"{pdf}: encrypted PDF")
    objs = _objects(data)
    pages = []
    for n in _page_ids(objs):
        body = objs[n]
        height = float(re.search(rb"/MediaBox\s*\[\s*[-\d.]+\s+[-\d.]+\s+[-\d.]+\s+([-\d.]+)", body).group(1))
        contents = re.search(rb"/Contents\s*(\[.*?\]|\d+ 0 R)", body, re.S)
        refs = [int(x) for x in re.findall(rb"(\d+) 0 R", contents.group(1))] if contents else []
        ops = b"".join(_stream(objs[r]) + b"\n" for r in refs).decode("latin-1")
        rects = []
        # Track q/Q and cm: a rectangle drawn while a cm is in effect is refused, not guessed.
        depth_cm: list[bool] = [False]
        for m in re.finditer(r"(?<![\w.])(q|Q)(?![\w*])|(?:-?[\d.]+\s+){6}cm(?!\w)|"
                             r"(-?[\d.]+)\s+(-?[\d.]+)\s+(-?[\d.]+)\s+(-?[\d.]+)\s+re\s+f\*?(?![\w*])", ops):
            if m.group(1) == "q":
                depth_cm.append(depth_cm[-1])
                continue
            if m.group(1) == "Q":
                if len(depth_cm) > 1:
                    depth_cm.pop()
                continue
            if m.group(2) is None:
                depth_cm[-1] = True
                continue
            x, y, w, h = map(float, m.group(2, 3, 4, 5))
            if 0 < abs(h) <= THIN and abs(w) > 1:
                if depth_cm[-1]:
                    raise ValueError(f"{pdf}: page {len(pages) + 1}: thin rectangle drawn under a cm")
                x0, x1 = sorted((x, x + w))
                y0, y1 = sorted((y, y + h))
                rects.append((x0, height - y1, x1, height - y0))
        pages.append(rects)
    return pages


def words(pdf: Path) -> list[list[list[Word]]]:
    """Per page, the lines of words with their boxes, as ``pdftotext -bbox-layout`` reads them."""
    out = subprocess.run(["pdftotext", "-bbox-layout", "-enc", "UTF-8", str(pdf), "-"],
                         check=True, capture_output=True).stdout.decode("utf-8")
    pages = []
    for page in re.findall(r"<page\b.*?</page>", out, re.S):
        lines = []
        for line in re.findall(r"<line\b.*?</line>", page, re.S):
            ws = [Word(html.unescape(t), float(a), float(b), float(c), float(d)) for a, b, c, d, t in
                  re.findall(r'<word xMin="([\d.]+)" yMin="([\d.]+)" xMax="([\d.]+)" yMax="([\d.]+)">(.*?)</word>',
                             line)]
            if ws:
                lines.append(ws)
        pages.append(lines)
    return pages


def mark(lines: list[list[Word]], rects: list[tuple[float, float, float, float]]) -> None:
    for line in lines:
        for w in line:
            h = w.bottom - w.top
            for x0, t, x1, b in rects:
                mid = (t + b) / 2
                rel = (mid - w.top) / h if h > 0 else -1
                cover = (min(x1, w.x1) - max(x0, w.x0)) / max(w.x1 - w.x0, 0.01)
                if BAND[0] <= rel <= BAND[1] and cover >= COVER:
                    w.struck = True
                    break


def struck_pages(pdf: Path) -> list[list[list[Word]]]:
    """The lines of each page, with every word marked struck or not."""
    ws, rs = words(pdf), thin_rects(pdf)
    if len(ws) != len(rs):
        raise ValueError(f"{pdf}: {len(ws)} pages of text but {len(rs)} page objects")
    for lines, rects in zip(ws, rs):
        mark(lines, rects)
    return ws


def struck_passages(pages: list[list[list[Word]]]) -> list[tuple[int, str]]:
    """The struck passages, as (page, words), a passage running across lines and pages."""
    out: list[tuple[int, str]] = []
    run: list[str] = []
    start = 0
    for p, lines in enumerate(pages, start=1):
        for line in lines:
            for w in line:
                if w.struck:
                    if not run:
                        start = p
                    run.append(w.text)
                elif run:
                    out.append((start, " ".join(run)))
                    run = []
    if run:
        out.append((start, " ".join(run)))
    return out


def _rows(lines: list[list[Word]], tol: float = 2.0) -> list[list[Word]]:
    """The words of a page grouped by their baseline, top to bottom, left to right: the rows of
    ``pdftotext -layout``, which puts on one line what ``-bbox-layout`` may split into blocks."""
    rows: list[list[Word]] = []
    for w in sorted((w for line in lines for w in line), key=lambda w: (w.bottom, w.x0)):
        if rows and abs(rows[-1][0].bottom - w.bottom) <= tol:
            rows[-1].append(w)
        else:
            rows.append([w])
    return [sorted(r, key=lambda w: w.x0) for r in rows]


#: A list number alone on its line: "1.", "(2)", "3)".
LIST_NUMBER = re.compile(r"^\(?\d+[.)]?$")


def drop_struck(layout: str, pages: list[list[list[Word]]]) -> tuple[str, list[tuple[int, str]]]:
    """The text of ``pdftotext -layout`` with the struck words blanked out (other words keep their
    columns), and a line left with no word removed.  A list number left alone on a row whose other
    words are struck is the number of a deleted item: it is removed too, and returned as
    (page, number).  Each line holding a struck word must match a row of word boxes word for word;
    if one does not, the text is refused."""
    out_pages = []
    left: list[tuple[int, str]] = []
    texts = layout.split("\f")
    if len(texts) < len(pages):
        raise ValueError(f"{len(texts)} pages of layout text, {len(pages)} pages of word boxes")
    for p, text in enumerate(texts):
        rows = _rows(pages[p]) if p < len(pages) else []
        struck_rows = [r for r in rows if any(w.struck for w in r)]
        k = 0  # next row to match: rows come in the order of the lines
        lines_out = []
        for line in text.split("\n"):
            tokens = list(re.finditer(r"\S+", line))
            words = [t.group(0) for t in tokens]
            j = k
            while j < len(rows) and [w.text for w in rows[j]] != words:
                j += 1
            if not words or j == len(rows):
                lines_out.append(line)
                continue
            k = j + 1
            row = rows[j]
            if not any(w.struck for w in row):
                lines_out.append(line)
                continue
            struck_rows.remove(row)
            chars = list(line)
            for t, w in zip(tokens, row):
                if w.struck:
                    chars[t.start():t.end()] = " " * (t.end() - t.start())
            kept = "".join(chars).rstrip()
            if LIST_NUMBER.match(kept.strip()):
                left.append((p + 1, kept.strip()))
            elif kept.strip():
                lines_out.append(kept)
        if struck_rows:
            raise ValueError(f"page {p + 1}: no line of the layout text matches the row "
                             f"{' '.join(w.text for w in struck_rows[0])!r}")
        out_pages.append("\n".join(lines_out))
    return "\f".join(out_pages), left


def clean_layout(pdf: Path) -> tuple[str, list[tuple[int, str]], list[tuple[int, str]]]:
    """The layout text of the PDF without its struck words, the struck passages, and the list
    numbers that the deletions left alone (see `drop_struck`)."""
    pages = struck_pages(pdf)
    layout = subprocess.run(["pdftotext", "-layout", "-enc", "UTF-8", str(pdf), "-"],
                            check=True, capture_output=True).stdout.decode("utf-8")
    text, left = drop_struck(layout, pages)
    return text, struck_passages(pages), left


def main(argv: list[str]) -> int:
    for page, text in struck_passages(struck_pages(Path(argv[0]))):
        print(f"page {page}: {text}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
