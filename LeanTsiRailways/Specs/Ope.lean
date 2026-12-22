import LeanTsiRailways.Register
import LeanTsiRailways.Related
import LeanTsiRailways.Core.Document
import LeanTsiRailways.Related.RinfParameters
import LeanTsiRailways.Specs.Ope.Text
import LeanTsiRailways.Specs.Tel.Annex.Appendices

/-!
  # OPE TSI: the amendment of 2023

  `LeanTsiRailways.Specs.Ope`: Commission Implementing Regulation (EU) 2023/1693 of 10 August
  2023, which amends Implementing Regulation (EU) 2019/773, the technical specification for
  interoperability relating to the operation and traffic management subsystem ("OPE TSI").
  Read in `sources/CELEX_32023R1693_EN_TXT.pdf` (OJ L 222, 8.9.2023, p. 1).

  The OPE TSI itself is not in `sources/`.  What is translated is the amending act, and what the
  OPE TSI says after it only where the amending act prints the words:
  * the act's identity and its relation to the OPE TSI, checked against the register;
  * its dates: publication, entry into force (Article 2), and the ten dates its provisions set;
  * the Articles 5a and 5b that Article 1(1) inserts into the OPE TSI;
  * the 54 instructions of its Annex: what each does, to what, and in which order.  The
    instructions are read from the text by `tools/amendment_extract.py` (`Specs.Ope.Text`); the
    reading of each, by hand, is held to the words read;
  * the headings it gives the points it replaces, held to the text read, and compared with the
    headings that the table of point 3.2, the TEL TSI and the CCS TSI give the same points;
  * the replaced Appendix A (ERTMS operational principles and rules): its numbered headings, and
    the European Instructions it cites, against those that Appendix C2 lists;
  * the parameters of the register of infrastructure (RINF) it cites, against those that the
    RINF Regulation defines (`Related.RinfParameters`, read in its consolidated version);
  * the citations of the OPE TSI in the other acts read.

  How "point X is replaced by the following" is read: as the words of point X before its first
  subpoint.  The act replaces point 4.2 in instruction (5) and then amends subpoints of 4.2 in
  instructions (6) to (26): read otherwise, those would amend points that (5) had removed
  (`subpoints_amended_after_parent_replaced`).  Instruction (36) gives point 4.7.1 a text that
  holds a subpoint 4.7.1.1: that subpoint is new, or replaces one of 2019/773; which, the text
  of 2019/773 would tell.

  Not translated: what the replaced and inserted provisions require, beyond their dates and
  headings; the sub-instructions of the appendices, but for the table lines of point 3.2 and the
  European Instructions of Appendix C2.  See `coverage/ope.md`.
-/

namespace LeanTsiRailways.Specs.Ope

open LeanTsiRailways.Core LeanTsiRailways.Register

/-- Words read in Implementing Regulation (EU) 2023/1693. -/
def q (place words : String) : Source := fileOpeAmendment.quote place words

/-! ## The act -/

/-- The amending act. -/
def act : ActId := reg2023_1693

/-- CELEX and ELI of the act as published, and the ELI of the file read. -/
theorem identifiers :
    act.celex = "32023R1693" ∧ act.eli = "http://data.europa.eu/eli/reg_impl/2023/1693/oj" ∧
    act.eli = fileOpeAmendment.eli := by decide +kernel

/-- The heading names the act, its date of adoption and the act it amends, the OPE TSI of the
    register; the register records 2023/1693 as the one amendment of the OPE TSI read. -/
theorem amends_ope :
    occursIn ("(EU) 2023/1693 of 10 August 2023 amending Implementing Regulation " ++
      ope.act.shortCitation) qOpeAmended.quote ∧
    ope.amendedBy = [act] := by decide +kernel

def qArticle1 : Source := q "Article 1, introductory words and point (1)"
  "Implementing Regulation (EU) 2019/773 is amended as follows: (1) the following Articles 5a and 5b are inserted:"
def qArticle1Annex : Source := q "Article 1, point (2)"
  "(2) the Annex to Implementing Regulation (EU) 2019/773 is amended in accordance with the Annex to this Regulation."
def qAnnexIntro : Source := q "Annex, introductory words"
  "The Annex to Implementing Regulation (EU) 2019/773 is amended as follows:"

/-- Article 1 amends the OPE TSI in two ways: it inserts two articles, and amends the Annex as
    the Annex of 2023/1693 sets out; that Annex amends the Annex of the OPE TSI. -/
theorem article1_amends_ope :
    occursIn ope.act.shortCitation qArticle1.quote ∧
    occursIn "Articles 5a and 5b are inserted" qArticle1.quote ∧
    occursIn ("the Annex to Implementing Regulation " ++ ope.act.shortCitation) qArticle1Annex.quote ∧
    opensWith ("The Annex to Implementing Regulation " ++ ope.act.shortCitation) qAnnexIntro.quote := by
  decide +kernel

/-! ## Dates -/

/-- Footnote (*) of the inserted Article 5a: the act's citation of itself. -/
def qSelfCitation : Source := q "Article 1(1), footnote (*) of the inserted Article 5a"
  "(*) Commission Implementing Regulation (EU) 2023/1693 of 10 August 2023 amending Implementing Regulation (EU) 2019/773 on the technical specification for interoperability relating to the operation and traffic management subsystem of the rail (OJ L 222, 8.9.2023, p. 1).’;"
def qEntryIntoForce : Source := q "Article 2"
  "This Regulation shall enter into force on the twentieth day following that of its publication in the Official Journal of the European Union."

/-- Date of publication: OJ L 222 of 8 September 2023. -/
def published : Date := ⟨2023, 9, 8⟩

/-- Article 2: "on the twentieth day following that of its publication". -/
def entryIntoForce : Date := published.addDays 20

/-- 2023/1693 entered into force on 28 September 2023. -/
theorem entry_into_force : entryIntoForce = ⟨2023, 9, 28⟩ := by decide +kernel

/-- The words read give the publication, in the act's citation of itself and in the description
    of the file, and the twentieth day. -/
theorem entry_into_force_quoted :
    occursIn s!"OJ L 222, {published.day}.{published.month}.{published.year}, p. 1" qSelfCitation.quote ∧
    occursIn s!"{published.day}.{published.month}.{published.year}" fileOpeAmendment.describes ∧
    occursIn "the twentieth day following that of its publication" qEntryIntoForce.quote := by
  decide +kernel

/-- A date the act sets, where, and the words that give it. -/
structure Dated where
  place : String
  date : Date
  /-- The words are words the act deletes (instruction (15)), not words it puts in place. -/
  deleted : Bool
  source : Source
  deriving Repr

def qArticle5a : Source := q "Article 1(1), inserted Article 5a"
  "By 28 March 2024, each Member State shall notify to the Commission and the Agency any national rules made redundant by the entry into force of Commission Implementing Regulation (EU) 2023/1693 (*), together with a timetable for their withdrawal if not yet done."
def qArticle5b : Source := q "Article 1(1), inserted Article 5b"
  "By 28 June 2024, railway undertakings and infrastructure managers shall change their safety management system as defined in Article 9 of Directive (EU) 2016/798 in accordance with the requirements laid down in the Annex to this Regulation."

