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

    def test_articles_and_paragraphs(self):
        self.assertEqual([(a.no, a.heading, a.paragraphs) for a in self.ex.articles],
                         [(1, "Subject matter", []), (2, "Scope", [1, 2]), (3, "Entry into force", [])])

    def test_points_with_pages(self):
        self.assertEqual([(p.no, p.heading, p.page) for p in self.ex.points], [
            ([1], "INTRODUCTION", 2), ([1, 1], "Technical scope", 2), ([1, 2], "Geographical scope", 2),
            ([2], "FUNCTIONS", 2), ([2, 1], "General", 2), ([2, 3], "Data exchange", 3),
            ([2, 3], "Data quality", 3), ([3, 1, 1], "Orphan point", 3)])

    def test_out_of_order_heading_is_rejected_not_dropped(self):
        self.assertEqual(self.ex.rejected, ["1.4. Out of order"])

    def test_number_without_final_dot_is_rejected(self):
        ex = ox.extract("ANNEX\n4. REQUIREMENTS\n4.1. Data\n4.2 Path details\n", "inline")
        self.assertEqual([p.no for p in ex.points], [[4], [4, 1]])
        self.assertEqual(ex.rejected, ["4.2 Path details (number without a final dot)"])

    def test_numbered_sentence_is_not_a_heading(self):
        self.assertNotIn([1], [p.no for p in self.ex.points[1:]])

    def test_appendices_parts_and_indexes(self):
        self.assertEqual([(a.label, a.heading, a.page) for a in self.ex.appendices],
                         [("A", "List of requirements", 3), ("A.1", "Mandatory requirements", 3)])
        self.assertEqual(self.ex.indexes, ["1", "2"])

    def test_table_of_contents(self):
        self.assertEqual([(e.label, e.heading, e.page) for e in self.ex.toc], [
            ("1", "Introduction", 2), ("1.1", "Technical scope", 2), ("1.2", "Geographical scope", 2),
            ("2", "Functions", 2), ("2.1", "General requirements", 2), ("2.2", "Interfaces", 3),
            ("2.3", "Data exchange", 2), ("A", "LIST OF REQUIREMENTS", 3)])

    def test_toc_entry_without_leaders_and_wrapped(self):
        # As in the TEL TSI: an entry whose page number is set apart without dot leaders, and
        # an entry with only two leaders.
        ex = ox.extract("ANNEX\nTABLE OF CONTENTS\n"
                        "A.2   Requirements related to capacity management, train preparation        72\n"
                        "APPENDIX E ACCURACY OF FORECAST INFORMATION . .        82\n"
                        "1. INTRODUCTION\n", "inline")
        self.assertEqual([(e.label, e.heading, e.page) for e in ex.toc], [
            ("A.2", "Requirements related to capacity management, train preparation", 72),
            ("E", "ACCURACY OF FORECAST INFORMATION", 82)])

    def test_letter_spaced_heading_takes_the_spacing_of_the_table(self):
        ex = ox.extract("ANNEX\nTABLE OF CONTENTS\n"
                        "3.2.1.    Wagon departure from origin . . . . . . 50\n"
                        "3.2.1. Wagon depar ture from or igin\n", "inline")
        self.assertEqual([p.heading for p in ex.points], ["Wagon departure from origin"])
        self.assertEqual(len(ex.respaced), 1)

    def test_page_furniture_removed(self):
        lines = [line for _, line, _ in ox.clean_lines(FIXTURE.read_text(encoding="utf-8"))]
        for noise in ("EN", "L series", "OJ L, 1.1.2099", "1/3", "2/3"):
            self.assertNotIn(noise, lines)
        self.assertFalse(any(x.startswith("ELI: ") for x in lines))


