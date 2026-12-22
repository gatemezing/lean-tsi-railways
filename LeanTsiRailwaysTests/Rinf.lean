import LeanTsiRailways.Related.Rinf

/-! Tests of `Related.Rinf`.  The mutation tests use made-up rows, entries, words and tables, not
    words of the act, to show that each check fails on what it should catch, so that the checks on
    the act are not vacuous. -/

namespace LeanTsiRailwaysTests.Rinf

open LeanTsiRailways.Core LeanTsiRailways.Register LeanTsiRailways.Related.Rinf

def row (no : List Nat) (deadline : String := "1 January 2021") (title : String := "T") : Row :=
  ⟨no, title, "D", deadline, [], [], 1⟩
def group (no : List Nat) : Row := ⟨no, "G", "", "", [], [], 1⟩
def citing (no : List Nat) (is : List (String × String)) (ccs : List String := []) : Row :=
  ⟨no, "T", "D", "1 January 2021", is, ccs, 1⟩
def entry (label part : String) (points : List (List Nat) := []) (ccs : Option String := none)
    (words : String := "W") : AppEntry :=
  ⟨label, part, words, points, ccs, 1⟩
def words (w : String) : Source := ⟨fileRinf.eli, .consolidatedText, "synthetic", fileRinf.name, w⟩

/-- A synthetic table: a heading, a group with two members, a group whose number ends in zeros. -/
def table : List Row :=
  [group [1], group [1, 1], group [1, 1, 0, 0, 0], row [1, 1, 0, 0, 0, 1], row [1, 1, 0, 0, 0, 2],
   group [1, 1, 1], row [1, 1, 1, 1]]

/-! ### Order and numbers -/

theorem lex_order :
    lexLt [1, 1, 1, 3, 4, 1] [1, 1, 1, 3, 4, 2] = true ∧ lexLt [1, 1] [1, 1, 0] = true ∧
    lexLt [1, 1, 1, 3, 7, 1, 1] [1, 1, 1, 3, 4, 2] = false ∧ lexLt [1, 2] [1, 2] = false := by
  decide +kernel

theorem table_ok :
    numbersUnique table = true ∧ outOfOrder table = [] ∧ orphans table = [] ∧
    leavesWithoutDeadline table = [] := by
  decide +kernel

-- A number printed twice.
theorem duplicate_found : numbersUnique (table ++ [row [1, 1, 1, 1]]) = false := by decide +kernel
-- A row printed before the one it follows in the numbering.
theorem swap_found :
    outOfOrder [group [1], row [1, 2], row [1, 1]] = [([1, 2], [1, 1])] := by decide +kernel
-- A row whose group is not printed; the zeros of 1.1.0.0.0 do not make it one.
theorem orphan_found : orphans (table ++ [row [1, 1, 2, 1]]) = [[1, 1, 2, 1]] := by decide +kernel
theorem zeros_climbed : parentIn (keysOf table) [1, 1, 0, 0, 0] = [1, 1] := by decide +kernel
-- Keys tell numbers apart, a longer number from a shorter one with trailing zeros among them.
theorem keys_differ :
    key [1, 1] != key [1, 1, 0] ∧ key [1, 2] != key [2, 1] ∧ key [1, 10] != key [1, 1, 0] ∧
    eqNos [1, 1, 0] [1, 1, 0] = true ∧ eqNos [1, 1] [1, 1, 0] = false := by
  decide +kernel
-- A row with no member and no deadline; a group with members is not one.
theorem empty_leaf_found :
    leavesWithoutDeadline (table ++ [group [1, 1, 2]]) = [[1, 1, 2]] := by decide +kernel

/-! ### Deadlines -/

theorem deadline_cells :
    deadlineCites [row [1, 1, 1] "12 months after publication of Artcile 7 Guide", row [1, 1, 2]] "Artcile" =
      [[1, 1, 1]] ∧
    deadlineCount [row [1, 1, 1], row [1, 1, 2], row [1, 1, 3] "16 January 2020"] "1 January 2021" = 2 ∧
    -- A cell that only contains the words is not counted as exactly them.
    deadlineCount [row [1, 1, 1] "by 1 January 2021"] "1 January 2021" = 0 := by
  decide +kernel

/-! ### Appendix A -/

def app : List AppEntry :=
  [entry "A" "A-1", entry "B" "A-1" [[1, 1, 1, 1]], entry "1" "A-2"]

