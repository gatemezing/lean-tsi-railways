"""Tests of tools/build_site.py, with fixture data (not the real register)."""

import copy
import json
import sys
import tempfile
import unittest
from html.parser import HTMLParser
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))

import build_site as bs  # noqa: E402

DATA = json.loads((ROOT / "tests" / "fixtures" / "site-data.json").read_text(encoding="utf-8"))
DEFECT = {
    "id": "TEL-T1", "tsi": "TEL", "section": "Annex, point 9.9.9",
    "title": "Fixture flaw <script>alert(1)</script>", "kind": "normative", "effect": "divergent",
    "passage": "Fixture passage & \"quotes\"", "lean": "LeanTsiRailways.Register.taf_tap_replaced_by_tel",
    "earlier_reports": "", "analysis": ["first point"],
}
VOID = {"meta", "link", "br", "img", "input", "hr"}


class Balanced(HTMLParser):
    """Fails on a closing tag that does not match the innermost open tag."""

    def __init__(self):
        super().__init__()
        self.stack, self.errors = [], []

    def handle_starttag(self, tag, attrs):
        if tag not in VOID:
            self.stack.append(tag)

    def handle_endtag(self, tag):
        if not self.stack or self.stack[-1] != tag:
            self.errors.append(f"</{tag}> with open {self.stack[-3:]}")
        else:
            self.stack.pop()


def build(defects, data=DATA):
    tmp = tempfile.TemporaryDirectory()
    out = Path(tmp.name) / "public"
    try:
        bs.build(data, defects, ROOT, out, "20 December 2026", "https://example.org/repo")
    except Exception:
        tmp.cleanup()
        raise
    return tmp, out


class Site(unittest.TestCase):
    def setUp(self):
        self.tmp, self.out = build([DEFECT])

    def tearDown(self):
        self.tmp.cleanup()

    def test_pages(self):
        for p in ("index.html", "defects.html", "specs.html", "style.css", "defects.js", "lean/index.html",
                  "lean/LeanTsiRailways/Register.lean.html", "coverage/tel.html"):
            self.assertTrue((self.out / p).is_file(), p)

    def test_html_is_balanced(self):
        for f in self.out.rglob("*.html"):
            p = Balanced()
            p.feed(f.read_text(encoding="utf-8"))
            self.assertEqual(p.errors, [], f)
            self.assertEqual(p.stack, [], f)

    def test_no_broken_links(self):
        self.assertEqual(bs.check_links(self.out), [])

    def test_defect_entry_is_escaped_and_linked(self):
        page = (self.out / "defects.html").read_text(encoding="utf-8")
        self.assertIn('id="TEL-T1"', page)
        self.assertNotIn("<script>alert(1)</script>", page)
        self.assertIn("&lt;script&gt;alert(1)&lt;/script&gt;", page)
        self.assertIn("lean/LeanTsiRailways/Register.lean.html#L", page)
        self.assertIn('data-k="normative"', page)

    def test_sources_note_is_escaped(self):
        page = (self.out / "specs.html").read_text(encoding="utf-8")
        self.assertIn("fixture &lt;b&gt;note&lt;/b&gt;", page)

    def test_repealed_act_shows_repealing_act(self):
        page = (self.out / "specs.html").read_text(encoding="utf-8")
        self.assertIn("Repealed by", page)
        self.assertIn("CELEX:32026R0253", page)

    def test_line_anchors(self):
        page = (self.out / "lean/LeanTsiRailways/Register.lean.html").read_text(encoding="utf-8")
        self.assertIn('id="L1"', page)


