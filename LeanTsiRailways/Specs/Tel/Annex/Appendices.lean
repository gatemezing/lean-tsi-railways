import LeanTsiRailways.Specs.Tel.Annex.Base

/-!
  # TEL TSI, Annex: section 5 and the appendices

  `LeanTsiRailways.Specs.Tel.Annex.Appendices`: section 5 (specific cases) and Appendices A to
  G of the Annex to Implementing Regulation (EU) 2026/253, read in
  `sources/OJ_L_202600253_EN_TXT.pdf`.

  * Section 5 and the appendices that have numbered subpoints (C.0, D.1 to D.3.C, E, G, and the
    note of Appendix F) are provisions, translated as the points of the Annex are
    (`Specs.Tel.Annex.Section2`).  Section 5 only says that there are no specific cases.
  * The tables are data: the interfaces with six other TSIs (Appendix A, `aRows`), the
    documents referenced and the points they are referenced for (Appendix C, `cDocs`,
    `cRows`), the essential requirements of each element of the subsystem (Appendix F,
    `fRows`) and the implementation milestones (Appendix G, `milestones`).  Appendix B, the
    open points, is checked against the text in `Specs.Tel.Annex`.

  The cells of a table are quoted where the text read prints them; which cells share a row is
  read from the layout of the page (`pdftotext -layout`), and checked against renderings of the
  pages and, for the points of the act, against the references the extractor reads in the
  tables (`Specs.Tel.Text`).  The marks of Appendix F are read from the renderings of pages 83
  and 84 and from the positions of the words on the page.  The references to the other TSIs
  (the right-hand columns of Appendix A) are recorded as printed and not checked: the texts of
  those TSIs are not read here.

  Findings: TEL-11 (a point 2.6.8 that does not exist, Appendix A.2), TEL-13 (Appendix E(5) and
  (7) refer to point (3) for what point (4) lays down), TEL-14 (Appendix G(2) cites Article
  16(4) for deadlines it does not set), TEL-15 (a milestone before the entry into force,
  Appendix G).  TEL-12 (Appendix A.2, point 2.4.4) is in `Specs.Tel.Annex`, beside Appendix B.
-/

namespace LeanTsiRailways.Specs.Tel.Annex

open LeanTsiRailways.Core LeanTsiRailways.Register
open LeanTsiRailways.Specs.Tel.Articles (Actor Kind Provision)

/-- Points 5 to 5.2: the list of specific cases, which is empty. -/
def section5 : List Provision := [
    { target := .point [5, 1], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 5.1(1)"
          "Railway undertakings subject to a positive self-assessment in accordance with Article 18 shall not be prevented by a specific case from accessing the corresponding network."] },
    { target := .point [5, 1], part := "(2)", kind := .rule,
      sources := [
        q "Annex, point 5.1(2)"
          "The specific cases as listed in point 5.2 describe special provisions that are needed and authorised on particular networks of each Member State and include interface requirements subject to specific cases declared in other acts adopted under Directives (EU) 2016/797 or (EU) 2016/798."] },
    { target := .point [5, 1], part := "(2)(a)", kind := .rule,
      sources := [
        q "Annex, point 5.1(2)"
          "The specific cases as listed in point 5.2 describe special provisions that are needed and authorised on particular networks of each Member State and include interface requirements subject to specific cases declared in other acts adopted under Directives (EU) 2016/797 or (EU) 2016/798.",
        q "Annex, point 5.1(2)(a)"
          "‘P’ case: permanent;"] },
    { target := .point [5, 1], part := "(2)(b)", kind := .rule,
      sources := [
        q "Annex, point 5.1(2)"
          "The specific cases as listed in point 5.2 describe special provisions that are needed and authorised on particular networks of each Member State and include interface requirements subject to specific cases declared in other acts adopted under Directives (EU) 2016/797 or (EU) 2016/798.",
        q "Annex, point 5.1(2)(b)"
          "‘T’ case: temporary, where corresponding interoperability requirements shall be met by a specified date."] },
    { target := .point [5, 2], kind := .rule,
      sources := [
        q "Annex, point 5.2"
          "There are no specific cases indicated for this TSI."] } ]

/-- The provisions of the appendices: C.0, D.1 to D.3.C, E, G(1) and (2), and the note marked
    (X) under the table of Appendix F. -/