theorem indexes_ok :
    citedIndexes [citing [1, 1, 1] [("A-1", "B")], citing [1, 1, 2] [("A-1", "B"), ("A-2", "1")]] =
      [("A-1", "B"), ("A-2", "1")] ∧
    unresolvedIndexes [citing [1, 1, 1] [("A-1", "B"), ("A-2", "1")]] app = [] ∧
    appendixPointsMissing app table = [] := by
  decide +kernel

-- An index that is not an entry, and an entry cited in the wrong part.
theorem index_missing_found :
    unresolvedIndexes [citing [1, 1, 1] [("A-1", "C"), ("A-1", "1")]] app = [("A-1", "C"), ("A-1", "1")] := by
  decide +kernel
-- An entry citing a parameter that is not a row.
theorem point_missing_found :
    appendixPointsMissing [entry "C.8" "A-1" [[1, 1, 1, 1], [1, 1, 1, 2]]] table = [("C.8", [1, 1, 1, 2])] := by
  decide +kernel

/-! ### The CCS TSI -/

def a2 : List LeanTsiRailways.Specs.Ccs.A2Row :=
  [⟨"4", "SYN-4", "1", .spec, 1⟩, ⟨"5", "", "", .deleted, 1⟩, ⟨"6", "", "", .reserved, 1⟩]

theorem ccs_index_ok : ccsIndexMismatches [entry "C" "A-1" [] (some "4") "SYN-4 System"] a2 = [] := by
  decide +kernel
-- A reference that differs from Table A 2, an index deleted or reserved, an index with no row.
theorem ccs_index_mismatch_found :
    ccsIndexMismatches
      [entry "C" "A-1" [] (some "4") "SYN-9", entry "D" "A-1" [] (some "5"),
       entry "E" "A-1" [] (some "6"), entry "F" "A-1" [] (some "7"), entry "G" "A-1"] a2 =
      ["C", "D", "E", "F"] := by
  decide +kernel

def annex : ActText := ⟨[], [⟨[6, 1, 1, 2], "P", 1⟩], [⟨"G", "A", 1⟩], [], [], []⟩

theorem ccs_resolves :
    ccsResolves annex "point 6.1.1.2" = true ∧ ccsResolves annex "Appendix G" = true ∧
    ccsResolves annex "point 6.1.1.3" = false ∧ ccsResolves annex "Appendix H" = false ∧
    ccsCited [citing [1] [] ["point 6.1.1.2", "Appendix G"], citing [2] [] ["point 6.1.1.2"]] =
      ["point 6.1.1.2", "Appendix G"] := by
  decide +kernel

/-! ### Provisions -/

def obligation (w : String) (b : List Bearer) (o : Origin := .original) (d : Option Date := none)
    (mark : Option Source := none) : Provision :=
  ⟨.article 1, .obligation, b, d, o, words w, mark⟩

theorem provision_ok :
    let p := obligation "The Agency shall publish by 16 June 2019." [.agency] .original (some ⟨2019, 6, 16⟩)
    p.kindQuoted && p.named && p.deadlineQuoted && p.originMarked && p.filed := by
  decide +kernel

-- The kind's word missing; no bearer for an obligation; a bearer not named.
theorem kind_found :
    (obligation "The Agency publishes." [.agency]).kindQuoted = false ∧
    (obligation "The Agency shall publish." []).kindQuoted = false ∧
    (obligation "The Agency shall publish." [.memberStates]).named = false := by
  decide +kernel
-- A deadline not printed, or not a date.
theorem deadline_found :
    (obligation "The Agency shall publish by 16 June 2019." [.agency] .original (some ⟨2019, 6, 17⟩)).deadlineQuoted = false ∧
    (obligation "The Agency shall publish by 31 June 2019." [.agency] .original (some ⟨2019, 6, 31⟩)).deadlineQuoted = false := by
  decide +kernel
-- Words of 2023/1694 without its mark; words of 2019/777 with it; replaced words not marked.
theorem origin_found :
    (obligation "The Agency shall publish." [.agency] .m1).originMarked = false ∧
    (obligation "▼M1 The Agency shall publish." [.agency] .m1).originMarked = true ∧
    (obligation "The Agency shall publish." [.agency] .m1 none (some (words "▼M1 Article 4"))).originMarked = true ∧
    (obligation "▼M1 The Agency shall publish." [.agency] .original).originMarked = false ∧
    (obligation "The Agency shall publish." [.agency] .originalWithM1Words).originMarked = false := by
  decide +kernel
-- Words from another file.
theorem filed_found :
    ({ obligation "The Agency shall publish." [.agency] with
        source := fileTel.quote "synthetic" "The Agency shall publish." } : Provision).filed = false := by
  decide +kernel

end LeanTsiRailwaysTests.Rinf
