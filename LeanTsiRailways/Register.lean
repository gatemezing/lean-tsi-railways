import LeanTsiRailways.Core.LegalAct

/-!
  # The register of TSIs

  `LeanTsiRailways.Register`: the acts that lay down the Technical Specifications for
  Interoperability (TSIs) of the rail system of the European Union, which act repeals which, and
  where each fact comes from.

  **Evidence.** Every entry carries its sources, and every source says how the fact was obtained
  (`Evidence`).  The number and date of adoption of every act, its title where one is recorded
  (all but the SRT TSI and the CCS TSI of 2016), and every repeal, were read in an act published
  in the Official Journal, a copy of which is in `sources/`: in the act
  itself, or in its citation by a later act (TSIs cite each other in their footnotes).  Such a
  source quotes the words read; `tools/verify_sources.py` checks that the words occur in the file
  and that the file is the one whose SHA-256 is in `sources/SHA256SUMS`, and the theorems below
  check that the structured facts agree with the words.

  Most amendments are still `reported`: stated by official or third-party pages seen through
  web-search summaries, so the source says where to check the fact, not that the page was read.
  `Export` publishes the evidence of each fact with the site.

  **What is not claimed.** The lists of amending acts are the amendments that were found, not
  all amendments.  A title is recorded as an act cites it, not as the act's own heading prints
  it (in capitals).
-/

namespace LeanTsiRailways.Register

open LeanTsiRailways.Core

/-! ## Evidence -/

/-- How a recorded fact was obtained. -/
inductive Evidence where
  /-- Read in an act as published in the Official Journal: the act itself, or its citation in
      another act.  The source names the file and quotes the words read. -/
  | primaryText
  /-- Read in a consolidated version on EUR-Lex, which "is meant purely as a documentation
      tool and has no legal effect".  The source names the file and quotes the words read. -/
  | consolidatedText
  /-- The verbatim title of the act's entry in an official catalogue (EUR-Lex, the
      Publications Office), not the act itself. -/
  | officialTitle
  /-- Stated by another page (EUR-Lex metadata, ERA, a national body, a summary) and not yet
      checked against the act. -/
  | reported
  /-- Read in a draft that is not adopted: it binds no one and may change.  The source names
      the file and quotes the words read; the quote is checked against the text with its
      struck-through (deleted) words left out.  No fact of this register is read in a draft. -/
  | draftText
  deriving DecidableEq, Repr

/-- Where a fact comes from. -/
structure Source where
  url : String
  evidence : Evidence
  /-- What the source supports, and where in it. -/
  note : String
  /-- The file in `sources/` that was read, or "" for a source that was not read here. -/
  file : String
  /-- The words read, verbatim (whitespace collapsed), or "". -/
  quote : String
  deriving DecidableEq, Repr

/-- A source seen through another page, not read here. -/
def reported (url note : String) : Source := ⟨url, .reported, note, "", ""⟩

/-- A copy of an act, kept in `sources/` (not committed; its SHA-256 is). -/
structure SourceFile where
  /-- File name in `sources/`. -/
  name : String
  /-- What the file is. -/
  describes : String
  /-- ELI of the act. -/
  eli : String
  evidence : Evidence
  deriving DecidableEq, Repr

/-- Words read at `place` in the file `f`. -/
def SourceFile.quote (f : SourceFile) (place words : String) : Source :=
  ⟨f.eli, f.evidence, f.describes ++ ", " ++ place, f.name, words⟩

/-- How many times a word occurs in a file of `sources/` (its text with whitespace collapsed),
    and the passages that hold those occurrences.  `tools/verify_sources.py` counts the word in
    the file; `accounted` checks that the passages hold that many.  Together they show that the
    passages are all the places where the act uses the word (the passages being distinct). -/
structure Occurrences where
  file : String
  word : String
  count : Nat
  places : List Source
  deriving Repr

/-- The passages quote the file and hold exactly `count` occurrences of the word. -/
def Occurrences.accounted (o : Occurrences) : Bool :=
  (o.places.map fun s => countIn (bytes o.word) (bytes s.quote)).foldl (· + ·) 0 == o.count &&
    o.places.all (·.file == o.file)

def fileTel : SourceFile :=
  ⟨"OJ_L_202600253_EN_TXT.pdf", "Implementing Regulation (EU) 2026/253 (TEL TSI), OJ L, 2026/253, 10.2.2026",
   "http://data.europa.eu/eli/reg_impl/2026/253/oj", .primaryText⟩