def appendixProvisions : List Provision := [
    { target := .appendix "C.0", part := "(1)", kind := .permission, bearers := [.agency],
      sources := [
        q "Annex, Appendix C.0(1)"
          "While only baseline versions of technical documents are listed below, where the maintenance of a technical document triggers a minor or a maintenance release, it may be issued by the Agency as an acceptable means of compliance in accordance with Article 12(2)."] },
    { target := .appendix "C.0", part := "(2)", kind := .requirement,
      sources := [
        q "Annex, Appendix C.0(2)"
          "Where an update of a technical document triggers a new baseline, that update shall include an indicative transition period for application pending further revision of this Regulation updating the references listed in Tables C.1 to C.4."] },
    { target := .appendix "D.1", part := "(1)", kind := .requirement,
      sources := [
        q "Annex, Appendix D.1(1)"
          "The telematics applications used by telematics stakeholders for the implementation of this Regulation shall be subject to a self-assessment of the compliance of the data shared against the requirements laid down in the Regulation."] },
    { target := .appendix "D.1", part := "(1), second sentence", kind := .requirement,
      sources := [
        q "Annex, Appendix D.1(1), second sentence"
          "Self-assessment performed by telematics stakeholders and notified to the Agency in accordance with Article 18 shall be accompanied by the following information automatically compiled by the web application provided by the Agency:"] },
    { target := .appendix "D.1", part := "(2)", kind := .requirement,
      sources := [
        q "Annex, Appendix D.1(2)"
          "For requests submitted to the Agency for correctness checks of the automated evidence-based declaration of compliance resulting from self-assessment in accordance with Article 18(8), the information referred to in subpoint (1) of this point shall also include background information and a timeline of the project to be assessed."] },
    { target := .appendix "D.1", part := "(3)", kind := .requirement,
      sources := [
        q "Annex, Appendix D.1(3)"
          "Where an existing self-assessment is to be renewed in accordance with Article 18(5), the self-assessment referred to in point (1) shall be limited to the elements affected by the changes self-assessed."] },
    { target := .appendix "D.1", part := "(3), second sentence", kind := .requirement,
      sources := [
        q "Annex, Appendix D.1(3), second sentence"
          "The information compiled pursuant to point (1) shall also include a reference to the previous self-assessment or to the evaluation report delivered by the Agency in accordance with Article 18(7)."] },
    { target := .appendix "D.1", part := "(4)", kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [
        q "Annex, Appendix D.1(4)"
          "To facilitate the testing of messages referred to in point (1)(b) and their sequence, telematics stakeholders shall self-assess the compliance of individual messages deployed and used for the purposes of implementing this Regulation."] },
    { target := .appendix "D.1", part := "(5)", kind := .obligation, bearers := [.agency],
      sources := [
        q "Annex, Appendix D.1(5)"
          "The Agency shall make available a web application for self-assessing message compliance where telematics stakeholders are to self-asses relevant files in accordance with point (1)(d) for automated testing against the specifications referenced in Appendix C, index [1]."] },
    { target := .appendix "D.1", part := "(6)", kind := .requirement,
      sources := [
        q "Annex, Appendix D.1(6)"
          "After self-assessment, that web application shall issue an automated acknowledgment of receipt and a self-compliance assessment result to be used by the self-assessed telematics stakeholder as an evidence-based declaration of presumption of compliance for the messages or sequence of messages tested."] },
    { target := .appendix "D.2", part := "(1)", kind := .obligation, bearers := [.agency],
      sources := [
        q "Annex, Appendix D.2(1)"
          "Where the Agency checks, pursuant to Article 18, paragraphs 6, 7, and 8, the correctness of the automated evidence-based declaration of presumption of compliance resulting from self-assessment, it shall report its evaluation on whether the telematics application used complies with this TSI."] },
    { target := .appendix "D.3.A", kind := .requirement,
      sources := [
        q "Annex, Appendix D.3.A"
          "Testing procedures for assessment of compliance against the requirements laid down in point 4.2 of this Annex shall be in accordance with the specifications referenced in Appendix C, index [B.17]."] },
    { target := .appendix "D.3.B", part := "(1)", kind := .rule,
      sources := [
        q "Annex, Appendix D.3.B(1)"
          "Testing procedures for assessment of compliance against the requirements laid down in point 4.3 of this Annex are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B to this Annex."] },
    { target := .appendix "D.3.B", part := "(2)", kind := .permission, bearers := [.telematicsStakeholder],
      sources := [
        q "Annex, Appendix D.3.B(2)"
          "Pending the development of relevant testing procedures pursuant to Article 23, points (c) and (e), automatic converters and validators based on an open architecture may be used by telematics stakeholders to self-assess the compatibility and interoperability of the data shared and the processes implemented against the specifications set out in point 4.3."] },
    { target := .appendix "D.3.C", part := "(1)", kind := .rule,
      sources := [
        q "Annex, Appendix D.3.C(1)"
          "Testing procedures for assessment of compliance against the requirements laid down in point 4.5 of this Annex are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B to this Annex."] },
    { target := .appendix "D.3.C", part := "(2)", kind := .permission, bearers := [.telematicsStakeholder],
      sources := [
        q "Annex, Appendix D.3.C(2)"
          "Pending the development of relevant testing procedures pursuant to Article 23, points (c) and (e), automatic validators based on an open architecture may be used by telematics stakeholders to self-assess the compatibility and interoperability of the data shared and the processes implemented against the specifications set out in point 4.5."] },
    { target := .appendix "E", part := "(1)", kind := .rule,
      sources := [
        q "Annex, Appendix E(1)"
          "Since the train forecast information referred to in point 2.6.4 and the wagon forecast information referred to in point 3.2.3 refer to the predicted time of arrival of a train and of a freight wagon and its load, respectively, at an agreed reporting point, it will be used by stakeholders and customers involved in the rail transport service to plan subsequent operations or onward connections."] },
    { target := .appendix "E", part := "(2)(a)", kind := .obligation, bearers := [.dataHolder],
      sources := [
        q "Annex, Appendix E(2)"
          "Since both the train forecast information referred to in point 2.6.4 and the freight wagon forecast information referred to in point 3.2.3 are an estimate that derive from the time originally planned in the working timetable +/- the deviation from the working timetable that occurred during the train operation, the originator of such a forecast shall:",
        q "Annex, Appendix E(2)(a)"
          "carry out an ex-post measurement of the accuracy of its forecast in accordance with Article 10 in order to create confidence in the data to be reused by the recipient for the planning of subsequent operation;"] },
    { target := .appendix "E", part := "(2)(b)", kind := .obligation, bearers := [.dataHolder],
      sources := [
        q "Annex, Appendix E(2)"
          "Since both the train forecast information referred to in point 2.6.4 and the freight wagon forecast information referred to in point 3.2.3 are an estimate that derive from the time originally planned in the working timetable +/- the deviation from the working timetable that occurred during the train operation, the originator of such a forecast shall:",
        q "Annex, Appendix E(2)(b)"
          "ensure that the recipient of the forecast referred to in point (a) is informed of the expected accuracy of the forecast based on earlier train runs."] },
    { target := .appendix "E", part := "(3)", kind := .permission, bearers := [.telematicsStakeholder],
      sources := [
        q "Annex, Appendix E(3)"
          "As an alternative to linear time-shifting methods commonly applied by some telematics stakeholders for the purposes of point (2) (a), others may apply different methods or use internal algorithm-based machine learning methods that may be integrated into an artificial intelligence to achieve more accurate and intelligent insights."] },
    { target := .appendix "E", part := "(4)(a)", kind := .rule,
      sources := [
        q "Annex, Appendix E(4)"
          "For the purpose of point (2), recurrent quality assurance checks on the accuracy of forecast information are laid down as follows:",
        q "Annex, Appendix E(4)(a)"
          "absolute error: The ‘absolute error’ is calculated as the absolute value of the difference between the actual date and time of arrival at a specified reporting point and the forecast date and time of arrival at that reporting point;"] },
    { target := .appendix "E", part := "(4)(b)", kind := .rule,
      sources := [
        q "Annex, Appendix E(4)"
          "For the purpose of point (2), recurrent quality assurance checks on the accuracy of forecast information are laid down as follows:",
        q "Annex, Appendix E(4)(b)"
          "relative error: To put the ‘absolute error’ at a specified reporting point in perspective with the duration of the remaining train journey, a ‘relative error’ is calculated as the ratio or percentage obtained by dividing the ‘absolute error’ by the ‘duration of the remaining train journey’;"] },
    { target := .appendix "E", part := "(4)(c)", kind := .rule,
      sources := [
        q "Annex, Appendix E(4)"
          "For the purpose of point (2), recurrent quality assurance checks on the accuracy of forecast information are laid down as follows:",
        q "Annex, Appendix E(4)(c)"
          "accuracy: The ‘accuracy’ are calculated as the complement of the ‘relative error’ to 100 %."] },
    { target := .appendix "E", part := "(5)", kind := .obligation, bearers := [.dataHolder],
      sources := [
        q "Annex, Appendix E(5)"
          "Where a data holder, that is to say the originator of the data, performs recurrent quality assurance checks as referred to in point (3), it shall assess the accuracy of the data as a stochastic probability of the statistical values of the forecast information at a specified reporting point for a group composed of previous rail transport services."] },
    { target := .appendix "E", part := "(6)", kind := .obligation, bearers := [.dataHolder],
      sources := [
        q "Annex, Appendix E(6)"
          "A data holder shall perform quality assurance checks on the accuracy of train forecast information only once that train has arrived, or after that freight wagon and its load have been handed over or delivered at, the reporting point that is subject to the forecast."] },
    { target := .appendix "E", part := "(6), second sentence", kind := .requirement,
      sources := [
        q "Annex, Appendix E(6), second sentence"
          "Quality assurance checks shall be based only on historical data."] },
    { target := .appendix "E", part := "(7)", kind := .requirement,
      sources := [
        q "Annex, Appendix E(7)"
          "Indicators resulting from the measurements referred to in point (3) shall be available through the common Union web UI referred to in Article 5."] },
    { target := .appendix "G", part := "(1)", kind := .rule,
      sources := [
        q "Annex, Appendix G(1)"
          "The subsystem shall be considered to have been deployed by a telematics stakeholder in accordance with this Regulation when the data sharing requirements and messages have been fully implemented in accordance with the specifications set out in this Annex and when corresponding telematics applications used for data sharing have been declared as compliant with this Regulation pursuant to Article 18 and point 1.6 of this Annex and are fully"] },
    { target := .appendix "G", part := "(2)", kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [
        q "Annex, Appendix G(2)"
          "To fulfil the deadlines laid down in Article 16, paragraphs (2), (3) and (4), each telematics stakeholder shall deploy the telematics subsystem in accordance with the milestones set out in the following table:"] },
    { target := .appendix "F", part := "note (X)", kind := .requirement,
      sources := [
        q "Annex, Appendix F, note (X)"
          "Where data stored or shared pursuant to this Regulation is intended to be used for the safety of operations, it shall be in accordance with point 1.1 and point 2.7.4 of Annex III to Directive (EU) 2016/797."] } ]

