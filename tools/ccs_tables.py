#!/usr/bin/env python3
"""Read the tables of Appendix A of the CCS TSI's Annex I, as an amending act puts it in place.

Usage:
    tools/ccs_tables.py sources/OJ_L_202600693_EN_TXT.pdf --annex I \\
        --namespace LeanTsiRailways.Specs.Ccs.Tables --lean LeanTsiRailways/Specs/Ccs/Tables.lean

Appendix A links the basic parameters of Chapter 4 to the specifications they make mandatory, in
two steps: a row of Table A 1 ("4.2.4 l") lists index numbers of Table A 2 ("93, 94, 95, 99"),
and a row of Table A 2 gives the specification at that index ("SUBSET-026", "4.0.0"), or says it
is "Intentionally deleted" or "Reserved".  The text cites the rows of Table A 1 ("Appendix A,
Table A 1, 4.2.4 l") and, here and there, indexes of Table A 2 ("Appendix A, Table A 2,
index 27").  This tool reads, as Lean data:

* the rows of Table A 1: the point and letter, and the indexes listed, or that the row is
  "Intentionally deleted";
* the rows of Table A 2: the index, the reference, the version as printed on the row's first
  line, and whether the row is a specification, "Reserved" or "Intentionally deleted";
* the rows of Tables A 3 and A 4 (standards): number, reference, version;
* every citation of a row of Table A 1 in the Annex, with its page and the words read;
* every citation of indexes of Table A 2 outside Table A 2, with its page and the words read.

The checks are made in Lean (`LeanTsiRailways.Specs.Ccs`), not here.  Tables are read from
`pdftotext -layout`; a cell wrapped onto later lines keeps only its first line.
"""

from __future__ import annotations

import argparse
import hashlib
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import oj_extract as oj  # noqa: E402

A1_ROW = re.compile(r"^(\d+(?:\.\d+)+) ([a-z]) (\S.*)$")
A2_ROW = re.compile(r"^(\s{2,12})(\d{1,3}[a-z]?)(\s{2,})(\S.*)$")
STD_ROW = re.compile(r"^(\s{2,12})(A\d+)(\s{2,})(\S.*)$")
A2_HEADER = ("Reference", "Name of Specification", "Version", "Notes")
STD_HEADER = ("Reference", "Document name and comments", "Version", "Note")
# An index: a number, and a letter that touches it or follows one space ("37 b"), but is not the
# start of a word or of a version ("85 v1.1.0").
LABEL = r"\d{1,3}(?:\s?[a-z](?![a-z0-9.]))?"
INDEX_CITATION = re.compile(r"\b[Ii]ndex(?:es)?\s+(" + LABEL + r"(?:\s*(?:,|and|or)\s*" + LABEL + r")*)")
ROW_CITATION = re.compile(r"\bTable A\s?\.?\s?1,\s*((?:\d+(?:\.\d+)+\s+[a-z]\b(?:\s*(?:,|and|or)\s*)?)+)")
ROW_IN_CITATION = re.compile(r"(\d+(?:\.\d+)+)\s+([a-z])\b")


@dataclass
class A1Row:
    point: list[int]
    letter: str
    indexes: list[tuple[str, str]] | None  # (label, qualifier such as "point 3.1"); None: deleted
    page: int
    words: str


@dataclass
class A2Row:
    index: str
    reference: str
    version: str
    status: str  # "spec" | "reserved" | "deleted"
    page: int
    words: str


@dataclass
class Standard:
    table: str
    no: str
    reference: str
    version: str
    page: int


@dataclass
class Tables:
    source: str
    sha256: str
    a1: list[A1Row] = field(default_factory=list)
    a2: list[A2Row] = field(default_factory=list)
    standards: list[Standard] = field(default_factory=list)
    row_citations: list[tuple[int, list[int], str, str]] = field(default_factory=list)
    index_citations: list[tuple[int, list[str], str]] = field(default_factory=list)


def label(s: str) -> str:
    return s.replace(" ", "")


def parse_indexes(cell: str) -> list[tuple[str, str]] | None:
    if cell.startswith("Intentionally deleted"):
        return None
    out = []
    for part in re.split(r",\s*", cell):
        m = re.match(r"^(\d{1,3}\s?[a-z]?)(?:\s*\((.*)\))?$", part.strip())
        if not m:
            raise ValueError(f"Table A 1: cannot read {part!r} in {cell!r}")
        out.append((label(m.group(1)), m.group(2) or ""))
    return out


def cells(raw: str, header: dict[str, int]) -> dict[str, str]:
    """The cells of a row, by the header column nearest to where each run of words starts."""
    out: dict[str, str] = {}
    for m in re.finditer(r"\S+(?: \S+)*", raw):
        col = min(header, key=lambda h: abs(header[h] - m.start()))
        out[col] = (out.get(col, "") + " " + m.group(0)).strip()
    return out


def header_cols(raw: str, names: tuple[str, ...]) -> dict[str, int] | None:
    if not all(n in raw for n in names):
        return None
    return {n: raw.index(n) for n in names}


