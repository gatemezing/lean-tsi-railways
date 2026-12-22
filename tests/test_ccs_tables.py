"""Tests of tools/ccs_tables.py on a synthetic fixture (not a legal text)."""

import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))

import ccs_tables as ct  # noqa: E402
import oj_extract as ox  # noqa: E402

FIXTURE = ROOT / "tests" / "fixtures" / "synthetic_replaced.txt"


def read():
    return ct.read(ox.replaced_annex(FIXTURE.read_text(encoding="utf-8"), "I"), "fixture")


class TableA1(unittest.TestCase):
    def test_rows(self):
        self.assertEqual([(r.point, r.letter, r.indexes, r.page) for r in read().a1], [
            ([4, 1], "a", None, 3), ([4, 1], "b", [("1", ""), ("2a", "")], 3),
            ([4, 2], "a", [("37b", ""), ("3", "point 3.1")], 3)])

    def test_indexes_with_a_space_and_a_qualifier(self):
        self.assertEqual(ct.parse_indexes("77 (point 3.1), 37 b, 6"),
                         [("77", "point 3.1"), ("37b", ""), ("6", "")])
        self.assertIsNone(ct.parse_indexes("Intentionally deleted"))
        with self.assertRaises(ValueError):
            ct.parse_indexes("see below")


class TableA2(unittest.TestCase):
    def test_rows_by_column(self):
        self.assertEqual([(r.index, r.reference, r.version, r.status) for r in read().a2], [
            ("1", "SYN-1", "1.0.0", "spec"), ("2a", "SYN-2", "2.0.0", "spec"), ("2b", "", "", "deleted"),
            ("3", "", "", "reserved"), ("37b", "SYN-37", "3.1.0", "spec")])

    def test_standards(self):
        self.assertEqual([(s.table, s.no, s.reference, s.version) for s in read().standards],
                         [("A 3", "A1", "EN 00000", "2099"), ("A 4", "A2", "EN 00001", "2098")])


class Citations(unittest.TestCase):
    def test_row_citations(self):
        # "Table A.1" is read too; a list of rows gives one citation per row.
        self.assertEqual([(p, no, l) for p, no, l, _ in read().row_citations],
                         [(2, [4, 1], "b"), (4, [4, 2], "a"), (4, [4, 1], "b"), (4, [4, 2], "a")])

    def test_index_citations(self):
        # "37 b" is index 37b; "85 v1.1.0" is index 85 and a version; Table A 2's own note is left out.
        self.assertEqual([(p, labels) for p, labels, _ in read().index_citations],
                         [(2, ["7"]), (4, ["37b"]), (4, ["85"])])


class LeanOutput(unittest.TestCase):
    def test_module(self):
        lean = ct.to_lean(read(), "LeanTsiRailwaysTests.Fixture")
        self.assertIn("namespace LeanTsiRailwaysTests.Fixture", lean)
        self.assertIn('⟨[4, 1], "a", none, 3⟩', lean)
        self.assertIn('⟨"37b", "SYN-37", "3.1.0", .spec, 3⟩', lean)
        self.assertIn('⟨"3", "", "", .reserved, 3⟩', lean)
        self.assertIn('⟨2, ["7"], "Index 7"⟩', lean)

    def test_cli(self):
        with tempfile.TemporaryDirectory() as d:
            out = Path(d) / "T.lean"
            self.assertEqual(ct.main([str(FIXTURE), "--namespace", "X", "--lean", str(out)]), 0)
            self.assertIn("def tableA2 : List A2Row", out.read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main()