def dated : List Dated :=
  [ ⟨"Article 5a of the OPE TSI, inserted by Article 1(1)", ⟨2024, 3, 28⟩, false, qArticle5a⟩,
    ⟨"Article 5b of the OPE TSI, inserted by Article 1(1)", ⟨2024, 6, 28⟩, false, qArticle5b⟩,
    ⟨"Annex, point 4.2.1.2 (instruction (7)), Future developments, point 3", ⟨2025, 12, 15⟩, false,
      q "Annex, instruction (7), point 4.2.1.2, Future developments, point 3"
        "At the latest by 15 December 2025, the Agency shall deliver a Recommendation on how to harmonise the digitalisation of real time information exchange, based on Appendix C, between members of IMs’ and RUs’ staff."⟩,
    ⟨"Annex, point 4.2.1.2.3 (instruction (11))", ⟨2026, 12, 15⟩, false,
      q "Annex, instruction (11), point 4.2.1.2.3"
        "The information shall be provided digitally to the train drivers by 15 December 2026."⟩,
    ⟨"Annex, point 4.2.2.1.3.2 (words deleted by instruction (15))", ⟨2020, 12, 31⟩, true,
      q "Annex, instruction (15), words deleted from point 4.2.2.1.3.2"
        "At the latest by 31 December 2020, the concerned Member States shall deliver to the Commission reports on their use of reflective plates, identifying any serious obstacles to the planned elimination of national rules."⟩,
    ⟨"Annex, point 4.2.2.5.1(B) (instruction (16)(a))", ⟨2026, 12, 15⟩, false,
      q "Annex, instruction (16)(a), point 4.2.2.5.1(B)"
        "At the latest by 15 December 2026, until RINF allows for hosting the following new parameters:"⟩,
    ⟨"Annex, point 4.8.1 (instruction (41))", ⟨2026, 12, 15⟩, false,
      q "Annex, instruction (41), point 4.8.1"
        "Until 15 December 2026, provided the necessary adaptations to RINF Application were implemented by the Agency, the infrastructure manager shall provide these information through other means free of charge as soon as possible and in electronic format to railway undertakings"⟩,
    ⟨"Annex, point 7.1.1 (instruction (43)): postponement of Appendices A and C", ⟨2025, 12, 16⟩, false,
      q "Annex, instruction (43), point 7.1.1"
        "the implementation of Appendix A and Appendix C to 16 December 2025 at the latest."⟩,
    ⟨"Annex, point 7.1.1 (instruction (43)): condition of the postponement", ⟨2024, 6, 16⟩, false,
      q "Annex, instruction (43), point 7.1.1"
        "This is subject to the condition that the Agency and the concerned NSA receive not later than 16 June 2024:"⟩,
    ⟨"Annex, point 7.1.1 (instruction (43)): training by railway undertakings", ⟨2025, 12, 16⟩, false,
      q "Annex, instruction (43), point 7.1.1"
        "RUs shall provide training to drivers and relevant staff to operate trains in accordance with Appendix A and C by 16 December 2025 at the latest or any earlier date defined by the IM."⟩ ]

/-- Every date exists, and the words read print it ("28 March 2024"). -/
def Dated.quoted (d : Dated) : Bool := d.date.valid && occursIn d.date.title d.source.quote

theorem dates_quoted : dated.all (·.quoted) = true := by decide +kernel

/-- The one date before the entry into force is in the words that instruction (15) deletes. -/
theorem dates_after_entry_into_force :
    (dated.filter (·.date.before entryIntoForce)).map (·.deleted) = [true] := by decide +kernel

/-- Point 7.1.1 lets an infrastructure manager postpone Appendices A and C on a condition met by
    16 June 2024, before Article 5b's date for changing the safety management system
    (28 June 2024); the postponement and the training of drivers end on the same day. -/
theorem postponement_dates :
    ∃ c ∈ dated, ∃ b ∈ dated, ∃ p ∈ dated, ∃ t ∈ dated,
      occursIn "condition" c.place ∧ opensWith "Article 5b" b.place ∧
      occursIn "postponement of" p.place ∧ occursIn "training" t.place ∧
      c.date.before b.date ∧ p.date = t.date := by
  decide +kernel

def qFuture1 : Source := q "Annex, instruction (7), point 4.2.1.2, Future developments, point 1"
  "12 months after the Agency has delivered the updates to the RINF Application in accordance with Article 6(1) of Implementing Regulation (EU) 2019/777 as amended by Implementing Regulation (EU) 2023/1694 and the IMs have made the data available through RINF, RUs shall base their Route Books on the information contained in RINF."
def qRinfArticle6 : Source := fileRinf.quote "Article 6(1)"
  "1. The Agency shall update the RINF application by 15 December 2024 in order to:"
def qRinfVersion : Source := fileRinf.quote "running head of the consolidated version"
  "02019R0777 — EN — 28.09.2023 — 001.001 — 1"

/-- Point 4.2.1.2 counts from the updates of the RINF application that Article 6(1) of the RINF
    Regulation, as amended by 2023/1694, provides for.  That Article 6(1) is in the version read
    (the consolidated version of 28 September 2023, the day 2023/1693 entered into force, whose
    one amending act is 2023/1694: `Related.qRinfAmended`), and it sets 15 December 2024, before
    the interim arrangements of points 4.2.2.5.1(B) and 4.8.1 end (15 December 2026). -/
theorem rinf_application_update :
    occursIn "Article 6(1) of Implementing Regulation (EU) 2019/777 as amended by Implementing Regulation (EU) 2023/1694" qFuture1.quote ∧
    occursIn "2023/1694" Related.qRinfAmended.quote ∧
    occursIn "28.09.2023" qRinfVersion.quote ∧ entryIntoForce = ⟨2023, 9, 28⟩ ∧
    occursIn "The Agency shall update the RINF application by 15 December 2024" qRinfArticle6.quote ∧
    (dated.filter fun d => occursIn "RINF" d.source.quote).all
      (fun d => Date.before ⟨2024, 12, 15⟩ d.date) := by
  decide +kernel

/-! ## The articles inserted into the OPE TSI -/

/-- What a provision of the inserted articles does. -/
inductive Kind where
  /-- "shall": the named parties must act. -/
  | obligation
  /-- What a change does not count as. -/
  | rule
  deriving DecidableEq, Repr

/-- A provision of Article 5a or 5b of the OPE TSI. -/
structure Provision where
  article : String
  kind : Kind
  /-- The parties it binds, as its words name them. -/
  bearers : List String
  deadline : Option Date
  source : Source
  deriving Repr

def inserted : List Provision :=
  [ ⟨"5a", .obligation, ["Member State"], some ⟨2024, 3, 28⟩, qArticle5a⟩,
    ⟨"5b", .obligation, ["railway undertakings", "infrastructure managers"], some ⟨2024, 6, 28⟩,
      qArticle5b⟩,
    ⟨"5b", .rule, [], none, q "Article 1(1), inserted Article 5b"
      "Such changes, if limited to those strictly necessary to apply this Regulation, as amended, shall not be considered to be substantial changes to the safety regulatory framework within the meaning of Article 10(15) of Directive (EU) 2016/798."⟩ ]

/-- An obligation says "shall" and names its bearers, and its deadline is printed in its words;
    every inserted article is one Article 1(1) inserts. -/
def Provision.held (p : Provision) : Bool :=
  (p.kind != .obligation || occursIn " shall " p.source.quote) &&
  p.bearers.all (occursIn · p.source.quote) &&
  p.deadline.all (fun d => occursIn d.title p.source.quote) &&
  occursIn p.article qArticle1.quote

theorem inserted_held : inserted.all (·.held) = true := by decide +kernel

def qPoint7_1 : Source := q "Annex, instruction (43), point 7.1"
  "In accordance with Article 9 of Directive (EU) 2016/798 and Article 5b of this Regulation, railway undertakings and infrastructure managers shall ensure compliance with this Regulation under their SMS"

/-- Point 7.1 of the Annex, as replaced, refers to "Article 5b of this Regulation": the article
    that Article 1(1) inserts. -/
theorem point7_1_refers_to_inserted_article :
    occursIn "Article 5b of this Regulation" qPoint7_1.quote ∧
    inserted.any (·.article == "5b") := by decide +kernel

/-! ## The instructions of the Annex -/

/-- What an instruction does, by the verb it prints. -/
inductive Op where
  | replace
  /-- "is amended as follows", "is modified as follows". -/
  | amend
  | delete
  deriving DecidableEq, Repr

def Op.words : Op → List String
  | .replace => ["replaced"]
  | .amend => ["amended", "modified"]
  | .delete => ["deleted"]

/-- What an instruction acts on in the Annex of the OPE TSI. -/
inductive Place where
  | chapter (n : Nat)
  | point (no : PointNo)
  | appendix (label : String)
  deriving DecidableEq, Repr