/-- The words of the provision of the appendices at the appendix (or part of one) and part. -/
def wordsA (label part : String) : String :=
  ((atA? appendixProvisions label part).map (·.words)).getD ""

/-- Words read in an appendix. -/
def qA (label words : String) : Source := q s!"Annex, Appendix {label}" words

/-! ## Appendix A: interfaces with other subsystems -/

/-- A part of Appendix A, the TSI its table links the Telematics TSI to (as the register records
    it), and the sentence that introduces the table. -/
structure APart where
  part : String
  tsi : TsiAct
  source : Source
  deriving Repr

def aParts : List APart :=
  [ ⟨"A.1", prm, qA "A.1" "The table below sets out the links between the requirements in the Annex to this TSI (the ‘Telematics TSI’) and the Annex to Regulation (EU) No 1300/2014 (the ‘PRM TSI’)."⟩,
    ⟨"A.2", ope, qA "A.2" "The table below sets out the links between the requirements of the Annex to this TSI (the ‘Telematics TSI’) and the Annex to Implementing Regulation (EU) 2019/773 (the ‘OPE TSI’)."⟩,
    ⟨"A.3", noi, qA "A.3" "The following table sets out the links between the requirements in the Annex to this TSI (the ‘Telematics TSI’) and the Annex to Regulation (EU) No 1304/2014 (the ‘NOI TSI’)."⟩,
    ⟨"A.4", ccs, qA "A.4" "The following table sets out the links between the requirements in the Annex to this TSI (the ‘Telematics TSI’) and in Annex I to Implementing Regulation (EU) 2023/1695 (the ‘CCS TSI’)."⟩,
    ⟨"A.5", ene, qA "A.5" "The following table sets out the links between the requirements in the Annex to this TSI (the ‘Telematics TSI’) and in the Annex to Commission Regulation (EU) 1301/2014 (the ‘ENE TSI’)."⟩,
    ⟨"A.6", locPas, qA "A.6" "The following table sets out the links between the requirements in the Annex to this TSI (the ‘Telematics TSI’) and in the Annex to Commission Regulation (EU) No 1302/2014 (the ‘Loc&Pas TSI’)."⟩ ]

/-- The parts of Appendix A are those of the layout, each linked to another TSI. -/
theorem a_parts_in_layout :
    aParts.map (·.part) = Text.text.appendixLabels.filter (opensWith "A." ·) ∧
    aParts.map (·.tsi.tsi) = [.prm, .ope, .noi, .ccs, .ene, .locPas] := by
  decide +kernel

/-- The number of an act as its citation prints it: "1300/2014" before 2015, "2019/773" from
    2015 on. -/
def actNumber (a : ActId) : String :=
  if 2015 ≤ a.year then s!"{a.year}/{a.number}" else s!"{a.number}/{a.year}"

/- Each part names the act of its TSI by number, and the TSI by the abbreviation the register
   gives it (case ignored: "Loc&Pas TSI").  All but A.5 cite the act as the register does; A.5
   writes "(EU) 1301/2014", without the "No" of acts adopted before 2015 (a slip). -/
#guard aParts.all fun p =>
  occursIn (actNumber p.tsi.act) p.source.quote &&
    listOccursIn (foldCase s!"‘{p.tsi.tsi.abbrev} TSI’") (foldCase p.source.quote)
#guard (aParts.filter fun p => !occursIn p.tsi.act.shortCitation p.source.quote).map (·.part)
  == ["A.5"]

/-- A row of a table of Appendix A: the requirement (the first column), the references in the
    Telematics TSI (a point and subpoint, or an appendix, with the heading printed beside it)
    and the references in the other TSI (its point and heading, as printed: not checked). -/
structure ARow where
  part : String
  requirement : String
  tel : List (Target × String × String)
  other : List (String × String)
  deriving Repr

