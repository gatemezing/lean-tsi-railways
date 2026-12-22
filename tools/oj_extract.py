#!/usr/bin/env python3
"""Extract the layout of an act published in the Official Journal of the European Union.

Reads the act as text: a PDF is converted with ``pdftotext -layout`` (which keeps a point number
on the line of its heading), a ``.txt`` file is read as it is.  Finds:

* the articles of the enacting terms (``Article 5``, its heading, its paragraphs ``1.``, ``2.``);
* the Annex's table of contents (entries with dot leaders and page numbers);
* the numbered points of the Annex (``4.2.1. Heading``) with the page they are printed on;
* the appendices (``Appendix A`` and parts such as ``A.1``, ``C.4.A``) and, in the table of
  referenced documents, the index labels (``[1]``, ``[103]``, ``[P.2]``) and the Annex points
  the table cites in its column "Telematics TSI point";
* the cross-references inside the act: ``Article 5``, ``Article 5(2)``, ``paragraph 2``,
  ``point 4.2.1``, ``Section 4``, ``Appendix D.1``, ``Appendix C, index [103]``.  A reference
  followed by "of Regulation ...", "of Directive ...", "of that Directive" and similar names
  another act and is listed apart.

Writes a JSON report (``--json``) and a Lean module (``--lean``) for
``LeanTsiRailways.Core.Document``.  The module states, as theorems, what this script finds with
the layout checks; Lean recomputes them when the module is built, so the build fails if this
script and the Lean definitions disagree.

The extraction is heuristic.  Lines that look like Annex headings but were not taken (numbered
lower than the point before them, too long, a single-level number not in capitals, or numbered
"4.2.2 Heading" without the final dot) are listed under ``rejected`` in the JSON report, for a
reader to check against the text.  A number equal
to the one before it is kept, so that a point printed twice is reported as a duplicate.  Acts
with several annexes have their points pooled, as if there were one Annex.

With ``--drop-struck`` (for a draft), the words struck through in the PDF are deleted words: they
are left out of the text read (``tools/pdf_struck.py``), and listed in the report and the module
(``deleted``), with the list numbers that a deletion left alone (``numbersLeft``).

No third-party Python packages are needed; PDF input needs ``pdftotext`` (poppler).
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import subprocess
import sys
from dataclasses import asdict, dataclass, field
from pathlib import Path

# Running headers and footers of the act-by-act Official Journal (L series), plain and layout.
PAGE_NUMBER = re.compile(r"^\d{1,3}$")

NOISE = [re.compile(p) for p in (
    r"^EN$",
    r"^OJ L, \d{1,2}\.\d{1,2}\.\d{4}$",
    r"^OJ L, \d{1,2}\.\d{1,2}\.\d{4}\s+EN$",
    r"^EN\s+OJ L, \d{1,2}\.\d{1,2}\.\d{4}$",
    r"^ELI: \S+$",
    r"^\d+/\d+\s+ELI: \S+$",
    r"^ELI: \S+\s+\d+/\d+$",
    r"^\d+/\d+$",
    r"^Official Journal$",
    r"^of the European Union$",
    r"^L series$",
)]

ARTICLE = re.compile(r"^Article (\d+)([a-z]?)$")
ANNEX = re.compile(r"^ANNEX(?: [IVX]+)?$")
ADOPTED = re.compile(r"^HAS ADOPTED THIS (?:REGULATION|DECISION|DIRECTIVE):?$")
POINT = re.compile(r"^(\d+(?:\.\d+)*)\.(?:\s+(.*))?$")
# "4.2.2 Path details": numbered like a point, but without the final dot the Official Journal prints.
POINT_NO_DOT = re.compile(r"^(\d+(?:\.\d+)+)\s+([A-Z].*)$")
PARAGRAPH = re.compile(r"^(\d{1,2})\.\s+\S")
APPENDIX = re.compile(r"^Appendix ([A-Z])$")
APPENDIX_PART = re.compile(r"^([A-Z][.-]\d+(?:\.[A-Z])?)\s+(\S.*)$")
INDEX_ENTRY = re.compile(r"^\[([A-Z]?\.?\d+(?:\.\d+)*|[A-Z])\]\s+\S")
# End of a table-of-contents entry: dot leaders and/or a page number set apart at the line end.
LEADERS = re.compile(r"(?:(?:\s?\.){2,}\s*(\d+)?|\s{3,}(\d{1,3}))\s*$")
TOC_START = re.compile(r"^(?:TABLE OF CONTENTS?|Table of contents)$")
TOC_POINT = re.compile(r"^(\d+(?:\.\d+)*)\.\s+(.*)$")
TOC_APPENDIX = re.compile(r"^APPENDIX ([A-Z])\s+(.*)$")
TOC_PART = re.compile(r"^([A-Z]\.\d+(?:\.[A-Z])?)\s+(.*)$")
# An Annex that an amending act puts in place ("Annex I is replaced by the text in Annex I to this
# Regulation"), read with --replaced-annex: its text opens with a quotation mark, "‘ANNEX I", and
# heads its appendices "Appendix A (40)", its parts "B1. Changes ..." and "Appendix C.1: ESC ...".
INNER_ANNEX = re.compile(r"^‘ANNEX ([IVX]+)$")
REPLACED_APPENDIX_PART = re.compile(r"^(?:Appendix\s+)?([A-Z]\.?\d+)[.:]\s+(\S.*)$")
TOC_APPENDIX_BARE = re.compile(r"^Appendix ([A-Z])(?:\s+(.*))?$")
# "Index 77, point 3.1.2.3": a point of the specification at index 77 of Appendix A, Table A 2;
# in a cell of Table A 1 the index stands alone: "77 (point 3.1)".
INDEX_POINT = re.compile(r"(?:\bIndex\s+\d+[a-z]?\s*,?\s*\(?|(?<![\d.])\d{1,3}[a-z]?\s+\()\s*points?\s+("
                         r"\d+(?:\.\d+)+(?:\s*(?:,|and|or)\s*(?:points?\s+)?\d+(?:\.\d+)+)*)")

# A reference that follows the name of another TSI ("TSI CCS, Appendix A, index [4]", "TSI CCS
# point 6.1.1.2") or the chapter of another document ("Chapter 7, Section 7.5.1.79").
PRECEDING_EXTERNAL = re.compile(r"(?:\bTSI [A-Z][\w&]*,?\s*(?:Appendix [A-Z],\s*)?|\bChapter \d+,\s*)$")

# A consolidated version (CELEX 0yyyyXnnnn-date): its running header, the lines that open a
# passage with the act that wrote it ("▼B", "▼M1"), the marks around words an amending act put in
# ("►M1 infrastructure manager ◄") and the line that stands for deleted words.
CONSOLIDATED_HEADER = re.compile(r"\s*0\d{4}[A-Z]\d{4} — [A-Z]{2} — \d\d\.\d\d\.\d{4}(?: — \d{3}\.\d{3} — \d+)?.*$")
CONSOLIDATED_MARKER_LINE = re.compile(r"^(?:▼[A-Z]+\d*|_{3,})$")
CONSOLIDATED_INLINE = re.compile(r"►[A-Z]+\d*\s?|\s?◄")

# Table header of a column that cites another TSI, as in Appendix A: "Reference in the OPE TSI".
OTHER_TSI_COLUMN = re.compile(r"Reference in the (?!Telematics\b)[A-Z][\w&]* TSI")
FOOTNOTE_MARK = re.compile(r"\s*\(\d+\)$")
# A line that ends where a reference continues on the next line.
WRAPPED_REF = re.compile(r"(?:\b[Pp]oints?|\bArticles?|\bAppendix|\bSections?|\band|\bor|\bto|,)$")
# Lines that open a new structural unit.
STRUCTURAL = re.compile(r"^(?:Article \d+[a-z]?$|ANNEX\b|Appendix\s|\d+(?:\.\d+)*\.(?:\s|$))")

NUM = r"\d+(?:\.\d+)+"
SEP = r"\s*(?:,\s*(?:and\s+|or\s+)?|and\s+|or\s+|to\s+)\s*"
REF_ARTICLE = re.compile(r"\bArticles?\s+(\d+[a-z]?(?:\(\d+\))*(?:\([a-z]+\))*"
                         r"(?:" + SEP + r"(?:\d+[a-z]?|\(\d+\))(?:\(\d+\))*(?:\([a-z]+\))*)*)")
REF_POINT = re.compile(r"\b[Pp]oints?\s+(" + NUM + r"(?:\(\w+\))*(?:" + SEP + NUM + r"(?:\(\w+\))*)*)")
REF_SECTION = re.compile(r"\bSections?\s+(\d+(?:\.\d+)*)\b")
REF_APPENDIX = re.compile(r"\bAppendix\s+([A-Z](?:[.-]\d+(?:\.[A-Z])?)?)\b")
REF_INDEX = re.compile(r"\bindex(?:es)?\s+(\[[A-Z0-9.]+\](?:" + SEP + r"\[[A-Z0-9.]+\])*)")
REF_PARAGRAPH = re.compile(r"\bparagraphs?\s+(\d+(?:\(\w+\))*(?:" + SEP + r"\d+(?:\(\w+\))*)*)")
ARTICLE_BEFORE = re.compile(r"Articles?\s+\d+[a-z]?(?:\(\d+\))*,\s*$")
# "Article 3, paragraph 2, subparagraph 2 of paragraph 3, and paragraph 4 to 6": paragraphs of
# that article, not of the article the words are in.
CHAIN = re.compile(r"\bArticle\s+(\d+)([a-z]?)((?:\s*,\s*(?:and\s+|or\s+)?(?:sub)?paragraphs?\s+\d+"
                   r"(?:\s*(?:,\s*(?:and\s+)?|and\s+|to\s+)\s*\d+)*(?:\s+of\s+paragraph\s+\d+)?)+)")
CHAIN_PARAGRAPHS = re.compile(r"(?<!sub)paragraphs?\s+(\d+(?:\s*(?:,\s*(?:and\s+)?|and\s+|to\s+)\s*\d+)*)")
# What may follow a reference before the words that say which act it is in.
TAIL = re.compile(
    r"^(?:\s*,?\s*(?:and|or)?\s*(?:"
    r"(?:sub)?paragraphs?\s+\d+(?:" + SEP + r"\d+)*"
    r"|points?\s+\([0-9a-z]+\)(?:" + SEP + r"\([0-9a-z]+\))*"
    r"|(?:first|second|third|fourth|fifth)\s+(?:sub)?paragraph"
    r"|(?:first|second|third|fourth|fifth)\s+indent"
    r"|Articles?\s+\d+[a-z]?(?:\(\d+\))*(?:\([a-z]+\))*"
    r"|\(\w+\)"
    r"))*\s*,?")
# What follows a reference into another act.
EXTERNAL = re.compile(
    r"^\s*(?:thereof\b|(?:referred\s+to\s+)?(?:of|in|to|under)\s+(?:the\s+)?"
    r"(?:Appendix\s+[A-Z](?:\.\d+)*\s+(?:to|of)\s+(?:the\s+)?)?"
    r"(?:Annex\s+(?:[IVX]+\s+)?(?:to|of)\s+)?(?:Annex\s+[IVX]+\b)?\s*"
    r"(?:Commission\s+|Council\s+|European\s+Parliament\s+)?"
    r"(?:Implementing\s+|Delegated\s+)?"
    r"(?:Regulation|Directive|Decision|Treaty|EN\b|ISO\b|IEC\b|UIC\b|that\b|those\b|"
    r"[A-Z&]{2,}\s+TSI|TSI\s+[A-Z&]{2,}|Annex\s+[IVX]+\b|"
    r"\[[^\]]+\]))")  # an act a draft names by a placeholder: "of [XYZ TSI]"


@dataclass
class Article:
    no: int
    heading: str
    paragraphs: list[int] = field(default_factory=list)
    letter: str = ""  # "a" for an article inserted as "Article 2a"

    @property
    def loc(self) -> tuple:
        return ("article", self.no) if not self.letter else ("lettered", self.no, self.letter)


@dataclass
class Point:
    no: list[int]
    heading: str
    page: int


@dataclass
class Appendix:
    label: str
    heading: str
    page: int


@dataclass
class TocEntry:
    label: str
    heading: str
    page: int


@dataclass
class Ref:
    src: tuple  # ("preamble",) | ("article", n) | ("lettered", n, "a") | ("point", [..]) | ("appendix", "A")
    target: tuple  # ("article", n) | ("paragraph", n, k) | ("lettered", n, "a") | ("lparagraph", n, "a", k)
    #                | ("point", [..]) | ("appendix", "A") | ("index", "1")
    text: str


@dataclass
class Extraction:
    source: str
    sha256: str
    articles: list[Article] = field(default_factory=list)
    points: list[Point] = field(default_factory=list)
    appendices: list[Appendix] = field(default_factory=list)
    indexes: list[str] = field(default_factory=list)
    toc: list[TocEntry] = field(default_factory=list)
    refs: list[Ref] = field(default_factory=list)
    external_refs: list[Ref] = field(default_factory=list)
    rejected: list[str] = field(default_factory=list)
    respaced: list[str] = field(default_factory=list)
    #: With ``--drop-struck``: the struck passages left out, and the list numbers they left alone,
    #: as (page, words).  ``None`` when struck text was not looked for.
    deleted: list[tuple[int, str]] | None = None
    numbers_left: list[tuple[int, str]] | None = None
    #: With ``--omit-table``: the number of lines of the table left out.
    omitted: int = 0


def read_text(path: Path) -> str:
    if path.suffix.lower() == ".pdf":
        out = subprocess.run(["pdftotext", "-layout", "-enc", "UTF-8", str(path), "-"],
                             check=True, capture_output=True)
        return out.stdout.decode("utf-8")
    return path.read_text(encoding="utf-8")


def collapse(s: str) -> str:
    return " ".join(s.replace("\u00a0", " ").replace("\u00ad", "").split())


def clean_lines(text: str) -> list[tuple[int, str, str]]:
    """(page, collapsed line, raw line) for every line that is not page furniture."""
    out = []
    for page, chunk in enumerate(text.split("\f"), start=1):
        raws = chunk.splitlines()
        filled = [i for i, raw in enumerate(raws) if raw.strip()]
        # A bare number that ends the page is its page number (a draft's footer).
        foot = filled[-1] if filled and PAGE_NUMBER.match(raws[filled[-1]].strip()) else None
        for i, raw in enumerate(raws):
            line = collapse(raw)
            if line and i != foot and not any(p.match(line) for p in NOISE):
                out.append((page, line, raw.expandtabs()))
    return out


def is_heading(no: list[int], heading: str) -> bool:
    if not heading or len(heading) > 150 or heading[-1] in ".;,:":
        return False
    if len(no) == 1:
        letters = [c for c in heading if c.isalpha()]
        return bool(letters) and all(c.isupper() for c in letters)
    return True


def text_point(ex: "Extraction", no: list[int], text: str, last: list[int] | None) -> bool:
    """A numbered paragraph of the Annex ("3.2.2. Data shall be accurate,"),
    taken as a point only where its number comes next: the first sub-point of the last point,
    or the next sibling of the last point or of one of its parents."""
    if len(no) < 2 or not text or last is None or no < last:
        return False
    nos = [p.no for p in ex.points]
    if no in nos or no[:-1] not in nos:
        return False
    return no == last + [1] or (no[-1] >= 2 and no[:-1] + [no[-1] - 1] in nos
                                and last[:len(no) - 1] + [no[-1] - 1] == last[:len(no)])


def clean_heading(h: str) -> str:
    return FOOTNOTE_MARK.sub("", h).strip()


def ascii_fold(s: str) -> str:
    """Lower-case ASCII letters and drop spaces, as `foldCase` in Lean."""
    return "".join(chr(ord(c) + 32) if "A" <= c <= "Z" else c for c in s if c != " ")


def headings_agree(a: str, b: str) -> bool:
    a, b = ascii_fold(a), ascii_fold(b)
    return a.startswith(b) or b.startswith(a)


def parse_toc_entry(text: str, page: int | None, replaced: bool = False) -> TocEntry | None:
    patterns = ((TOC_APPENDIX, TOC_APPENDIX_BARE, REPLACED_APPENDIX_PART, TOC_PART, TOC_POINT)
                if replaced else (TOC_APPENDIX, TOC_PART, TOC_POINT))
    for pattern in patterns:
        m = pattern.match(text)
        if m:
            return TocEntry(m.group(1), clean_heading(m.group(2) or ""), page or 0)
    return None


def consolidated(text: str) -> str:
    """A consolidated version without its cover page (everything before the first "▼B"), its
    running headers and its marks; marks within a line become spaces, so that the columns of a
    table keep their place.  Pages are kept."""
    out, started = [], False
    for chunk in text.split("\f"):
        kept = []
        for raw in chunk.split("\n"):
            raw = CONSOLIDATED_HEADER.sub("", raw)
            line = collapse(raw)
            if line == "▼B":
                started = True
            if not started or CONSOLIDATED_MARKER_LINE.match(line):
                kept.append("")
                continue
            kept.append(CONSOLIDATED_INLINE.sub(lambda m: " " * len(m.group(0)), raw))
        out.append("\n".join(kept))
    if not started:
        raise ValueError("no ▼B in the text: not a consolidated version")
    return "\f".join(out)


def replaced_annex(text: str, label: str) -> str:
    """The text of the Annex `label` that an amending act puts in place: from its line
    "‘ANNEX I" to the next Annex of the amending act ("ANNEX II") or the end.  Every other line
    is blanked, and the pages are kept, so that page numbers stay those printed."""
    pages = text.split("\f")
    inside, seen, out = False, False, []
    for chunk in pages:
        kept = []
        for raw in chunk.split("\n"):
            line = collapse(raw)
            m = INNER_ANNEX.match(line)
            if m and not seen:
                inside = seen = m.group(1) == label
            elif inside and ANNEX.match(line):
                inside = False
            kept.append(raw if inside else "")
        out.append("\n".join(kept))
    if not seen:
        raise ValueError(f"no ‘ANNEX {label} in the text")
    return "\f".join(out)


def extract(text: str, source: str, replaced: bool = False, omit_table: str | None = None) -> Extraction:
    """`replaced`: `text` is an Annex that an amending act puts in place (`replaced_annex`): it
    has no articles, its references to articles are to the act it amends, and it heads its
    appendices and parts as the CCS TSI does.  `omit_table`: the caption of a table of the
    Annex ("Table 1") left out of the layout, from the caption to the next numbered point: a tool
    of its own reads it by column (`tools/rinf_parameters.py`)."""
    ex = Extraction(source=source, sha256=hashlib.sha256(text.encode("utf-8")).hexdigest())
    lines = clean_lines(text)
    has_preamble_end = any(ADOPTED.match(line) for _, line, _ in lines)
    state = "annex" if replaced else "preamble" if has_preamble_end else "articles"
    sections: list[tuple[tuple, list[str]]] = [(("preamble",), [])]
    last_point: list[int] | None = None
    current_article: Article | None = None
    current_appendix = ""
    toc_pending = ""
    std_col: int | None = None
    other_col: int | None = None
    tel_col: int | None = None
    omitting, omitted = False, omit_table is None
    i = 0
    while i < len(lines):
        page, line, raw = lines[i]
        nxt = lines[i + 1][1] if i + 1 < len(lines) else ""
        if not omitted and state == "annex" and line == omit_table:
            omitting = omitted = True  # the caption of the table left out; once only
        if omitting:
            if not POINT.match(line):
                ex.omitted += 1
                i += 1
                continue
            omitting = False  # the next numbered point ends the table

        if state == "preamble":
            if ADOPTED.match(line):
                state = "articles"
            sections[-1][1].append(line)
            i += 1
            continue

        if state == "articles":
            m = ARTICLE.match(line)
            if m:
                has_heading = bool(nxt) and len(nxt) <= 150 and nxt[-1] not in ".;:," \
                    and not ARTICLE.match(nxt) and not PARAGRAPH.match(nxt)
                current_article = Article(int(m.group(1)), nxt if has_heading else "", letter=m.group(2))
                ex.articles.append(current_article)
                sections.append((current_article.loc, []))
                i += 2 if has_heading else 1
                continue
            if ANNEX.match(line):
                state = "annex"
                current_article = None
                i += 1
                continue
            m = PARAGRAPH.match(line)
            if m and current_article is not None and int(m.group(1)) <= 30:
                current_article.paragraphs.append(int(m.group(1)))
            sections[-1][1].append(line)
            i += 1
            continue

        if state == "annex" and TOC_START.match(line):
            state = "toc"
            i += 1
            continue

        if replaced and state == "annex" and not ex.toc and not ex.points:
            lm = LEADERS.search(raw.rstrip())
            if lm and parse_toc_entry(collapse(raw.rstrip()[:lm.start()]), None, True):
                state = "toc"  # a table of contents without a heading
                continue

        if state == "toc":
            m = POINT.match(line)
            if ex.toc and m and not LEADERS.search(raw.rstrip()) and not toc_pending \
                    and m.group(1) == ex.toc[0].label:
                state = "annex"  # the body starts with the first entry of the table
                continue
            lm = LEADERS.search(raw.rstrip())
            body = collapse(raw.rstrip()[:lm.start()]) if lm else line
            entry_text = (toc_pending + " " + body).strip() if toc_pending else body
            if lm:
                page_no = lm.group(1) or lm.group(2)
                entry = parse_toc_entry(entry_text, int(page_no) if page_no else None, replaced)
                if entry:
                    ex.toc.append(entry)
                toc_pending = ""
            elif parse_toc_entry(entry_text, None, replaced) or toc_pending:
                toc_pending = entry_text
            i += 1
            continue

        m = APPENDIX.match(clean_heading(line) if replaced else line)
        if m and replaced:
            # Appendices come in order, A first: "Appendix E" alone on a line before Appendix D
            # is a cell of a table that cites it.
            letters = [a.label for a in ex.appendices if len(a.label) == 1]
            if m.group(1) != (chr(ord(letters[-1]) + 1) if letters else "A"):
                m = None
        if m and state in ("annex", "appendix"):
            state, current_appendix, std_col, other_col, tel_col = "appendix", m.group(1), None, None, None
            heading = clean_heading(nxt) if nxt and not APPENDIX_PART.match(nxt) \
                and not (replaced and (REPLACED_APPENDIX_PART.match(nxt) or APPENDIX.match(nxt)
                                       or nxt.endswith("."))) else ""
            ex.appendices.append(Appendix(current_appendix, heading, page))
            sections.append((("appendix", current_appendix), []))
            i += 2 if heading else 1
            continue

        if state == "appendix":
            m = APPENDIX_PART.match(line)
            if replaced:
                m = REPLACED_APPENDIX_PART.match(line)
                if m and not m.group(1).startswith(current_appendix):
                    m = None
            if m and (m.group(1).startswith(current_appendix) if replaced
                      else m.group(1)[:2] in (current_appendix + ".", current_appendix + "-")) \
                    and len(m.group(2)) <= 150 and m.group(1) not in [a.label for a in ex.appendices]:
                ex.appendices.append(Appendix(m.group(1), clean_heading(m.group(2)), page))
                sections.append((("appendix", m.group(1)), []))
                other_col = tel_col = None
                i += 1
                continue
            im = INDEX_ENTRY.match(line)
            if im and im.group(1) not in ex.indexes:
                ex.indexes.append(im.group(1))
            if "Mandatory standard point" in raw:
                std_col = raw.index("Mandatory standard point")
            elif std_col is not None:
                table_point_refs(ex, sections[-1][0], raw, std_col)
            om = OTHER_TSI_COLUMN.search(raw)
            if om:
                # Cells are not aligned with their header: the column of the other TSI starts
                # half-way between the end of the header before it and its own header.
                tm = raw.find("Reference in the Telematics TSI")
                left = tm + len("Reference in the Telematics TSI") if 0 <= tm < om.start() else om.start() - 4
                other_col = (left + om.start()) // 2
                tel_col = tm if 0 <= tm < om.start() else None
            elif other_col is not None:
                if len(raw) > other_col:
                    line = collapse(raw[:other_col])  # the cell names a point of the other TSI
                if tel_col is not None:
                    interface_point_ref(ex, sections[-1][0], raw[:other_col], tel_col)
            sections[-1][1].append(line)
            i += 1
            continue

        # Annex body: numbered points.
        m = POINT.match(line)
        if m:
            no = [int(x) for x in m.group(1).split(".")]
            heading = clean_heading(m.group(2) or "")
            consumed = 1
            # A reference wrapped onto this line ("see point\n4.2.1."), on the same page: the line
            # before a page break ends a footnote of the page before.
            wrapped = i > 0 and lines[i - 1][0] == page and WRAPPED_REF.search(lines[i - 1][1]) is not None
            if not heading and not wrapped and nxt and not STRUCTURAL.match(nxt):
                heading, consumed = clean_heading(nxt), 2
            if is_heading(no, heading) and (last_point is None or no >= last_point):
                ex.points.append(Point(no, heading, page))
                last_point = no
                sections.append((("point", no), []))
                i += consumed
                continue
            if not wrapped and consumed == 1 and text_point(ex, no, heading, last_point):
                # "3.2.2. Data shall be accurate,": a numbered
                # paragraph, not a heading, in its place in the numbering.
                ex.points.append(Point(no, heading, page))
                last_point = no
                sections.append((("point", no), []))
                i += 1
                continue
            if not wrapped and (is_heading(no, heading) or len(no) > 1):
                ex.rejected.append(line if consumed == 1 else f"{line} {heading}")
        elif POINT_NO_DOT.match(line) and is_heading([0, 0], POINT_NO_DOT.match(line).group(2)):
            ex.rejected.append(f"{line} (number without a final dot)")
        sections[-1][1].append(line)
        i += 1

    for loc, body in sections:
        find_refs(ex, loc, " ".join(body), replaced)
    repair_spacing(ex)
    return ex


def repair_spacing(ex: Extraction) -> None:
    """Headings printed letter-spaced come out of pdftotext with spaces inside words
    ("Wagon depar ture"). A body heading that equals its table-of-contents entry once spaces
    and case are ignored, but not as printed, takes the spacing of the table."""
    toc = {e.label: e.heading for e in ex.toc}
    for item in ex.points:
        label = ".".join(map(str, item.no))
        t = toc.get(label)
        if t and t.lower() != item.heading.lower() and ascii_fold(t) == ascii_fold(item.heading):
            ex.respaced.append(f"{label}: {item.heading!r} -> {t!r}")
            item.heading = t


TSI_POINT_CELL = re.compile(r"(?<![\w.])(\d+(?:\.\d+)+)((?:\(\w+\))*)(?![\w.])")


def table_point_refs(ex: Extraction, loc: tuple, raw: str, std_col: int) -> None:
    """In the table of referenced documents, the cell left of "Mandatory standard point" holds
    the Annex point ("Telematics TSI point") the document is referenced for.  The cells of the
    column "Mandatory standard point" itself, points of the document referenced ("2.3.1" in
    Appendix C, index [2], of the TEL TSI), start a few characters left of its centred header:
    they are not points of the act."""
    for m in TSI_POINT_CELL.finditer(raw):
        if std_col - 30 <= m.start() < std_col - 12:
            ex.refs.append(Ref(loc, ("point", [int(x) for x in m.group(1).split(".")]),
                               "table: " + collapse(raw)))


def interface_point_ref(ex: Extraction, loc: tuple, cut: str, tel_col: int) -> None:
    """In a table of interfaces with another TSI (Appendix A of the TEL TSI), the cell under the
    centred header "Reference in the Telematics TSI" starts with the point of the act the row
    refers to ("2.5.1 Train composition"): the first point number near the header's start."""
    for m in TSI_POINT_CELL.finditer(cut):
        if tel_col - 15 <= m.start() < tel_col + 5:
            ex.refs.append(Ref(loc, ("point", [int(x) for x in m.group(1).split(".")]),
                               "table: " + collapse(cut)))
            return