def fileCcsAmendment : SourceFile :=
  ⟨"OJ_L_202600693_EN_TXT.pdf", "Implementing Regulation (EU) 2026/693, OJ L, 2026/693, 15.4.2026",
   "http://data.europa.eu/eli/reg_impl/2026/693/oj", .primaryText⟩

def fileOpeAmendment : SourceFile :=
  ⟨"CELEX_32023R1693_EN_TXT.pdf", "Implementing Regulation (EU) 2023/1693, OJ L 222, 8.9.2023",
   "http://data.europa.eu/eli/reg_impl/2023/1693/oj", .primaryText⟩

def fileCapacity : SourceFile :=
  ⟨"OJ_L_202601184_EN_TXT.pdf", "Regulation (EU) 2026/1184, OJ L, 2026/1184, 10.6.2026",
   "http://data.europa.eu/eli/reg/2026/1184/oj", .primaryText⟩

def fileRinf : SourceFile :=
  ⟨"CELEX_02019R0777-20230928_EN_TXT.pdf",
   "Implementing Regulation (EU) 2019/777, consolidated version 02019R0777-20230928",
   "http://data.europa.eu/eli/reg_impl/2019/777/oj", .consolidatedText⟩

def fileTenT : SourceFile :=
  ⟨"DOC_1.pdf", "Regulation (EU) 2024/1679, consolidated version 02024R1679-20240628",
   "http://data.europa.eu/eli/reg/2024/1679/oj", .consolidatedText⟩

/-- The files read. -/
def sourceFiles : List SourceFile :=
  [fileTel, fileCcsAmendment, fileOpeAmendment, fileCapacity, fileRinf, fileTenT]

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
  /-- The full title, verbatim, as the act is cited, if recorded. -/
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

/-! ## Sources not read here -/

def srcEra2022 : Source :=
  reported "https://www.era.europa.eu/system/files/2022-10/TSIs%20chronology%20table.pdf"
    "ERA chronology table of the structural TSIs and their amendments (October 2022)"

def srcRssb : Source :=
  reported "https://www.rssb.co.uk/standards/types-of-standards-and-how-they-work/technical-specifications-for-interoperability"
    "RSSB list of TSIs: ENE amended by 2019/776; LOC&PAS amended by 2019/776 and 2020/387"

def srcEli2023_1694 : Source :=
  reported "https://eur-lex.europa.eu/eli/reg_impl/2023/1694/oj/eng"
    "2023/1694 amends 321/2013, 1299/2014, 1300/2014, 1301/2014, 1302/2014 and 1304/2014"

def srcLeg2019_776 : Source :=
  reported "https://www.legislation.gov.uk/eur/2019/776/annexes/2019-05-16"
    "2019/776 amends 321/2013, 1299/2014, 1301/2014, 1302/2014 and 1303/2014"

def srcCrrPrm : Source :=
  reported "https://www.crr.ie/assets/files/pdf/crr-g-024-d_annex_1_.pdf"
    "PRM TSI 1300/2014 as amended by 2019/772"

def srcOpTel : Source :=
  ⟨"https://op.europa.eu/en/publication-detail/-/publication/beb9a1a1-0621-11f1-825d-01aa75ed71a1/language-en",
   .officialTitle,
   "Title of the TEL TSI in the Publications Office catalogue, as listed by a web search: the same words as the Official Journal, without the quotation marks around TEL TSI, TAP TSI and TAF TSI",
   "", ""⟩

/-! ## Sources read here -/

/-- The title of each TSI as the TEL TSI cites it in its footnotes. -/
def telFootnote (n : Nat) (words : String) : Source := fileTel.quote s!"footnote ({n})" words

def qTap : Source := telFootnote 2
  "Commission Regulation (EU) No 454/2011 of 5 May 2011 on the technical specification for interoperability relating to the subsystem ‘telematics applications for passenger services’ of the trans-European rail system"
def qTaf : Source := telFootnote 3
  "Commission Regulation (EU) No 1305/2014 of 11 December 2014 on the technical specification for interoperability relating to the telematics applications for freight subsystem of the rail system in the European Union"