def Place.render : Place → String
  | .chapter n => s!"Chapter {n}"
  | .point no => no.render
  | .appendix l => s!"Appendix {l}"

/-- The order of the Annex: chapters and points by number, then the appendices by letter. -/
def Place.key : Place → List Nat
  | .chapter n => [n]
  | .point no => no
  | .appendix l => [100 + ((bytes l).headD 0).toNat]

/-- `a` comes before `b` in the order of the Annex. -/
def lexLt : List Nat → List Nat → Bool
  | [], [] => false
  | [], _ :: _ => true
  | _ :: _, [] => false
  | a :: as, b :: bs => a < b || (a == b && lexLt as bs)

/-- `a` is a subpoint of `b`. -/
def Place.within : Place → Place → Bool
  | .point p, .point q => q.length < p.length && q.isPrefixOf p
  | _, _ => false

/-- An instruction of the Annex, as read by hand. -/
structure Instruction where
  no : Nat
  op : Op
  targets : List Place
  /-- The words name a part of the target (a paragraph, an indent, a table line, a title, a
      word, a letter), not the whole of it. -/
  part : Bool
  deriving Repr

private def pt (no : PointNo) : Place := .point no

def instructions : List Instruction :=
  [ ⟨1, .replace, [pt [1, 3]], false⟩,
    ⟨2, .replace, [.chapter 2], false⟩,
    ⟨3, .amend, [pt [3, 2]], false⟩,
    ⟨4, .replace, [pt [4, 1]], false⟩,
    ⟨5, .replace, [pt [4, 2]], false⟩,
    ⟨6, .replace, [pt [4, 2, 1, 1]], false⟩,
    ⟨7, .replace, [pt [4, 2, 1, 2]], false⟩,
    ⟨8, .replace, [pt [4, 2, 1, 2, 1]], false⟩,
    ⟨9, .replace, [pt [4, 2, 1, 2, 2]], false⟩,
    ⟨10, .delete, [pt [4, 2, 1, 2, 2, 1], pt [4, 2, 1, 2, 2, 2], pt [4, 2, 1, 2, 2, 3]], false⟩,
    ⟨11, .replace, [pt [4, 2, 1, 2, 3]], false⟩,
    ⟨12, .replace, [pt [4, 2, 1, 2, 4]], false⟩,
    ⟨13, .replace, [pt [4, 2, 1, 3], pt [4, 2, 1, 4]], false⟩,
    ⟨14, .replace, [pt [4, 2, 2, 1, 2]], true⟩,
    ⟨15, .delete, [pt [4, 2, 2, 1, 3, 2]], true⟩,
    ⟨16, .amend, [pt [4, 2, 2, 5, 1]], false⟩,
    ⟨17, .amend, [pt [4, 2, 2, 5, 2]], false⟩,
    ⟨18, .replace, [pt [4, 2, 2, 6]], false⟩,
    ⟨19, .amend, [pt [4, 2, 2, 6, 2]], false⟩,
    ⟨20, .amend, [pt [4, 2, 2, 8]], false⟩,
    ⟨21, .replace, [pt [4, 2, 2, 9]], false⟩,
    ⟨22, .replace, [pt [4, 2, 3]], false⟩,
    ⟨23, .replace, [pt [4, 2, 3, 1]], false⟩,
    ⟨24, .replace, [pt [4, 2, 3, 3, 1]], false⟩,
    ⟨25, .replace, [pt [4, 2, 3, 5, 1], pt [4, 2, 3, 5, 2]], true⟩,
    ⟨26, .replace, [pt [4, 2, 3, 4, 3]], true⟩,
    ⟨27, .replace, [pt [4, 3, 1]], true⟩,
    ⟨28, .amend, [pt [4, 3, 2]], true⟩,
    ⟨29, .amend, [pt [4, 3, 3, 1]], false⟩,
    ⟨30, .replace, [pt [4, 3, 4]], true⟩,
    ⟨31, .replace, [pt [4, 3, 6]], true⟩,
    ⟨32, .delete, [pt [4, 4, 3]], true⟩,
    ⟨33, .replace, [pt [4, 6, 1]], true⟩,
    ⟨34, .replace, [pt [4, 6, 2, 2]], true⟩,
    ⟨35, .delete, [pt [4, 6, 3, 1], pt [4, 6, 3, 2]], true⟩,
    ⟨36, .replace, [pt [4, 7, 1]], false⟩,
    ⟨37, .amend, [pt [4, 7, 2, 1, 1]], true⟩,
    ⟨38, .amend, [pt [4, 7, 2, 1, 2]], true⟩,
    ⟨39, .amend, [pt [4, 7, 2, 2, 2]], true⟩,
    ⟨40, .amend, [pt [4, 7, 2, 2, 2]], true⟩,
    ⟨41, .replace, [pt [4, 8, 1]], false⟩,
    ⟨42, .replace, [pt [6, 2, 1]], true⟩,
    ⟨43, .replace, [pt [7, 1]], false⟩,
    ⟨44, .replace, [pt [7, 2, 2, 1]], false⟩,
    ⟨45, .replace, [.appendix "A"], false⟩,
    ⟨46, .amend, [.appendix "B"], false⟩,
    ⟨47, .amend, [.appendix "C"], false⟩,
    ⟨48, .amend, [.appendix "D"], false⟩,
    ⟨49, .replace, [.appendix "F"], true⟩,
    ⟨50, .replace, [.appendix "G"], true⟩,
    ⟨51, .replace, [.appendix "G"], true⟩,
    ⟨52, .replace, [.appendix "G"], true⟩,
    ⟨53, .replace, [.appendix "I"], false⟩,
    ⟨54, .amend, [.appendix "J"], false⟩ ]

/-- The words of instruction `n`, as `tools/amendment_extract.py` read them. -/
def words (n : Nat) : String := ((Text.instructions.find? (·.1 == n)).map (·.2.1)).getD ""

/-- The first line of the text that follows instruction `n`. -/
def opening (n : Nat) : String := ((Text.instructions.find? (·.1 == n)).map (·.2.2)).getD ""

/-- Every instruction read, numbered 1 to 54 without a gap, and read by hand. -/
theorem instructions_numbered :
    Text.instructions.map (·.1) = List.range' 1 54 ∧
    instructions.map (·.no) = Text.instructions.map (·.1) := by decide +kernel

def Instruction.targetsNamed (i : Instruction) : Bool :=
  i.targets.all fun t => occursIn t.render (words i.no)

def Instruction.opNamed (i : Instruction) : Bool := i.op.words.any (occursIn · (words i.no))

/-- The words of every instruction name each of its targets. -/
theorem targets_named : instructions.all (·.targetsNamed) = true := by decide +kernel

/-- The words of every instruction name what it does, but those of (29), "in point 4.3.3.1:",
    which leaves it to its points (a) and (b) ("the line ... is replaced by the following"). -/
theorem ops_named :
    (instructions.filter (!·.opNamed)).map (·.no) = [29] ∧ words 29 = "in point 4.3.3.1:" := by
  decide +kernel

def Instruction.key (i : Instruction) : List Nat := ((i.targets.head?).map (·.key)).getD []

/-- The pairs of consecutive instructions whose targets are not in the order of the Annex. -/
def outOfOrder : List Instruction → List (Nat × Nat)
  | a :: b :: rest => (if lexLt b.key a.key then [(a.no, b.no)] else []) ++ outOfOrder (b :: rest)
  | _ => []

/-- The instructions follow the order of the Annex they amend, but for (25), on points
    4.2.3.5.1 and 4.2.3.5.2, printed before (26), on point 4.2.3.4.3. -/
theorem out_of_order : outOfOrder instructions = [(25, 26)] := by decide +kernel

/-- The text that follows the instruction opens with the number of what it acts on:
    "‘4.2.1.2.2. R o u t e B o o k", "‘2. DESCRIPTION OF SCOPE", "‘Appendix A". -/