def external(after: str) -> bool:
    m = TAIL.match(after)
    rest = after[m.end():] if m else after
    return EXTERNAL.match(rest) is not None


def add(ex: Extraction, loc: tuple, target: tuple, joined: str, m: re.Match, is_external: bool) -> None:
    ref = Ref(loc, target, joined[max(0, m.start() - 40): m.end() + 60])
    is_external = is_external or PRECEDING_EXTERNAL.search(joined[max(0, m.start() - 40): m.start()]) is not None
    (ex.external_refs if is_external else ex.refs).append(ref)


def article_target(n: int, letter: str, k: int | None) -> tuple:
    if letter:
        return ("lettered", n, letter) if k is None else ("lparagraph", n, letter, k)
    return ("article", n) if k is None else ("paragraph", n, k)


def find_refs(ex: Extraction, loc: tuple, joined: str, replaced: bool = False) -> None:
    """`replaced`: the text is an Annex put in place by an amending act, which has no articles of
    its own: every reference to an article is to another act, the one amended or another."""
    for m in REF_ARTICLE.finditer(joined):
        ext = replaced or external(joined[m.end():])
        art: tuple[int, str] | None = None
        for item in re.finditer(r"(?:(\d+)([a-z]?)|\((\d+)\))((?:\(\d+\))*)", m.group(1)):
            if item.group(3):  # "Article 9(3) to (6)": another paragraph of the same article
                if art is not None:
                    add(ex, loc, article_target(art[0], art[1], int(item.group(3))), joined, m, ext)
                continue
            art = (int(item.group(1)), item.group(2))
            paras = re.findall(r"\((\d+)\)", item.group(4))
            add(ex, loc, article_target(art[0], art[1], int(paras[0]) if paras else None), joined, m, ext)
    chains = []
    for m in CHAIN.finditer(joined):
        chains.append((m.start(), m.end()))
        ext = replaced or external(joined[m.end():])
        n, letter = int(m.group(1)), m.group(2)
        for pm in CHAIN_PARAGRAPHS.finditer(m.group(3)):
            for num in re.findall(r"\d+", pm.group(1)):
                add(ex, loc, article_target(n, letter, int(num)), joined, m, ext)
    # In a replaced Annex, a point number that the section cites as a point of a specification
    # ("Index 77, point 3.1.2.3") is that specification's wherever the section cites it.
    of_index = {n for m in INDEX_POINT.finditer(joined) for n in re.findall(r"\d+(?:\.\d+)+", m.group(1))} \
        if replaced else set()
    for m in REF_POINT.finditer(joined):
        ext = external(joined[m.end():])
        for num in re.findall(NUM, m.group(1)):
            add(ex, loc, ("point", [int(x) for x in num.split(".")]), joined, m, ext or num in of_index)
    for m in REF_SECTION.finditer(joined):
        add(ex, loc, ("point", [int(x) for x in m.group(1).split(".")]), joined, m,
            external(joined[m.end():]))
    for m in REF_APPENDIX.finditer(joined):
        add(ex, loc, ("appendix", m.group(1)), joined, m, external(joined[m.end():]))
    for m in REF_INDEX.finditer(joined):
        ext = external(joined[m.end():])
        for label in re.findall(r"\[([A-Z0-9.]+)\]", m.group(1)):
            add(ex, loc, ("index", label), joined, m, ext)
    if loc[0] in ("article", "lettered"):
        for m in REF_PARAGRAPH.finditer(joined):
            if any(a <= m.start() < b for a, b in chains):
                continue  # "Article 4, paragraph 3, ...": read with that article above
            if ARTICLE_BEFORE.search(joined[max(0, m.start() - 30):m.start()]):
                continue  # "Article 10, paragraphs 2 and 3, ...": part of that reference
            after = joined[m.end():]
            of_article = re.match(r"^\s*of Article (\d+)([a-z]?)\b", after)
            if of_article:
                art, letter = int(of_article.group(1)), of_article.group(2)
            else:
                art, letter = loc[1], (loc[2] if loc[0] == "lettered" else "")
            ext = external(after[of_article.end():] if of_article else after)
            for num in re.findall(r"(?<!\()\b\d+\b(?!\))", m.group(1)):
                add(ex, loc, article_target(art, letter, int(num)), joined, m, ext)


