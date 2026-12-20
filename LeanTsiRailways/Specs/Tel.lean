import LeanTsiRailways.Register
import LeanTsiRailways.Core.Document

/-!
  # TEL TSI

  `LeanTsiRailways.Specs.Tel`: Commission Implementing Regulation (EU) 2026/253 of 6 February 2026,
  the technical specification for the telematics subsystem ("TEL TSI"), which repeals the TAP TSI
  (Regulation (EU) No 454/2011) and the TAF TSI (Regulation (EU) No 1305/2014).

  **Status.** Only the act's identity and title are translated so far: the Official Journal text
  could not be fetched when this module was written.  The next layer is
  `LeanTsiRailways.Specs.Tel.Text`, generated from the text by `tools/oj_extract.py` (see
  `sources/README.md`).  It holds the articles, Annex points, appendices and cross-references,
  and its theorems state what the layout checks of `Core.Document` find.  After that come the
  normative content of the Annex (requirements, data exchanges, implementation rules), each item
  with its point number, as in `coverage/tel.md`.

  The statements below compare the register's structured facts with the act's title, so a wrong
  number, date or repeal in the register fails the build.
-/

namespace LeanTsiRailways.Specs.Tel

open LeanTsiRailways.Core LeanTsiRailways.Register

/-- The register entry of the TEL TSI. -/
def entry : TsiAct := Register.tel

/-- The title, verbatim (Publications Office catalogue entry). -/
def title : String := entry.title.getD ""

/-- CELEX and ELI of the act as published. -/
theorem identifiers :
    entry.act.celex = "32026R0253" ∧
    entry.act.eli = "http://data.europa.eu/eli/reg_impl/2026/253/oj" := by decide +kernel

/-- The title opens with the citation of the act and the date of adoption. -/
theorem title_opens_with_citation :
    title.startsWith "Commission Implementing Regulation (EU) 2026/253 of 6 February 2026" = true := by
  decide +kernel

/-- The title names the act "TEL TSI", and gives each repealed act with its TSI abbreviation:
    454/2011 is the TAP TSI, 1305/2014 the TAF TSI. -/
theorem title_names_tsis :
    occursIn "(TEL TSI)" title = true ∧
    occursIn (Register.tap.act.shortCitation ++ " (TAP TSI)") title = true ∧
    occursIn (Register.taf.act.shortCitation ++ " (TAF TSI)") title = true := by
  decide +kernel

/-- The acts the register says the TEL TSI repeals are, in the title's order, the register
    entries of the TAP TSI and of the TAF TSI, and nothing else. -/
theorem repeals_as_titled :
    entry.repeals.map (fun a => (register.filter (·.act == a)).map (·.tsi)) =
      [[.tap], [.taf]] := by
  decide +kernel

end LeanTsiRailways.Specs.Tel