def aRows : List ARow :=
  [ ⟨"A.1", "Facilities for persons with disabilities and persons with reduced mobility (PRM)",
      [(.point [4, 4, 3, 1], "", "Accessibility of rolling stock")],
      [("4.2.2", "Rolling stock subsystem")]⟩,
    ⟨"A.1", "Wheelchair", [(.point [4, 4, 3, 1], "", "Accessibility of rolling stock")],
      [("App. M", "Wheelchair transportable by train")]⟩,
    ⟨"A.1", "Accessibility data", [(.point [4, 4, 3, 2], "", "Accessibility of stations")],
      [("7.2.1.1", "Inventory of assets – infrastructure")]⟩,
    ⟨"A.1", "Customer information",
      [(.point [4, 4, 1], "", "Conditions of carriage"),
       (.point [4, 7, 1], "", "Information in the station"),
       (.point [4, 7, 2], "", "Information in the vehicle"),
       (.point [4, 7, 1, 1], "(3)", "Information in the station"),
       (.point [4, 7, 2], "(2)", "Information in the vehicle")],
      [("4.2.1.10", "Visual information"), ("4.2.1.11", "Spoken information"),
       ("4.2.2.7", "Customer information"), ("4.4.1", "Operating rules – infrastructure subsystem"),
       ("4.4.2", "Operating rules – rolling stock subsystem"),
       ("7.1", "Application of this [PRM] TSI to new infrastructure and rolling stock"),
       ("7.2", "Application of this [PRM] TSI to existing infrastructure and rolling stock")]⟩,
    ⟨"A.2", "Identification of trains", [(.point [2, 1], "", "Object identifiers")],
      [("4.2.3.2", "Identification of trains")]⟩,
    ⟨"A.2", "Capacity allocation", [(.point [2, 3], "", "Capacity allocation")],
      [("4.2.3.1", "Train planning and timetable"), ("4.2.3.2", "Identification of trains")]⟩,
    ⟨"A.2", "Temporary restrictions or modification",
      [(.point [2, 4, 4], "", "Publication of capacity restrictions")],
      [("4.2.1.2.2", "Route book"), ("4.8.1", "Additional information on infrastructure")]⟩,
    ⟨"A.2", "Train preparation",
      [(.point [2, 5, 1], "", "Train composition"), (.point [2, 5, 2], "", "Train ready")],
      [("4.2.2.5.2", "Train composition"),
       ("4.2.2.7", "Ensuring that the train is in running order"),
       ("Appendix J", "Train composition"), ("4.2.3.3", "Train departure")]⟩,
    ⟨"A.2", "Train reporting",
      [(.point [2, 5, 3], "", "Train readiness forecast"),
       (.point [2, 6, 3], "", "Train running information"),
       (.point [2, 6, 4], "", "Train forecast information"),
       (.point [3, 2, 3], "", "Wagon forecast information"),
       (.appendix "E", "", "Accuracy of forecast information for train and wagon movements"),
       (.point [2, 6, 8], "", "Historical record of train traffic data")],
      [("4.2.3.4.2", "Train reporting"), ("4.2.3.4.4", "Operational quality"),
       ("4.2.3.5", "Data recording")]⟩,
    ⟨"A.2", "Freight wagon reporting", [(.point [3, 2, 1, 3], "", "Wagon ready for movement")],
      [("4.2.2.4.1", "Safety of load")]⟩,
    ⟨"A.3", "Capacity allocation", [(.point [2, 3], "", "Capacity allocation")],
      [("Appendix D", "Quieter routes")]⟩,
    ⟨"A.3", "Train preparation", [(.point [2, 5, 1], "", "Train composition")],
      [("4.4.", "Specific rules for the operation of wagons on quieter routes"),
       ("7.2.2", "Additional provisions for the application of this TSI to existing wagons")]⟩,
    ⟨"A.4", "Train preparation", [(.point [2, 5, 2], "", "Train ready")],
      [("4.2.4.2", "Voice and operational communication applications"),
       ("4.2.2", "On-Board ETCS functionality")]⟩,
    ⟨"A.5", "Train preparation", [(.point [2, 5, 1], "", "Train composition")],
      [("4.2.17", "On-ground energy data collecting system")]⟩,
    ⟨"A.6", "Train preparation", [(.point [2, 5, 1], "", "Train composition")],
      [("4.2.8.2.8", "On-board energy measurement system")]⟩ ]

/-- The cells of a row as the text prints them: its requirement and its headings. -/
def ARow.sources (r : ARow) : List Source :=
  qA r.part r.requirement :: (r.tel.map fun t => qA r.part t.2.2) ++
    r.other.map fun o => qA r.part o.2

/-- The points of the act the rows give, with their part. -/
def aPoints (rows : List ARow) : List (String × PointNo) :=
  rows.flatMap fun r => r.tel.filterMap fun t => match t.1 with
    | .point p => some (r.part, p)
    | _ => none

/-- The points the extractor reads in the column "Reference in the Telematics TSI". -/
def layoutAPoints : List (String × PointNo) :=
  Text.refs.filterMap fun x => match x.src, x.target with
    | .appendix a, .point p => if opensWith "A." a then some (a, p) else none
    | _, _ => none

/-- The rows give the points the extractor reads in the column of the Telematics TSI, in the
    same order, and Appendix E, which it reads there as a reference. -/
theorem a_rows_in_layout :
    aPoints aRows = layoutAPoints ∧
    aRows.flatMap (fun r => r.tel.filterMap fun t => match t.1 with
      | .appendix a => some (r.part, a)
      | _ => none) = [("A.2", "E")] ∧
    Text.refs.contains ⟨.appendix "A.2", .appendix "E"⟩ = true := by
  decide +kernel

/-- The rows' points that the act does not have. -/
def aMissing (rows : List ARow) : List (String × PointNo) :=
  (aPoints rows).filter fun x => !Text.text.resolves (.point x.2)

/-- Finding (TEL-11): the row "Train reporting" of Appendix A.2 gives a point 2.6.8,
    "Historical record of train traffic data", which it links to point 4.2.3.5 (data recording)
    of the OPE TSI.  Point 2.6 has sub-points 2.6.1 to 2.6.7 only: the reference is the second
    of the act, with Article 23(b)'s, whose target is missing (`Text.dangling_refs`).  The
    historic record is point 2.7, "Historic record of train related data", which records data
    "pursuant to OPE TSI, as referred to in Appendix A" and which Article 5(1) cites for the
    historic record of train data; no row of Appendix A gives point 2.7. -/
theorem tel11_appendix_a_names_missing_point :
    aMissing aRows = [("A.2", [2, 6, 8])] ∧
    Text.text.pointNos.filter (·.parent == some [2, 6]) =
      [[2, 6, 1], [2, 6, 2], [2, 6, 3], [2, 6, 4], [2, 6, 5], [2, 6, 6], [2, 6, 7]] ∧
    Text.refs.contains ⟨.point [2, 7], .appendix "A"⟩ = true ∧
    (aPoints aRows).all (·.2 != [2, 7]) = true ∧
    Articles.provisions.any (fun p =>
      p.target == .paragraph 5 1 && p.refs.contains (.point [2, 7])) = true := by
  decide +kernel

