"""Tests of tools/verify_sources.py, with a synthetic text file (not a legal text)."""

import hashlib
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))

import verify_sources as vs  # noqa: E402

sys.path.insert(0, str(ROOT / "tests"))
from pdf_fixture import make_pdf  # noqa: E402

TEXT = ("SYNTHETIC. Regulations (EU) No 1/2099 and\n(EU) No 2/2099   are repealed.\n"
        "Each party shall selfassess its data, +/the deviation.\n"
        "‘4.2. R o u t e B o o k\nThe Route Book is kept.\n")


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

    def run_on(self, sources, require=False, occurrences=(), absences=()):
        return vs.verify({"sources": sources, "occurrences": list(occurrences), "absences": list(absences)},
                         self.dir, self.dir / "cache", require)

    def test_absence_holds(self):
        self.assertEqual(self.run_on([], absences=[source("No 3/2099")]), ([], []))

    def test_absence_found_fails(self):
        problems, _ = self.run_on([], absences=[source("No 2/2099 are repealed")])
        self.assertEqual(len(problems), 1)
        self.assertIn("recorded as absent but found", problems[0])

    def test_absence_found_with_the_hyphen_dropped_fails(self):
        problems, _ = self.run_on([], absences=[source("shall self-assess")])
        self.assertEqual(len(problems), 1)

    @unittest.skipUnless(shutil.which("pdftotext"), "needs pdftotext (poppler)")
    def test_draft_quote_is_checked_without_struck_words(self):
        make_pdf(self.dir / "draft.pdf", [[("1. Data shall be kept.", set(), set()),
                                           ("2. Data shall be erased.", {1, 2, 3, 4}, set())]])
        digest = hashlib.sha256((self.dir / "draft.pdf").read_bytes()).hexdigest()
        with (self.dir / "SHA256SUMS").open("a", encoding="utf-8") as f:
            f.write(f"{digest}  draft.pdf\n")
        def draft(q):
            return {**source(q, "draft.pdf"), "evidence": "draftText"}
        self.assertEqual(self.run_on([draft("Data shall be kept.")]), ([], []))
        problems, _ = self.run_on([draft("Data shall be erased.")])
        self.assertEqual(len(problems), 1)
        # The same words quoted as a printed text (not a draft) are found: they are printed.
        self.assertEqual(self.run_on([{**source("Data shall be erased.", "draft.pdf")}]), ([], []))
        # A deleted passage is absent from the draft's text.
        self.assertEqual(self.run_on([], absences=[draft("Data shall be erased.")]), ([], []))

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

    def test_letter_spaced_heading_is_found_and_reported(self):
        # pdftotext gives a heading printed letter-spaced with a space between its letters.
        spaced: list[str] = []
        problems, _ = vs.verify({"sources": [source("‘4.2. Route Book"), source("The Route Book is kept.")]},
                                self.dir, self.dir / "cache", False, spaced)
        self.assertEqual(problems, [])
        self.assertEqual(len(spaced), 1)
        self.assertIn("4.2. Route Book", spaced[0])

    def test_spaces_are_ignored_only_where_the_text_is_letter_spaced(self):
        # Without letter spacing in the text, a quote that splits a word still fails.
        problems, _ = self.run_on([source("The RouteBook is kept.")])
        self.assertEqual(len(problems), 1)
        problems, _ = self.run_on([source("‘4.2. Rout Book")])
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
