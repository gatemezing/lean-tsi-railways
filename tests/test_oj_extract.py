"""Tests of tools/oj_extract.py on a synthetic fixture (not a legal text)."""

import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))

import oj_extract as ox  # noqa: E402

FIXTURE = ROOT / "tests" / "fixtures" / "synthetic_oj.txt"
GENERATED = ROOT / "LeanTsiRailwaysTests" / "Generated" / "Synthetic.lean"
NAMESPACE = "LeanTsiRailwaysTests.Generated.Synthetic"
SOURCE_NAME = "tests/fixtures/synthetic_oj.txt"


def extract():
    return ox.extract(FIXTURE.read_text(encoding="utf-8"), SOURCE_NAME)


class Layout(unittest.TestCase):
    def setUp(self):
        self.ex = extract()

    def test_articles(self):
        self.assertEqual([(a.no, a.heading) for a in self.ex.articles],
                         [(1, "Subject matter"), (2, "Scope"), (3, "Entry into force")])

    def test_points(self):
        self.assertEqual([(p.no, p.heading) for p in self.ex.points], [
            ([1], "INTRODUCTION"), ([1, 1], "Technical scope"), ([1, 2], "Geographical scope"),
            ([2], "FUNCTIONS"), ([2, 1], "General"), ([2, 3], "Data exchange"),
            ([2, 3], "Data quality"), ([3, 1, 1], "Orphan point")])

    def test_out_of_order_heading_is_rejected_not_dropped(self):
        self.assertEqual(self.ex.rejected, ["1.4. Out of order"])

    def test_numbered_sentence_is_not_a_heading(self):
        self.assertNotIn([1], [p.no for p in self.ex.points[1:]])

    def test_appendices(self):
        self.assertEqual(self.ex.appendices, ["A"])

    def test_page_furniture_removed(self):
        lines = ox.clean_lines(FIXTURE.read_text(encoding="utf-8"))
        for noise in ("EN", "L series", "OJ L, 1.1.2099", "1/3"):
            self.assertNotIn(noise, lines)
        self.assertFalse(any(x.startswith("ELI: ") for x in lines))


class References(unittest.TestCase):
    def setUp(self):
        self.ex = extract()

    def test_internal(self):
        self.assertEqual([(r.src, r.target) for r in self.ex.refs], [
            (("article", 2), ("point", [1, 1])), (("article", 2), ("point", [2, 1])),
            (("article", 3), ("article", 2)), (("article", 3), ("article", 4)),
            (("point", [1, 1]), ("point", [2, 2])),
            (("point", [2, 1]), ("appendix", "A")), (("point", [2, 1]), ("appendix", "B")),
            (("point", [2, 3]), ("point", [2, 1]))])

    def test_wrapped_reference_is_a_reference_not_a_heading(self):
        # "... defined in point" / "2.2." in the fixture
        self.assertIn((("point", [1, 1]), ("point", [2, 2])), [(r.src, r.target) for r in self.ex.refs])
        self.assertNotIn([2, 2], [p.no for p in self.ex.points])

    def test_references_into_other_acts_are_separate(self):
        self.assertEqual([(r.src, r.target) for r in self.ex.external_refs], [
            (("preamble",), ("article", 3)), (("point", [2, 3]), ("point", [4, 2, 1]))])

    def test_ranges_and_lists(self):
        ex = ox.extract("Article 1\nScope\nSee points 4.2.1 to 4.2.5, 4.3.1 and 4.3.2, and Articles 2 and 3(1).\n"
                        "Article 2\nX\nArticle 3\nY\n", "inline")
        self.assertEqual([r.target for r in ex.refs],
                         [("point", [4, 2, 1]), ("point", [4, 2, 5]), ("point", [4, 3, 1]),
                          ("point", [4, 3, 2]), ("article", 2), ("article", 3)])

    def test_sentence_initial_point(self):
        ex = ox.extract("Article 1\nScope\nPoint 4.2.1 applies.\n", "inline")
        self.assertEqual([r.target for r in ex.refs], [("point", [4, 2, 1])])


class Checks(unittest.TestCase):
    def setUp(self):
        self.ex = extract()

    def test_dangling(self):
        self.assertEqual([(r.src, r.target) for r in ox.dangling(self.ex)], [
            (("article", 3), ("article", 4)), (("point", [1, 1]), ("point", [2, 2])),
            (("point", [2, 1]), ("appendix", "B"))])

    def test_numbering(self):
        self.assertEqual(ox.orphans(self.ex), [[3, 1, 1]])
        self.assertEqual(ox.sibling_gaps(self.ex), [[2, 3], [2, 3]])
        self.assertEqual(ox.duplicates(self.ex), [[2, 3]])
        self.assertTrue(ox.articles_consecutive(self.ex))


class LeanOutput(unittest.TestCase):
    def test_committed_module_is_current(self):
        """The Lean module built by `lake build` is what the extractor makes of the fixture now."""
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "Synthetic.lean"
            ox.main([str(FIXTURE), "--namespace", NAMESPACE, "--title", "Synthetic fixture",
                     "--source-name", SOURCE_NAME, "--lean", str(out)])
            self.assertEqual(out.read_text(encoding="utf-8"), GENERATED.read_text(encoding="utf-8"),
                             "rerun tools/oj_extract.py on the fixture (see scripts/check.sh)")

    def test_string_escaping(self):
        self.assertEqual(ox.lean_str('a "b" \\ c\nd'), '"a \\"b\\" \\\\ c\\nd"')


if __name__ == "__main__":
    unittest.main()