#guard headingOf [2, 7] == "Historic record of train related data"

/-- The rows' headings that are neither the heading of their point nor that of the point above
    it (case and spaces ignored): part, point and heading as printed. -/
def aHeadingMismatches (rows : List ARow) : List (String × PointNo × String) :=
  rows.flatMap fun r => r.tel.filterMap fun t => match t.1 with
    | .point p =>
      if foldCase t.2.2 == foldCase (headingOf p) ||
          foldCase t.2.2 == foldCase (headingOf (p.parent.getD [])) then none
      else some (r.part, p, t.2.2)
    | _ => none

/- Every heading Appendix A prints beside a point is the heading of that point or of the point
   above it (4.4.1 is printed with the heading of 4.4, 4.7.1.1 with that of 4.7.1), but for two:
   the missing point 2.6.8 (TEL-11) and point 2.4.4 (TEL-12, in `Specs.Tel.Annex`). -/
#guard aHeadingMismatches aRows ==
  [("A.2", [2, 4, 4], "Publication of capacity restrictions"),
   ("A.2", [2, 6, 8], "Historical record of train traffic data")]

/-- The points that refer to Appendix A and have no row there, at the point or above it. -/
def aUnlisted (rows : List ARow) : List PointNo :=
  (Text.refs.filterMap fun r => match r.src, r.target with
    | .point p, .appendix "A" => some p
    | _, _ => none).eraseDups.filter fun p => !(aPoints rows).any (·.2.isPrefixOf p)

/-- Observation, not a flaw: points 2.6.5 (train delay cause) and 2.6.6 (service disruption)
    refer to the OPE TSI "as referred to in Appendix A" and have no row in Appendix A; nor has
    point 2.7 (see TEL-11).  Appendix A does not say that it lists every link. -/
theorem points_citing_appendix_a_without_row :
    aUnlisted aRows = [[2, 6, 5], [2, 6, 6], [2, 7]] := by
  decide +kernel

/-! ## Appendix C: referenced standards and technical documents -/

/-- A document of Appendix C: its index, and its identifier and version as printed. -/
structure CDoc where
  index : String
  source : Source
  deriving Repr

/-- The parts of Appendix C, with the documents each lists and the rows that give a point (and
    subpoint) or an appendix of the Telematics TSI, in the order printed: (index, target,
    subpoint).  Which characteristic a row assesses is not recorded. -/
def cTable : List (String × List CDoc × List (String × Target × String)) :=
  [ ("C.1",
      [⟨"1", qA "C.1" "ERA Ontology – Version 4"⟩, ⟨"2", qA "C.1" "ERA/TD/CCT – Version 2"⟩,
       ⟨"100", qA "C.1" "ERA-TD-100 – Version 4"⟩, ⟨"103", qA "C.1" "ERA-TD-103 – Version 4"⟩,
       ⟨"105", qA "C.1" "ERA-TD-105 – Version 4"⟩, ⟨"106", qA "C.1" "ERA-TD-106 – Version 4"⟩],
      [("1", .point [1, 4], ""), ("2", .point [3, 3, 3], "(3)(a)"),
       ("2", .point [3, 3, 3], "(3)(b)"), ("2", .point [3, 3, 3], "(5)(a)"),
       ("100", .point [2, 3], ""), ("100", .point [2, 5], ""), ("100", .point [2, 6], ""),
       ("100", .point [3, 1, 1], ""), ("100", .point [3, 2, 1], ""), ("100", .point [4, 5], ""),
       ("100", .point [4, 5, 4], ""),
       ("103", .point [1, 2, 1], ""), ("103", .point [1, 2, 2], ""), ("103", .point [3, 3, 2], ""),
       ("103", .point [3, 3, 3], ""),
       ("105", .point [1, 4], "(2)(a)"), ("105", .point [4, 8], ""),
       ("106", .point [1, 3], "(b)")]),
    ("C.2", [⟨"104", qA "C.2" "ERA-TD-104 – Version 4"⟩], [("104", .point [1, 7], "")]),
    ("C.3", [⟨"102", qA "C.3" "ERA-TD-102 – Version 4"⟩], [("102", .point [3, 3, 4, 1], "")]),
    ("C.4.A",
      [⟨"P.1", qA "C.4.A" "CEN/TS 16614-1:2025"⟩, ⟨"P.2", qA "C.4.A" "CEN/TS 16614-2:2025"⟩,
       ⟨"P.3", qA "C.4.A" "CEN/TS 16614-3:2025"⟩, ⟨"P.4", qA "C.4.A" "CEN/TS 16614-4:2025"⟩,
       ⟨"P.5", qA "C.4.A" "EN 15531-2:2022"⟩, ⟨"P.6", qA "C.4.A" "EN 301549:2021"⟩,
       ⟨"P.7", qA "C.4.A" "EN 12896-1:2016"⟩],
      [("P.1", .point [4, 9], ""),
       ("P.2", .point [4, 2, 1], ""), ("P.2", .point [4, 2, 2], ""), ("P.2", .point [4, 9], ""),
       ("P.2", .point [4, 7, 1], ""),
       ("P.3", .point [4, 3, 1], ""), ("P.3", .point [4, 9], ""),
       ("P.4", .point [4, 2, 1], ""), ("P.4", .point [4, 2, 2], ""), ("P.4", .point [4, 9], ""),
       ("P.4", .point [4, 7, 1], ""),
       ("P.5", .point [4, 9], ""), ("P.6", .point [4, 4], ""),
       ("P.7", .point [1, 4], "(2)(b)"), ("P.7", .point [4, 3, 1], "(2)")]),
    ("C.4.B",
      [⟨"B.5", qA "C.4.B" "ERA/TD/B.5 – Version 4"⟩, ⟨"B.10", qA "C.4.B" "ERA/TD/B.10 – Version 4"⟩,
       ⟨"B.11", qA "C.4.B" "ERA/TD/B.11 – Version 4"⟩, ⟨"B.12", qA "C.4.B" "ERA/TD/B.12 – Version 4"⟩,
       ⟨"B.14", qA "C.4.B" "ERA/TD/B.14 – Version 4"⟩, ⟨"B.15", qA "C.4.B" "ERA/TD/B.15 – Version 4"⟩,
       ⟨"B.16", qA "C.4.B" "ERA/TD/B.16 – Version 4"⟩, ⟨"B.17", qA "C.4.B" "ERA/TD/B.17 – Version 4"⟩],
      [("B.5", .point [4, 5, 2], ""), ("B.5", .point [4, 5, 3], ""), ("B.5", .point [4, 6, 2], ""),
       ("B.10", .point [4, 5, 4], ""), ("B.11", .point [4, 6, 3], ""), ("B.12", .point [4, 6, 1], ""),
       ("B.14", .point [4, 6, 4, 1], ""), ("B.15", .point [4, 4, 3, 2], ""),
       ("B.16", .point [4, 3, 1], ""), ("B.17", .appendix "D.3.A", "")]) ]

