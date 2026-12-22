import LeanTsiRailways.Core.Document

/-!
  # CCS TSI: the shape of the tables of Appendix A

  The rows of the tables of Appendix A of Annex I, and the citations of them in the Annex, as
  `tools/ccs_tables.py` reads them (`Specs.Ccs.Tables`).  Appendix A links each basic parameter
  of Chapter 4 to the specifications it makes mandatory in two steps: a row of Table A 1
  ("4.2.4 l") lists indexes of Table A 2 ("93, 94, 95, 99"), and a row of Table A 2 gives the
  specification at an index.
-/

namespace LeanTsiRailways.Specs.Ccs

open LeanTsiRailways.Core

/-- A row of Table A 1, "References between basic parameters and mandatory specifications". -/
structure A1Row where
  /-- The point of Chapter 4 the row is under ("4.2.4"). -/
  point : PointNo
  /-- Its letter ("l" in "4.2.4 l"). -/
  letter : String
  /-- The indexes of Table A 2 it lists, each with what it adds ("point 3.1" in "77 (point 3.1)"),
      or `none` where the row reads "Intentionally deleted". -/
  indexes : Option (List (String × String))
  page : Nat
  deriving Repr, DecidableEq

/-- What a row of Table A 2 holds. -/
inductive Status where
  /-- A specification, with its reference and version. -/
  | spec
  /-- "Reserved": a specification still to come. -/
  | reserved
  /-- "Intentionally deleted". -/
  | deleted
  deriving Repr, DecidableEq

/-- A row of Table A 2, "List of mandatory specifications". -/
structure A2Row where
  /-- The index ("10a", "37b"). -/
  index : String
  /-- The reference ("SUBSET-026"), empty for a deleted row. -/
  reference : String
  /-- The version, as the row's first line prints it ("4.0.0"). -/
  version : String
  status : Status
  page : Nat
  deriving Repr, DecidableEq

/-- A row of Table A 3 (standards) or Table A 4 (standards for accredited laboratories). -/
structure Standard where
  table : String
  no : String
  reference : String
  version : String
  page : Nat
  deriving Repr, DecidableEq

/-- A citation of a row of Table A 1 in the Annex ("Appendix A, Table A 1, 4.2.4 l"). -/
structure RowCitation where
  page : Nat
  point : PointNo
  letter : String
  /-- The words read, from "Table A" on. -/
  words : String
  deriving Repr, DecidableEq

/-- A citation of indexes of Table A 2 outside Table A 2 ("Appendix A, Table A 2, index 27"). -/
structure IndexCitation where
  page : Nat
  indexes : List String
  words : String
  deriving Repr, DecidableEq

/-- The label of a row of Table A 1, as the text cites it: "4.2.4 l". -/
def A1Row.label (r : A1Row) : String := s!"{r.point.render} {r.letter}"

end LeanTsiRailways.Specs.Ccs