class References(unittest.TestCase):
    def setUp(self):
        self.ex = extract()

    def test_internal(self):
        self.assertEqual([(r.src, r.target) for r in self.ex.refs], [
            (("article", 2), ("point", [1, 1])), (("article", 2), ("point", [2, 1])),
            (("article", 2), ("appendix", "A")), (("article", 2), ("index", "2")),
            (("article", 2), ("paragraph", 2, 1)), (("article", 2), ("paragraph", 2, 3)),
            (("article", 3), ("paragraph", 2, 1)), (("article", 3), ("article", 4)),
            (("article", 3), ("paragraph", 2, 5)),
            (("point", [1, 1]), ("point", [2, 2])),
            (("point", [2, 1]), ("appendix", "A")), (("point", [2, 1]), ("appendix", "B")),
            (("point", [2, 3]), ("point", [2, 1])),
            (("appendix", "A.1"), ("index", "1")), (("appendix", "A.1"), ("index", "3"))])

    def test_wrapped_reference_is_a_reference_not_a_heading(self):
        # "... defined in point" / "2.2." in the fixture
        self.assertIn((("point", [1, 1]), ("point", [2, 2])), [(r.src, r.target) for r in self.ex.refs])
        self.assertNotIn([2, 2], [p.no for p in self.ex.points])

    def test_references_into_other_acts_are_separate(self):
        self.assertEqual([(r.src, r.target) for r in self.ex.external_refs], [
            (("preamble",), ("article", 3)), (("point", [2, 3]), ("point", [4, 2, 1]))])

    def test_index_of_another_act(self):
        # Recital (40) of the TEL TSI: indexes of an appendix of the CCS TSI.
        ex = ox.extract("Whereas: index [33] of Appendix A to that Annex, and index [4] referred to in "
                        "the Appendix A to that Annex.\nHAS ADOPTED THIS REGULATION:\n", "inline")
        self.assertEqual(ex.refs, [])
        self.assertEqual([r.target for r in ex.external_refs],
                         [("appendix", "A"), ("appendix", "A"), ("index", "33"), ("index", "4")])

    def test_column_citing_another_tsi_is_external(self):
        # Appendix A.2 of the TEL TSI: the right-hand column cites points of the OPE TSI, the
        # column under "Reference in the Telematics TSI" points of the act.
        ex = ox.extract(
            "ANNEX\n1. INTRODUCTION\nAppendix A\nInterfaces\nA.2 Capacity\n"
            "    Requirement     Reference in the Telematics TSI          Reference in the OPE TSI\n"
            "    Preparation     2.5.1     Train composition                Appendix J      Composition\n"
            "    Reporting       2.6.8     Historical record                4.2.3.5         Data recording\n"
            "                    Appendix E Accuracy\n"
            "OJ L, 10.2.2026\n", "inline")
        self.assertEqual([(r.src, r.target) for r in ex.refs], [
            (("appendix", "A.2"), ("point", [2, 5, 1])), (("appendix", "A.2"), ("point", [2, 6, 8])),
            (("appendix", "A.2"), ("appendix", "E"))])
        self.assertIn((("appendix", "A.2"), ("point", [2, 6, 8])),
                      [(r.src, r.target) for r in ox.dangling(ex)])

    def test_mandatory_standard_point_is_not_a_point_of_the_act(self):
        # Appendix C.1 of the TEL TSI, index [2]: "2.3.1" is a point of ERA/TD/CCT.
        ex = ox.extract(
            "ANNEX\n3. FREIGHT\nAppendix C\nDocuments\nC.1 Common\n"
            "    Index     Characteristics to be assessed      Telematics TSI point      Mandatory standard point\n"
            "    [2]       Identifiers of ILUs                 3.3.3(3)(a)        2.3.1\n"
            "              Availability and reservation        4.5.2, 4.5.3            2, 3\n", "inline")
        self.assertEqual([r.target for r in ex.refs],
                         [("point", [3, 3, 3]), ("point", [4, 5, 2]), ("point", [4, 5, 3])])

    def test_ranges_and_lists(self):
        ex = ox.extract("Article 1\nScope\nSee points 4.2.1 to 4.2.5, 4.3.1 and 4.3.2, and Articles 2 and 3(1).\n"
                        "Article 2\nX\nArticle 3\nY\n", "inline")
        self.assertEqual([r.target for r in ex.refs],
                         [("article", 2), ("paragraph", 3, 1), ("point", [4, 2, 1]), ("point", [4, 2, 5]),
                          ("point", [4, 3, 1]), ("point", [4, 3, 2])])

    def test_paragraph_range_of_an_article(self):
        ex = ox.extract("Article 1\nApplication\nArticle 9(3) to (6) shall apply.\nArticle 9\nX\n", "inline")
        self.assertEqual([r.target for r in ex.refs], [("paragraph", 9, 3), ("paragraph", 9, 6)])

    def test_sentence_initial_point(self):
        ex = ox.extract("Article 1\nScope\nPoint 4.2.1 applies.\n", "inline")
        self.assertEqual([r.target for r in ex.refs], [("point", [4, 2, 1])])