def cDocs : List CDoc := cTable.flatMap (·.2.1)

def cRows : List (String × Target × String) := cTable.flatMap (·.2.2)

/-- The indexes of the table are those the extractor reads, in the same order; the parts are
    those of the layout that list documents. -/
theorem appendix_c_indexes :
    cDocs.map (·.index) = Text.text.indexes ∧
    cTable.map (·.1) = ["C.1", "C.2", "C.3", "C.4.A", "C.4.B"] := by
  decide +kernel

/-- The points the extractor reads in the column "Telematics TSI point" of Appendix C. -/
def layoutCPoints : List (String × PointNo) :=
  Text.refs.filterMap fun x => match x.src, x.target with
    | .appendix a, .point p => if opensWith "C." a then some (a, p) else none
    | _, _ => none

/-- The rows give the points the extractor reads, part by part and in the same order. -/
theorem appendix_c_rows_in_layout :
    cTable.flatMap (fun c => c.2.2.filterMap fun r => match r.2.1 with
      | .point p => some (c.1, p)
      | _ => none) = layoutCPoints := by
  decide +kernel

/-- The index is cited at the target, at a point above it or at a point below it. -/
def citedAt (i : String) (t : Target) : Bool :=
  Text.refs.any fun x =>
    (match x.src, t with
      | .point q, .point p => q.isPrefixOf p || p.isPrefixOf q
      | .appendix a, .appendix b => a == b
      | _, _ => false) && x.target == .index i

/-- Only point 1.4(4), for "the sequence of the messages", cites index [100], the figures and
    sequence diagrams of the messages: the points its rows give do not cite it. -/
theorem index_100_cited_only_at_1_4 :
    (Text.refs.filter (·.target == .index "100")).map (·.src) = [.point [1, 4]] := by
  decide +kernel

/- Every row's document is cited at its point, at a point above it or at a point below it, but
   the seven rows of [100]. -/
#guard (cRows.filter fun r => !citedAt r.1 r.2.1).map (·.1) == List.replicate 7 "100"

/-! ## Appendix D: testing procedures, and Article 18 -/

/-- Article 18 and Appendix D refer to each other: the article to D.1 and D.2, D.1 to the
    paragraphs of Article 18 on renewal (5), the evaluation report (7) and evaluation on request
    (8), D.2 to Article 18; point 1.6 refers to Appendix D. -/
theorem appendix_d_and_article_18 :
    [(CrossRef.mk (.article 18) (.appendix "D.1")), ⟨.article 18, .appendix "D.2"⟩,
     ⟨.appendix "D.1", .paragraph 18 5⟩, ⟨.appendix "D.1", .paragraph 18 7⟩,
     ⟨.appendix "D.1", .paragraph 18 8⟩, ⟨.appendix "D.2", .article 18⟩,
     ⟨.point [1, 6], .appendix "D"⟩].all Text.refs.contains = true := by
  decide +kernel

/-! ## Appendix E: accuracy of forecast information -/

/-- Appendix E and the forecasts it is about refer to each other: points 2.6.4 (train forecast)
    and 3.2.3 (wagon forecast). -/
theorem appendix_e_and_forecasts :
    [(CrossRef.mk (.point [2, 6, 4]) (.appendix "E")), ⟨.point [3, 2, 3], .appendix "E"⟩,
     ⟨.appendix "E", .point [2, 6, 4]⟩, ⟨.appendix "E", .point [3, 2, 3]⟩].all
      Text.refs.contains = true := by
  decide +kernel

/-- Finding (TEL-13): Appendix E(5) applies "where a data holder ... performs recurrent quality
    assurance checks as referred to in point (3)", and E(7) makes available the indicators
    "resulting from the measurements referred to in point (3)".  Point (3) permits other
    methods than linear time-shifting to forecast; the recurrent quality assurance checks, and
    the measurements (absolute error, relative error, accuracy), are laid down in point (4). -/
theorem tel13_appendix_e_refers_to_point_3 :
    (atA? appendixProvisions "E" "(3)").map (·.kind) = some .permission ∧
    ["(4)(a)", "(4)(b)", "(4)(c)"].all (fun s =>
      (atA? appendixProvisions "E" s).map (·.kind) == some .rule) = true ∧
    (atA? appendixProvisions "E" "(5)").map (·.kind) = some .obligation := by
  decide +kernel

#guard occursIn "recurrent quality assurance checks as referred to in point (3)" (wordsA "E" "(5)")
#guard occursIn "Indicators resulting from the measurements referred to in point (3)" (wordsA "E" "(7)")
#guard occursIn "recurrent quality assurance checks on the accuracy of forecast information are laid down as follows"
  (wordsA "E" "(4)(a)")
#guard ["absolute error", "relative error", "accuracy"].all fun w =>
  ["(4)(a)", "(4)(b)", "(4)(c)"].any fun s => occursIn s!"‘{w}’" (wordsA "E" s)
#guard !occursIn "quality assurance" (wordsA "E" "(3)") && occursIn "different methods" (wordsA "E" "(3)")

/-! ## Appendix F: essential requirements -/

/-- The essential requirements of Annex III to Directive (EU) 2016/797, the columns of
    Appendix F. -/
inductive Essential where
  | safety
  | reliability
  | health
  | environment
  | compatibility
  | accessibility
  deriving DecidableEq, Repr

/-- A row of Appendix F: the point, the element of the subsystem as printed, the columns marked
    X, and whether the column "Safety" is marked (X), the mark of the note under the table. -/
structure FRow where
  point : PointNo
  element : String
  marks : List Essential
  safety : Bool
  deriving Repr

/-- Read from the renderings of pages 83 and 84 and from the positions of the marks on the page.
    No row is marked X under "Safety". -/
