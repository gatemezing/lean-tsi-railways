import LeanTsiRailways.Register

/-!
  # Acts related to the TSIs

  `LeanTsiRailways.Related`: acts that are not TSIs but bear on them, read in copies kept in
  `sources/`: the register of railway infrastructure (RINF), the regulation on the use of railway
  infrastructure capacity, and the TEN-T guidelines.

  Each act is recorded with its number, its date of adoption, the regulations it amends or
  repeals as its heading names them (directives are not modelled), and quotes that say how it
  bears on the TSIs.  The form of an act named in a heading is recorded only when one of the
  sources cites it with its form: `Regulation (EU) No 913/2010 of the European Parliament and of
  the Council` is (recital 5 of the capacity regulation); 2021/1153 and 1315/2013, named in the
  heading of the TEN-T regulation, are not, so they are left out.

  The RINF Regulation itself is translated in `LeanTsiRailways.Related.Rinf`.
-/

namespace LeanTsiRailways.Related

open LeanTsiRailways.Core LeanTsiRailways.Register

/-- An act related to the TSIs. -/
structure RelatedAct where
  act : ActId
  adopted : Date
  /-- This project's short name for the act. -/
  name : String
  /-- How the act bears on the TSIs, in this project's words; the quotes are in `sources`. -/
  relation : String
  /-- Regulations the act amends or repeals, as its heading names them, when their form is
      sourced. -/
  amends : List ActId
  repeals : List ActId
  /-- Amending acts found; not claimed to be all of them. -/
  amendedBy : List ActId
  sources : List Source
  deriving Repr

private abbrev PC : ActForm := .parliamentCouncilRegulation

/-- Regulation (EU) No 913/2010 of the European Parliament and of the Council (rail freight
    corridors). -/
def reg913_2010 : ActId := ⟨PC, 2010, 913⟩

def qRinfCited : Source := fileCcsAmendment.quote "footnote (11)"
  "Commission Implementing Regulation (EU) 2019/777 of 16 May 2019 on the common specifications for the register of railway infrastructure and repealing Decision 2014/880/EU"
def qRinfHeading : Source := fileRinf.quote "heading of the consolidated version"
  "COMMISSION IMPLEMENTING REGULATION (EU) 2019/777 of 16 May 2019 on the common specifications for the register of railway infrastructure and repealing Implementing Decision 2014/880/EU"
def qRinfAmended : Source := fileRinf.quote "list of amending acts, M1"
  "Commission Implementing Regulation (EU) 2023/1694 of 10 August"
def qRinfInTel : Source := fileTel.quote "recital (41)"
  "Article 4(1) of Implementing Regulation (EU) 2019/777 requires infrastructure managers to publish in the register of"

def qCapacityHeading : Source := fileCapacity.quote "heading"
  "REGULATION (EU) 2026/1184 OF THE EUROPEAN PARLIAMENT AND OF THE COUNCIL of 20 May 2026 on the use of railway infrastructure capacity in the single European railway area, amending Directive 2012/34/EU and repealing Regulation (EU) No 913/2010"
def qCapacityTel : Source := fileCapacity.quote "Annex IX"
  "subject to the respective responsibilities of stakeholders as referred to by the Commission Implementing Regulation (EU) 2026/253"
def q913Form : Source := fileCapacity.quote "recital (5)"
  "Regulation (EU) No 913/2010 of the European Parliament and of the Council"

def qTenTHeading : Source := fileTenT.quote "heading of the consolidated version"
  "REGULATION (EU) 2024/1679 OF THE EUROPEAN PARLIAMENT AND OF THE COUNCIL of 13 June 2024 on Union guidelines for the development of the trans-European transport network, amending Regulations (EU) 2021/1153 and (EU) No 913/2010 and repealing Regulation (EU) No 1315/2013"
def qTenTTsis : Source := fileTenT.quote "Article 15(1)(b)"
  "the requirements of the technical specifications for interoperability (TSIs) adopted pursuant to Articles 4 and 5 of Directive (EU) 2016/797"

/-- The register of railway infrastructure (RINF). -/
def rinf : RelatedAct :=
  { act := ⟨.implementingRegulation, 2019, 777⟩, adopted := ⟨2019, 5, 16⟩,
    name := "RINF (register of railway infrastructure)",
    relation := "Common specifications for the register of railway infrastructure; the TEL TSI's recital (41) refers to its Article 4(1)",
    amends := [], repeals := [], amendedBy := [reg2023_1694],
    sources := [qRinfCited, qRinfHeading, qRinfAmended, qRinfInTel] }