def opensWithNumber (i : Instruction) : Bool :=
  i.targets.any fun
    | .point no => opensWith s!"‘{no.render}." (opening i.no)
    | .chapter n => opensWith s!"‘{n}." (opening i.no)
    | .appendix l => opensWith s!"‘Appendix {l}" (opening i.no)

/-- Every replacement of a whole point, chapter or appendix is followed by the text that takes
    its place, opening with its number, but (13), which replaces points 4.2.1.3 and 4.2.1.4 by
    ‘Not used’ in its own words. -/
theorem whole_replacements_open_with_number :
    (instructions.filter fun i => i.op == .replace && !i.part && !opensWithNumber i).map (·.no) =
      [13] ∧ occursIn "‘Not used’" (words 13) := by
  decide +kernel

/-- Of the instructions that amend ("is modified as follows") a whole point, (20) alone is
    followed by the whole point, number and heading first, as a replacement is: it does not say
    what it modifies. -/
theorem amendment_given_as_whole_point :
    (instructions.filter fun i => i.op == .amend && !i.part && opensWithNumber i).map (·.no) =
      [20] ∧ occursIn "is modified as follows" (words 20) := by
  decide +kernel

/-- The pairs (an instruction that replaces a whole point, a later one that acts on one of its
    subpoints). -/
def subpointsAfterParent : List (Nat × Nat) :=
  instructions.flatMap fun i =>
    if i.op == .replace && !i.part then
      (instructions.filter fun j => i.no < j.no &&
        j.targets.any fun t => i.targets.any (t.within ·)).map fun j => (i.no, j.no)
    else []

/-- Five instructions replace a point whose subpoints later instructions amend: (5) point 4.2,
    then (6) to (26); (7) point 4.2.1.2, then (8) to (12); (9) point 4.2.1.2.2, then (10); (18)
    point 4.2.2.6, then (19); (22) point 4.2.3, then (23) to (26).  So "point X is replaced"
    replaces the words of X, not its subpoints. -/
theorem subpoints_amended_after_parent_replaced :
    (subpointsAfterParent.map (·.1)).eraseDups = [5, 7, 9, 18, 22] ∧
    (subpointsAfterParent.filter (·.1 == 5)).map (·.2) = List.range' 6 21 ∧
    subpointsAfterParent.length = 32 := by
  decide +kernel

/-! ## Headings -/

/-- A heading the act gives a point of the OPE TSI, in the text it puts in place. -/
structure Heading where
  instruction : Nat
  point : PointNo
  heading : String
  source : Source
  deriving Repr

/-- The words of a heading as quoted: the number, a dot, the heading. -/
def hq (n : Nat) (no : PointNo) (h : String) (open_ : Bool := true) : Heading :=
  ⟨n, no, h, q s!"Annex, instruction ({n}), point {no.render}"
    s!"{if open_ then "‘" else ""}{no.render}. {h}"⟩

/-- The headings of the points replaced, and of the subpoints their text holds.  Most are
    printed letter-spaced: `tools/verify_sources.py` finds them with spaces ignored, and
    `headings_as_read` holds them to the text the extractor read. -/
def headings : List Heading :=
  [ hq 1 [1, 3] "Content",
    hq 2 [2] "DESCRIPTION OF SCOPE",
    hq 4 [4, 1] "Introduction",
    hq 5 [4, 2] "Functional and technical specifications of the subsystem",
    hq 6 [4, 2, 1, 1] "General requirements",
    hq 7 [4, 2, 1, 2] "Information exchange between IMs and RUs, including information for staff executing safety-critical tasks",
    hq 8 [4, 2, 1, 2, 1] "Rule Book",
    hq 9 [4, 2, 1, 2, 2] "Route Book",
    hq 11 [4, 2, 1, 2, 3] "Train running information for drivers",
    hq 12 [4, 2, 1, 2, 4] "Informing the driver in real time during train operation",
    hq 18 [4, 2, 2, 6] "Train braking",
    hq 20 [4, 2, 2, 8] "Requirements for signal and lineside marker sighting",
    hq 21 [4, 2, 2, 9] "Driver Vigilance",
    hq 22 [4, 2, 3] "Specifications relating to train operations, including ERTMS based operation",
    hq 23 [4, 2, 3, 1] "Train planning and timetable",
    hq 24 [4, 2, 3, 3, 1] "Checks and tests before departure",
    hq 36 [4, 7, 1] "Introduction",
    hq 36 [4, 7, 1, 1] "Alcohol, drugs and psychotropic medication limits" false,
    hq 37 [4, 7, 2, 1, 1] "Content of the medical examination",
    hq 39 [4, 7, 2, 2, 2] "Content of the periodic medical examination",
    hq 41 [4, 8, 1] "Infrastructure",
    hq 43 [7, 1] "General rules for implementation",
    hq 43 [7, 1, 1] "Specific transition rules for Appendices A and C" false,
    hq 44 [7, 2, 2, 1] "Permanent specific case (P) Estonia, Latvia, Lithuania, Poland, Hungary and Slovakia" ]

/-- The heading of the point an instruction acts on agrees with the text the extractor read
    after it, spaces and case ignored (the text read is the first line: the heading of (7) runs
    over two); every other heading is that of a subpoint of the point acted on. -/
def Heading.asRead (h : Heading) : Bool :=
  match instructions.find? (·.no == h.instruction) with
  | none => false
  | some i =>
    if i.targets.any (· == .point h.point) || i.targets.any (· == .chapter (h.point.headD 0)) then
      headingsAgree s!"‘{h.point.render}. {h.heading}" (opening h.instruction)
    else i.targets.any fun t => (Place.point h.point).within t

theorem headings_as_read : headings.all (·.asRead) = true := by decide +kernel

/-- The heading the act gives point `p` (rendered "4.8.1"), if any. -/
def headingOf (p : String) : Option String := (headings.find? (·.point.render == p)).map (·.heading)

/-- The titles the act gives the appendices it replaces or adds, and to two it amends. -/
def appendixTitles : List (String × String × Source) :=
  [ ("Appendix A", "ERTMS operational principles and rules – version 6",
      q "Annex, instruction (45)" "‘Appendix A ERTMS operational principles and rules – version 6"),
    ("Appendix B", "Fundamental operational principles and common operational rules",
      q "Annex, instruction (46)(a)" "‘Appendix B Fundamental operational principles and common operational rules’;"),
    ("Appendix C2", "European Instructions", q "Annex, instruction (47)(c)(i)" "‘C2. European Instructions"),
    ("Appendix D2", "Elements the infrastructure manager has to provide to the railway undertaking for the Route Book",
      q "Annex, instruction (48)(c)" "‘Appendix D2 Elements the infrastructure manager has to provide to the railway undertaking for the Route Book"),
    ("Appendix D3", "ERTMS trackside engineering information relevant to operation that the infrastructure manager shall provide to the railway undertaking",
      q "Annex, instruction (48)(d)" "‘Appendix D3 ERTMS trackside engineering information relevant to operation that the infrastructure manager shall provide to the railway undertaking"),
    ("Appendix F", "Elements relevant to professional qualification for the tasks associated with “accompanying trains”",
      q "Annex, instruction (49)" "(49) Appendix F title is replaced as follows throughout the text: ‘Elements relevant to professional qualification for the tasks associated with “accompanying trains”’;"),
    ("Appendix G", "Elements relevant to professional qualification for the task of preparing trains",
      q "Annex, instruction (50)" "(50) Appendix G title is replaced as follows throughout the text: ‘Elements relevant to professional qualification for the task of preparing trains’;"),
    ("Appendix I", "List of areas for which national rules may continue to apply according to Article 8 of Directive (EU) 2016/798",
      q "Annex, instruction (53)" "‘Appendix I List of areas for which national rules may continue to apply according to Article 8 of Directive (EU) 2016/798") ]

/-- Every title is in its words. -/
theorem appendix_titles_quoted :
    appendixTitles.all (fun (_, t, s) => occursIn t s.quote) = true := by decide +kernel