def fRows : List FRow :=
  [ ⟨[1, 2], "Common reference data", [.reliability, .compatibility], false⟩,
    ⟨[1, 3], "Security", [.reliability, .compatibility], false⟩,
    ⟨[1, 4], "Data presentation", [.compatibility], false⟩,
    ⟨[1, 5], "Data quality", [.reliability, .compatibility], false⟩,
    ⟨[1, 7], "APIs", [.reliability, .compatibility], false⟩,
    ⟨[1, 7], "Web UIs", [.reliability, .health, .compatibility, .accessibility], false⟩,
    ⟨[2, 1], "Object identifiers", [.compatibility], false⟩,
    ⟨[2, 2], "Strategic management of infrastructure capacity",
      [.reliability, .environment, .compatibility], false⟩,
    ⟨[2, 3], "Capacity allocation", [.reliability, .environment, .compatibility], false⟩,
    ⟨[2, 4], "Capacity restrictions", [.reliability, .environment, .compatibility], true⟩,
    ⟨[2, 5, 1], "Train composition", [.reliability, .environment, .compatibility], true⟩,
    ⟨[2, 5, 2], "Train ready", [.reliability, .compatibility], true⟩,
    ⟨[2, 5, 3], "Train readiness forecast", [.reliability, .compatibility], true⟩,
    ⟨[2, 6], "Train traffic data", [.reliability, .compatibility], true⟩,
    ⟨[3, 1, 1], "Consignment note", [.compatibility], true⟩,
    ⟨[3, 2], "Movements of freight wagons and their load", [.reliability, .compatibility], true⟩,
    ⟨[3, 3], "Freight-specific reference data", [.reliability, .environment, .compatibility], false⟩,
    ⟨[4, 2], "Passenger timetable data", [.compatibility, .accessibility], false⟩,
    ⟨[4, 3], "Tariff data", [.compatibility], false⟩,
    ⟨[4, 4], "Conditions of carriage", [.compatibility, .accessibility], false⟩,
    ⟨[4, 5], "Availability and reservation", [.compatibility, .accessibility], false⟩,
    ⟨[4, 6], "Security elements for product distribution", [.reliability, .compatibility], false⟩,
    ⟨[4, 7], "Passenger travel information during the train journey",
      [.health, .compatibility, .accessibility], false⟩,
    ⟨[4, 8], "Common reference data for rail ticketing", [.reliability, .compatibility], false⟩ ]

/-- The words of a row as the text prints them (the second row of point 1.7 prints no point). -/
def FRow.source (r : FRow) : Source :=
  if r.element == "Web UIs" then qA "F" r.element else qA "F" s!"{r.point.render} {r.element}"

/-- Every row is a point of the act, marked for technical compatibility; no row is marked X for
    safety, and the rows marked (X) for safety, under the note, are those from the capacity
    restrictions to the movements of freight wagons. -/
theorem f_rows :
    fRows.all (fun r => Text.text.resolves (.point r.point)) = true ∧
    fRows.all (·.marks.contains .compatibility) = true ∧
    fRows.all (!·.marks.contains .safety) = true ∧
    (fRows.filter (·.safety)).map (·.point) =
      [[2, 4], [2, 5, 1], [2, 5, 2], [2, 5, 3], [2, 6], [3, 1, 1], [3, 2]] := by
  decide +kernel

/- Point 1.1(2) refers to "the column ‘Safety’ of Appendix F"; the note refers to point 1.1. -/
#guard occursIn "point 1.1" (wordsA "F" "note (X)")
#guard Text.refs.contains ⟨.appendix "F", .point [1, 1]⟩

/-- The rows whose element is not the heading of their point, nor a part of it that opens it
    (case and spaces ignored): Appendix F names elements of the subsystem, not headings. -/
def fNames (rows : List FRow) : List (PointNo × String) :=
  (rows.filter fun r => !headingsAgree r.element (headingOf r.point)).map fun r => (r.point, r.element)

/- Observation, not a flaw: eight elements are named otherwise than their point.  One is not a
   shortening of the heading: point 4.6, "Tickets issuing for product distribution", is the
   element "Security elements for product distribution", in Appendix F and in Appendix G. -/
#guard fNames fRows ==
  [([1, 3], "Security"), ([1, 7], "APIs"), ([1, 7], "Web UIs"), ([2, 4], "Capacity restrictions"),
   ([2, 6], "Train traffic data"), ([3, 1, 1], "Consignment note"),
   ([4, 6], "Security elements for product distribution"),
   ([4, 7], "Passenger travel information during the train journey")]

/-! ## Appendix G: implementation milestones -/

/-- A milestone of Appendix G: the point (the "basic parameter"), the services it is limited to
    ("" for none), and the date (`none` where the table prints no date but a dash and a
    slash), with the row as printed. -/
structure Milestone where
  point : PointNo
  services : String
  date : Option Date
  source : Source
  deriving Repr

def qG (words : String) : Source := qA "G" words

def milestones : List Milestone :=
  [ ⟨[2, 1], "", some ⟨2029, 3, 4⟩, qG "2.1 – Object identifiers 4.3.2029"⟩,
    ⟨[2, 3], "", some ⟨2029, 3, 4⟩, qG "2.3 – Capacity allocation 4.3.2029"⟩,
    ⟨[2, 5, 1], "", some ⟨2029, 12, 9⟩, qG "2.5.1 – Train composition — Freight rail transport services — Passenger rail transport services 9.12.2029"⟩,
    ⟨[2, 5, 2], "", some ⟨2029, 12, 9⟩, qG "2.5.2 – Train ready 9.12.2029"⟩,
    ⟨[2, 5, 3], "", some ⟨2029, 12, 9⟩, qG "2.5.3 – Train readiness forecast 9.12.2029"⟩,
    ⟨[2, 6], "Freight services", some ⟨2029, 12, 9⟩, qG "2.6 – Train traffic data — Freight services — Passenger services 9.12.2029 10.12.2028"⟩,
    ⟨[2, 6], "Passenger services", some ⟨2028, 12, 10⟩, qG "2.6 – Train traffic data — Freight services — Passenger services 9.12.2029 10.12.2028"⟩,
    ⟨[3, 1, 1], "", some ⟨2029, 12, 9⟩, qG "3.1.1 – Consignment note 9.12.2029"⟩,
    ⟨[3, 2, 1], "", some ⟨2029, 12, 9⟩, qG "3.2.1 – Wagon running information 9.12.2029"⟩,
    ⟨[3, 2, 3], "", some ⟨2029, 12, 9⟩, qG "3.2.3 – Wagon forecast information 9.12.2029"⟩,
    ⟨[1, 2], "", some ⟨2026, 12, 13⟩, qG "1.2 – Common reference data — organisations — locations 13.12.2026"⟩,
    ⟨[3, 3, 2], "", some ⟨2028, 12, 10⟩, qG "3.3.2 – Rolling stock reference data 10.12.2028"⟩,
    ⟨[3, 3, 3], "", some ⟨2028, 12, 10⟩, qG "3.3.3 – Intermodal loading unit reference data 10.12.2028"⟩,
    ⟨[3, 3, 4], "", none, qG "3.3.4 – Wagon and intermodal loading unit operational data -/-"⟩,
    ⟨[4, 8], "", some ⟨2028, 12, 10⟩, qG "4.8 – Common reference data for rail ticketing 10.12.2028"⟩,
    ⟨[4, 2, 1], "", some ⟨2025, 12, 14⟩, qG "4.2.1 – Passenger timetable data 14.12.2025"⟩,
    ⟨[4, 2, 2], "", some ⟨2027, 12, 12⟩, qG "4.2.2 – Passenger timetable data of connection times 12.12.2027"⟩,
    ⟨[4, 3], "", some ⟨2028, 12, 10⟩, qG "4.3 – Tariff data 10.12.2028"⟩,
    ⟨[4, 4], "", some ⟨2026, 12, 13⟩, qG "4.4 – Conditions of carriage 13.12.2026"⟩,
    ⟨[4, 5], "", some ⟨2029, 6, 10⟩, qG "4.5 – Availability and reservations 10.6.2029"⟩,
    ⟨[4, 6], "", some ⟨2026, 12, 13⟩, qG "4.6 – Security elements for product distribution 13.12.2026"⟩,
    ⟨[4, 7], "", some ⟨2027, 12, 12⟩, qG "4.7 – Passenger travel information during the train journey 12.12.2027"⟩ ]

