import LeanTsiRailways.Specs.Ope

/-! Tests of `Specs.Ope`.  The mutation tests use made-up instructions, headings, openings and
    numbers, not words of the act, to show that each check fails on what it should catch, so
    that the checks on the act are not vacuous. -/

namespace LeanTsiRailwaysTests.Ope

open LeanTsiRailways.Core LeanTsiRailways.Register LeanTsiRailways.Specs.Ope

def synI (no : Nat) (t : Place) (op : Op := .replace) (part : Bool := false) : Instruction :=
  ⟨no, op, [t], part⟩

/-! ### Order of the instructions -/

-- In the order of the Annex: points by number, then appendices by letter.
theorem in_order : outOfOrder [synI 1 (.point [4, 2, 3, 4, 3]), synI 2 (.point [4, 2, 3, 5, 1]),
    synI 3 (.appendix "A"), synI 4 (.appendix "B")] = [] := by decide +kernel
-- Two points swapped, as (25) and (26) are.
theorem swapped_points : outOfOrder [synI 1 (.point [4, 2, 3, 5, 1]),
    synI 2 (.point [4, 2, 3, 4, 3])] = [(1, 2)] := by decide +kernel
-- An appendix before a point.
theorem appendix_before_point : outOfOrder [synI 1 (.appendix "A"), synI 2 (.point [7, 1])] =
    [(1, 2)] := by decide +kernel
-- A chapter before its own points is in order; a subpoint before its point is not.
theorem chapter_then_point : outOfOrder [synI 1 (.chapter 2), synI 2 (.point [2, 1])] = [] := by
  decide +kernel
theorem subpoint_then_point : outOfOrder [synI 1 (.point [4, 2, 1]), synI 2 (.point [4, 2])] =
    [(1, 2)] := by decide +kernel

/-! ### Subpoints -/

theorem subpoint_within : (Place.point [4, 2, 1, 2, 2]).within (.point [4, 2]) = true := by
  decide +kernel
-- A point is not within itself, nor within a point that only shares its opening digits.
theorem point_not_within_itself : (Place.point [4, 2]).within (.point [4, 2]) = false := by
  decide +kernel
theorem sibling_not_within : (Place.point [4, 2, 1]).within (.point [4, 3]) = false := by
  decide +kernel

/-! ### Headings -/

-- A heading agrees with the letter-spaced line read, and with its first line only.
theorem spaced_heading_agrees :
    headingsAgree "‘4.2.1.2.2. Route Book" "‘4.2.1.2.2. R o u t e B o o k" = true := by
  decide +kernel
theorem wrapped_heading_agrees :
    headingsAgree "‘4.2.1.2. Information exchange between IMs and RUs, including information"
      "‘4.2.1.2. I n fo r m a t i o n e x ch a n g e" = true := by decide +kernel
-- Another heading, or the heading under another number, does not.
theorem other_heading_differs :
    headingsAgree "Infrastructure" "Additional information on infrastructure" = false := by
  decide +kernel
theorem other_number_differs :
    headingsAgree "‘4.2.1.2.3. Route Book" "‘4.2.1.2.2. R o u t e B o o k" = false := by
  decide +kernel

/-! ### Numbering of an appendix -/

theorem complete_numbering :
    numberingComplete [([1], "A"), ([1, 1], "B"), ([1, 2], "(not used)"), ([2], "C")] = true := by
  decide +kernel
-- A number left out, without its "(not used)".
theorem gap_found : numberingComplete [([1], "A"), ([1, 1], "B"), ([1, 3], "C")] = false := by
  decide +kernel
-- A subpoint whose point is not printed.
theorem orphan_found : numberingComplete [([1], "A"), ([2, 1], "B")] = false := by decide +kernel
-- A number printed twice.
theorem duplicate_found : numberingComplete [([1], "A"), ([1], "B")] = false := by decide +kernel

/-! ### Instructions against their words -/

-- An instruction whose target or verb its words do not name.
theorem wrong_target :
    (synI 9 (.point [4, 2, 1, 2, 3])).targetsNamed = false := by decide +kernel
theorem wrong_verb : (synI 9 (.point [4, 2, 1, 2, 2]) .delete).opNamed = false := by
  decide +kernel
theorem right_target_and_verb :
    (synI 9 (.point [4, 2, 1, 2, 2])).targetsNamed && (synI 9 (.point [4, 2, 1, 2, 2])).opNamed =
      true := by decide +kernel

/-! ### Dates -/

-- A date that the words do not print, and a date that does not exist.
theorem date_not_printed :
    (Dated.mk "x" ⟨2024, 3, 29⟩ false (fileOpeAmendment.quote "test" "By 28 March 2024")).quoted =
      false := by decide +kernel
theorem date_invalid :
    (Dated.mk "x" ⟨2024, 2, 30⟩ false (fileOpeAmendment.quote "test" "By 30 February 2024")).quoted =
      false := by decide +kernel

/-! ### Parameters of the register of infrastructure -/

theorem made_up_parameter_not_defined :
    LeanTsiRailways.Related.RinfParameters.parameters.contains [1, 1, 1, 9, 9, 9] = false := by
  decide +kernel
-- A part of a parameter number is not a parameter by itself unless the RINF defines it.
theorem parameter_defined :
    LeanTsiRailways.Related.RinfParameters.parameters.contains [1, 1, 1, 3, 14, 3] = true := by
  decide +kernel

end LeanTsiRailwaysTests.Ope