/-- The heading or title the act gives a point or an appendix of the OPE TSI. -/
def titleOf (p : String) : Option String :=
  match headingOf p with
  | some h => some h
  | none => (appendixTitles.find? (·.1 == p)).map (·.2.1)

/-! ### The table of point 3.2 -/

/-- A line of the table of point 3.2 (the essential requirements each point meets), as
    instruction (3) puts it in place: the point, and the heading the line gives it. -/
structure TableLine where
  sub : String
  point : PointNo
  heading : String
  source : Source
  deriving Repr

def tl (sub : String) (no : PointNo) (h : String) (words : String) : TableLine :=
  ⟨sub, no, h, q s!"Annex, instruction (3)({sub}), table of point 3.2" words⟩

def table32 : List TableLine :=
  [ tl "b" [4, 2, 1, 2] "Documentation for staff executing safety-critical tasks"
      "(b) table line 4.2.1.2 is replaced by: ‘4.2.1.2 Documentation for staff executing safety-critical tasks",
    tl "c" [4, 2, 1, 2, 1] "Rule book" "(c) table line 4.2.1.2.1 is replaced by: ‘4.2.1.2.1 Rule book",
    tl "e" [4, 2, 1, 2, 3] "Train running information for drivers"
      "(e) table line 4.2.1.2.3 is replaced by: ‘4.2.1.2.3 Train running information for drivers",
    tl "f" [4, 2, 1, 2, 4] "Informing the driver in real time during train operation"
      "(f) table line 4.2.1.2.4 is replaced by: ‘4.2.1.2.4 Informing the driver in real time during train operation",
    tl "h" [4, 2, 3, 1] "Train planning and timetable"
      "(h) table line 4.2.3.1 is replaced by: ‘4.2.3.1 Train planning and timetable",
    tl "i" [4, 2, 3, 5, 1] "Recording of monitoring data outside the train"
      "‘4.2.3.5.1 Recording of monitoring data outside the train",
    tl "i" [4, 2, 3, 5, 2] "Recording of monitoring data on-board the train"
      "4.2.3.5.2 Recording of monitoring data on-board the train" ]

/-- The table lines that instruction (3) deletes, and the words. -/
def table32Deleted : List (String × List PointNo × Source) :=
  [ ("d", [[4, 2, 1, 2, 2, 1], [4, 2, 1, 2, 2, 2], [4, 2, 1, 2, 2, 3]],
      q "Annex, instruction (3)(d)" "(d) table lines 4.2.1.2.2.1, 4.2.1.2.2.2 and 4.2.1.2.2.3 are deleted;"),
    ("g", [[4, 2, 1, 3], [4, 2, 1, 4]],
      q "Annex, instruction (3)(g)" "(g) table lines 4.2.1.3 and 4.2.1.4 are deleted;") ]

/-- Every line names its point and heading in its words. -/
theorem table32_quoted :
    table32.all (fun l => occursIn s!"{l.point.render} {l.heading}" l.source.quote) &&
    table32Deleted.all (fun (_, ps, s) => ps.all (occursIn ·.render s.quote)) = true := by
  decide +kernel

/-- The table follows the points: it deletes the lines of the points that (10) deletes and (13)
    sets to ‘Not used’, and its lines for points 4.2.3.5.1 and 4.2.3.5.2 say "monitoring", the
    word (25) puts in their titles. -/
theorem table32_follows_points :
    (table32Deleted.flatMap (·.2.1)).map Place.point =
      ((instructions.filter fun i => i.no == 10 || i.no == 13).flatMap (·.targets)) ∧
    (table32.filter fun l => l.point.length == 5 && opensWith "Recording" l.heading).all
      (fun l => occursIn "monitoring" l.heading) ∧
    occursIn "replaced by ‘monitoring’" (words 25) := by
  decide +kernel

/-- The table lines whose point the act gives a heading, and whether the two agree. -/
def table32Agrees : List (PointNo × Bool) :=
  table32.filterMap fun l => (headingOf l.point.render).map fun h => (l.point, headingsAgree l.heading h)

/-- **OPE-A2.** The table of point 3.2, as instruction (3)(b) puts it in place, gives point
    4.2.1.2 the heading "Documentation for staff executing safety-critical tasks"; instruction
    (7) gives point 4.2.1.2 itself the heading "Information exchange between IMs and RUs,
    including information for staff executing safety-critical tasks".  The other four lines
    whose point the act gives a heading agree with it (case ignored). -/
theorem opeA2_table_heading_of_4_2_1_2 :
    table32Agrees = [([4, 2, 1, 2], false), ([4, 2, 1, 2, 1], true), ([4, 2, 1, 2, 3], true),
      ([4, 2, 1, 2, 4], true), ([4, 2, 3, 1], true)] := by
  decide +kernel

/-! ### The headings other TSIs give the points of the OPE TSI -/

/-- The points of the OPE TSI that Appendix A.2 of the TEL TSI cites, with the headings it
    prints beside them (`Specs.Tel.Annex.aRows`). -/
def telA2 : List (String × String) :=
  (Tel.Annex.aRows.filter (·.part == "A.2")).flatMap (·.other)

/-- Of the points Appendix A.2 of the TEL TSI cites, those whose heading 2023/1693 prints, and
    whether the two headings agree (case ignored). -/
def telA2Agrees : List (String × Bool) :=
  telA2.filterMap fun (p, h) => (titleOf p).map fun t => (p, headingsAgree h t)

/-- **TEL-16.** Appendix A.2 of the TEL TSI cites point 4.8.1 of the OPE TSI with the heading
    "Additional information on infrastructure"; instruction (41) of 2023/1693 replaced point
    4.8.1 with the heading "Infrastructure".  The two other points of Appendix A.2 whose heading
    2023/1693 prints agree with it. -/
theorem tel16_appendix_a2_heading_of_ope_4_8_1 :
    telA2Agrees = [("4.2.3.1", true), ("4.2.1.2.2", true), ("4.8.1", false)] ∧
    telA2.contains ("4.8.1", "Additional information on infrastructure") ∧
    headingOf "4.8.1" = some "Infrastructure" := by
  decide +kernel

/-- Words read in point 4.3.1 of Annex I to the CCS TSI as Implementing Regulation (EU)
    2026/693 prints it: the table of its interfaces with the OPE TSI. -/
def qCcsTable (words : String) : Source :=
  fileCcsAmendment.quote "Annex, point 4.3.1, table ‘Interface with Operation and Traffic Management TSI’, page 32" words

/-- The OPE TSI column of that table: point, parameter as printed, words. -/
def ccsOpeColumn : List (String × String × Source) :=
  [ ("4.2.1.2.1", "Rule book", qCcsTable "Rule book 4.2.1.2.1 Operating rules 4.4"),
    ("Appendix D3", "ERTMS trackside engineering information relevant to operation",
      qCcsTable "ERTMS trackside engineering information relevant to operation Appendix D3"),
    ("4.2.2.8", "Requirements for signal and lineside marker sighting",
      qCcsTable "Requirements for signal and lineside marker sighting 4.2.2.8"),
    ("4.2.2.6", "Train braking", qCcsTable "Train braking 4.2.2.6"),
    ("4.2.3.5", "Data recording", qCcsTable "Data recording 4.2.3.5"),
    ("4.2.3.2.1", "Format of train running number", qCcsTable "Format of train running number 4.2.3.2.1"),
    ("4.2.2.7", "Ensuring that the train is in running order",
      qCcsTable "Ensuring that the train is in running order 4.2.2.7"),
    ("Appendix D1", "Parameters for the vehicle and train compatibility over the route intended for operation",
      qCcsTable "Parameters for the vehicle and train compatibility over the route intended for operation Appendix D1") ]

/-- Every row's parameter and point are in its words. -/
theorem ccs_column_quoted :
    ccsOpeColumn.all (fun (p, h, s) => occursIn s!"{h} {p}" s.quote) = true := by decide +kernel

