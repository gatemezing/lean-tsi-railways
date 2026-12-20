#!/usr/bin/env python3
"""Extract the layout of an act published in the Official Journal of the European Union.

Reads the text of the act (a PDF, converted with ``pdftotext``, or a plain-text file) and finds:

* the articles of the enacting terms (``Article 5`` followed by its heading);
* the numbered points of the Annex (``4.2.1. Heading``);
* the appendices (``Appendix A``);
* the cross-references inside the act (``point 4.2.1``, ``Article 5(2)``, ``Appendix A``).
  A reference followed by "of Regulation ...", "of Directive ...", "of EN ..." and similar is a
  reference into another act and is listed separately.

Writes a JSON report (``--json``) and a Lean module (``--lean``) for
``LeanTsiRailways.Core.Document``.  The Lean module states, as theorems, what this script finds
with the layout checks (dangling references, orphan points, gaps, duplicates).  Lean
recomputes them when the module is built, so the build fails if this script and the Lean
definitions disagree.

The extraction is heuristic.  Lines that look like Annex headings but were rejected (numbered
lower than the point before them, too long, a single-level number not in capitals) are listed
under ``rejected`` in the JSON report, for a reader to check against the text.  A number equal to
the one before it is kept, so that a point printed twice is reported as a duplicate.

Acts with several annexes (ANNEX I, ANNEX II, ...) have their points pooled, as if there were one
Annex; references to "point 2.1 of Annex II" are then resolved against the pool.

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

# Running headers and footers of the act-by-act Official Journal (L series).
NOISE = [re.compile(p) for p in (
    r"^EN$",
    r"^OJ L, \d{1,2}\.\d{1,2}\.\d{4}$",
    r"^ELI: \S+$",
    r"^\d+/\d+$",
    r"^Official Journal$",
    r"^of the European Union$",
    r"^L series$",
)]

ARTICLE = re.compile(r"^Article (\d+)$")
ANNEX = re.compile(r"^ANNEX(?: [IVX]+)?$")
POINT = re.compile(r"^(\d+(?:\.\d+)*)\.(?:\s+(.*))?$")
APPENDIX = re.compile(r"^Appendix ([A-Z]{1,2}|[IVX]+|\d+)\b\s*[-–—:]?\s*(.*)$")

# A line that ends where a reference continues on the next line.
WRAPPED_REF = re.compile(r"(?:\b[Pp]oints?|\bArticles?|\bAppendix|\band|\bor|\bto|,)$")
# Lines that open a new structural unit.
STRUCTURAL = re.compile(r"^(?:Article \d+$|ANNEX\b|Appendix\s|\d+(?:\.\d+)*\.(?:\s|$))")

NUM = r"\d+(?:\.\d+)+"
REF_POINT = re.compile(r"\b[Pp]oints?\s+(" + NUM + r"(?:\s*(?:,|and|or|to)\s*" + NUM + r")*)")
REF_ARTICLE = re.compile(
    r"\bArticles?\s+(\d+(?:\(\d+\))?(?:\s*(?:,|and|or|to)\s*\d+(?:\(\d+\))?)*)")
REF_APPENDIX = re.compile(r"\bAppendix\s+([A-Z]{1,2}|[IVX]+|\d+)\b")
# What follows a reference into another act.
EXTERNAL = re.compile(
    r"^\s*(?:\([0-9a-z]+\)\s*)*(?:of|in|to)\s+(?:the\s+)?"
    r"(?:Annex\s+(?:[IVX]+\s+)?(?:to|of)\s+)?"
    r"(?:Commission\s+|Council\s+|European\s+Parliament\s+)?"
    r"(?:Implementing\s+|Delegated\s+)?"
    r"(?:Regulation|Directive|Decision|EN\b|ISO\b|IEC\b|UIC\b|that\b|those\b|"
    r"[A-Z&]{2,}\s+TSI|TSI\s+[A-Z&]{2,})")


@dataclass
class Article:
    no: int
    heading: str


@dataclass
class Point:
    no: list[int]
    heading: str


@dataclass
class Ref:
    src: tuple  # ("preamble",) | ("article", n) | ("point", [..]) | ("appendix", "A")
    target: tuple  # ("article", n) | ("point", [..]) | ("appendix", "A")
    text: str


@dataclass
class Extraction:
    source: str
    sha256: str
    articles: list[Article] = field(default_factory=list)
    points: list[Point] = field(default_factory=list)
    appendices: list[str] = field(default_factory=list)
    refs: list[Ref] = field(default_factory=list)
    external_refs: list[Ref] = field(default_factory=list)
    rejected: list[str] = field(default_factory=list)


def read_text(path: Path) -> str:
    if path.suffix.lower() == ".pdf":
        out = subprocess.run(["pdftotext", "-enc", "UTF-8", str(path), "-"],
                             check=True, capture_output=True)
        return out.stdout.decode("utf-8")
    return path.read_text(encoding="utf-8")


def clean_lines(text: str) -> list[str]:
    lines = []
    for raw in text.splitlines():
        line = " ".join(raw.replace("\u00a0", " ").split())
        if line and not any(p.match(line) for p in NOISE):
            lines.append(line)
    return lines


def is_heading(no: list[int], heading: str) -> bool:
    if not heading or len(heading) > 150 or heading[-1] in ".;,:":
        return False
    if len(no) == 1:
        letters = [c for c in heading if c.isalpha()]
        return bool(letters) and all(c.isupper() for c in letters)
    return True


def split_numbers(s: str, pattern: str) -> list[str]:
    return re.findall(pattern, s)


def extract(text: str, source: str) -> Extraction:
    ex = Extraction(source=source, sha256=hashlib.sha256(text.encode("utf-8")).hexdigest())
    lines = clean_lines(text)
    sections: list[tuple[tuple, list[str]]] = [(("preamble",), [])]
    in_annex = False
    last_point: list[int] | None = None
    i = 0
    while i < len(lines):
        line = lines[i]
        m = ARTICLE.match(line)
        if m and not in_annex:
            nxt = lines[i + 1] if i + 1 < len(lines) else ""
            # Article headings are short and carry no final full stop; otherwise the article
            # has no heading and the next line is its first sentence.
            has_heading = bool(nxt) and len(nxt) <= 150 and nxt[-1] not in ".;:," \
                and not ARTICLE.match(nxt)
            ex.articles.append(Article(int(m.group(1)), nxt if has_heading else ""))
            sections.append((("article", int(m.group(1))), []))
            i += 2 if has_heading else 1
            continue
        if ANNEX.match(line):
            in_annex = True
            i += 1
            continue
        m = APPENDIX.match(line) if in_annex else None
        # A heading line ("Appendix A", "Appendix A — Messages"), not a sentence or a wrapped
        # line that starts with "Appendix A sets out ..." or "Appendix A of this Annex".
        if m and not re.match(r"^[a-z(]", m.group(2)):
            if m.group(1) not in ex.appendices:
                ex.appendices.append(m.group(1))
            sections.append((("appendix", m.group(1)), []))
            i += 1
            continue
        m = POINT.match(line) if in_annex else None
        if m:
            no = [int(x) for x in m.group(1).split(".")]
            heading = (m.group(2) or "").strip()
            consumed = 1
            # A number alone on its line is a heading whose text is on the next line, unless
            # it is the end of a reference wrapped onto a new line ("... in point" / "2.2.")
            # or the next line is itself a heading.
            wrapped = i > 0 and WRAPPED_REF.search(lines[i - 1]) is not None
            if not heading and not wrapped and i + 1 < len(lines) \
                    and not STRUCTURAL.match(lines[i + 1]):
                heading, consumed = lines[i + 1], 2
            if is_heading(no, heading) and (last_point is None or no >= last_point):
                ex.points.append(Point(no, heading))
                last_point = no
                sections.append((("point", no), []))
                i += consumed
                continue
            if not wrapped and (is_heading(no, heading) or len(no) > 1):
                ex.rejected.append(line if consumed == 1 else f"{line} {heading}")
        sections[-1][1].append(line)
        i += 1

    for loc, body in sections:
        joined = " ".join(body)
        for m in REF_POINT.finditer(joined):
            for num in split_numbers(m.group(1), NUM):
                add_ref(ex, loc, ("point", [int(x) for x in num.split(".")]), joined, m)
        for m in REF_ARTICLE.finditer(joined):
            for num in split_numbers(m.group(1), r"\d+(?:\(\d+\))?"):
                add_ref(ex, loc, ("article", int(num.split("(")[0])), joined, m)
        for m in REF_APPENDIX.finditer(joined):
            add_ref(ex, loc, ("appendix", m.group(1)), joined, m)
    return ex


def add_ref(ex: Extraction, loc: tuple, target: tuple, joined: str, m: re.Match) -> None:
    after = joined[m.end(): m.end() + 120]
    ref = Ref(loc, target, joined[max(0, m.start() - 40): m.end() + 40])
    (ex.external_refs if EXTERNAL.match(after) else ex.refs).append(ref)


# Layout checks, with the same definitions as LeanTsiRailways.Core.Document.

def resolves(ex: Extraction, target: tuple) -> bool:
    kind, val = target
    if kind == "article":
        return val in [a.no for a in ex.articles]
    if kind == "point":
        return val in [p.no for p in ex.points]
    return val in ex.appendices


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
    return [a.no for a in ex.articles] == list(range(1, len(ex.articles) + 1))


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
    if kind == "point":
        return f".point {lean_pno(loc[1])}"
    return f".appendix {lean_str(loc[1])}"


def lean_ref(r: Ref) -> str:
    return f"⟨{lean_loc(r.src)}, {lean_loc(r.target)}⟩"


def to_lean(ex: Extraction, namespace: str, title: str) -> str:
    arts = [f"⟨{a.no}, {lean_str(a.heading)}⟩" for a in ex.articles]
    pts = [f"⟨{lean_pno(p.no)}, {lean_str(p.heading)}⟩" for p in ex.points]
    apps = [lean_str(a) for a in ex.appendices]
    refs = [lean_ref(r) for r in ex.refs]
    return f"""import LeanTsiRailways.Core.Document

