#!/usr/bin/env python3
"""Read the amending instructions of an act that amends the Annex of another, and write them as a Lean module.

An amending act such as Implementing Regulation (EU) 2023/1693 does not have the layout of a TSI:
its Annex is a numbered list of instructions ("(9) point 4.2.1.2.2 is replaced by the
following:"), each followed by the words it puts in place.  ``tools/oj_extract.py`` would read
the point numbers of those words as points of the amending act, so this tool reads the act
instead as a list of instructions.  From the text ``pdftotext -layout`` gives, it reads:

* the instructions of the Annex: the lines, after the heading ``ANNEX``, that open with a
  number in brackets followed by what they act on ("point", "points", "Chapter", "Appendix",
  "letter", "section", "in point", "the title of point", ...).  For each: its number, its words
  up to the colon or semicolon that ends them, and the first line of the text that follows;
* the numbered headings of each appendix that an instruction replaces as a whole ("Appendix A
  is replaced by the following:"): a line "6.33. Revoking an authorisation ..." that follows an
  empty line of the layout (a number that a line break puts at the start of a line inside a
  paragraph, "2.2. It is also applicable ...", is not a heading);
* the European Instructions each instruction cites by number, in its words and the text that
  follows ("European Instruction 1, 2 or 7");
* the parameters of the register of infrastructure (RINF) each instruction cites: numbers of
  four or more parts that start with 1 ("1.1.1.3.14.3").

The Lean module states nothing but this data; the checks are theorems of the modules that
import it.  ``scripts/check.sh`` regenerates the module from the PDF and compares it with the
committed one.  Limits: a number that a line break or a table cell splits is read in parts, and
the words of the instructions are those of the layout text (``tools/verify_sources.py`` checks
them against the default text of the PDF when the Lean side quotes them).
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from oj_extract import NOISE, collapse, lean_list, lean_str, read_text  # noqa: E402

INSTRUCTION = re.compile(r"^\((\d{1,3})\)\s+(.*)$")
# What an instruction acts on, as its words open: "point 1.3", "in point 4.3.1", "the title of
# point 4.7.2.1.1", "the word ‘supervision’ in the title of points ...", "letter (a) of point 1
# of Appendix G", "Chapter 2", "Appendix A".
ACTS_ON = re.compile(
    r"^(?:in\s+)?(?:the\s+)?(?:(?:title|word|second|first|third|fourth|fifth|last)\b.*?\b)?"
    r"(?:of\s+)?(?:points?|Chapter|Appendix|Appendices|letter|section)\b")
WHOLE_APPENDIX = re.compile(r"^Appendix ([A-Z]) is replaced\b")
HEADING = re.compile(r"^‘?(\d+(?:\.\d+)*)\.\s+(\S.*)$")
# The running heads of the Official Journal before 2024 ("8.9.2023 EN Official Journal of the
# European Union L 222/5", and the reverse on even pages); the later layout is in NOISE.
RUNNING_HEAD = [re.compile(p) for p in (
    r"^\d{1,2}\.\d{1,2}\.\d{4} EN Official Journal of the European Union L \d+(?: [IVX]+)?/\d+$",
    r"^L \d+(?: [IVX]+)?/\d+ EN Official Journal of the European Union \d{1,2}\.\d{1,2}\.\d{4}$",
)]
EUROPEAN_INSTRUCTION = re.compile(
    r"\bEuropean Instructions?\s+(\d+(?:\s*(?:,|\bor\b|\band\b)\s*\d+)*)")
RINF_PARAMETER = re.compile(r"(?<![\d.])(1\.\d+\.\d+\.\d+(?:\.\d+)*)(?!\d)")


@dataclass
class Instruction:
    no: int
    words: str
    opening: str = ""
    lines: list[str] = field(default_factory=list)
    # The lines with the empty lines of the layout kept, as "".
    rows: list[str] = field(default_factory=list)


@dataclass
class Amendment:
    source: str
    sha256: str
    instructions: list[Instruction] = field(default_factory=list)
    headings: list[tuple[int, list[int], str]] = field(default_factory=list)
    european_instructions: list[tuple[int, list[int]]] = field(default_factory=list)
    rinf_parameters: list[tuple[int, list[list[int]]]] = field(default_factory=list)


def nums(s: str) -> list[int]:
    return [int(x) for x in s.split(".")]


def rows_of(text: str) -> list[str]:
    """The collapsed lines of the text, "" for an empty line, without the page furniture."""
    out = []
    for raw in text.replace("\f", "\n").splitlines():
        line = collapse(raw)
        if line and any(p.match(line) for p in NOISE + RUNNING_HEAD):
            continue
        out.append(line)
    return out


def extract(text: str, source: str) -> Amendment:
    am = Amendment(source, hashlib.sha256(text.encode("utf-8")).hexdigest())
    rows = rows_of(text)
    try:
        start = rows.index("ANNEX")
    except ValueError:
        return am
    current: Instruction | None = None
    for line in rows[start + 1:]:
        m = INSTRUCTION.match(line)
        if m and ACTS_ON.match(m.group(2)):
            current = Instruction(int(m.group(1)), m.group(2))
            am.instructions.append(current)
            continue
        if current is None:
            continue
        current.rows.append(line)
        if line:
            current.lines.append(line)
    for ins in am.instructions:
        # The words run on until a colon or a semicolon ends a line ("(27) in point 4.3.1, the
        # table line ‘...’ is" / "replaced by the following:").
        while not re.search(r"[:;]$", ins.words) and ins.lines:
            ins.words += " " + ins.lines.pop(0)
        ins.opening = ins.lines[0] if ins.lines else ""
        body = " ".join([ins.words] + ins.lines)
        eis = sorted({int(n) for m in EUROPEAN_INSTRUCTION.finditer(body)
                      for n in re.findall(r"\d+", m.group(1))})
        if eis:
            am.european_instructions.append((ins.no, eis))
        params: list[list[int]] = []
        for p in RINF_PARAMETER.findall(body):
            if nums(p) not in params:
                params.append(nums(p))
        if params:
            am.rinf_parameters.append((ins.no, sorted(params)))
        if WHOLE_APPENDIX.match(ins.words):
            prev = ""
            for line in ins.rows:
                h = HEADING.match(line)
                if h and not prev:
                    am.headings.append((ins.no, nums(h.group(1)), h.group(2).rstrip("’;")))
                prev = line
    return am


def lean_nat_list(xs: list[int]) -> str:
    return "[" + ", ".join(map(str, xs)) + "]"


def to_lean(am: Amendment, namespace: str, title: str) -> str:
    ins = [f"({i.no}, {lean_str(i.words)}, {lean_str(i.opening)})" for i in am.instructions]
    heads = [f"({n}, {lean_nat_list(no)}, {lean_str(h)})" for n, no, h in am.headings]
    eis = [f"({n}, {lean_nat_list(xs)})" for n, xs in am.european_instructions]
    rinf = [f"({n}, [{', '.join(lean_nat_list(p) for p in ps)}])" for n, ps in am.rinf_parameters]
    return f"""/-!
  # {title}: the amending instructions

  Generated by `tools/amendment_extract.py` from `{am.source}`
  (SHA-256 of the text read: `{am.sha256}`).
  Do not edit by hand: rerun the tool.

  {len(am.instructions)} instructions in the Annex, {len(am.headings)} numbered headings in the appendices replaced
  as a whole, the European Instructions cited by {len(am.european_instructions)} instructions, and the parameters of
  the register of infrastructure cited by {len(am.rinf_parameters)}.  The module states only data: the checks are
  theorems of the modules that import it.