/-- The CCS TSI, as amended in 2026, names the four points of the OPE TSI whose heading
    2023/1693 prints by that heading (case ignored; "Appendix D3" by the opening of its title). -/
theorem ccs_table_agrees :
    (ccsOpeColumn.filterMap fun (p, h, _) => (titleOf p).map fun t => (p, headingsAgree h t)) =
      [("4.2.1.2.1", true), ("Appendix D3", true), ("4.2.2.8", true), ("4.2.2.6", true)] := by
  decide +kernel

def qOpeTable434 : Source := q "Annex, instruction (30), table of point 4.3.4"
  "Parameters for the vehicle and train compatibility over the route intended for operation Appendix D1"

/-- The parameter by which the CCS TSI's table names Appendix D1 is the one by which the OPE
    TSI's own table of point 4.3.4 (instruction (30)) names it. -/
theorem appendix_d1_named_alike :
    ccsOpeColumn.any (fun (p, _, s) => p == "Appendix D1" && s.quote == qOpeTable434.quote) = true := by
  decide +kernel

/-! ## Appendix A as replaced: its headings -/

/-- The numbered headings of Appendix A as instruction (45) puts it in place. -/
def headingsA : List (PointNo × String) :=
  (Text.appendixHeadings.filter (·.1 == 45)).map (·.2)

/-- Every heading's point is printed once, its parent is printed, and so is the point before it
    at its level. -/
def numberingComplete (hs : List (PointNo × String)) : Bool :=
  (hs.map (·.1)).eraseDups.length == hs.length &&
  hs.all fun (p, _) =>
    p.parent.all (fun r => hs.any (·.1 == r)) && p.prevSibling.all (fun r => hs.any (·.1 == r))

/-- 159 headings, numbered without a gap: the numbers that are not used are kept, as
    "(not used)". -/
theorem appendix_a_numbering :
    headingsA.length = 159 ∧ numberingComplete headingsA = true ∧
    (headingsA.filter (·.2 == "(not used)")).map (·.1) =
      [[4, 1], [5, 1, 3], [5, 1, 4], [5, 1, 5], [5, 2], [6, 5], [6, 6], [6, 8, 2], [6, 9, 2],
       [6, 10], [6, 31], [7, 5], [7, 8]] := by
  decide +kernel

def qAppendixAParts : Source := q "Annex, instruction (45), Appendix A, point 3.1"
  "Part A is intentionally blank. Part B contains the different ETCS operational train categories. Part C contains the list of references to non-harmonised rules."
def qAppendixIPartC : Source := q "Annex, instruction (53), Appendix I, point 1(a)"
  "National rules for ERTMS shunting are limited to the areas defined in Part C of Appendix A"

/-- The sections of Appendix A, and its three parts as point 3.1 describes them; Part C, to which
    Appendix I refers, is section 10. -/
theorem appendix_a_sections :
    (headingsA.filter fun (p, _) => p.length == 1).map (·.2) =
      ["INTENTIONALLY BLANK", "INTENTIONALLY BLANK", "INTRODUCTION",
       "REFERENCES, TERMS AND ABBREVIATIONS", "PRINCIPLES", "ETCS OPERATIONAL RULES",
       "GSM/R VOICE RADIO OPERATIONAL RULES", "PART A – INTENTIONALLY BLANK",
       "PART B – LIST OF ETCS OPERATIONAL TRAIN CATEGORIES",
       "PART C – TABLE OF REFERENCES TO NON-HARMONISED RULES"] ∧
    occursIn "Part A is intentionally blank" qAppendixAParts.quote ∧
    occursIn "Part C of Appendix A" qAppendixIPartC.quote ∧
    headingsA.any (fun (p, h) => p == [10] && opensWith "PART C" h) := by
  decide +kernel

/-! ## European Instructions -/

/-- Words of Appendix C2, point 1, as instruction (47)(c)(i) puts it in place. -/
def qC2 (words : String) : Source := q "Annex, instruction (47)(c)(i), Appendix C2, point 1" words

def qC2Cases : Source := qC2
  "(1) Authorisation to pass an End of Authority; (2) Authorisation to proceed after trip; (3) Obligation to remain at standstill; (4) Revocation of an instruction; (5) Obligation to run with speed restriction; (6) Obligation to run on sight; (7) Authorisation to start after preparing a movement; (8) Authorisation to pass defective level crossing(s); (9) Obligation to run with power supply restriction; (10-20) RESERVED"
def qC2Reserved : Source := qC2 "The numbers 1 to 20 are reserved for European Instructions."
def qC2Mandatory : Source := qC2
  "The use of the European Instructions numbers 1-4 and 7 is mandatory for ETCS, in accordance with the rules of Appendix A."
def qC2National : Source := qC2
  "If numbered, the national instructions drawn up by the individual infrastructure managers shall start from 21 onwards."
def qC2Revocation : Source := q "Annex, instruction (47)(c)(ii), Appendix C2, point 2"
  "By way of derogation, a European Instruction 3 can also be revoked by a European Instruction 1, 2 or 7 without requiring a dedicated European Instruction 4."
def qAppendixARevoke : Source := q "Annex, instruction (45), Appendix A, point 6.33.2"
  "(ii) revoke European Instruction 3 if one has been issued."
def qAppendixASpeedSR : Source := q "Annex, instruction (45), Appendix A, point 5.1.7"
  "by means of a European Instruction 1, 2, 5, 6, 7 or 8 except if the driver is informed by a dedicated document/computer medium about these speed limitations."
def qAppendixAC2 : Source := q "Annex, instruction (45), Appendix A, point 3.1"
  "The European Instructions referenced in this Appendix are listed under Appendix C2 to this TSI."

/-- The cases of European Instructions that Appendix C2 lists. -/
def c2Cases : List (Nat × String) :=
  [(1, "Authorisation to pass an End of Authority"), (2, "Authorisation to proceed after trip"),
   (3, "Obligation to remain at standstill"), (4, "Revocation of an instruction"),
   (5, "Obligation to run with speed restriction"), (6, "Obligation to run on sight"),
   (7, "Authorisation to start after preparing a movement"),
   (8, "Authorisation to pass defective level crossing(s)"),
   (9, "Obligation to run with power supply restriction")]

/-- The European Instructions that Appendix C2 makes mandatory for ETCS: "1-4 and 7". -/
def mandatory : List Nat := [1, 2, 3, 4, 7]

/-- The European Instructions that the rules of Appendix A cite, as the extractor read them. -/
def citedInA : List Nat := (Text.europeanInstructions.lookup 45).getD []

/-- Appendix C2 lists nine European Instructions, numbered 1 to 9 within the numbers 1 to 20
    it reserves for them; every one Appendix A cites is listed, as Appendix A says; and of those
    C2 makes mandatory for ETCS "in accordance with the rules of Appendix A", Appendix A cites all
    but 4, the revocation of an instruction, which it calls for by requiring the signaller to
    "revoke European Instruction 3" (C2, point 2, also lets 1, 2 or 7 revoke it).  So the rules
    agree.  Appendix A cites 5, 6 and 8 too, as options, in point 5.1.7. -/
theorem european_instructions_agree :
    c2Cases.map (·.1) = List.range' 1 9 ∧
    c2Cases.all (fun (n, w) => occursIn s!"({n}) {w};" qC2Cases.quote) ∧
    occursIn "1 to 20 are reserved" qC2Reserved.quote ∧ occursIn "from 21 onwards" qC2National.quote ∧
    occursIn "listed under Appendix C2" qAppendixAC2.quote ∧
    citedInA = [1, 2, 3, 5, 6, 7, 8] ∧ citedInA.all (fun n => c2Cases.any (·.1 == n)) ∧
    occursIn "numbers 1-4 and 7 is mandatory for ETCS" qC2Mandatory.quote ∧
    mandatory.filter (!citedInA.contains ·) = [4] ∧
    c2Cases.lookup 4 = some "Revocation of an instruction" ∧
    occursIn "revoke European Instruction 3" qAppendixARevoke.quote ∧
    occursIn "European Instruction 3 can also be revoked" qC2Revocation.quote ∧
    occursIn "European Instruction 1, 2, 5, 6, 7 or 8" qAppendixASpeedSR.quote ∧
    (Text.europeanInstructions.lookup 47) = some [1, 2, 3, 4, 7] := by
  decide +kernel