/-!
  # {title}: layout

  Generated by `tools/oj_extract.py` from `{ex.source}`
  (SHA-256 of the text read: `{ex.sha256}`).  Do not edit by hand: rerun the tool.

  {len(ex.articles)} articles, {len(ex.points)} Annex points, {len(ex.appendices)} appendices,
  {len(ex.refs)} references inside the act ({len(ex.external_refs)} references into other acts
  are left out).  The theorems at the end state what the layout checks find.  The script computed
  them and Lean recomputes them, so the two must agree for the module to build.
-/

namespace {namespace}

open LeanTsiRailways.Core

def articles : List Article := {lean_list(arts)}

def points : List Point := {lean_list(pts)}

def appendices : List String := {lean_list(apps)}

def refs : List CrossRef := {lean_list(refs)}

def text : ActText := ⟨articles, points, appendices, refs⟩

/-- Articles are numbered consecutively from 1. -/
theorem articles_consecutive : text.articlesConsecutive = {str(articles_consecutive(ex)).lower()} := by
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

end {namespace}
"""


def to_json(ex: Extraction) -> dict:
    d = asdict(ex)
    d["checks"] = {
        "articles_consecutive": articles_consecutive(ex),
        "dangling": [asdict(r) for r in dangling(ex)],
        "orphans": orphans(ex),
        "sibling_gaps": sibling_gaps(ex),
        "duplicates": duplicates(ex),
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
    args = ap.parse_args(argv)

    ex = extract(read_text(args.input), args.source_name or args.input.name)
    if args.lean:
        args.lean.parent.mkdir(parents=True, exist_ok=True)
        args.lean.write_text(to_lean(ex, args.namespace, args.title), encoding="utf-8")
    if args.json:
        args.json.parent.mkdir(parents=True, exist_ok=True)
        args.json.write_text(json.dumps(to_json(ex), indent=2, ensure_ascii=False) + "\n",
                             encoding="utf-8")
    summary = to_json(ex)["checks"]
    print(f"{len(ex.articles)} articles, {len(ex.points)} points, {len(ex.appendices)} appendices, "
          f"{len(ex.refs)} internal and {len(ex.external_refs)} external references, "
          f"{len(ex.rejected)} rejected heading candidates; "
          f"{len(summary['dangling'])} dangling, {len(summary['orphans'])} orphans, "
          f"{len(summary['sibling_gaps'])} gaps, {len(summary['duplicates'])} duplicates",
          file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