# Layout checks, with the same definitions as LeanTsiRailways.Core.Document.

def resolves(ex: Extraction, target: tuple) -> bool:
    kind = target[0]
    if kind == "article":
        return any(a.no == target[1] and not a.letter for a in ex.articles)
    if kind == "paragraph":
        return any(a.no == target[1] and not a.letter and target[2] in a.paragraphs for a in ex.articles)
    if kind == "lettered":
        return any(a.no == target[1] and a.letter == target[2] for a in ex.articles)
    if kind == "lparagraph":
        return any(a.no == target[1] and a.letter == target[2] and target[3] in a.paragraphs
                   for a in ex.articles)
    if kind == "point":
        return target[1] in [p.no for p in ex.points]
    if kind == "appendix":
        return target[1] in [a.label for a in ex.appendices]
    return target[1] in ex.indexes


def dangling(ex: Extraction) -> list[Ref]:
    return [r for r in ex.refs if not resolves(ex, r.target)]


def point_nos(ex: Extraction) -> list[list[int]]:
    return [p.no for p in ex.points]


def orphans(ex: Extraction) -> list[list[int]]:
    ps = point_nos(ex)
    return [p for p in ps if len(p) > 1 and p[:-1] not in ps]


def sibling_gaps(ex: Extraction) -> list[list[int]]:
    ps = point_nos(ex)
    return [p for p in ps if p[-1] >= 2 and p[:-1] + [p[-1] - 1] not in ps]


