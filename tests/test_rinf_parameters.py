"""Tests of tools/rinf_parameters.py on a synthetic consolidated version (not a legal text)."""

import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import oj_extract as ox  # noqa: E402
import rinf_parameters as rp  # noqa: E402

CONSOLIDATED = ROOT / "tests" / "fixtures" / "synthetic_consolidated.txt"


class Table1(unittest.TestCase):
    def setUp(self):
        self.rows = rp.table_rows(ox.consolidated(CONSOLIDATED.read_text(encoding="utf-8")))

    def test_rows_in_order_printed_across_pages(self):
        self.assertEqual([r.no for r in self.rows], [
            [1], [1, 1], [1, 1, 0, 0, 0], [1, 1, 0, 0, 0, 1], [1, 1, 1], [1, 1, 1, 2], [1, 1, 1, 1],
            [1, 1, 1, 3, 1], [1, 2], [1, 2, 1]])
        self.assertEqual([r.page for r in self.rows], [3] * 8 + [4, 4])

    def test_cells_joined_by_column(self):
        r = self.rows[3]
        self.assertEqual((r.title, r.deadline), ("Line code", "16 January 2020"))
        self.assertEqual(r.definition, "Unique code of the line, as referenced in Appendix A-1, index [B] and index [C].")
        self.assertEqual((self.rows[0].title, self.rows[0].definition, self.rows[0].deadline), ("MEMBER STATE", "", ""))
        self.assertEqual(self.rows[5].deadline, "12 months after publication of Artcile 7 Guide")

    def test_citations_of_appendix_a_and_of_the_ccs_tsi(self):
        self.assertEqual(self.rows[3].indexes, [("A-1", "B"), ("A-1", "C")])
        self.assertEqual(self.rows[9].indexes, [("A-2", "1")])
        self.assertEqual(self.rows[5].ccs, ["point 6.1.1.2", "Appendix G", "Article 13"])

    def test_citations_forms(self):
        self.assertEqual(rp.citations("see Appendix A-1, index [E] and index [F], and Appendix A-1, index [E]"),
                         ([("A-1", "E"), ("A-1", "F")], []))
        for words in ("TSI CCS Art. 13", "in accordance with TSI CCS Article13", "article 13 of TSI CCS"):
            self.assertEqual(rp.citations(words)[1], ["Article 13"], words)
        self.assertEqual(rp.citations("Article 13 of TSI CCS and TSI CCS point 7.2.10.3")[1],
                         ["Article 13", "point 7.2.10.3"])
        # A citation of the CCS TSI as a whole, or of an Appendix of this act, is not a point of it.
        self.assertEqual(rp.citations("fully compliant with the TSI CCS; Appendix A-1"), ([], []))

    def test_no_table(self):
        with self.assertRaises(ValueError):
            rp.table_rows("1. SCOPE\nNo table here.\n")


class AppendixA(unittest.TestCase):
    def setUp(self):
        self.entries = rp.appendix_a(ox.consolidated(CONSOLIDATED.read_text(encoding="utf-8")))

    def test_entries_and_parts(self):
        self.assertEqual([(e.label, e.part) for e in self.entries], [
            ("A", "A-1"), ("B", "A-1"), ("B.1", "A-1"), ("C", "A-1"), ("1", "A-2"), ("1.1", "A-2")])

    def test_points_characteristics_and_ccs_index(self):
        b1, c = self.entries[2], self.entries[3]
        # "Table 1," and the column "Mandatory technical document point" ("2.1") are not RINF points.
        self.assertEqual(b1.points, [[1, 1, 0, 0, 0, 1], [1, 1, 9, 9]])
        self.assertEqual(b1.characteristic, ["Codification of lines"])
        self.assertEqual(c.ccs_index, "4")
        self.assertEqual(self.entries[0].characteristic, ["Synthetic Vocabulary", "SYN/TD/Vocabulary version 1.0.0"])


class Module(unittest.TestCase):
    def test_lean_literals(self):
        clean = ox.consolidated(CONSOLIDATED.read_text(encoding="utf-8"))
        lean = rp.to_lean([[1, 1, 0, 0, 0, 1]], rp.table_rows(clean), rp.appendix_a(clean), "Test.Rinf", "fixture", "0" * 64)
        self.assertIn("namespace Test.Rinf", lean)
        self.assertIn('[1, 1, 0, 0, 0, 1], "Line code", "Unique code of the line, as referenced in Appendix A-1, '
                      'index [B] and index [C].", "16 January 2020", [("A-1", "B"), ("A-1", "C")], [], 3⟩', lean)
        self.assertIn('["point 6.1.1.2", "Appendix G", "Article 13"], 3⟩', lean)
        self.assertIn('⟨"C", "A-1", "SYN-026 Synthetic Requirements Specification TSI CCS, Appendix A, index [4]", [], some "4", 4⟩',
                      lean)


if __name__ == "__main__":
    unittest.main()