/-- The regulation on the use of railway infrastructure capacity. -/
def capacity : RelatedAct :=
  { act := ⟨PC, 2026, 1184⟩, adopted := ⟨2026, 5, 20⟩,
    name := "Capacity regulation",
    relation := "Use of railway infrastructure capacity; amends Directive 2012/34/EU; its Annex IX lists the information to be provided to operational stakeholders by reference to the TEL TSI",
    amends := [], repeals := [reg913_2010], amendedBy := [],
    sources := [qCapacityHeading, qCapacityTel, q913Form] }

/-- The TEN-T guidelines. -/
def tenT : RelatedAct :=
  { act := ⟨PC, 2024, 1679⟩, adopted := ⟨2024, 6, 13⟩,
    name := "TEN-T guidelines",
    relation := "Union guidelines for the trans-European transport network; Article 15(1)(b) requires the railway infrastructure of the comprehensive network to comply with the TSIs; also amends 2021/1153 and repeals 1315/2013",
    amends := [reg913_2010], repeals := [], amendedBy := [],
    sources := [qTenTHeading, qTenTTsis, q913Form] }

def related : List RelatedAct := [rinf, capacity, tenT]

/-- The words read about an act, in the Official Journal or a consolidated version. -/
def RelatedAct.quotes (r : RelatedAct) : List String := r.sources.map (·.quote)

/-- The quotes give the act's number with its date of adoption, every act it amends or repeals,
    and every amending act. -/
def RelatedAct.quoted (r : RelatedAct) : Bool :=
  let qs := r.quotes
  qs.any (fun q => occursIn r.act.shortCitation q && occursIn (" of " ++ r.adopted.title) q) &&
  (r.amends ++ r.repeals ++ r.amendedBy).all fun a => qs.any (occursIn a.shortCitation)

/-- Every source names one of the files in `sources/` and quotes words. -/
def RelatedAct.filed (r : RelatedAct) : Bool :=
  r.sources.all fun s => sourceFiles.any (·.name == s.file) && !(bytes s.quote).isEmpty

/-- Each related act's number, date of adoption, amendments and repeals are in the words read. -/
theorem related_quoted : related.all (·.quoted) = true := by decide +kernel

/-- Every source of a related act is a file in `sources/`, with a quote. -/
theorem related_filed : related.all (·.filed) = true := by decide +kernel

/-- Dates exist, and have the year of the act's number. -/
theorem related_dates_valid :
    related.all (fun r => r.adopted.valid && r.adopted.year == r.act.year) = true := by
  decide +kernel

/-- Regulation (EU) No 913/2010 is amended by the TEN-T regulation of 13 June 2024 and repealed
    by the capacity regulation of 20 May 2026, in that order.  The form of 913/2010 is quoted. -/
theorem freight_corridors_amended_then_repealed :
    tenT.amends.contains reg913_2010 ∧ capacity.repeals.contains reg913_2010 ∧
    tenT.adopted.before capacity.adopted ∧
    occursIn (reg913_2010.citation ++ " of the European Parliament and of the Council") q913Form.quote := by
  decide +kernel

/-- The capacity regulation refers to the TEL TSI (Annex IX), the TSI in force for telematics in
    the register. -/
theorem capacity_refers_to_tel :
    occursIn Register.tel.act.citation qCapacityTel.quote ∧ Register.tel.inForce := by
  decide +kernel

/-- The TEN-T regulation requires compliance with the TSIs (Article 15(1)(b)), and the TEL TSI
    refers to Article 4(1) of the RINF regulation (recital 41). -/
theorem tsis_named :
    occursIn "technical specifications for interoperability (TSIs)" qTenTTsis.quote ∧
    occursIn rinf.act.shortCitation qRinfInTel.quote := by
  decide +kernel

/-- The heading of the TEN-T regulation names it a regulation of the European Parliament and of
    the Council, so its form is sourced. -/
theorem tenT_form_quoted :
    occursIn "REGULATION (EU) 2024/1679 OF THE EUROPEAN PARLIAMENT AND OF THE COUNCIL"
      qTenTHeading.quote = true := by
  decide +kernel

end LeanTsiRailways.Related