def read(text: str, source: str) -> Tables:
    t = Tables(source=source, sha256=hashlib.sha256(text.encode("utf-8")).hexdigest())
    lines = oj.clean_lines(text)

    def find(pred, start: int = 0) -> int:
        for k in range(start, len(lines)):
            if pred(lines[k][1]):
                return k
        raise ValueError("table not found")

    app_a = find(lambda s: oj.clean_heading(s) == "Appendix A")
    t1 = find(lambda s: s == "Table A 1", app_a)
    t2 = find(lambda s: s == "Table A 2", t1)
    t3 = find(lambda s: s == "Table A 3", t2)
    t4 = find(lambda s: s == "Table A 4", t3)
    app_b = find(lambda s: oj.clean_heading(s) == "Appendix B", t4)

    for page, line, _ in lines[t1:t2]:
        m = A1_ROW.match(line)
        if m:
            t.a1.append(A1Row([int(x) for x in m.group(1).split(".")], m.group(2),
                              parse_indexes(m.group(3)), page, line))

    header: dict[str, int] | None = None
    for page, line, raw in lines[t2:t3]:
        header = header_cols(raw, A2_HEADER) or header
        m = A2_ROW.match(raw)
        if m and header:
            c = cells(" " * m.end(3) + raw[m.end(3):], header)  # the label blanked
            rest = oj.collapse(m.group(4))
            status = ("deleted" if rest.startswith("Intentionally deleted")
                      else "reserved" if rest.startswith("Reserved") else "spec")
            t.a2.append(A2Row(m.group(2), "" if status == "deleted" else c.get("Reference", ""),
                              c.get("Version", "") if status == "spec" else "", status, page, line))

    for name, (a, b) in (("A 3", (t3, t4)), ("A 4", (t4, app_b))):
        header = None
        for page, line, raw in lines[a:b]:
            header = header_cols(raw, STD_HEADER) or header
            m = STD_ROW.match(raw)
            if m and header:
                c = cells(" " * m.end(3) + raw[m.end(3):], header)
                t.standards.append(Standard(name, m.group(2), c.get("Reference", ""),
                                            c.get("Version", ""), page))

    # Citations, in the text joined line by line; each is given the page its words start on.
    joined, starts = "", []
    for page, line, _ in lines:
        starts.append((len(joined), page))
        joined += line + " "

    def page_at(pos: int) -> int:
        p = starts[0][1]
        for off, pg in starts:
            if off > pos:
                break
            p = pg
        return p

    t2_from, t2_to = starts[t2][0], starts[t3][0]
    for m in ROW_CITATION.finditer(joined):
        for no, letter in ROW_IN_CITATION.findall(m.group(1)):
            t.row_citations.append((page_at(m.start()), [int(x) for x in no.split(".")], letter,
                                    joined[m.start():m.end()].strip()))
    for m in INDEX_CITATION.finditer(joined):
        if t2_from <= m.start() < t2_to:
            continue  # Table A 2 itself, and its notes
        labels = [label(x) for x in re.findall(LABEL, m.group(1))]
        t.index_citations.append((page_at(m.start()), labels, joined[m.start():m.end()].strip()))
    return t


def to_lean(t: Tables, namespace: str) -> str:
    pno = oj.lean_pno
    s = oj.lean_str

    def idx(r: A1Row) -> str:
        if r.indexes is None:
            return "none"
        return "some [" + ", ".join(f"({s(a)}, {s(q)})" for a, q in r.indexes) + "]"

    a1 = [f"⟨{pno(r.point)}, {s(r.letter)}, {idx(r)}, {r.page}⟩" for r in t.a1]
    a2 = [f"⟨{s(r.index)}, {s(r.reference)}, {s(r.version)}, .{r.status}, {r.page}⟩" for r in t.a2]
    st = [f"⟨{s(x.table)}, {s(x.no)}, {s(x.reference)}, {s(x.version)}, {x.page}⟩" for x in t.standards]
    rc = [f"⟨{p}, {pno(no)}, {s(letter)}, {s(w)}⟩" for p, no, letter, w in t.row_citations]
    ic = [f"⟨{p}, [{', '.join(s(x) for x in labels)}], {s(w)}⟩" for p, labels, w in t.index_citations]
    return f"""import LeanTsiRailways.Specs.Ccs.Base

/-!
  # CCS TSI, Annex I, Appendix A: the tables

  Generated by `tools/ccs_tables.py` from `{t.source}`
  (SHA-256 of the text read: `{t.sha256}`).
  Do not edit by hand: rerun the tool.

  {len(t.a1)} rows of Table A 1, {len(t.a2)} rows of Table A 2, {len(t.standards)} standards (Tables A 3
  and A 4), {len(t.row_citations)} citations of rows of Table A 1 and {len(t.index_citations)} citations of
  indexes of Table A 2 in the rest of the Annex.  The checks are in `LeanTsiRailways.Specs.Ccs`.
-/

namespace {namespace}

open LeanTsiRailways.Core LeanTsiRailways.Specs.Ccs

def tableA1 : List A1Row := {oj.lean_list(a1)}

def tableA2 : List A2Row := {oj.lean_list(a2)}

def standards : List Standard := {oj.lean_list(st)}

def rowCitations : List RowCitation := {oj.lean_list(rc)}

def indexCitations : List IndexCitation := {oj.lean_list(ic)}

end {namespace}
"""


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("input", type=Path, help="PDF of the amending act, or its layout text")
    ap.add_argument("--annex", default="I", help="The Annex the act puts in place (default: I)")
    ap.add_argument("--namespace", required=True, help="Lean namespace of the generated module")
    ap.add_argument("--source-name", help="Name of the source recorded in the module")
    ap.add_argument("--lean", type=Path, help="Write the Lean module here")
    args = ap.parse_args(argv)
    text = oj.replaced_annex(oj.read_text(args.input), args.annex)
    t = read(text, args.source_name or args.input.name)
    if args.lean:
        args.lean.parent.mkdir(parents=True, exist_ok=True)
        args.lean.write_text(to_lean(t, args.namespace), encoding="utf-8")
    print(f"{len(t.a1)} rows of Table A 1, {len(t.a2)} of Table A 2, {len(t.standards)} standards, "
          f"{len(t.row_citations)} row citations, {len(t.index_citations)} index citations",
          file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
