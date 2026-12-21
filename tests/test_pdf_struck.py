"""Tests of tools/pdf_struck.py and of `oj_extract.py --drop-struck`, on a synthetic PDF."""

import shutil
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
sys.path.insert(0, str(ROOT / "tests"))

import oj_extract as ox  # noqa: E402
import pdf_struck as ps  # noqa: E402
from pdf_fixture import make_pdf  # noqa: E402

NONE: set[int] = set()

#: Article 1(2) struck through but for its number; "kept." underlined (a link, not a deletion);
#: the page ends with its page number.
PAGES = [[("Article 1", NONE, NONE), ("Scope", NONE, NONE), ("1. Data shall be kept.", NONE, {4}),
          ("2. Data shall be erased.", {1, 2, 3, 4}, NONE), ("3. Data shall be sent.", NONE, NONE),
          ("7", NONE, NONE)],
         [("Article 2", NONE, NONE), ("Review", NONE, NONE),
          ("The Agency shall report.", NONE, NONE), ("8", NONE, NONE)]]


@unittest.skipUnless(shutil.which("pdftotext"), "needs pdftotext (poppler)")
class Struck(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.pdf = Path(self.tmp.name) / "draft.pdf"
        make_pdf(self.pdf, PAGES)

    def tearDown(self):
        self.tmp.cleanup()

    def test_strike_marks_words_and_underline_does_not(self):
        pages = ps.struck_pages(self.pdf)
        marked = [w.text for line in pages[0] for w in line if w.struck]
        self.assertEqual(marked, ["Data", "shall", "be", "erased."])

    def test_passages_and_numbers_left(self):
        text, passages, left = ps.clean_layout(self.pdf)
        self.assertEqual(passages, [(1, "Data shall be erased.")])
        self.assertEqual(left, [(1, "2.")])
        self.assertNotIn("erased", text)
        self.assertIn("kept.", text)

    def test_extractor_leaves_the_deletion_out(self):
        out = Path(self.tmp.name) / "Draft.lean"
        ox.main([str(self.pdf), "--drop-struck", "--namespace", "Draft", "--lean", str(out),
                 "--json", str(Path(self.tmp.name) / "draft.json")])
        lean = out.read_text(encoding="utf-8")
        # Paragraph 2 is deleted with its number; the page numbers are not headings.
        self.assertIn('⟨1, "Scope", [1, 3], ""⟩', lean)
        self.assertIn('⟨2, "Review", [], ""⟩', lean)
        self.assertIn('def deleted : List (Nat × String) := [\n  (1, "Data shall be erased.")]', lean)
        self.assertIn('def numbersLeft : List (Nat × String) := [\n  (1, "2.")]', lean)

    def test_a_row_that_matches_no_line_is_refused(self):
        pages = ps.struck_pages(self.pdf)
        with self.assertRaises(ValueError):
            ps.drop_struck("Article 1\nScope\nsomething else entirely\n", pages)


class PageNumbers(unittest.TestCase):
    def test_bare_number_ending_a_page_is_its_page_number(self):
        ex = ox.extract("Article 1\n0\n\fScope\n1. Text.\nArticle 2\nReview\n", "inline")
        self.assertEqual([(a.no, a.heading) for a in ex.articles], [(1, "Scope"), (2, "Review")])

    def test_bare_number_inside_a_page_is_kept(self):
        ex = ox.extract("ANNEX\n1. SCOPE\n2\nText.\n", "inline")
        self.assertEqual([p.no for p in ex.points], [[1]])
        self.assertIn("2", [line for _, line, _ in ox.clean_lines("ANNEX\n1. SCOPE\n2\nText.\n")])


if __name__ == "__main__":
    unittest.main()
