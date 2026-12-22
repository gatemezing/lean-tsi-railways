"""Tests of tools/amendment_extract.py and tools/rinf_parameters.py, on synthetic text that imitates
the layout pdftotext gives of an amending act (not a legal text)."""

import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))

import amendment_extract as ae  # noqa: E402
import rinf_parameters as rp  # noqa: E402

ACT = """\
SYNTHETIC TEST FIXTURE. Not a legal text.

                                          Article 1
(1) the following Article 9a is inserted:

1.1.2.3.4 is a number before the Annex, not read.
\f1.1.2099 EN Official Journal of the European Union L 999/2

                                            ANNEX

The Annex to Regulation (EU) 2099/1 is amended as follows:

(1)   point 4.2 is replaced by the following:

      ‘4.2. H e a d i n g    s p a c e d

      The manager shall apply European Instruction 1, 2 or 7 and parameter 1.1.1.3.14.3.

      (2) The manager shall inform the undertaking.’;

(2)   in point 4.3.1, the table line ‘A long line’ is
      replaced by the following:

      ‘Line   4.3.1’

(3)   points 4.4.1 and 4.4.2 are deleted;
L 999/3 EN Official Journal of the European Union 1.1.2099

(4)   Appendix A is replaced by the following:

      ‘Appendix A

      1. FIRST

      1.1. Purpose
      This applies up to and including
      2.2. It is also applicable to version 3, read on.

      1.2. (not used)

      2. SECOND
      European Instruction 3, and then European Instructions 5 and 8.’;

(5)   the title of point 4.7.1 is modified as follows:

      ‘4.7.1. Title’;
"""


class Instructions(unittest.TestCase):
    def setUp(self):
        self.am = ae.extract(ACT, "fixture")

    def test_numbers_and_words(self):
        self.assertEqual([i.no for i in self.am.instructions], [1, 2, 3, 4, 5])
        self.assertEqual(self.am.instructions[0].words, "point 4.2 is replaced by the following:")

    def test_words_run_on_to_the_colon(self):
        # The words of (2) end on the next line, at the colon.
        self.assertEqual(self.am.instructions[1].words,
                         "in point 4.3.1, the table line ‘A long line’ is replaced by the following:")
        self.assertEqual(self.am.instructions[1].opening, "‘Line 4.3.1’")

    def test_opening_keeps_letter_spacing(self):
        self.assertEqual(self.am.instructions[0].opening, "‘4.2. H e a d i n g s p a c e d")

    def test_instruction_ended_by_a_semicolon_has_no_opening_of_its_own(self):
        self.assertEqual(self.am.instructions[2].words, "points 4.4.1 and 4.4.2 are deleted;")
        self.assertEqual(self.am.instructions[2].opening, "")

    def test_lists_in_replacement_texts_are_not_instructions(self):
        # "(2) The manager shall ..." in the text of (1) does not open an instruction: its words
        # do not open with what an instruction acts on.  The "(1)" of Article 1, before the
        # Annex, is not read either.
        self.assertEqual([i.no for i in self.am.instructions], [1, 2, 3, 4, 5])
        self.assertIn("(2) The manager shall inform the undertaking.’;", self.am.instructions[0].lines)

    def test_list_item_that_names_a_point_is_read_as_an_instruction(self):
        # A limit of the reading: "(3) point (a) of this list ..." opens like an instruction.
        # The Lean side requires the numbers 1 to 54 without a gap, so such a line breaks the
        # build rather than passing unseen.
        am = ae.extract(ACT.replace("(2) The manager shall inform the undertaking.",
                                    "(7) point (a) of this list names a point."), "fixture")
        self.assertEqual([i.no for i in am.instructions], [1, 7, 2, 3, 4, 5])

    def test_running_heads_are_dropped(self):
        self.assertFalse(any("Official Journal" in line
                             for i in self.am.instructions for line in i.lines))


class AppendixHeadings(unittest.TestCase):
    def setUp(self):
        self.am = ae.extract(ACT, "fixture")

    def test_headings_of_a_replaced_appendix(self):
        self.assertEqual([(n, no, h) for n, no, h in self.am.headings],
                         [(4, [1], "FIRST"), (4, [1, 1], "Purpose"), (4, [1, 2], "(not used)"),
                          (4, [2], "SECOND")])

    def test_number_wrapped_inside_a_paragraph_is_not_a_heading(self):
        # "2.2. It is also applicable ..." follows a line of the same paragraph.
        self.assertNotIn([2, 2], [no for _, no, _ in self.am.headings])

    def test_only_appendices_replaced_as_a_whole(self):
        # The heading of the point replaced by (1) is the opening of (1), not an appendix heading.
        self.assertNotIn([4, 2], [no for _, no, _ in self.am.headings])


class Citations(unittest.TestCase):
    def setUp(self):
        self.am = ae.extract(ACT, "fixture")

    def test_european_instructions(self):
        self.assertEqual(self.am.european_instructions, [(1, [1, 2, 7]), (4, [3, 5, 8])])

    def test_rinf_parameters(self):
        # The number before the Annex is not read; a date of three parts is not a parameter.
        self.assertEqual(self.am.rinf_parameters, [(1, [[1, 1, 1, 3, 14, 3]])])


class Lean(unittest.TestCase):
    def test_module(self):
        lean = ae.to_lean(ae.extract(ACT, "fixture"), "Test.Ns", "Fixture")
        self.assertIn("namespace Test.Ns", lean)
        self.assertIn('(1, "point 4.2 is replaced by the following:", "‘4.2. H e a d i n g s p a c e d")',
                      lean)
        self.assertIn("(4, [1, 2], \"(not used)\")", lean)
        self.assertIn("(1, [[1, 1, 1, 3, 14, 3]])", lean)


RINF = """\
      Number         Title                         Definition
      1.1.1.3.14     Signals                       A group heading.
      1.1.1.3.14.3   Location and orientation      Relative position to the line identified
                                                   under parameter 1.1.0.0.0.2
      1.1.1.3.14.3   Location and orientation      (the same row on the next page)
      1.2.0.0.0.5
                                                                    and Belgium until 1.1.2026
                                                                           1.2.1.1.1.16.13
"""


class RinfParameters(unittest.TestCase):
    def test_rows_at_the_margin(self):
        self.assertEqual(rp.parameters(RINF),
                         [[1, 1, 1, 3, 14], [1, 1, 1, 3, 14, 3], [1, 2, 0, 0, 0, 5]])

    def test_module(self):
        lean = rp.to_lean(rp.parameters(RINF), [], [], "Test.Rinf", "fixture", "0" * 64)
        self.assertIn("namespace Test.Rinf", lean)
        self.assertIn("[1, 1, 1, 3, 14, 3]", lean)


if __name__ == "__main__":
    unittest.main()
