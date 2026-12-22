#!/usr/bin/env python3
"""Check every quoted source against the file it names.

Reads the sources exported by ``lake exe tsi-export`` (``build/site-data.json``).  For each source
that names a file in ``sources/`` and quotes words from it:

* the file's SHA-256 must be the one recorded in ``sources/SHA256SUMS``;
* the quoted words must occur in the file's text, with whitespace collapsed on both sides, or
  else with hyphens (and the spaces after them) also removed on both sides: in its default mode
  ``pdftotext`` drops a hyphen that ends a line ("self-" / "assess" becomes "selfassess"), and a
  quote gives the word as printed; or else, last, with all spaces removed as well, but only
  where the words matched in the text are letter-spaced (hold four or more words of one
  character in a row): a heading printed letter-spaced comes out of ``pdftotext`` with a space
  between its letters ("R o u t e B o o k"), and a quote gives it as it reads ("Route Book").
  A quote that splits or joins words elsewhere still fails ("self assess" for "selfassess").
  The summary names every quote found this way;
* for each word counted (``occurrences``), the file's text must contain it exactly as many times
  as recorded;
* each absence (``absences``: a source whose words a reader found missing from the file, such as
  a passage of a draft that the version in force does not have) must not occur in the file's
  text, in either form.

A source with the evidence ``draftText`` quotes a draft: its words are looked for in the text
without the words struck through in the PDF (``tools/pdf_struck.py``), so a quote cannot pass on
words the draft deletes.

The text of a PDF is read with ``pdftotext`` (poppler) in its default mode, and cached under
``build/text/``.  The files are not committed (see ``sources/README.md``): a source whose file is
absent is reported as not verified here, and does not fail the check, unless ``--require`` is
given.  A file that is present but differs from its recorded checksum, or a quote that is not in
the text, fails the check.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path


def collapse(s: str) -> str:
    return " ".join(s.replace("\u00a0", " ").replace("\u00ad", "").split())


def unhyphen(s: str) -> str:
    """The collapsed text without hyphens, nor the spaces that follow them."""
    return re.sub(r"-\s*", "", s)


LETTER_SPACED = re.compile(r"(?<!\S)\S(?: \S){3,}(?!\S)")


class Unspaced:
    """A text without hyphens (see ``unhyphen``), and the same without spaces, with the place in
    the first of each character of the second."""

    def __init__(self, text: str):
        self.text = unhyphen(text)
        self.pos = [i for i, c in enumerate(self.text) if c != " "]
        self.flat = "".join(self.text[i] for i in self.pos)

    def letter_spaced_match(self, quote: str) -> bool:
        """The quote, without hyphens and spaces, occurs where the text is letter-spaced."""
        q = re.sub(r"\s+", "", unhyphen(collapse(quote)))
        if not q:
            return False
        start = self.flat.find(q)
        while start != -1:
            a, b = self.pos[start], self.pos[start + len(q) - 1] + 1
            if LETTER_SPACED.search(self.text[a:b]):
                return True
            start = self.flat.find(q, start + 1)
        return False


def read_sums(path: Path) -> dict[str, str]:
    sums = {}
    if path.exists():
        for line in path.read_text(encoding="utf-8").splitlines():
            m = re.match(r"^([0-9a-f]{64})\s+\*?(.+)$", line.strip())
            if m:
                sums[m.group(2)] = m.group(1)
    return sums


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def text_of(path: Path, cache: Path) -> str:
    if path.suffix.lower() != ".pdf":
        return collapse(path.read_text(encoding="utf-8"))
    cache.mkdir(parents=True, exist_ok=True)
    cached = cache / (path.stem + ".txt")
    if not cached.exists() or cached.stat().st_mtime < path.stat().st_mtime:
        out = subprocess.run(["pdftotext", "-enc", "UTF-8", str(path), "-"],
                             check=True, capture_output=True)
        cached.write_bytes(out.stdout)
    return collapse(cached.read_text(encoding="utf-8"))


def live_text_of(path: Path, cache: Path) -> str:
    """The text of a draft without its struck-through words, whitespace collapsed."""
    cache.mkdir(parents=True, exist_ok=True)
    cached = cache / (path.stem + ".live.txt")
    if not cached.exists() or cached.stat().st_mtime < path.stat().st_mtime:
        sys.path.insert(0, str(Path(__file__).resolve().parent))
        import pdf_struck
        cached.write_text(pdf_struck.clean_layout(path)[0], encoding="utf-8")
    return collapse(cached.read_text(encoding="utf-8"))


def verify(data: dict, sources_dir: Path, cache: Path, require: bool,
           spaced: list[str] | None = None) -> tuple[list[str], list[str]]:
    """Return (problems, notes).  The quotes found only with spaces ignored are added to
    ``spaced``, when given."""
    sums = read_sums(sources_dir / "SHA256SUMS")
    problems: list[str] = []
    notes: list[str] = []
    texts: dict[tuple[str, bool], str] = {}
    unhyphened: dict[tuple[str, bool], str] = {}
    nospace: dict[tuple[str, bool], Unspaced] = {}
    checked_files: set[str] = set()

    def found(src: dict, where: str) -> bool | None:
        """Whether the quoted words occur in the file's text; None if the file is absent."""
        name, quote = src["file"], src["quote"]
        path = sources_dir / name
        if not path.exists():
            (problems if require else notes).append(f"{where}: file absent, not verified here")
            return None
        if name not in checked_files:
            checked_files.add(name)
            if name not in sums:
                problems.append(f"{name}: no checksum in SHA256SUMS")
            elif sha256(path) != sums[name]:
                problems.append(f"{name}: SHA-256 differs from SHA256SUMS")
        live = src.get("evidence") == "draftText" and path.suffix.lower() == ".pdf"
        key = (name, live)
        if key not in texts:
            texts[key] = live_text_of(path, cache) if live else text_of(path, cache)
        if collapse(quote) in texts[key]:
            return True
        if key not in unhyphened:
            unhyphened[key] = unhyphen(texts[key])
        if unhyphen(collapse(quote)) in unhyphened[key]:
            return True
        if key not in nospace:
            nospace[key] = Unspaced(texts[key])
        if nospace[key].letter_spaced_match(quote):
            if spaced is not None:
                spaced.append(f"{where}: {quote[:80]!r}")
            return True
        return False

    for src in data.get("sources", []):
        name, quote = src.get("file", ""), src.get("quote", "")
        if not name:
            continue
        where = f"{name} ({src.get('note', '')})"
        if not quote:
            problems.append(f"{where}: names a file but quotes nothing")
            continue
        if found(src, where) is False:
            problems.append(f"{where}: quote not found: {quote[:100]!r}")
    for src in data.get("absences", []):
        name, quote = src.get("file", ""), src.get("quote", "")
        where = f"{name} ({src.get('note', '')})"
        if not name or not quote:
            problems.append(f"{where}: an absence names no file or no words")
            continue
        if found(src, where):
            problems.append(f"{where}: recorded as absent but found: {quote[:100]!r}")
    for occ in data.get("occurrences", []):
        name, word, count = occ.get("file", ""), occ.get("word", ""), occ.get("count")
        path = sources_dir / name
        if not word:
            problems.append(f"{name}: counts an empty word")
            continue
        if not path.exists():
            (problems if require else notes).append(f"{name} (count of {word!r}): file absent, not verified here")
            continue
        key = (name, False)
        if key not in texts:
            texts[key] = text_of(path, cache)
        n = texts[key].count(collapse(word))
        if n != count:
            problems.append(f"{name}: {word!r} occurs {n} times, recorded {count}")
    return problems, notes


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--data", type=Path, default=Path("build/site-data.json"))
    ap.add_argument("--sources", type=Path, default=Path("sources"))
    ap.add_argument("--cache", type=Path, default=Path("build/text"))
    ap.add_argument("--require", action="store_true", help="fail if a file is absent")
    args = ap.parse_args(argv)

    data = json.loads(args.data.read_text(encoding="utf-8"))
    spaced: list[str] = []
    problems, notes = verify(data, args.sources, args.cache, args.require, spaced)
    quoted = [s for s in data.get("sources", []) if s.get("file")]
    absences = data.get("absences", [])
    absent = len({n.split(" (")[0] for n in notes})
    for p in problems:
        print("FAIL", p, file=sys.stderr)
    print(f"{len(quoted)} quotes from {len({s['file'] for s in quoted})} files"
          + (f", {len(absences)} absences" if absences else "")
          + f": {len(problems)} problems, {absent} files absent (not verified here)", file=sys.stderr)
    if spaced:
        print(f"{len(spaced)} quotes found only with spaces ignored (letter-spaced headings):",
              file=sys.stderr)
        for q in spaced:
            print("  " + q, file=sys.stderr)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
