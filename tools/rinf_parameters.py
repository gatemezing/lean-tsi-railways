#!/usr/bin/env python3
"""Read the parameters the register of infrastructure (RINF) defines, and write them as a Lean module.

The Annex to Implementing Regulation (EU) 2019/777 defines the parameters of the register in
Table 1, whose first column is the parameter's number ("1.1.1.3.14.3"), followed by its title,
its definition and the deadline to provide it; Appendix A lists the technical documents and
standards that the parameters refer to.  From the text ``pdftotext -layout`` gives of the act
(here its consolidated version), this tool reads:

* ``parameters``: every line that opens, at the left margin of the page (indent of at most 12
  columns), with a number of three or more parts starting with 1: the rows of the tables of
  parameters, group headings included ("1.1.1.3.5 Train protection legacy systems").  A number
  deeper in a line (a table cell that refers to a parameter) or a date ("1.1.2025") is not a row.
  This is the reading the OPE TSI's checks use.
* ``rows``: the rows of Table 1, from its caption to the next numbered point of the Annex, with
  their cells.  The columns are found on each page from the rows whose first line has all four
  cells (their most common starts), and each run of words is given to the column it starts in.
  For each row, the indexes of Appendix A its cells cite ("Appendix A-1, index [E] and index
  [F]") and what of the CCS TSI they cite ("TSI CCS point 6.1.1.2 and Appendix G", "Article 13
  of TSI CCS"), in the order printed.
* ``appendixA``: the entries of Appendix A ("[C.1] ETCS M_version"): the label, its part ("A-1"
  technical documents, "A-2" standards), the words of the
  column "Characteristics to be assessed", the RINF parameters cited in the column "RINF point",
  and the index of the CCS TSI's Appendix A an entry names ("TSI CCS, Appendix A, index [4]").

The checks are made in Lean (``LeanTsiRailways.Related.Rinf``), not here.  The cleaning of the
consolidated version (its running headers and the marks of the acts that wrote each passage) is
``oj_extract.consolidated``.  ``scripts/check.sh`` regenerates the module from the PDF and compares
it with the committed one.
"""

from __future__ import annotations

import argparse
import collections
import hashlib
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import oj_extract as oj  # noqa: E402

ROW = re.compile(r"^( *)(1\.\d+(?:\.\d+)+)(?:\s+\S.*)?$")
MAX_INDENT = 12
TABLE_ROW = re.compile(r"^( {0,12})(1(?:\.\d+)*)(?:\s{2,}|$)")
TABLE_HEADER = re.compile(r"Number\s+Title\s+Definition\s+Deadline to provide the parameter")
TABLE_END = re.compile(r"^\d+\.\s+[A-Z]")  # the next numbered point of the Annex
ENTRY = re.compile(r"^( {0,12})\[([A-Z0-9.]+)\]\s+(\S.*)$")
APP_HEADER = re.compile(r"Index\s+Characteristics to be assessed\s+RINF point")
RINF_POINT = re.compile(r"^1(?:\.\d+){3,}$")
CCS_INDEX = re.compile(r"TSI CCS, Appendix A, index \[(\d+)\]")
PART = re.compile(r"^ {0,12}(A-\d+)\s+\S")
APP_CITE = re.compile(r"Appendix (A-\d+),?((?:\s*(?:and\s+)?index \[[^\]]+\])+)")
CCS_POINT = re.compile(r"TSI CCS point (\d+(?:\.\d+)*)(?: and Appendix ([A-Z]))?")
CCS_ARTICLE = re.compile(r"\b[Aa]rticle ?(\d+) of TSI CCS|TSI CCS Art(?:icle|\.) ?(\d+)")


def parameters(text: str) -> list[list[int]]:
    out: list[list[int]] = []
    for raw in text.replace("\f", "\n").splitlines():
        m = ROW.match(raw.expandtabs())
        if m and len(m.group(1)) <= MAX_INDENT:
            no = [int(x) for x in m.group(2).split(".")]
            if no not in out:
                out.append(no)
    return out


