import LeanTsiRailways.Core.LegalAct

/-!
  # The register of TSIs

  `LeanTsiRailways.Register`: the acts that lay down the Technical Specifications for
  Interoperability (TSIs) of the rail system of the European Union, which act repeals which, and
  where each fact comes from.

  **Evidence.** Every entry carries its sources, and every source says how the fact was obtained
  (`Evidence`).  None of the facts below has yet been checked against the text of the act in the
  Official Journal: the texts could not be fetched when the register was written (see
  `sources/README.md`).  The TEL TSI title is the title of its catalogue entry at the Publications
  Office; the other facts were reported by official or third-party pages and are marked
  `reported`.  They were seen through web-search summaries of those pages, so a `reported`
  source says where to check a fact, not that the page was read.  `Export` publishes the evidence of each fact with the site, so the gap is visible
  wherever the register is used.

  **What is not claimed.** The lists of amending acts are the amendments that were found, not
  all amendments.  Dates of entry into force and of application are not recorded.
-/

namespace LeanTsiRailways.Register

open LeanTsiRailways.Core

/-! ## Evidence -/

/-- How a recorded fact was obtained. -/
inductive Evidence where
  /-- Read in the act as published in the Official Journal (a copy is listed in
      `sources/SHA256SUMS`). -/
  | primaryText
  /-- The verbatim title of the act's entry in an official catalogue (EUR-Lex, the
      Publications Office), not the act itself. -/
  | officialTitle
  /-- Stated by another page (EUR-Lex metadata, ERA, a national body, a summary) and not yet
      checked against the act. -/
  | reported
  deriving DecidableEq, Repr

/-- Where a fact comes from. -/
structure Source where
  url : String
  evidence : Evidence
  /-- What the source supports. -/
  note : String
  deriving DecidableEq, Repr

/-! ## The TSIs -/

/-- The TSIs, by the abbreviation the European Union Agency for Railways uses. -/
inductive Tsi where
  | wag | inf | prm | ene | locPas | srt | noi | ccs | ope | taf | tap | tel
  deriving DecidableEq, Repr

def Tsi.abbrev : Tsi → String
  | .wag => "WAG" | .inf => "INF" | .prm => "PRM" | .ene => "ENE" | .locPas => "LOC&PAS"
  | .srt => "SRT" | .noi => "NOI" | .ccs => "CCS" | .ope => "OPE" | .taf => "TAF"
  | .tap => "TAP" | .tel => "TEL"