class Amendments(unittest.TestCase):
    """Features of amended and draft acts: inserted articles, paragraph chains, placeholders."""

    def test_inserted_article_is_its_own_article(self):
        ex = ox.extract("Article 1\nScope\n1. See Article 2a(2) and Article 3a.\nArticle 2\nX\n"
                        "Article 2a\nReview\n1. One.\n2. Two.\nArticle 3\nY\n", "inline")
        self.assertEqual([(a.no, a.letter, a.paragraphs) for a in ex.articles],
                         [(1, "", [1]), (2, "", []), (2, "a", [1, 2]), (3, "", [])])
        self.assertEqual(ex.rejected, [])
        self.assertEqual([r.target for r in ox.dangling(ex)], [("lettered", 3, "a")])
        self.assertTrue(ox.articles_consecutive(ex))

    def test_paragraph_chain_belongs_to_the_article_it_follows(self):
        ex = ox.extract("Article 1\nScope\n1. One.\n2. Two.\n3. Three.\n4. Four.\nArticle 2\nApplication\n"
                        "Article 1, paragraph 2, subparagraph 2 of paragraph 3, and paragraph 4 to 5 shall apply.\n",
                        "inline")
        self.assertEqual([r.target for r in ex.refs], [("article", 1), ("paragraph", 1, 2), ("paragraph", 1, 3),
                                                       ("paragraph", 1, 4), ("paragraph", 1, 5)])
        self.assertEqual([r.target for r in ox.dangling(ex)], [("paragraph", 1, 5)])

    def test_placeholder_act_name_is_another_act(self):
        ex = ox.extract("Article 1\nScope\nArticle 12 of [ABC TSI] and point 4.4.1 of [XYZ Regulation] apply.\n", "inline")
        self.assertEqual(ex.refs, [])
        self.assertEqual(len(ex.external_refs), 2)

    def test_one_letter_index(self):
        ex = ox.extract("ANNEX\n1. SCOPE\nAs listed in Appendix A, index [A].\nAppendix A\nList\n"
                        "[A] Reference document, version 1\n", "inline")
        self.assertEqual(ex.indexes, ["A"])
        self.assertEqual(ox.dangling(ex), [])

    def test_numbered_list_item_in_sequence_is_a_point(self):
        ex = ox.extract("ANNEX\n3. DATA\n3.1. Elements\n3.2. Rules\n3.2.1. Data shall be complete,\n"
                        "3.2.2. Data shall be accurate,\n3.3. Quality\n", "inline")
        self.assertEqual([p.no for p in ex.points], [[3], [3, 1], [3, 2], [3, 2, 1], [3, 3]])
        self.assertEqual(ex.rejected, [])


class Checks(unittest.TestCase):
    def setUp(self):
        self.ex = extract()

    def test_dangling(self):
        self.assertEqual([(r.src, r.target) for r in ox.dangling(self.ex)], [
            (("article", 2), ("paragraph", 2, 3)), (("article", 3), ("article", 4)),
            (("article", 3), ("paragraph", 2, 5)), (("point", [1, 1]), ("point", [2, 2])),
            (("point", [2, 1]), ("appendix", "B")), (("appendix", "A.1"), ("index", "3"))])

    def test_numbering(self):
        self.assertEqual(ox.orphans(self.ex), [[3, 1, 1]])
        self.assertEqual(ox.sibling_gaps(self.ex), [[2, 3], [2, 3]])
        self.assertEqual(ox.duplicates(self.ex), [[2, 3]])
        self.assertTrue(ox.articles_consecutive(self.ex))
        self.assertEqual(ox.paragraph_gaps(self.ex), [])

    def test_table_of_contents_against_body(self):
        self.assertEqual(ox.toc_missing(self.ex), ["3.1.1", "A.1"])
        self.assertEqual(ox.toc_extra(self.ex), ["2.2"])
        # "General" is a prefix of "General requirements"; "Data quality" is not "Data exchange".
        self.assertEqual(ox.toc_heading_mismatches(self.ex), ["2.3"])
        self.assertEqual(ox.toc_page_mismatches(self.ex), ["2.3"])

    def test_headings_agree_ignores_case_and_spaces(self):
        self.assertTrue(ox.headings_agree("WAGON DEPARTURE", "Wagon depar ture from origin"))
        self.assertFalse(ox.headings_agree("Train arrivals", "Train departures"))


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