/-- "4.3.2029": a date as Appendix G prints it. -/
def Date.dotted (d : Date) : String := s!"{d.day}.{d.month}.{d.year}"

/- Each row's words give its point and its date as printed (a dash and a slash for none), and
   its services. -/
#guard milestones.all fun m =>
  opensWith (m.point.render ++ " – ") m.source.quote &&
    occursIn ((m.date.map Date.dotted).getD "-/-") m.source.quote &&
    occursIn m.services m.source.quote

/-- The date of Article 16(2), from which the working timetables for 2030 apply. -/
def article16Date : Option Date :=
  (deadlines.find? (·.provisions == [.paragraph 16 2])).map (·.date)

/-- Every milestone is a point of the act and a date, but that of the operational databases of
    point 3.3.4, which has none; no milestone falls after 9 December 2029, the date of Article
    16(2) for the processes of the working timetables of 2030. -/
theorem milestones_by_article_16 :
    milestones.all (fun m => Text.text.resolves (.point m.point)) = true ∧
    milestones.all (fun m => m.date.all Date.valid) = true ∧
    (milestones.filter (·.date.isNone)).map (·.point) = [[3, 3, 4]] ∧
    article16Date = some ⟨2029, 12, 9⟩ ∧
    milestones.all (fun m => m.date.all fun d => article16Date.any (d.onOrBefore ·)) = true := by
  decide +kernel

/-- Finding (TEL-14): Appendix G(2) has each telematics stakeholder deploy the subsystem "to
    fulfil the deadlines laid down in Article 16, paragraphs (2), (3) and (4)".  Article 16(4)
    lays down no deadline: it permits operators of service facilities not referred to in the
    other paragraphs to apply the Regulation "on a voluntary basis".  Article 16(5) itself
    speaks of "the deadlines set out in paragraphs 2 and 3", the only deadlines of the article
    (paragraph 2 a date, paragraph 3 an additional period of 12 months). -/
theorem tel14_appendix_g_cites_article_16_4 :
    Text.refs.contains ⟨.appendix "G", .article 16⟩ = true ∧
    (Articles.provisions.find? (·.target == .paragraph 16 4)).map (fun p => (p.kind, p.bearers)) =
      some (.permission, [.serviceFacilityOperator]) ∧
    (Articles.provisions.find? (·.target == .paragraph 16 5)).map (·.refs) =
      some [.paragraph 16 2, .paragraph 16 3] ∧
    (deadlines.filter fun d => opensWith "Article 16" d.place).map (·.provisions) =
      [[.paragraph 16 2]] := by
  decide +kernel

#guard occursIn "the deadlines laid down in Article 16, paragraphs (2), (3) and (4)" (wordsA "G" "(2)")
#guard occursIn "on a voluntary basis" (articleWords (.paragraph 16 4))
#guard occursIn "the deadlines set out in paragraphs 2 and 3" (articleWords (.paragraph 16 5))
#guard occursIn "additional transitional period of 12 months" (articleWords (.paragraph 16 3))

/-- Finding (TEL-15): Appendix G gives the passenger timetable data of point 4.2.1 the milestone
    14.12.2025, before the act was adopted (6 February 2026), let alone entered into force
    (2 March 2026); Article 16(2) has each telematics stakeholder "follow the milestones set out
    in Appendix G" for its existing telematics applications.  It is the only milestone before
    the entry into force. -/
theorem tel15_milestone_before_entry_into_force :
    (milestones.filter fun m => m.date.any (·.before entryIntoForce)).map (·.point) = [[4, 2, 1]] ∧
    milestones.all (fun m => m.date.all fun d =>
      !d.before entryIntoForce || entry.adopted.any (d.before ·)) = true ∧
    Articles.provisions.any (fun p =>
      p.target == .paragraph 16 2 && p.refs.contains (.appendix "G")) = true := by
  decide +kernel

#guard occursIn "shall follow the milestones set out in Appendix G" (articleWords (.paragraph 16 2))

/-- The element a row names: its words after the point and before the date. -/
def Milestone.element (m : Milestone) : String :=
  (((m.source.quote.splitOn " – ").getD 1 "").splitOn ((m.date.map Date.dotted).getD "-/-")).headD ""

/-- The points whose row names an element that is not the heading of the point (case and spaces
    ignored, a heading that opens the other agreeing). -/
def gNames : List PointNo :=
  ((milestones.filter fun m => !headingsAgree m.element (headingOf m.point)).map (·.point)).eraseDups

/- Observation, not a flaw: four points are named otherwise than by their heading, among them
   point 4.6 (see Appendix F). -/
#guard gNames == [[2, 6], [3, 1, 1], [4, 6], [4, 7]]

/-! ## Sources -/

/-- Every source quoted in the tables of the appendices (the provisions' are in
    `Specs.Tel.Annex.sources`). -/
def appendixTableSources : List Source :=
  aParts.map (·.source) ++ aRows.flatMap (·.sources) ++ cDocs.map (·.source) ++
    fRows.map (·.source) ++ milestones.map (·.source)

end LeanTsiRailways.Specs.Tel.Annex