class Validation(unittest.TestCase):
    def test_empty_defects_page(self):
        tmp, out = build([])
        with tmp:
            self.assertIn("No flaws are published yet", (out / "defects.html").read_text(encoding="utf-8"))

    def assertRejected(self, change, message):
        d = dict(DEFECT, **change)
        with self.assertRaisesRegex(ValueError, message):
            tmp, _ = build([d])
            tmp.cleanup()

    def test_unknown_theorem_rejected(self):
        self.assertRejected({"lean": "LeanTsiRailways.Register.no_such_theorem"}, "not in the sources")

    def test_bad_kind_rejected(self):
        self.assertRejected({"kind": "serious"}, "unknown kind")

    def test_bad_effect_rejected(self):
        self.assertRejected({"effect": "maybe"}, "unknown effect")

    def test_unknown_tsi_rejected(self):
        self.assertRejected({"tsi": "XYZ"}, "unknown TSI")

    def test_missing_passage_rejected(self):
        self.assertRejected({"passage": ""}, "missing passage")

    def test_duplicate_id_rejected(self):
        with self.assertRaisesRegex(ValueError, "duplicate id"):
            tmp, _ = build([DEFECT, DEFECT])
            tmp.cleanup()

    def test_check_without_theorem_rejected(self):
        data = copy.deepcopy(DATA)
        data["checks"][0]["theorem"] = "LeanTsiRailways.Register.missing"
        with self.assertRaisesRegex(ValueError, "has no theorem"):
            tmp, _ = build([], data)
            tmp.cleanup()