def qOpe : Source := telFootnote 27
  "Commission Implementing Regulation (EU) 2019/773 of 16 May 2019 on the technical specification for interoperability relating to the operation and traffic management subsystem of the rail system within the European Union and repealing Decision 2012/757/EU"
def qCcs : Source := telFootnote 28
  "Commission Implementing Regulation (EU) 2023/1695 of 10 August 2023 on the technical specification for interoperability relating to the control-command and signalling subsystems of the rail system in the European Union and repealing Regulation (EU) 2016/919"
def qPrm : Source := telFootnote 29
  "Commission Regulation (EU) No 1300/2014 of 18 November 2014 on the technical specifications for interoperability relating to accessibility of the Union’s rail system for persons with disabilities and persons with reduced mobility"
def qNoi : Source := telFootnote 30
  "Commission Regulation (EU) No 1304/2014 of 26 November 2014 on the technical specification for interoperability relating to the subsystem ‘rolling stock — noise’ amending Decision 2008/232/EC and repealing Decision 2011/229/EU"
def qEne : Source := telFootnote 31
  "Commission Regulation (EU) No 1301/2014 of 18 November 2014 on the technical specifications for interoperability relating to the energy subsystem of the rail system in the Union"
def qLocPas : Source := telFootnote 32
  "Commission Regulation (EU) No 1302/2014 of 18 November 2014 concerning a technical specification for interoperability relating to the rolling stock — locomotives and passenger rolling stock subsystem of the rail system in the European Union"

def qTelRepeal : Source := fileTel.quote "Article 25(1)"
  "Regulations (EU) No 454/2011 and (EU) No 1305/2014 are repealed."
def qTelHeading : Source := fileTel.quote "heading"
  "COMMISSION IMPLEMENTING REGULATION (EU) 2026/253 of 6 February 2026"
/-- The TEL TSI as the capacity regulation cites it. -/
def qTelCited : Source := fileCapacity.quote "Annex IX, footnote (1)"
  "Commission Implementing Regulation (EU) 2026/253 of 6 February 2026 on a technical specification relating to the telematics subsystem of the rail system in the European Union for interoperability of data sharing in rail transport (‘TEL TSI’) and repealing Regulations (EU) No 454/2011 (‘TAP TSI’) and (EU) No 1305/2014 (‘TAF TSI’)"

def qWag : Source := fileCcsAmendment.quote "Annex, point 4.3.3 of the CCS TSI as amended"
  "Commission Regulation (EU) No 321/2013 of 13 March 2013 concerning the technical specification for interoperability relating to the subsystem rolling stock — freight wagons of the rail system in the European Union and repealing Decision 2006/861/EC"
def qInf : Source := fileCcsAmendment.quote "Annex, footnote to point 4.3.3 of the CCS TSI as amended"
  "Commission Regulation (EU) No 1299/2014 of 18 November 2014 on the technical specifications for interoperability relating to the “infrastructure” subsystem of the rail system in the European Union"
def qSrt : Source := fileCcsAmendment.quote "Annex, footnote on the SRT TSI"
  "Commission Regulation (EU) No 1303/2014 of 18 November 2014 concerning the technical specification for interoperability relating to safety in railway tunnels of the rail system of the European Union (OJ L 356, 12.12.2014, p. 394) amended by Commission Implementing Regulation (EU) 2019/776"
def qCcs2016 : Source := fileCcsAmendment.quote "footnote (4)"
  "Commission Regulation (EU) 2016/919 of 27 May 2016"
def qCcsAmended : Source := fileCcsAmendment.quote "heading"
  "COMMISSION IMPLEMENTING REGULATION (EU) 2026/693 of 19 March 2026 amending Implementing Regulation (EU) 2023/1695 as regards new testing specifications, a set of reduced specifications and transitional measures"
def qOpeAmended : Source := fileOpeAmendment.quote "heading"
  "COMMISSION IMPLEMENTING REGULATION (EU) 2023/1693 of 10 August 2023 amending Implementing Regulation (EU) 2019/773 on the technical specification for interoperability relating to the operation and traffic management subsystem of the rail system within the European Union"

/-! ## The register -/

def wag : TsiAct :=
  { tsi := .wag, act := ⟨R, 2013, 321⟩, adopted := some ⟨2013, 3, 13⟩, title := some qWag.quote,
    repeals := [], amendedBy := [reg2019_776, reg2023_1694], translation := none,
    sources := [qWag, srcLeg2019_776, srcEli2023_1694] }