/-! ## The register of infrastructure -/

/-- Every parameter of the register of infrastructure that 2023/1693 cites, 130 distinct numbers
    in the words of three instructions, is a parameter of the tables of the RINF Regulation as
    consolidated on 28 September 2023, which includes the amendment by 2023/1694 that
    2023/1693 cites (`rinf_application_update`).  A number that a line break or a table cell
    splits is read in parts, and a part is not checked as a number of its own. -/
theorem rinf_parameters_defined :
    Text.rinfParameters.map (·.1) = [16, 19, 48] ∧
    (Text.rinfParameters.flatMap (·.2)).eraseDups.length = 130 ∧
    Text.rinfParameters.all (fun (_, ps) => ps.all (Related.RinfParameters.parameters.contains ·)) = true := by
  decide +kernel

/-- Words of the RINF Regulation's table of parameters, as consolidated (`Register.fileRinf`). -/
def qRinf (no words : String) : Source :=
  fileRinf.quote s!"Annex, table of parameters, parameter {no}" words

/-- The parameters that point 4.2.2.5.1(B), as instruction (16)(a) puts it in place, lists with
    their names: number, name in 2023/1693, title in the RINF Regulation, the words of each. -/
def listedParameters : List (PointNo × String × String × Source × Source) :=
  let o (no : String) (n : String) := q s!"Annex, instruction (16)(a), point 4.2.2.5.1(B), parameter {no}" s!"{no}. {n}"
  [ ([1, 1, 1, 1, 3, 4], "Standard combined transport profile number for swap bodies",
      "Standard combined transport profile number for swap bodies",
      o "1.1.1.1.3.4" "Standard combined transport profile number for swap bodies",
      qRinf "1.1.1.1.3.4" "1.1.1.1.3.4 Standard combined transport profile number for swap bodies"),
    ([1, 1, 1, 1, 3, 9], "Standard combined transport profile number for roller units",
      "Standard combined transport profile number for roller units",
      o "1.1.1.1.3.9" "Standard combined transport profile number for roller units",
      qRinf "1.1.1.1.3.9" "1.1.1.1.3.9 Title Definition Deadline to provide the parameter Standard combined transport profile number for roller units"),
    ([1, 1, 1, 1, 3, 8], "Standard combined transport profile number for container",
      "Standard combined transport profile number for containers",
      o "1.1.1.1.3.8" "Standard combined transport profile number for container",
      qRinf "1.1.1.1.3.8" "1.1.1.1.3.8 Standard combined transport profile number for containers"),
    ([1, 1, 1, 1, 3, 5], "Standard combined transport profile number for semi-trailers",
      "Standard combined transport profile number for semi-trailers",
      o "1.1.1.1.3.5" "Standard combined transport profile number for semi-trailers",
      qRinf "1.1.1.1.3.5" "1.1.1.1.3.5 Title Definition Deadline to provide the parameter Standard combined transport profile number for semi-trailers"),
    ([1, 1, 1, 3, 4], "Train detection systems defined based on frequency bands",
      "Train detection systems defined based on frequency bands",
      o "1.1.1.3.4" "Train detection systems defined based on frequency bands",
      qRinf "1.1.1.3.4" "1.1.1.3.4 Train detection systems defined based on frequency bands"),
    ([1, 1, 1, 3, 4, 2], "Frequency bands for detection", "Frequency bands for detection",
      o "1.1.1.3.4.2" "Frequency bands for detection",
      qRinf "1.1.1.3.4.2" "1.1.1.3.4.2 Frequency bands for detection"),
    ([1, 1, 1, 3, 4, 2, 1], "Maximum interference current", "Maximum interference current",
      o "1.1.1.3.4.2.1" "Maximum interference current",
      qRinf "1.1.1.3.4.2.1" "1.1.1.3.4.2.1 Maximum interference current"),
    ([1, 1, 1, 3, 4, 2, 2], "Minimum Input impedance", "Vehicle impedance",
      o "1.1.1.3.4.2.2" "Minimum Input impedance",
      qRinf "1.1.1.3.4.2.2" "1.1.1.3.4.2.2 Title Vehicle impedance"),
    ([1, 1, 1, 3, 4, 2, 3], "Maximum magnetic field", "Maximum magnetic field",
      o "1.1.1.3.4.2.3" "Maximum magnetic field",
      qRinf "1.1.1.3.4.2.3" "1.1.1.3.4.2.3 Maximum magnetic field"),
    ([1, 1, 1, 3, 2, 11], "Safe consist length information from on-board necessary for access to the line and SIL",
      "Safe consist length information from on-board necessary for access the line and SIL",
      o "1.1.1.3.2.11" "Safe consist length information from on-board necessary for access to the line and SIL",
      qRinf "1.1.1.3.2.11" "1.1.1.3.2.11 Safe consist length information from on-board necessary for access the line and SIL") ]

/-- Every name and title is in its words, after its number; every number is one the extractor
    read in instruction (16) and a parameter of the RINF Regulation. -/
theorem listed_parameters_quoted :
    listedParameters.all (fun (no, n, t, so, sr) =>
      occursIn s!"{no.render}. {n}" so.quote && occursIn no.render sr.quote && occursIn t sr.quote &&
      ((Text.rinfParameters.lookup 16).getD []).contains no &&
      Related.RinfParameters.parameters.contains no) = true := by
  decide +kernel

