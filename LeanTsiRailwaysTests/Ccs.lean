import LeanTsiRailways.Specs.Ccs

/-! Tests of `Specs.Ccs`.  The mutation tests use made-up tables, rows and citations, not words
    of the act, to show that each check fails on what it should catch, so that the checks on the
    act are not vacuous. -/

namespace LeanTsiRailwaysTests.Ccs

open LeanTsiRailways.Core LeanTsiRailways.Register LeanTsiRailways.Specs.Ccs

def spec (i : String) : A2Row := ⟨i, "SYN-" ++ i, "1", .spec, 1⟩
def reserved (i : String) : A2Row := ⟨i, "", "", .reserved, 1⟩
def deleted (i : String) : A2Row := ⟨i, "", "", .deleted, 1⟩
def row (p : PointNo) (l : String) (is : List String) : A1Row :=
  ⟨p, l, some (is.map fun i => (i, "")), 1⟩
def gone (p : PointNo) (l : String) : A1Row := ⟨p, l, none, 1⟩
def cite (p : PointNo) (l : String) : RowCitation := ⟨1, p, l, "Table A 1, " ++ p.render ++ " " ++ l⟩

/-- A synthetic Table A 2: 1, 2a, 2b, 3 (reserved), 4 (deleted). -/
def a2rows : List A2Row := [spec "1", spec "2a", spec "2b", reserved "3", deleted "4"]

/-- A synthetic Table A 1 that lists every row of `a2rows` but the deleted one. -/
def a1rows : List A1Row :=
  [row [4, 1] "a" ["1"], row [4, 1] "b" ["2a", "2b"], gone [4, 1] "c", row [4, 2] "a" ["3"]]

/-! ### Index numbers -/

theorem number_of_lettered : indexNumber "37b" = 37 ∧ indexNumber "104" = 104 := by decide +kernel
theorem lettered_index : lettered "37b" = true ∧ lettered "37" = false := by decide +kernel
-- A label with no number reads as 0.
theorem no_number : indexNumber "b" = 0 := by decide +kernel

/-! ### Numbering of Table A 2 -/

theorem numbered_ok : numbered a2rows 4 = true := by decide +kernel
-- A number left out.
theorem gap_found : numbered [spec "1", spec "3"] 3 = false := by decide +kernel
-- An index printed twice.
theorem duplicate_found : numbered [spec "1", spec "1", spec "2"] 2 = false := by decide +kernel
-- A row beyond the last number, or with no number.
theorem beyond_found : numbered [spec "1", spec "2", spec "5"] 2 = false := by decide +kernel
theorem unnumbered_found : numbered [spec "1", spec "x"] 1 = false := by decide +kernel

/-! ### Table A 1 against Table A 2 -/

theorem resolves_ok : unresolved a1rows a2rows = [] ∧ unlisted a1rows a2rows = [] := by
  decide +kernel
-- An index with no row, and an index whose row is deleted.
theorem missing_index_found :
    unresolved [row [4, 1] "a" ["1", "9"]] a2rows = [("4.1 a", "9")] := by decide +kernel
theorem deleted_index_found :
    unresolved [row [4, 1] "a" ["4"]] a2rows = [("4.1 a", "4")] := by decide +kernel
-- A reserved index is not unresolved, but is reported.
theorem reserved_reported :
    toReserved a1rows a2rows = [("4.2 a", "3")] ∧ unresolved [row [4, 2] "a" ["3"]] a2rows = [] := by
  decide +kernel
-- A specification no row lists; a deleted row need not be listed.
theorem unlisted_found : unlisted (a1rows.take 1) a2rows = ["2a", "2b", "3"] := by decide +kernel

/-! ### Letters of Table A 1 -/

theorem letters_ok : lettersConsecutive a1rows = true := by decide +kernel
-- A letter skipped, and a letter repeated.
theorem letter_skipped : lettersConsecutive [row [4, 1] "a" ["1"], row [4, 1] "c" ["1"]] = false := by
  decide +kernel
theorem letter_repeated : lettersConsecutive [row [4, 1] "a" ["1"], row [4, 1] "a" ["1"]] = false := by
  decide +kernel
-- Under another point the letters start again at a.
theorem letters_restart : lettersConsecutive [row [4, 1] "a" ["1"], row [4, 2] "a" ["1"]] = true := by
  decide +kernel

/-! ### Citations of Table A 1 -/

theorem citations_ok :
    citationsUnresolved [cite [4, 1] "a", cite [4, 1] "b", cite [4, 2] "a"] a1rows = [] ∧
    uncited a1rows [cite [4, 1] "a", cite [4, 1] "b", cite [4, 2] "a"] = [] := by decide +kernel
-- A citation of a row that is not there, and of a deleted row.
theorem citation_of_absent_row :
    (citationsUnresolved [cite [4, 1] "d"] a1rows).map (·.letter) = ["d"] := by decide +kernel
theorem citation_of_deleted_row :
    (citationsUnresolved [cite [4, 1] "c"] a1rows).map (·.letter) = ["c"] := by decide +kernel
-- A row no citation names; the deleted row need not be cited.
theorem uncited_found : uncited a1rows [cite [4, 1] "a"] = ["4.1 b", "4.2 a"] := by decide +kernel

/-! ### Citations of Table A 2 -/

theorem index_citation_ok : indexCitationsUnresolved [⟨1, ["1", "2b"], ""⟩] a2rows = [] := by
  decide +kernel
-- A reserved, a deleted and an absent index are not specifications.
theorem index_citation_found :
    indexCitationsUnresolved [⟨1, ["3", "4", "9", "1"], ""⟩] a2rows = ["3", "4", "9"] := by
  decide +kernel

/-! ### Points cited by the articles -/

theorem missing_point_found :
    missingPoints [("x", [6, 1, 2, 3], qPoint6_1_2_3), ("y", [6, 1, 2, 4], qArticle1_4)]
      [[6, 1, 2, 1], [6, 1, 2, 2], [6, 1, 2, 3]] = [[6, 1, 2, 4]] := by decide +kernel
-- Its parent being a point does not make a point exist.
theorem parent_not_enough :
    missingPoints [("y", [6, 1, 2, 4], qArticle1_4)] [[6, 1, 2]] = [[6, 1, 2, 4]] := by
  decide +kernel

end LeanTsiRailwaysTests.Ccs