/-- A short description of what each TSI covers (this project's wording, not a quotation). -/
def Tsi.subject : Tsi → String
  | .wag => "Rolling stock: freight wagons"
  | .inf => "Infrastructure"
  | .prm => "Accessibility for persons with disabilities and persons with reduced mobility"
  | .ene => "Energy"
  | .locPas => "Rolling stock: locomotives and passenger rolling stock"
  | .srt => "Safety in railway tunnels"
  | .noi => "Rolling stock: noise"
  | .ccs => "Control-command and signalling"
  | .ope => "Operation and traffic management"
  | .taf => "Telematics applications for freight services"
  | .tap => "Telematics applications for passenger services"
  | .tel => "Telematics subsystem: data sharing in rail transport"

/-- One act that lays down a TSI. -/
structure TsiAct where
  tsi : Tsi
  act : ActId
  /-- Date of adoption, from the title ("of 6 February 2026"), if recorded. -/
  adopted : Option Date
  /-- The full title, verbatim, if recorded. -/
  title : Option String
  /-- Acts this act repeals. -/
  repeals : List ActId
  /-- Amending acts that were found; not claimed to be all of them. -/
  amendedBy : List ActId
  /-- Lean module that translates the text of the act, once there is one. -/
  translation : Option String
  sources : List Source
  deriving Repr

/-! ## Acts -/

private abbrev R : ActForm := .regulation
private abbrev IR : ActForm := .implementingRegulation

/-- Commission Implementing Regulation (EU) 2019/772 (amends the PRM TSI). -/
def reg2019_772 : ActId := ⟨IR, 2019, 772⟩
/-- Commission Implementing Regulation (EU) 2019/776 (amends several 2013/2014 TSIs). -/
def reg2019_776 : ActId := ⟨IR, 2019, 776⟩
/-- Commission Implementing Regulation (EU) 2020/387 (amends the LOC&PAS TSI). -/
def reg2020_387 : ActId := ⟨IR, 2020, 387⟩
/-- Commission Implementing Regulation (EU) 2023/1693 (amends the OPE TSI). -/
def reg2023_1693 : ActId := ⟨IR, 2023, 1693⟩
/-- Commission Implementing Regulation (EU) 2023/1694 (the 2023 revision of six TSIs). -/
def reg2023_1694 : ActId := ⟨IR, 2023, 1694⟩
/-- Commission Implementing Regulation (EU) 2026/693 (amends the CCS TSI 2023/1695). -/
def reg2026_693 : ActId := ⟨IR, 2026, 693⟩

/-! ## Sources -/

def srcEra2022 : Source :=
  ⟨"https://www.era.europa.eu/system/files/2022-10/TSIs%20chronology%20table.pdf", .reported,
   "ERA chronology table of the structural TSIs and their amendments (October 2022)"⟩

def srcRssb : Source :=
  ⟨"https://www.rssb.co.uk/standards/types-of-standards-and-how-they-work/technical-specifications-for-interoperability",
   .reported, "RSSB list of TSIs: ENE amended by 2019/776; LOC&PAS amended by 2019/776 and 2020/387; NOI 1304/2014"⟩

def srcEli2023_1694 : Source :=
  ⟨"https://eur-lex.europa.eu/eli/reg_impl/2023/1694/oj/eng", .reported,
   "2023/1694 amends 321/2013, 1299/2014, 1300/2014, 1301/2014, 1302/2014 and 1304/2014"⟩

def srcLeg2019_776 : Source :=
  ⟨"https://www.legislation.gov.uk/eur/2019/776/annexes/2019-05-16", .reported,
   "2019/776 amends 321/2013, 1299/2014, 1301/2014, 1302/2014 and 1303/2014"⟩

def srcCrrPrm : Source :=
  ⟨"https://www.crr.ie/assets/files/pdf/crr-g-024-d_annex_1_.pdf", .reported,
   "PRM TSI 1300/2014 as amended by 2019/772"⟩

def srcEli2019_773 : Source :=
  ⟨"https://eur-lex.europa.eu/eli/reg_impl/2019/773", .reported,
   "OPE TSI: Commission Implementing Regulation (EU) 2019/773 of 16 May 2019"⟩

def srcEraOpe : Source :=
  ⟨"https://www.era.europa.eu/era-railway-terminology-collection/tsi/abbreviation_1/operation",
   .reported, "ERA terminology cites Implementing Regulation (EU) 2023/1693 for the OPE TSI"⟩

def srcEli2023_1695 : Source :=
  ⟨"https://eur-lex.europa.eu/eli/reg_impl/2023/1695/oj", .reported,
   "CCS TSI 2023/1695, repealing Regulation (EU) 2016/919 (the form of act of 2016/919, Commission Regulation, is not in this source)"⟩

def srcEli2026_693 : Source :=
  ⟨"https://eur-lex.europa.eu/eli/reg_impl/2026/693/oj/eng", .reported,
   "2026/693 of 19 March 2026 amends the CCS TSI 2023/1695 (consolidated version 02023R1695-20260505)"⟩

def srcOpTel : Source :=
  ⟨"https://op.europa.eu/en/publication-detail/-/publication/beb9a1a1-0621-11f1-825d-01aa75ed71a1/language-en",
   .officialTitle,
   "Title of the TEL TSI, verbatim: the title of the Publications Office catalogue page, as listed by a web search"⟩

def srcEliTel : Source :=
  ⟨"https://eur-lex.europa.eu/eli/reg_impl/2026/253/oj/eng", .reported,
   "EUR-Lex entry of Implementing Regulation (EU) 2026/253 (TEL TSI)"⟩

def srcEnePkg : Source :=
  ⟨"https://www.era.europa.eu/era-railway-terminology-collection/energy%28ene%29tsi/term/operation",
   .reported, "ENE TSI: Commission Regulation (EU) No 1301/2014 of 18 November 2014"⟩

def srcWagTitle : Source :=
  ⟨"https://www.era.europa.eu/era-railway-terminology-collection/wagon%28wag%29tsi/term/operation",
   .reported, "WAG TSI: Commission Regulation (EU) No 321/2013 of 13 March 2013"⟩

/-! ## The register -/

def wag : TsiAct :=
  { tsi := .wag, act := ⟨R, 2013, 321⟩, adopted := some ⟨2013, 3, 13⟩, title := none,
    repeals := [], amendedBy := [reg2019_776, reg2023_1694], translation := none,
    sources := [srcWagTitle, srcLeg2019_776, srcEli2023_1694] }

def inf : TsiAct :=
  { tsi := .inf, act := ⟨R, 2014, 1299⟩, adopted := none, title := none,
    repeals := [], amendedBy := [reg2019_776, reg2023_1694], translation := none,
    sources := [srcEra2022, srcLeg2019_776, srcEli2023_1694] }

def prm : TsiAct :=
  { tsi := .prm, act := ⟨R, 2014, 1300⟩, adopted := none, title := none,
    repeals := [], amendedBy := [reg2019_772, reg2023_1694], translation := none,
    sources := [srcEra2022, srcCrrPrm, srcEli2023_1694] }

def ene : TsiAct :=
  { tsi := .ene, act := ⟨R, 2014, 1301⟩, adopted := some ⟨2014, 11, 18⟩, title := none,
    repeals := [], amendedBy := [reg2019_776, reg2023_1694], translation := none,
    sources := [srcEnePkg, srcLeg2019_776, srcEli2023_1694] }

def locPas : TsiAct :=
  { tsi := .locPas, act := ⟨R, 2014, 1302⟩, adopted := none, title := none,
    repeals := [], amendedBy := [reg2019_776, reg2020_387, reg2023_1694], translation := none,
    sources := [srcRssb, srcLeg2019_776, srcEli2023_1694] }

def srt : TsiAct :=
  { tsi := .srt, act := ⟨R, 2014, 1303⟩, adopted := none, title := none,
    repeals := [], amendedBy := [reg2019_776], translation := none,
    sources := [srcEra2022, srcLeg2019_776] }

def noi : TsiAct :=
  { tsi := .noi, act := ⟨R, 2014, 1304⟩, adopted := none, title := none,
    repeals := [], amendedBy := [reg2023_1694], translation := none,
    sources := [srcRssb, srcEli2023_1694] }

/-- The CCS TSI of 2016, repealed by 2023/1695. -/
def ccs2016 : TsiAct :=
  { tsi := .ccs, act := ⟨R, 2016, 919⟩, adopted := none, title := none,
    repeals := [], amendedBy := [], translation := none,
    sources := [srcEli2023_1695] }

def ccs : TsiAct :=
  { tsi := .ccs, act := ⟨IR, 2023, 1695⟩, adopted := none, title := none,
    repeals := [ccs2016.act], amendedBy := [reg2026_693], translation := none,
    sources := [srcEli2023_1695, srcEli2026_693] }

def ope : TsiAct :=
  { tsi := .ope, act := ⟨IR, 2019, 773⟩, adopted := some ⟨2019, 5, 16⟩, title := none,
    repeals := [], amendedBy := [reg2023_1693], translation := none,
    sources := [srcEli2019_773, srcEraOpe] }

def taf : TsiAct :=
  { tsi := .taf, act := ⟨R, 2014, 1305⟩, adopted := none, title := none,
    repeals := [], amendedBy := [], translation := none,
    sources := [srcOpTel] }

def tap : TsiAct :=
  { tsi := .tap, act := ⟨R, 2011, 454⟩, adopted := none, title := none,
    repeals := [], amendedBy := [], translation := none,
    sources := [srcOpTel] }

/-- The TEL TSI, which merges and replaces the TAF and TAP TSIs. -/
def tel : TsiAct :=
  { tsi := .tel, act := ⟨IR, 2026, 253⟩, adopted := some ⟨2026, 2, 6⟩,
    title := some ("Commission Implementing Regulation (EU) 2026/253 of 6 February 2026 on a " ++
      "technical specification relating to the telematics subsystem of the rail system in the " ++
      "European Union for interoperability of data sharing in rail transport (TEL TSI) and " ++
      "repealing Regulations (EU) No 454/2011 (TAP TSI) and (EU) No 1305/2014 (TAF TSI)"),
    repeals := [tap.act, taf.act], amendedBy := [], translation := none,
    sources := [srcOpTel, srcEliTel] }

/-- Every act recorded, current and repealed. -/
def register : List TsiAct :=
  [wag, inf, prm, ene, locPas, srt, noi, ccs2016, ccs, ope, taf, tap, tel]

/-! ## Derived notions -/

/-- The acts in the register that repeal `a`. -/
def repealedBy (a : ActId) : List ActId :=
  (register.filter fun e => e.repeals.contains a).map (·.act)

/-- Not repealed by any act in the register. -/
def TsiAct.inForce (e : TsiAct) : Bool := (repealedBy e.act).isEmpty

/-- The acts in force, in register order. -/
def inForce : List TsiAct := register.filter (·.inForce)

/-- What the title, when recorded, must agree with: it opens with the citation of the act,
    names the date of adoption ("of 6 February 2026"), and cites every repealed act. -/
def TsiAct.titleConsistent (e : TsiAct) : Bool :=
  match e.title with
  | none => true
  | some t =>
    t.startsWith e.act.citation &&
    (match e.adopted with
     | none => true
     | some d => occursIn (" of " ++ d.title ++ " ") t) &&
    e.repeals.all fun a => occursIn a.shortCitation t

/-- Facts of the register by evidence: how many sources of each kind. -/
def evidenceCount (k : Evidence) : Nat :=
  ((register.flatMap (·.sources)).filter (·.evidence == k)).length

/-! ## Checks

  Each check is a Boolean definition, so that `Export` publishes the very value the theorem
  below proves. -/

/-- No act is recorded twice. -/
def celexDistinct : Bool := decide (register.map (·.act.celex)).Nodup

/-- Every repealed act is itself in the register. -/
def repealedRecorded : Bool :=
  register.all fun e => e.repeals.all fun a => register.any (·.act == a)

/-- No act repeals an act adopted in a later year. -/
def repealsEarlier : Bool :=
  register.all fun e => e.repeals.all fun a => a.year ≤ e.act.year

/-- Every recorded date of adoption exists, and has the year in the act's number. -/
def datesValid : Bool :=
  register.all fun e => e.adopted.all fun d => d.valid && d.year == e.act.year

/-- Every recorded title agrees with the act's number, date and repeals. -/
def titlesConsistent : Bool := register.all (·.titleConsistent)

/-- One act in force per TSI. -/
def oneActPerTsi : Bool := decide (inForce.map (·.tsi)).Nodup

/-! ## Facts about the register -/

/-- No act is recorded twice (CELEX numbers are distinct). -/
theorem celex_nodup : celexDistinct = true := by decide +kernel

/-- Every repealed act is itself in the register. -/
theorem repealed_recorded : repealedRecorded = true := by decide +kernel

/-- No act repeals an act adopted in a later year. -/
theorem repeals_earlier : repealsEarlier = true := by decide +kernel

/-- Every recorded date of adoption exists, and has the year in the act's number. -/
theorem dates_valid : datesValid = true := by decide +kernel

/-- Every recorded title opens with the act's citation, names its date of adoption and cites
    every act it repeals. -/
theorem titles_consistent : titlesConsistent = true := by decide +kernel

/-- One act in force per TSI. -/
theorem one_act_per_tsi : oneActPerTsi = true := by decide +kernel

/-- The TSIs in force, according to the register: WAG, INF, PRM, ENE, LOC&PAS, SRT, NOI, CCS,
    OPE and TEL, one act each (TAF and TAP are repealed by TEL, the 2016 CCS TSI by the 2023 one). -/
theorem in_force_tsis :
    inForce.map (·.tsi) = [.wag, .inf, .prm, .ene, .locPas, .srt, .noi, .ccs, .ope, .tel] := by
  decide +kernel

/-- TAF and TAP are no longer in force, and the TEL TSI is what repeals them. -/
theorem taf_tap_replaced_by_tel :
    repealedBy taf.act = [tel.act] ∧ repealedBy tap.act = [tel.act] ∧
    !taf.inForce ∧ !tap.inForce ∧ tel.inForce := by
  decide +kernel

/-- The CCS TSI of 2016 is repealed by the CCS TSI of 2023. -/
theorem ccs2016_replaced : repealedBy ccs2016.act = [ccs.act] := by decide +kernel

end LeanTsiRailways.Register