/-- The listed parameters whose name differs from their title in the RINF Regulation (spaces and
    case ignored): two by a word ("container" for "containers"; "access to the line" for the
    RINF's "access the line"), and 1.1.1.3.4.2.2, which 2023/1693 calls "Minimum Input
    impedance" and the RINF Regulation "Vehicle impedance" (OPE-A5). -/
theorem listed_parameters_named_differently :
    (listedParameters.filter fun (_, n, t, _, _) => foldCase n != foldCase t).map (·.1) =
      [[1, 1, 1, 1, 3, 8], [1, 1, 1, 3, 4, 2, 2], [1, 1, 1, 3, 2, 11]] := by
  decide +kernel

/-- **OPE-A5.** Point 4.2.2.5.1(B), as instruction (16)(a) puts it in place, lists RINF parameter
    1.1.1.3.4.2.2 as "Minimum Input impedance"; the RINF Regulation, in the version amended by
    2023/1694 on the same day, calls it "Vehicle impedance". -/
theorem opeA5_parameter_1_1_1_3_4_2_2_named_differently :
    ∃ e ∈ listedParameters, e.1 = [1, 1, 1, 3, 4, 2, 2] ∧ e.2.1 = "Minimum Input impedance" ∧
      e.2.2.1 = "Vehicle impedance" ∧ occursIn "Minimum Input impedance" e.2.2.2.1.quote ∧
      occursIn "Vehicle impedance" e.2.2.2.2.quote := by
  decide +kernel

/-! ## Citations of the OPE TSI and of this act -/

/-- The citations of the OPE TSI read in the acts in `sources/`, but for the TEL TSI's, which the
    register takes as the title (`Register.qOpe`). -/
def qOpeIn2023_1693 : Source := q "footnote (2), page L 222/1"
  "(2) Commission Implementing Regulation (EU) 2019/773 of 16 May 2019 on the technical specification for interoperability relating to the operation and traffic management subsystem of the rail system within the European Union and repealing Decision 2012/757/EU (OJ L 139 I, 27.5.2019, p. 5)."
def qOpeInCapacity : Source := fileCapacity.quote "footnote (17)"
  "Commission Implementing Regulation (EU) 2019/773 of 16 May 2019 on the technical specification for interoperability relating to the operation and traffic management subsystem of the rail system within the European Union and repealing Decision 2012/757/EU (OJ L 139 I, 27.5.2019, p. 5, ELI: http://data.europa.eu/eli/reg_impl/2019/773/oj)."
def qOpeInCcs : Source := fileCcsAmendment.quote "footnote (1) of point 4.3.1, page 32"
  "In accordance with Commission Implementing Regulation (EU) 2019/773 of 16 May 2019 on the technical specification for interoperability relating to the operation and traffic management subsystem of the rail system within the European Union and repealing Decision (OJ L 139 I, 27.5.2019, p. 5)."

def opeCitations : List Source := [qOpe, qOpeIn2023_1693, qOpeInCapacity, qOpeInCcs]

/-- Which citations give the OPE TSI's title in full, as the register records it. -/
theorem ope_citations :
    ope.title = some qOpe.quote ∧
    opeCitations.map (fun s => occursIn qOpe.quote s.quote) = [true, true, true, false] := by
  decide +kernel

/-- **CCS-A1.** Footnote (1) of point 4.3.1 of the CCS TSI, as Implementing Regulation (EU)
    2026/693 prints it, cites the OPE TSI as "repealing Decision (OJ L 139 I, ...)": the number of
    the decision, 2012/757/EU, which the OPE TSI's title gives and the other citations read
    print, is missing. -/
theorem ccsA1_citation_of_ope_omits_repealed_decision :
    occursIn "and repealing Decision (OJ L 139 I, 27.5.2019, p. 5)" qOpeInCcs.quote ∧
    occursIn "and repealing Decision 2012/757/EU" qOpe.quote ∧
    occursIn "2012/757/EU" qOpeInCcs.quote = false := by
  decide +kernel

/-- **OPE-A3.** Footnote (*) of the inserted Article 5a cites 2023/1693 as "... relating to the
    operation and traffic management subsystem of the rail (OJ L 222, 8.9.2023, p. 1)": its title
    ends "subsystem of the rail system within the European Union". -/
theorem opeA3_article5a_footnote_truncates_title :
    occursIn "traffic management subsystem of the rail (OJ L 222, 8.9.2023, p. 1)" qSelfCitation.quote ∧
    occursIn "traffic management subsystem of the rail system within the European Union" qOpeAmended.quote ∧
    occursIn "rail system within the European Union" qSelfCitation.quote = false := by
  decide +kernel

def qTelRecital41 : Source := fileTel.quote "recital (41)"
  "Points 4.2.1.2.2 and 4.8.1 of the Annex to Implementing Regulation (EU) 2019/773 (‘OPE TSI’) require infrastructure managers to publish in the RINF any changes to the nominal infrastructure characteristics, whenever such information becomes available and affects the operation of train on the network, including permanent or temporary restrictions and modifications."
def qPoint4_2_1_2_2 : Source := q "Annex, instruction (9), point 4.2.1.2.2"
  "The infrastructure manager shall inform the railway undertaking of any changes to the infrastructure information, whenever such information becomes available and affects train operations, including permanent or temporary restrictions and modifications."
def qPoint4_8_1 : Source := q "Annex, instruction (41), point 4.8.1"
  "The infrastructure manager shall inform the railway undertaking of the changes on the infrastructure related data through RINF whenever such information becomes available and affects trains operation."

/-- Recital (41) of the TEL TSI reads points 4.2.1.2.2 and 4.8.1 of the OPE TSI together as
    requiring infrastructure managers to publish changes in the RINF "whenever such information
    becomes available": both points, as 2023/1693 replaced them, oblige the infrastructure
    manager to inform of changes "whenever such information becomes available"; 4.8.1 says
    through the RINF, and 4.2.1.2.2 speaks of the restrictions and modifications the recital
    names.  So the recital agrees with the points as amended. -/
theorem tel_recital41_agrees :
    occursIn "Points 4.2.1.2.2 and 4.8.1 of the Annex to Implementing Regulation (EU) 2019/773" qTelRecital41.quote ∧
    [qPoint4_2_1_2_2, qPoint4_8_1].all (fun s => occursIn "whenever such information becomes available" s.quote) ∧
    occursIn "through RINF" qPoint4_8_1.quote ∧
    occursIn "permanent or temporary restrictions and modifications" qPoint4_2_1_2_2.quote ∧
    occursIn "permanent or temporary restrictions and modifications" qTelRecital41.quote := by
  decide +kernel

/-! ## Appendix I as replaced -/

def qAppendixI1 : Source := q "Annex, instruction (53), Appendix I, end of point 1 and start of point 2"
  "(k) Requirements on route knowledge under the national transposition of Directive 2007/59/EC’; 2. LIST OF OPEN POINTS"
def qAppendixI2 : Source := q "Annex, instruction (53), Appendix I, points 2(c) and 2(d)"
  "(c) Train running information for drivers (see 4.2.1.2.3) — Additional information’; (d) Recording of monitoring data outside the train (see 4.2.3.5.1)"
def qAppendixI3 : Source := q "Annex, end of instruction (53) and start of instruction (54)"
  "(j) Operations in long tunnels (see 4.3.5) — Additional information’; (54) Appendix J is amended as follows:"

/-- **OPE-A4.** The text that instruction (53) puts in place of Appendix I closes its quotation
    three times: after point 1(k) ("Directive 2007/59/EC’;"), after point 2(c) ("Additional
    information’;") and at its end.  Read as printed, the quotation, hence the new Appendix I,
    ends after point 1(k), and its part 2, "LIST OF OPEN POINTS", is outside it; the extractor,
    which reads up to the next instruction, finds both parts. -/
theorem opeA4_appendix_i_quotation_closed_early :
    occursIn "2007/59/EC’; 2. LIST OF OPEN POINTS" qAppendixI1.quote ∧
    occursIn "Additional information’; (d) Recording" qAppendixI2.quote ∧
    occursIn "Additional information’; (54) Appendix J" qAppendixI3.quote ∧
    (Text.appendixHeadings.filter (·.1 == 53)).map (·.2) =
      [([1], "AREAS FOR NATIONAL RULES"), ([2], "LIST OF OPEN POINTS")] := by
  decide +kernel

/-! ## Sources -/

/-- Every source quoted in this module. -/
def sources : List Source :=
  [qArticle1, qArticle1Annex, qAnnexIntro, qSelfCitation, qEntryIntoForce, qFuture1, qRinfArticle6,
   qRinfVersion, qPoint7_1, qOpeTable434, qAppendixAParts, qAppendixIPartC, qC2Cases, qC2Reserved,
   qC2Mandatory, qC2National, qC2Revocation, qAppendixARevoke, qAppendixASpeedSR, qAppendixAC2,
   qOpeIn2023_1693, qOpeInCapacity, qOpeInCcs, qTelRecital41, qPoint4_2_1_2_2, qPoint4_8_1,
   qAppendixI1, qAppendixI2, qAppendixI3] ++
  dated.map (·.source) ++ inserted.map (·.source) ++ headings.map (·.source) ++
  appendixTitles.map (·.2.2) ++ table32.map (·.source) ++ table32Deleted.map (·.2.2) ++
  ccsOpeColumn.map (·.2.2) ++ listedParameters.flatMap (fun e => [e.2.2.2.1, e.2.2.2.2])

/-- Words recorded as absent from a file: the consolidated RINF Regulation marks no second
    amending act (►M2), so the version read is 2019/777 as amended by 2023/1694 alone. -/
def absences : List Source := [fileRinf.quote "list of amending acts: no second act" "►M2"]

/-- The instructions whose number the default text of the PDF does not print next to their
    words: it puts "(4)" before the table line that ends instruction (3). -/
def numberApart : List Nat := [4]

/-- The instructions with the words the extractor read: `tools/verify_sources.py` checks these
    against the default text of the PDF, read apart from the layout text the extractor used. -/
def instructionSources : List Source :=
  Text.instructions.map fun (n, w, _) =>
    q s!"Annex, instruction ({n})" (if numberApart.contains n then w else s!"({n}) {w}")

end LeanTsiRailways.Specs.Ope