-/

namespace {namespace}

/-- The instructions of the Annex, in the order printed: number, words up to the colon or
    semicolon that ends them, and the first line of the text that follows. -/
def instructions : List (Nat × String × String) := {lean_list(ins)}

/-- The numbered headings of the appendices replaced as a whole: instruction, number, heading. -/
def appendixHeadings : List (Nat × List Nat × String) := {lean_list(heads)}

/-- The European Instructions each instruction cites, by number, in its words and the text
    that follows. -/
def europeanInstructions : List (Nat × List Nat) := {lean_list(eis)}

/-- The parameters of the register of infrastructure each instruction cites, in its words and
    the text that follows. -/
def rinfParameters : List (Nat × List (List Nat)) := {lean_list(rinf)}

end {namespace}
"""


def to_json(am: Amendment) -> dict:
    return {
        "source": am.source, "sha256": am.sha256,
        "instructions": [{"no": i.no, "words": i.words, "opening": i.opening}
                         for i in am.instructions],
        "appendix_headings": [{"instruction": n, "no": no, "heading": h}
                              for n, no, h in am.headings],
        "european_instructions": [{"instruction": n, "numbers": xs}
                                  for n, xs in am.european_instructions],
        "rinf_parameters": [{"instruction": n, "parameters": [".".join(map(str, p)) for p in ps]}
                            for n, ps in am.rinf_parameters],
    }


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("input", type=Path, help="PDF of the amending act, or its layout text")
    ap.add_argument("--namespace", required=True, help="Lean namespace of the generated module")
    ap.add_argument("--title", default="Amending act", help="Short title for the module comment")
    ap.add_argument("--source-name", help="Name of the source recorded in the module")
    ap.add_argument("--lean", type=Path, help="Write the Lean module here")
    ap.add_argument("--json", type=Path, help="Write the JSON report here")
    args = ap.parse_args(argv)
    am = extract(read_text(args.input), args.source_name or args.input.name)
    if args.lean:
        args.lean.parent.mkdir(parents=True, exist_ok=True)
        args.lean.write_text(to_lean(am, args.namespace, args.title), encoding="utf-8")
    if args.json:
        args.json.parent.mkdir(parents=True, exist_ok=True)
        args.json.write_text(json.dumps(to_json(am), indent=2, ensure_ascii=False) + "\n",
                             encoding="utf-8")
    print(f"{len(am.instructions)} instructions, {len(am.headings)} appendix headings, "
          f"European Instructions cited by {len(am.european_instructions)}, RINF parameters "
          f"cited by {len(am.rinf_parameters)}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