@dataclass
class Row:
    no: list[int]
    page: int
    lines: list[list[tuple[int, str]]] = field(default_factory=list)
    title: str = ""
    definition: str = ""
    deadline: str = ""
    indexes: list[tuple[str, str]] = field(default_factory=list)
    ccs: list[str] = field(default_factory=list)


@dataclass
class Entry:
    label: str
    part: str
    page: int
    characteristic: list[str] = field(default_factory=list)
    points: list[list[int]] = field(default_factory=list)
    ccs_index: str | None = None


def runs(raw: str) -> list[tuple[int, str]]:
    """The runs of words of a line, split where two spaces or more part them, with their column."""
    return [(m.start(), m.group(0)) for m in re.finditer(r"\S+(?: \S+)*", raw)]


def pages_lines(text: str):
    for page, chunk in enumerate(text.split("\f"), start=1):
        for raw in chunk.split("\n"):
            raw = raw.expandtabs().rstrip()
            if raw.strip():
                yield page, raw


def table_rows(text: str) -> list[Row]:
    """The rows of Table 1 of the consolidated text `text` (cleaned by `oj.consolidated`)."""
    rows: list[Row] = []
    inside = done = False
    for page, raw in pages_lines(text):
        line = oj.collapse(raw)
        if not inside and not done and line == "Table 1":
            inside = True
            continue
        if not inside:
            continue
        if TABLE_END.match(line) and not TABLE_ROW.match(raw):
            inside, done = False, True
            continue
        if TABLE_HEADER.search(raw) or line == "Items for the register of infrastructure (RINF)":
            continue
        m = TABLE_ROW.match(raw)
        if m:
            rows.append(Row([int(x) for x in m.group(2).split(".")], page, [runs(raw)]))
        elif rows:
            rows[-1].lines.append(runs(raw))
    if not done:
        raise ValueError("Table 1 not found, or not ended by a numbered point")
    # The columns of each page: the most common starts of the cells of rows whose first line has
    # all four; a page without such a row takes the columns of the page before.
    starts: dict[int, tuple[int, ...]] = {}
    found = collections.defaultdict(list)
    for r in rows:
        if len(r.lines[0]) == 4:
            found[r.page].append(tuple(pos for pos, _ in r.lines[0][1:]))
    last = None
    for page in sorted({r.page for r in rows}):
        if found[page]:
            last = tuple(collections.Counter(x[k] for x in found[page]).most_common(1)[0][0] for k in range(3))
        if last is None:
            raise ValueError(f"no row with four cells on or before page {page}")
        starts[page] = last
    for r in rows:
        _, d, dl = starts[r.page]
        cells: dict[str, list[str]] = {"title": [], "definition": [], "deadline": []}
        for k, line_runs in enumerate(r.lines):
            for pos, words in line_runs:
                if k == 0 and pos <= MAX_INDENT:
                    continue  # the number
                col = "deadline" if pos >= dl - 4 else "definition" if pos >= d - 4 else "title"
                cells[col].append(words)
        r.title, r.definition, r.deadline = (" ".join(cells[c]) for c in ("title", "definition", "deadline"))
        r.indexes, r.ccs = citations(" ".join((r.title, r.definition, r.deadline)))
    return rows


def citations(words: str) -> tuple[list[tuple[str, str]], list[str]]:
    """The indexes of Appendix A that `words` cite, as (part, label), and what of the CCS TSI they
    cite: "point 7.2.10.3", "Appendix G", "Article 13"; each once, in the order printed."""
    indexes: list[tuple[str, str]] = []
    for m in APP_CITE.finditer(words):
        for label in re.findall(r"\[([^\]]+)\]", m.group(2)):
            if (m.group(1), label) not in indexes:
                indexes.append((m.group(1), label))
    found: list[tuple[int, str]] = []
    for m in CCS_POINT.finditer(words):
        found.append((m.start(1), "point " + m.group(1)))
        if m.group(2):
            found.append((m.start(2), "Appendix " + m.group(2)))
    for m in CCS_ARTICLE.finditer(words):
        found.append((m.start(), "Article " + (m.group(1) or m.group(2))))
    ccs: list[str] = []
    for _, c in sorted(found):
        if c not in ccs:
            ccs.append(c)
    return indexes, ccs