def duplicates(ex: Extraction) -> list[list[int]]:
    ps = point_nos(ex)
    out: list[list[int]] = []
    for p in ps:
        if ps.count(p) > 1 and p not in out:
            out.append(p)
    return out


def articles_consecutive(ex: Extraction) -> bool:
    """The articles without a letter are numbered 1, 2, ..., n (inserted articles, "Article 2a",
    are left out)."""
    nos = [a.no for a in ex.articles if not a.letter]
    return nos == list(range(1, len(nos) + 1))


def paragraph_gaps(ex: Extraction) -> list[tuple[int, str]]:
    return [(a.no, a.letter) for a in ex.articles
            if a.paragraphs and a.paragraphs != list(range(1, len(a.paragraphs) + 1))]


def body_entries(ex: Extraction) -> list[TocEntry]:
    return ([TocEntry(".".join(map(str, p.no)), p.heading, p.page) for p in ex.points]
            + [TocEntry(a.label, a.heading, a.page) for a in ex.appendices])


def toc_missing(ex: Extraction) -> list[str]:
    if not ex.toc:
        return []
    labels = [e.label for e in ex.toc]
    return [b.label for b in body_entries(ex) if b.label not in labels]


def toc_extra(ex: Extraction) -> list[str]:
    labels = [b.label for b in body_entries(ex)]
    return [e.label for e in ex.toc if e.label not in labels]