def inf : TsiAct :=
  { tsi := .inf, act := ⟨R, 2014, 1299⟩, adopted := some ⟨2014, 11, 18⟩, title := some qInf.quote,
    repeals := [], amendedBy := [reg2019_776, reg2023_1694], translation := none,
    sources := [qInf, srcEra2022, srcLeg2019_776, srcEli2023_1694] }

def prm : TsiAct :=
  { tsi := .prm, act := ⟨R, 2014, 1300⟩, adopted := some ⟨2014, 11, 18⟩, title := some qPrm.quote,
    repeals := [], amendedBy := [reg2019_772, reg2023_1694], translation := none,
    sources := [qPrm, srcEra2022, srcCrrPrm, srcEli2023_1694] }

def ene : TsiAct :=
  { tsi := .ene, act := ⟨R, 2014, 1301⟩, adopted := some ⟨2014, 11, 18⟩, title := some qEne.quote,
    repeals := [], amendedBy := [reg2019_776, reg2023_1694], translation := none,
    sources := [qEne, srcRssb, srcLeg2019_776, srcEli2023_1694] }

def locPas : TsiAct :=
  { tsi := .locPas, act := ⟨R, 2014, 1302⟩, adopted := some ⟨2014, 11, 18⟩,
    title := some qLocPas.quote,
    repeals := [], amendedBy := [reg2019_776, reg2020_387, reg2023_1694], translation := none,
    sources := [qLocPas, srcRssb, srcLeg2019_776, srcEli2023_1694] }

/-- The SRT TSI.  The title is not recorded: the citation read runs on into the reference to the
    Official Journal and the amending act. -/
def srt : TsiAct :=
  { tsi := .srt, act := ⟨R, 2014, 1303⟩, adopted := some ⟨2014, 11, 18⟩, title := none,
    repeals := [], amendedBy := [reg2019_776], translation := none,
    sources := [qSrt, srcEra2022, srcLeg2019_776] }

def noi : TsiAct :=
  { tsi := .noi, act := ⟨R, 2014, 1304⟩, adopted := some ⟨2014, 11, 26⟩, title := some qNoi.quote,
    repeals := [], amendedBy := [reg2023_1694], translation := none,
    sources := [qNoi, srcEli2023_1694] }

/-- The CCS TSI of 2016, repealed by 2023/1695.  Its title is not recorded: the copy read breaks
    "control-command" over two lines. -/
def ccs2016 : TsiAct :=
  { tsi := .ccs, act := ⟨R, 2016, 919⟩, adopted := some ⟨2016, 5, 27⟩, title := none,
    repeals := [], amendedBy := [], translation := none,
    sources := [qCcs2016] }

def ccs : TsiAct :=
  { tsi := .ccs, act := ⟨IR, 2023, 1695⟩, adopted := some ⟨2023, 8, 10⟩, title := some qCcs.quote,
    repeals := [ccs2016.act], amendedBy := [reg2026_693], translation := none,
    sources := [qCcs, qCcsAmended] }

def ope : TsiAct :=
  { tsi := .ope, act := ⟨IR, 2019, 773⟩, adopted := some ⟨2019, 5, 16⟩, title := some qOpe.quote,
    repeals := [], amendedBy := [reg2023_1693], translation := none,
    sources := [qOpe, qOpeAmended] }

def taf : TsiAct :=
  { tsi := .taf, act := ⟨R, 2014, 1305⟩, adopted := some ⟨2014, 12, 11⟩, title := some qTaf.quote,
    repeals := [], amendedBy := [], translation := none,
    sources := [qTaf] }

def tap : TsiAct :=
  { tsi := .tap, act := ⟨R, 2011, 454⟩, adopted := some ⟨2011, 5, 5⟩, title := some qTap.quote,
    repeals := [], amendedBy := [], translation := none,
    sources := [qTap] }

/-- The TEL TSI, which merges and replaces the TAF and TAP TSIs. -/
def tel : TsiAct :=
  { tsi := .tel, act := ⟨IR, 2026, 253⟩, adopted := some ⟨2026, 2, 6⟩, title := some qTelCited.quote,
    repeals := [tap.act, taf.act], amendedBy := [], translation := some "LeanTsiRailways.Specs.Tel",
    sources := [qTelCited, qTelHeading, qTelRepeal, srcOpTel] }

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
    opensWith e.act.citation t &&
    (match e.adopted with
     | none => true
     | some d => occursIn (" of " ++ d.title ++ " ") t) &&
    e.repeals.all fun a => occursIn a.shortCitation t

