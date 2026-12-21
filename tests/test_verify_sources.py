"""Tests of tools/verify_sources.py, with a synthetic text file (not a legal text)."""

import hashlib
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))

import verify_sources as vs  # noqa: E402

TEXT = ("SYNTHETIC. Regulations (EU) No 1/2099 and\n(EU) No 2/2099   are repealed.\n"
        "Each party shall selfassess its data, +/the deviation.\n")


def source(quote: str, file: str = "act.txt") -> dict:
    return {"url": "u", "evidence": "primaryText", "note": "fixture", "file": file, "quote": quote}


class Verify(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.dir = Path(self.tmp.name)
        (self.dir / "act.txt").write_text(TEXT, encoding="utf-8")
        digest = hashlib.sha256(TEXT.encode("utf-8")).hexdigest()
        (self.dir / "SHA256SUMS").write_text(f"{digest}  act.txt\n", encoding="utf-8")

    def tearDown(self):
        self.tmp.cleanup()

    def run_on(self, sources, require=False, occurrences=()):
        return vs.verify({"sources": sources, "occurrences": list(occurrences)},
                         self.dir, self.dir / "cache", require)

    def test_word_count_matches(self):
        occ = {"file": "act.txt", "word": "2099", "count": 2}
        self.assertEqual(self.run_on([], occurrences=[occ]), ([], []))

    def test_word_count_differs_fails(self):
        occ = {"file": "act.txt", "word": "2099", "count": 1}
        problems, _ = self.run_on([], occurrences=[occ])
        self.assertEqual(len(problems), 1)
        self.assertIn("occurs 2 times, recorded 1", problems[0])

    def test_word_count_on_absent_file_is_skipped_unless_required(self):
        occ = {"file": "missing.txt", "word": "x", "count": 1}
        self.assertEqual(len(self.run_on([], occurrences=[occ])[1]), 1)
        self.assertEqual(len(self.run_on([], require=True, occurrences=[occ])[0]), 1)

    def test_quote_found_across_line_breaks(self):
        problems, notes = self.run_on([source("Regulations (EU) No 1/2099 and (EU) No 2/2099 are repealed.")])
        self.assertEqual((problems, notes), ([], []))

    def test_hyphen_dropped_at_a_line_break(self):
        # pdftotext drops the hyphen of "self-" / "assess" and of "+/-" / "the" at a line end.
        self.assertEqual(self.run_on([source("shall self-assess its data, +/- the deviation.")]), ([], []))
        problems, _ = self.run_on([source("shall self assess its data")])
        self.assertEqual(len(problems), 1)

    def test_quote_not_in_text_fails(self):
        problems, _ = self.run_on([source("Regulations (EU) No 1/2099 and (EU) No 3/2099 are repealed.")])
        self.assertEqual(len(problems), 1)
        self.assertIn("quote not found", problems[0])

    def test_changed_file_fails(self):
        (self.dir / "act.txt").write_text(TEXT + "edited\n", encoding="utf-8")
        problems, _ = self.run_on([source("are repealed.")])
        self.assertEqual(problems, ["act.txt: SHA-256 differs from SHA256SUMS"])

    def test_file_without_checksum_fails(self):
        (self.dir / "other.txt").write_text(TEXT, encoding="utf-8")
        problems, _ = self.run_on([source("are repealed.", "other.txt")])
        self.assertEqual(problems, ["other.txt: no checksum in SHA256SUMS"])

    def test_absent_file_is_skipped_unless_required(self):
        problems, notes = self.run_on([source("x", "missing.pdf")])
        self.assertEqual(problems, [])
        self.assertEqual(len(notes), 1)
        problems, _ = self.run_on([source("x", "missing.pdf")], require=True)
        self.assertEqual(len(problems), 1)

    def test_file_without_quote_fails(self):
        problems, _ = self.run_on([source("")])
        self.assertEqual(len(problems), 1)

    def test_sources_not_read_here_are_ignored(self):
        problems, notes = self.run_on([{"url": "u", "evidence": "reported", "note": "n", "file": "", "quote": ""}])
        self.assertEqual((problems, notes), ([], []))


if __name__ == "__main__":
    unittest.main()
