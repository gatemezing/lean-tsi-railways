/-!
  # The register of infrastructure: structures of its tables

  `LeanTsiRailways.Related.Rinf.Base`: the rows of Table 1 and the entries of Appendix A of the
  Annex to Implementing Regulation (EU) 2019/777, as `tools/rinf_parameters.py` reads them into
  `LeanTsiRailways.Related.RinfParameters`.  The checks are in `LeanTsiRailways.Related.Rinf`.
-/

namespace LeanTsiRailways.Related.Rinf

/-- A row of Table 1: the parameter's number, title, definition and deadline to provide it, as
    printed (a cell on several lines is joined with spaces); the indexes of Appendix A its cells
    cite, as (part, label): ("A-1", "C") for "Appendix A-1, index [C]"; what of the CCS TSI they
    cite: "point 7.2.10.3", "Appendix G", "Article 13"; and the page. -/
structure Row where
  no : List Nat
  title : String
  definition : String
  deadline : String
  indexes : List (String × String)
  ccs : List String
  page : Nat
  deriving Repr, DecidableEq

/-- An entry of Appendix A: its label ("C.1"), its part ("A-1" technical documents, "A-2"
    standards), the words of the column "Characteristics to be assessed", the RINF parameters it
    cites, the index of the CCS TSI's Appendix A it names, if any, and the page. -/
structure AppEntry where
  label : String
  part : String
  characteristic : String
  points : List (List Nat)
  ccsIndex : Option String
  page : Nat
  deriving Repr, DecidableEq

end LeanTsiRailways.Related.Rinf