def appendix_a(text: str) -> list[Entry]:
    """The entries of Appendix A of the consolidated text `text`."""
    lines = list(pages_lines(text))
    start = max(i for i, (_, raw) in enumerate(lines) if oj.collapse(raw) == "Appendix A")
    entries: list[Entry] = []
    point_col: int | None = None
    part = ""
    for page, raw in lines[start + 1:]:
        pm = PART.match(raw)
        if pm:
            part = pm.group(1)  # "A-1 Technical documents ...", "A-2 Standards"
            continue
        if APP_HEADER.search(raw):
            point_col = raw.index("RINF point")
            continue
        m = ENTRY.match(raw)
        if m:
            entries.append(Entry(m.group(2), part, page))
            line_runs = runs(raw)[1:]
        elif entries:
            line_runs = runs(raw)
        else:
            continue
        e = entries[-1]
        for pos, words in line_runs:
            if RINF_POINT.match(words):
                e.points.append([int(x) for x in words.split(".")])
            elif point_col is None or pos < point_col - 4:
                e.characteristic.append(words)
        cm = CCS_INDEX.search(" ".join(e.characteristic))
        if cm:
            e.ccs_index = cm.group(1)
    return entries


def to_lean(params: list[list[int]], rows: list[Row], entries: list[Entry], namespace: str,
            source: str, sha: str) -> str:
    s, pno = oj.lean_str, oj.lean_pno
    items = ["[" + ", ".join(map(str, p)) + "]" for p in params]
    rs = [f"⟨{pno(r.no)}, {s(r.title)}, {s(r.definition)}, {s(r.deadline)}, "
          f"[{', '.join(f'({s(a)}, {s(b)})' for a, b in r.indexes)}], [{', '.join(s(c) for c in r.ccs)}], {r.page}⟩"
          for r in rows]
    es = [f"⟨{s(e.label)}, {s(e.part)}, {s(' '.join(e.characteristic))}, [{', '.join(pno(p) for p in e.points)}], "
          f"{'some ' + s(e.ccs_index) if e.ccs_index else 'none'}, {e.page}⟩" for e in entries]
    return f"""import LeanTsiRailways.Related.Rinf.Base

/-!
  # The parameters of the register of infrastructure

  Generated by `tools/rinf_parameters.py` from `{source}`
  (SHA-256 of the text read: `{sha}`).
  Do not edit by hand: rerun the tool.

  From the Annex to Implementing Regulation (EU) 2019/777: the numbers of the {len(params)} rows of
  its tables of parameters, group headings included, in the order printed (`parameters`); the
  {len(rows)} rows of Table 1 with their title, definition and deadline (`rows`); and the
  {len(entries)} entries of Appendix A (`appendixA`).  The version read is a consolidated text,
  which has no legal effect: the authentic acts are 2019/777 and its amendments as published in
  the Official Journal.  The checks are in `LeanTsiRailways.Related.Rinf`.
-/

namespace {namespace}

open LeanTsiRailways.Related.Rinf

def parameters : List (List Nat) := {oj.lean_list(items)}

def rows : List Row := {oj.lean_list(rs)}

def appendixA : List AppEntry := {oj.lean_list(es)}

end {namespace}
"""


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("input", type=Path, help="PDF of the RINF Regulation, or its layout text")
    ap.add_argument("--namespace", required=True, help="Lean namespace of the generated module")
    ap.add_argument("--source-name", help="Name of the source recorded in the module")
    ap.add_argument("--lean", type=Path, help="Write the Lean module here")
    args = ap.parse_args(argv)
    text = oj.read_text(args.input)
    params = parameters(text)
    clean = oj.consolidated(text)
    rows, entries = table_rows(clean), appendix_a(clean)
    if args.lean:
        args.lean.parent.mkdir(parents=True, exist_ok=True)
        args.lean.write_text(
            to_lean(params, rows, entries, args.namespace, args.source_name or args.input.name,
                    hashlib.sha256(text.encode("utf-8")).hexdigest()), encoding="utf-8")
    print(f"{len(params)} parameters, {len(rows)} rows of Table 1, {len(entries)} entries of Appendix A",
          file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