def toc_heading_mismatches(ex: Extraction) -> list[str]:
    body = body_entries(ex)
    return [e.label for e in ex.toc
            if any(b.label == e.label and not headings_agree(b.heading, e.heading) for b in body)]


def toc_page_mismatches(ex: Extraction) -> list[str]:
    body = body_entries(ex)
    return [e.label for e in ex.toc
            if e.page != 0 and any(b.label == e.label and b.page != e.page for b in body)]


# Lean output.

def lean_str(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n") + '"'


def lean_list(items: list[str], indent: str = "  ") -> str:
    if not items:
        return "[]"
    return "[\n" + ",\n".join(indent + x for x in items) + "]"


def lean_pno(p: list[int]) -> str:
    return "[" + ", ".join(str(x) for x in p) + "]"


def lean_loc(loc: tuple) -> str:
    kind = loc[0]
    if kind == "preamble":
        return ".preamble"
    if kind == "article":
        return f".article {loc[1]}"
    if kind == "paragraph":
        return f".paragraph {loc[1]} {loc[2]}"
    if kind == "lettered":
        return f".lettered {loc[1]} {lean_str(loc[2])}"
    if kind == "lparagraph":
        return f".letteredParagraph {loc[1]} {lean_str(loc[2])} {loc[3]}"
    if kind == "point":
        return f".point {lean_pno(loc[1])}"
    if kind == "index":
        return f".index {lean_str(loc[1])}"
    return f".appendix {lean_str(loc[1])}"


def lean_ref(r: Ref) -> str:
    return f"⟨{lean_loc(r.src)}, {lean_loc(r.target)}⟩"


def lean_strs(xs: list[str]) -> str:
    return lean_list([lean_str(x) for x in xs], "    ")


def lean_pages(xs: list[tuple[int, str]]) -> str:
    return lean_list([f"({p}, {lean_str(t)})" for p, t in xs])


def struck_part(ex: Extraction) -> str:
    if ex.deleted is None:
        return ""
    return f"""
/-- The passages struck through in the PDF (deletions), as (page, words): left out of the text
    above. -/
def deleted : List (Nat × String) := {lean_pages(ex.deleted)}

/-- List numbers whose item is struck through but which are not struck themselves, as
    (page, number): left out of the text above with their item. -/
def numbersLeft : List (Nat × String) := {lean_pages(ex.numbers_left or [])}
"""


def to_lean(ex: Extraction, namespace: str, title: str) -> str:
    arts = [f"⟨{a.no}, {lean_str(a.heading)}, {lean_pno(a.paragraphs)}, {lean_str(a.letter)}⟩" for a in ex.articles]
    pts = [f"⟨{lean_pno(p.no)}, {lean_str(p.heading)}, {p.page}⟩" for p in ex.points]
    apps = [f"⟨{lean_str(a.label)}, {lean_str(a.heading)}, {a.page}⟩" for a in ex.appendices]
    toc = [f"⟨{lean_str(e.label)}, {lean_str(e.heading)}, {e.page}⟩" for e in ex.toc]
    return f"""import LeanTsiRailways.Core.Document

/-!
  # {title}: layout

  Generated by `tools/oj_extract.py` from `{ex.source}`
  (SHA-256 of the text read: `{ex.sha256}`).
  Do not edit by hand: rerun the tool.

  {len(ex.articles)} articles, {len(ex.points)} Annex points, {len(ex.appendices)} appendices and parts,
  {len(ex.indexes)} indexes of referenced documents, {len(ex.toc)} table-of-contents entries,
  {len(ex.refs)} references inside the act ({len(ex.external_refs)} references into other acts are left out).
  The theorems at the end state what the layout checks find.  The script computed them and Lean
  recomputes them, so the two must agree for the module to build.
-/

namespace {namespace}

open LeanTsiRailways.Core

def articles : List Article := {lean_list(arts)}

def points : List Point := {lean_list(pts)}

def appendices : List Appendix := {lean_list(apps)}

def indexes : List String := {lean_list([lean_str(x) for x in ex.indexes])}

def toc : List TocEntry := {lean_list(toc)}

def refs : List CrossRef := {lean_list([lean_ref(r) for r in ex.refs])}

def text : ActText := ⟨articles, points, appendices, indexes, toc, refs⟩
{struck_part(ex)}
/-- Articles are numbered consecutively from 1. -/
theorem articles_consecutive : text.articlesConsecutive = {str(articles_consecutive(ex)).lower()} := by
  decide +kernel

/-- Articles whose paragraphs are not numbered 1, 2, ..., n. -/
theorem paragraph_gaps : text.paragraphGaps = {lean_list([f"({n}, {lean_str(s)})" for n, s in paragraph_gaps(ex)], "    ")} := by
  decide +kernel

/-- References inside the act whose target is not in the act. -/
theorem dangling_refs : text.dangling = {lean_list([lean_ref(r) for r in dangling(ex)], "    ")} := by
  decide +kernel

/-- Points printed without their parent point. -/
theorem orphan_points : text.orphans = {lean_list([lean_pno(p) for p in orphans(ex)], "    ")} := by
  decide +kernel

/-- Points printed without the point before them at the same level. -/
theorem numbering_gaps : text.siblingGaps = {lean_list([lean_pno(p) for p in sibling_gaps(ex)], "    ")} := by
  decide +kernel

/-- Point numbers printed more than once. -/
theorem duplicate_points : text.duplicatePoints = {lean_list([lean_pno(p) for p in duplicates(ex)], "    ")} := by
  decide +kernel

/-- Headings of the body that the table of contents does not list. -/
theorem toc_missing : text.tocMissing = {lean_strs(toc_missing(ex))} := by
  decide +kernel

/-- Entries of the table of contents that the body does not print. -/
theorem toc_extra : text.tocExtra = {lean_strs(toc_extra(ex))} := by
  decide +kernel

/-- Entries of the table of contents whose heading differs from the body heading. -/
theorem toc_heading_mismatches : text.tocHeadingMismatches = {lean_strs(toc_heading_mismatches(ex))} := by
  decide +kernel

/-- Entries of the table of contents whose page is not the page of the body heading. -/
theorem toc_page_mismatches : text.tocPageMismatches = {lean_strs(toc_page_mismatches(ex))} := by
  decide +kernel

end {namespace}
"""


def to_json(ex: Extraction) -> dict:
    d = asdict(ex)
    d["checks"] = {
        "articles_consecutive": articles_consecutive(ex),
        "paragraph_gaps": paragraph_gaps(ex),
        "dangling": [asdict(r) for r in dangling(ex)],
        "orphans": orphans(ex),
        "sibling_gaps": sibling_gaps(ex),
        "duplicates": duplicates(ex),
        "toc_missing": toc_missing(ex),
        "toc_extra": toc_extra(ex),
        "toc_heading_mismatches": toc_heading_mismatches(ex),
        "toc_page_mismatches": toc_page_mismatches(ex),
    }
    return d


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("input", type=Path, help="PDF of the act, or its text")
    ap.add_argument("--namespace", required=True, help="Lean namespace of the generated module")
    ap.add_argument("--title", default="Act", help="Short title used in the module comment")
    ap.add_argument("--source-name", help="Name of the source recorded in the module "
                    "(default: the input file name)")
    ap.add_argument("--lean", type=Path, help="Write the Lean module here")
    ap.add_argument("--json", type=Path, help="Write the JSON report here")
    ap.add_argument("--drop-struck", action="store_true",
                    help="Leave out the words struck through in the PDF (a draft's deletions)")
    ap.add_argument("--replaced-annex", metavar="LABEL",
                    help="Read only the Annex LABEL (I, II, ...) that an amending act puts in place "
                         "of the Annex of the act it amends")
    ap.add_argument("--consolidated", action="store_true",
                    help="The text is a consolidated version: leave out its cover page, running "
                         "headers and the marks of the acts that wrote each passage")
    ap.add_argument("--omit-table", metavar="CAPTION",
                    help="Leave out of the layout the table of the Annex with this caption "
                         "(\"Table 1\"), from the caption to the next numbered point")
    args = ap.parse_args(argv)
    if sum(map(bool, (args.replaced_annex, args.drop_struck, args.consolidated))) > 1:
        ap.error("--replaced-annex, --drop-struck and --consolidated cannot be combined")

    if args.drop_struck:
        if args.input.suffix.lower() != ".pdf":
            ap.error("--drop-struck needs a PDF")
        sys.path.insert(0, str(Path(__file__).resolve().parent))
        import pdf_struck
        text, deleted, left = pdf_struck.clean_layout(args.input)
        ex = extract(text, args.source_name or args.input.name, omit_table=args.omit_table)
        ex.deleted, ex.numbers_left = deleted, left
    elif args.replaced_annex:
        text = replaced_annex(read_text(args.input), args.replaced_annex)
        ex = extract(text, args.source_name or args.input.name, replaced=True, omit_table=args.omit_table)
    else:
        text = read_text(args.input)
        ex = extract(consolidated(text) if args.consolidated else text,
                     args.source_name or args.input.name, omit_table=args.omit_table)
    if args.lean:
        args.lean.parent.mkdir(parents=True, exist_ok=True)
        args.lean.write_text(to_lean(ex, args.namespace, args.title), encoding="utf-8")
    if args.json:
        args.json.parent.mkdir(parents=True, exist_ok=True)
        args.json.write_text(json.dumps(to_json(ex), indent=2, ensure_ascii=False) + "\n",
                             encoding="utf-8")
    c = to_json(ex)["checks"]
    print(f"{len(ex.articles)} articles, {len(ex.points)} points, {len(ex.appendices)} appendices, "
          f"{len(ex.indexes)} indexes, {len(ex.toc)} toc entries, "
          f"{len(ex.refs)} internal and {len(ex.external_refs)} external references, "
          f"{len(ex.rejected)} rejected; {len(c['dangling'])} dangling, {len(c['orphans'])} orphans, "
          f"{len(c['sibling_gaps'])} gaps, {len(c['duplicates'])} duplicates, "
          f"paragraph gaps {c['paragraph_gaps']}, toc missing {len(c['toc_missing'])}, "
          f"extra {len(c['toc_extra'])}, heading {len(c['toc_heading_mismatches'])}, "
          f"page {len(c['toc_page_mismatches'])}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