REPLACED = ROOT / "tests" / "fixtures" / "synthetic_replaced.txt"


def replaced(label: str = "I", text: str | None = None):
    text = REPLACED.read_text(encoding="utf-8") if text is None else text
    return ox.extract(ox.replaced_annex(text, label), "fixture", replaced=True)


class ReplacedAnnex(unittest.TestCase):
    """--replaced-annex: an Annex that an amending act puts in place, read on a synthetic fixture."""

    def setUp(self):
        self.ex = replaced()

    def test_only_the_annex_named_is_read(self):
        self.assertEqual([p.no for p in replaced("II").points], [[1]])
        self.assertEqual(replaced("II").points[0].heading, "GENERAL")
        with self.assertRaises(ValueError):
            ox.replaced_annex(REPLACED.read_text(encoding="utf-8"), "III")

    def test_pages_are_kept(self):
        self.assertEqual([(p.no, p.page) for p in self.ex.points],
                         [([1], 2), ([1, 1], 2), ([2], 2), ([2, 1], 2), ([2, 2], 3)])

    def test_table_of_contents_without_heading(self):
        self.assertEqual([(t.label, t.heading, t.page) for t in self.ex.toc], [
            ("1", "INTRODUCTION", 2), ("1.1", "Scope", 2), ("2", "REQUIREMENTS", 2), ("2.1", "General", 2),
            ("2.2", "Testing", 3), ("A", "Specifications", 3), ("B", "", 4), ("B1", "Transitions", 4)])
        self.assertEqual((ox.toc_missing(self.ex), ox.toc_extra(self.ex)), ([], []))
        self.assertEqual((ox.toc_heading_mismatches(self.ex), ox.toc_page_mismatches(self.ex)), ([], []))

    def test_appendices_in_order_with_footnote_mark(self):
        # "Appendix A (1)": a footnote mark; "Appendix E" alone, after Appendix A: a table cell.
        # Appendix B has no title: the part after it is not taken for one.
        self.assertEqual([(a.label, a.heading) for a in self.ex.appendices],
                         [("A", "Specifications"), ("B", ""), ("B1", "Transitions")])

    def test_heading_after_a_page_break(self):
        # The line before "2.2." ends with ",", but on the page before: it is not a reference
        # wrapped onto "2.2.", so the next line is its heading.
        self.assertIn(([2, 2], "Testing"), [(p.no, p.heading) for p in self.ex.points])
        text = REPLACED.read_text(encoding="utf-8")
        p1, p2, p3, p4 = text.split("\f")
        same_page = replaced(text="\f".join([p1, p2 + p3, p4]))
        self.assertNotIn([2, 2], [p.no for p in same_page.points])

    def test_articles_and_points_of_a_specification_are_external(self):
        ext = [(r.src, r.target) for r in self.ex.external_refs]
        self.assertIn((("point", [1, 1]), ("article", 2)), ext)
        self.assertIn((("point", [2, 1]), ("point", [3, 1, 2, 3])), ext)  # "Index 7, point 3.1.2.3"
        self.assertIn((("appendix", "A"), ("point", [3, 1])), ext)  # Table A 1: "3 (point 3.1)"
        self.assertEqual([(r.src, r.target) for r in ox.dangling(self.ex)], [
            (("point", [2, 1]), ("point", [9, 9])), (("appendix", "A"), ("appendix", "E")),
            (("appendix", "B1"), ("point", [6, 6]))])

    def test_generic_mode_misreads_it(self):
        # Without --replaced-annex the same text yields no table of contents.
        ex = ox.extract(ox.replaced_annex(REPLACED.read_text(encoding="utf-8"), "I"), "fixture")
        self.assertEqual(ex.toc, [])

    def test_cli_refuses_drop_struck_with_replaced_annex(self):
        with self.assertRaises(SystemExit):
            ox.main([str(REPLACED), "--replaced-annex", "I", "--drop-struck", "--namespace", "X"])