/-- The words read in the entry's sources, from the Official Journal only. -/
def TsiAct.primaryQuotes (e : TsiAct) : List String :=
  (e.sources.filter (·.evidence == .primaryText)).map (·.quote)

/-- The words read in the Official Journal contain the recorded title, the act's citation with
    its date of adoption ("Commission Regulation (EU) No 1301/2014 of 18 November 2014"), and each
    act it repeals. -/
def TsiAct.quoted (e : TsiAct) : Bool :=
  let qs := e.primaryQuotes
  e.title.all (fun t => qs.any (occursIn t)) &&
  e.adopted.all (fun d => qs.any (occursIn (e.act.citation ++ " of " ++ d.title))) &&
  e.repeals.all fun a => qs.any (occursIn a.shortCitation)

/-- The amendment `a` of `e` is named in words read in the Official Journal (otherwise it rests
    on reported sources). -/
def TsiAct.amendmentQuoted (e : TsiAct) (a : ActId) : Bool :=
  e.primaryQuotes.any (occursIn a.shortCitation)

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

/-- Every act's number, date of adoption, recorded title and repeals are in words read in the
    Official Journal. -/
def allQuoted : Bool := register.all (·.quoted)

/-- Every source read names a file in `sourceFiles`, and quotes words.  (Emptiness is tested
    on the bytes, which the kernel computes lazily: only the first byte is needed.) -/
def quotesFiled : Bool :=
  (register.flatMap (·.sources)).all fun s =>
    (bytes s.file).isEmpty || (sourceFiles.any (·.name == s.file) && !(bytes s.quote).isEmpty)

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

/-- The number, date of adoption, recorded title and repeals of every act in the register are in
    words read in the Official Journal. -/
theorem all_quoted : allQuoted = true := by decide +kernel

/-- Every source read names one of the files in `sources/`, and quotes the words read. -/
theorem quotes_filed : quotesFiled = true := by decide +kernel

/-- Which amendments rest on the Official Journal: 2019/776 of the SRT TSI, 2026/693 of the CCS
    TSI and 2023/1693 of the OPE TSI.  The others are reported. -/
theorem amendments_quoted :
    (register.flatMap fun e => (e.amendedBy.filter (e.amendmentQuoted ·)).map (e.tsi, ·)) =
      [(.srt, reg2019_776), (.ccs, reg2026_693), (.ope, reg2023_1693)] := by
  decide +kernel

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

/-! ## Defects in the acts read -/

/-- Footnote (5) of Implementing Regulation (EU) 2023/1693, which amends the OPE TSI: the
    citation of the CCS TSI, as printed on page L 222/2. -/
def qOpeAmendmentFootnote5 : Source := fileOpeAmendment.quote "footnote (5), page L 222/2"
  "Commission Implementing Regulation (EU) 2023/1695 of 10 August 2023 on the technical specification for interoperability relating to the control-command and signalling subsystems of the rail system in the European Union and repealing Regulation (EU) 2016/91 (see page 380 of this Official Journal)."

/-- Sources quoted for defects, not for register facts. -/
def defectSources : List Source := [qOpeAmendmentFootnote5]

/-- **OPE-A1.** Footnote (5) of Implementing Regulation (EU) 2023/1693 cites the CCS TSI
    2023/1695 as "repealing Regulation (EU) 2016/91".  The CCS TSI repeals 2016/919: so says its
    citation in footnote (28) of the TEL TSI, and so says the register. -/
theorem ope_amendment_cites_wrong_repeal :
    occursIn ccs.act.shortCitation qOpeAmendmentFootnote5.quote ∧
    occursIn "repealing Regulation (EU) 2016/91 (" qOpeAmendmentFootnote5.quote ∧
    occursIn ccs2016.act.shortCitation qOpeAmendmentFootnote5.quote = false ∧
    occursIn ("repealing Regulation " ++ ccs2016.act.shortCitation) qCcs.quote ∧
    ccs.repeals = [ccs2016.act] := by
  decide +kernel

end LeanTsiRailways.Register