class Helpers(unittest.TestCase):
    def test_broken_link_detected(self):
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp)
            (out / "a.html").write_text('<a href="b.html">x</a><a href="a.html#nope">y</a><a id="ok" href="#ok">z</a>')
            self.assertEqual(sorted(bs.check_links(out)), ["a.html: a.html#nope (no anchor)", "a.html: b.html"])

    def test_articles_table(self):
        tel = {"articles": [{
            "place": "Article 9(7)", "kind": "obligation", "bearers": ["infrastructure manager"],
            "processes": [], "refs": ["Annex, point 1.2"], "appliesFrom": "2026-03-02",
            "deadline": "2026-09-02", "uses": ["Article 9(1)"], "quotes": ["Fixture <words> & more"]}],
            "tests": {"kindsQuoted": True, "bearersAndProcessesNamed": True, "variantStakeholder": []}}
        html = bs.build_articles(tel)
        self.assertIn("2 September 2026", html)
        self.assertIn("Article 9(1) (needed)", html)
        self.assertIn("Fixture &lt;words&gt; &amp; more", html)
        self.assertRegex(html, r"not proved:\s+pass\.")
        tel["tests"]["kindsQuoted"] = False
        self.assertIn("FAIL", bs.build_articles(tel))
        self.assertEqual(bs.build_articles({}), "")

    def test_annex_tables(self):
        tel = {"annex": {
            "provisions": [{"place": "point 2.3.2(2)", "kind": "obligation", "bearers": ["applicant"],
                            "quotes": ["To request a path, <the applicant> shall send"]}],
            "exchanges": [{"place": "point 2.3.2(2)", "senders": ["applicant"],
                           "messages": ["PathRequestMessage"], "receivers": []}],
            "tests": {"kindsQuoted": True, "bearersNamed": True, "messagesNamed": True,
                      "citationsQuoted": True, "misprinted": ["point 2.6.5(2)"]}}}
        html = bs.build_annex(tel)
        self.assertNotIn("Appendix A)", html)
        self.assertNotIn("Appendix G)", html)
        tel["annex"]["interfaces"] = [{"part": "A.2", "tsi": "OPE", "requirement": "Fixture <requirement>",
                                       "tel": ["Annex, point 2.1 Object identifiers"],
                                       "other": ["4.2.3.2 Identification of trains"]}]
        tel["annex"]["milestones"] = [
            {"point": "Annex, point 2.1", "services": "", "date": "2029-03-04", "quote": "2.1 – Fixture 4.3.2029"},
            {"point": "Annex, point 3.3.4", "services": "", "date": None, "quote": "3.3.4 – Fixture -/-"}]
        html = bs.build_annex(tel)
        self.assertIn("Fixture &lt;requirement&gt;", html)
        self.assertIn("4.2.3.2 Identification of trains", html)
        self.assertIn("4 March 2029", html)
        self.assertRegex(html, r"<td>none</td><td><q>3\.3\.4 – Fixture -/-</q>")
        self.assertIn("1 provisions", html)
        self.assertIn("PathRequestMessage", html)
        self.assertIn("&lt;the applicant&gt;", html)
        self.assertRegex(html, r"not proved:\s+pass\.")
        self.assertIn("point 2.6.5(2)", html)
        tel["annex"]["tests"]["messagesNamed"] = False
        self.assertIn("FAIL", bs.build_annex(tel))
        self.assertEqual(bs.build_annex({}), "")

    def test_ope_section(self):
        act = {"short": "(EU) 2099/1", "url": "https://example.org/act"}
        ope = {"act": act, "published": "2099-01-01", "entryIntoForce": "2099-01-21",
               "dated": [{"place": "Article 5a", "date": "2099-06-30", "deleted": False, "quote": "By <30 June>"},
                         {"place": "point 7.1", "date": "2098-01-01", "deleted": True, "quote": "Fixture & old"}],
               "inserted": [{"article": "5a", "kind": "obligation", "bearers": ["Member State"],
                             "deadline": "2099-06-30", "quote": "each Member State shall notify"}],
               "instructions": [{"no": 1, "op": "replace", "targets": ["1.3"], "part": False,
                                 "words": "point 1.3 is replaced by the following:"},
                                {"no": 2, "op": "delete", "targets": ["4.2"], "part": True,
                                 "words": "in point 4.2, the <second> paragraph is deleted;"}],
               "headingChecks": [{"by": "Table of point 3.2", "point": "4.2.1.2", "agrees": False}],
               "appendixAHeadings": 3, "europeanInstructionsInAppendixA": [1, 2],
               "rinfParametersCited": 4, "rinfParametersDefined": 9, "outOfOrder": [[2, 1]]}
        html = bs.build_ope_section(ope)
        self.assertIn("21 January 2099", html)
        self.assertIn("By &lt;30 June&gt;", html)
        self.assertIn("deleted by the act", html)
        self.assertIn("deleted (in part)", html)
        self.assertIn("the &lt;second&gt; paragraph", html)
        self.assertIn("<td>DIFFERS</td>", html)
        self.assertIn("Out of order: (2) before (1).", html)
        self.assertIn("2 instructions", html)
        checker = Balanced()
        checker.feed(html)
        self.assertEqual(checker.errors, [])
        self.assertNotIn("coverage/", html)
        act["celex"] = "32099R0001"
        self.assertIn('href="coverage/amend.html"', bs.build_ope_section(ope, {"32099R0001": "amend"}))
        ope["outOfOrder"] = []
        self.assertIn("Out of order: none.", bs.build_ope_section(ope))
        self.assertEqual(bs.build_ope_section(None), "")

    def test_ccs_section(self):
        act = {"short": "(EU) 2099/2", "url": "https://example.org/act2"}
        lay = {"points": 3, "appendices": 1, "tocEntries": 2, "references": 4, "tocMissing": 1,
               "tocMissingBelowLevel3": 1, "tocOther": 0, "orphans": 0, "numberingGaps": 0, "duplicates": 0,
               "dangling": [{"from": "Annex I, Appendix B1", "to": "Annex I, point 9.9"}]}
        ccs = {"act": act, "adopted": "2099-01-01", "published": "2099-02-01", "entryIntoForce": "2099-02-21",
               "instructions": [{"no": "(1)", "target": "Annex <I>", "op": "replace", "quote": "Annex I & more"}],
               "articleCitations": [{"in": "Article 2", "point": "7.1", "exists": True, "quote": "point 7.1"},
                                    {"in": "Article 3", "point": "6.9", "exists": False, "quote": "point 6.9"}],
               "annexI": lay, "annexII": dict(lay, dangling=[], tocMissing=2, tocMissingBelowLevel3=1),
               "tables": {"a1Rows": 5, "a1Deleted": ["4.1 a"], "a2Rows": 7, "a2Reserved": ["3"], "a2Deleted": 1,
                          "standards": 2, "rowCitations": 9, "indexCitations": 4, "unresolved": 0,
                          "toReserved": [{"row": "4.2 a", "index": "3"}], "unlisted": 0,
                          "citationsUnresolved": 0, "uncited": 1, "indexCitationsUnresolved": 0}}
        html = bs.build_ccs_section(ccs)
        self.assertIn("21 February 2099", html)
        self.assertIn("Annex &lt;I&gt;", html)
        self.assertIn("Annex I &amp; more", html)
        self.assertIn("<td>NO</td>", html)
        self.assertIn("Annex I, Appendix B1 cites Annex I, point 9.9", html)
        self.assertIn("4.2 a (index 3)", html)
        self.assertIn("(1 of them of the first three levels)", html)
        self.assertEqual(html.count("of them of the first three levels"), 1)
        self.assertIn("1 (all of the fourth level or below", html)
        self.assertIn("annex1_dangling_explained", html)
        checker = Balanced()
        checker.feed(html)
        self.assertEqual(checker.errors, [])
        self.assertNotIn("coverage/", html)
        act["celex"] = "32099R0002"
        self.assertIn('href="coverage/ccs.html"', bs.build_ccs_section(ccs, {"32099R0002": "ccs"}))
        self.assertEqual(bs.build_ccs_section(None), "")

    def test_rinf_section(self):
        act = {"short": "(EU) 2099/3", "url": "https://example.org/act3"}
        thm = "LeanTsiRailways.Related.Rinf.obs_x"
        rinf = {"act": act, "adopted": "2099-01-01", "published": "2099-01-10", "entryIntoForce": "2099-01-30",
                "appliesFrom": "2099-01-30", "consolidated": "2099-05-01", "m1Published": "2099-04-11",
                "provisions": [{"place": "Article 2(3)", "kind": "obligation", "bearers": ["Agency"],
                                "deadline": "2099-06-16", "origin": "2099/3", "quote": "shall <act> & more"},
                               {"place": "Article 1(1)", "kind": "rule", "bearers": [], "deadline": None,
                                "origin": "2099/3", "quote": "rule"}],
                "layout": {"articles": 3, "points": 4, "appendices": 1, "indexes": 2, "references": 5, "dangling": 0},
                "table1": {"rows": 9, "parameters": 7, "outOfOrder": [{"row": "1.1.2", "before": "1.1.1"}],
                           "orphans": ["1.1.3.1"], "leavesWithoutDeadline": ["1.1.4"],
                           "citedIndexes": ["A-1 [B]"], "unresolvedIndexes": 0, "ccsCited": ["point 6.1"]},
                "appendixA": {"entries": 2, "pointsMissing": [{"entry": "C.8", "point": "1.1.9"}],
                              "ccsIndexes": [{"entry": "D", "index": "77", "reference": "SYN-77", "version": "5.1"},
                                             {"entry": "E", "index": "99", "reference": None, "version": None}],
                              "ccsMismatches": 1},
                "observations": [{"theorem": thm, "statement": "An <observation>"}]}
        thms = {thm: {"file": "LeanTsiRailways/Related/Rinf.lean", "line": 7, "doc": ""}}
        html = bs.build_rinf_section(rinf, thms)
        self.assertIn("16 June 2099", html)
        self.assertIn("shall &lt;act&gt; &amp; more", html)
        self.assertIn("1.1.2 before 1.1.1", html)
        self.assertIn("[C.8] cites 1.1.9", html)
        self.assertIn("<td>no row</td>", html)
        self.assertIn("An &lt;observation&gt;", html)
        self.assertIn('href="lean/LeanTsiRailways/Related/Rinf.lean.html#L7"', html)
        checker = Balanced()
        checker.feed(html)
        self.assertEqual(checker.errors, [])
        self.assertNotIn("coverage/", html)
        act["celex"] = "32099R0003"
        self.assertIn('href="coverage/rinf.html"', bs.build_rinf_section(rinf, thms, {"32099R0003": "rinf"}))
        self.assertEqual(bs.build_rinf_section(None, thms), "")
        with self.assertRaises(SystemExit):
            bs.build_rinf_section(rinf, {})

    def test_fmt_date(self):
        self.assertEqual(bs.fmt_date("2026-02-06"), "6 February 2026")
        self.assertEqual(bs.fmt_date(None), "date not recorded")

    def test_markdown_table_and_links(self):
        out = bs.markdown("# T\n\n| a | b |\n|---|---|\n| `x` | [l](other.md) |\n\n- one\n- two\n")
        self.assertIn("<h1>T</h1>", out)
        self.assertIn("<td><code>x</code></td>", out)
        self.assertIn('<a href="other.html">l</a>', out)
        self.assertIn("<ul><li>one</li><li>two</li></ul>", out)

    def test_theorem_index_reads_namespaces_and_docs(self):
        idx = bs.theorem_index(ROOT)
        t = idx["LeanTsiRailways.Specs.Tel.title_names_tsis"]
        self.assertEqual(t["file"], "LeanTsiRailways/Specs/Tel.lean")
        self.assertTrue(t["doc"].startswith("The title names the act"))


if __name__ == "__main__":
    unittest.main()