CONSOLIDATED = ROOT / "tests" / "fixtures" / "synthetic_consolidated.txt"


class Consolidated(unittest.TestCase):
    """--consolidated and --omit-table: a consolidated version on EUR-Lex, read on a synthetic fixture."""

    def setUp(self):
        self.text = CONSOLIDATED.read_text(encoding="utf-8")
        self.clean = ox.consolidated(self.text)
        self.ex = ox.extract(self.clean, "fixture", omit_table="Table 1")

    def test_cover_headers_and_marks_removed(self):
        self.assertEqual(self.clean.count("\f"), self.text.count("\f"))  # pages kept
        self.assertNotIn("no legal effect", self.clean)  # the cover page, before the first ▼B
        self.assertNotIn("02099R0001 — EN", self.clean)
        self.assertNotIn("▼", self.clean)
        self.assertNotIn("►", self.clean)
        self.assertNotIn("◄", self.clean)
        # The words a mark surrounds stay where they were, so that table columns keep their place.
        raw = next(l for l in self.text.split("\n") if "register keeper" in l)
        line = next(l for l in self.clean.split("\n") if "register keeper" in l)
        self.assertEqual(line.index("shall keep"), raw.index("shall keep"))

    def test_not_a_consolidated_version(self):
        with self.assertRaises(ValueError):
            ox.consolidated(FIXTURE.read_text(encoding="utf-8"))

    def test_articles_with_an_inserted_one(self):
        self.assertEqual([(a.no, a.letter, a.heading, a.paragraphs) for a in self.ex.articles], [
            (1, "", "Subject matter", [1, 2]), (2, "", "Keepers", []), (2, "a", "Vocabulary", []),
            (3, "", "Entry into force", [])])

    def test_table_left_out(self):
        # Rows of Table 1 ("1.1.0.0.0.1", "1.2") are not points; the point after the table is.
        self.assertEqual([p.no for p in self.ex.points], [[1], [2], [2, 1], [3]])
        self.assertGreater(self.ex.omitted, 0)
        # Read as text, the cells' references would be taken for references of point 2.1.
        whole = ox.extract(self.clean, "fixture")
        self.assertEqual(whole.omitted, 0)
        self.assertIn((("point", [2, 1]), ("index", "C")), [(r.src, r.target) for r in whole.refs])
        self.assertNotIn((("point", [2, 1]), ("index", "C")), [(r.src, r.target) for r in self.ex.refs])

    def test_appendix_parts_and_indexes(self):
        self.assertEqual([a.label for a in self.ex.appendices], ["A", "A-1", "A-2"])
        self.assertEqual(self.ex.indexes, ["A", "B", "B.1", "C", "1", "1.1"])

    def test_references(self):
        self.assertEqual([(r.src, r.target) for r in self.ex.refs], [
            (("article", 1), ("article", 2)), (("article", 2), ("article", 1)),
            (("lettered", 2, "a"), ("appendix", "A-1")), (("lettered", 2, "a"), ("index", "A")),
            (("point", [2, 1]), ("appendix", "A-1")), (("point", [2, 1]), ("index", "B")),
            (("point", [3]), ("point", [2, 1]))])
        # "TSI CCS point 9.9.9" and "TSI CCS, Appendix A, index [4]" are points of another act.
        ext = [(r.src, r.target) for r in self.ex.external_refs]
        self.assertIn((("point", [1]), ("point", [9, 9, 9])), ext)
        self.assertIn((("appendix", "A-1"), ("index", "4")), ext)
        self.assertEqual(ox.dangling(self.ex), [])

    def test_cli_refuses_consolidated_with_drop_struck(self):
        with self.assertRaises(SystemExit):
            ox.main([str(CONSOLIDATED), "--consolidated", "--drop-struck", "--namespace", "X"])


if __name__ == "__main__":
    unittest.main()
