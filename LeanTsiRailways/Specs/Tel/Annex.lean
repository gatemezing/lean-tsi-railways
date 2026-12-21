import LeanTsiRailways.Specs.Tel.Annex.Section1
import LeanTsiRailways.Specs.Tel.Annex.Section2
import LeanTsiRailways.Specs.Tel.Annex.Section3
import LeanTsiRailways.Specs.Tel.Annex.Section4
import LeanTsiRailways.Specs.Tel.Annex.Appendices

/-!
  # TEL TSI, the Annex

  `LeanTsiRailways.Specs.Tel.Annex`: the checks that hold the translation of the Annex
  (`Annex.Section1` to `Annex.Section4`, and `Annex.Appendices` for section 5 and the
  appendices) to the words read, to the layout of the act (`Specs.Tel.Text`), to the articles
  (`Specs.Tel.Articles`) and to itself.

  * Coverage: every point of the Annex that has words of its own is translated
    (`every_point_translated`), and every provision is a point or an appendix of the act; every
    appendix is translated as provisions, as a table, or is a heading over its parts
    (`every_appendix_translated`).
  * Provisions: an obligation's words contain "shall" and name each bearer, a permission's
    "may"; a party limited to freight or passenger traffic is bound only in the section of
    that traffic.
  * Messages: every message exchanged is specified by some subpoint, which cites the index of
    Appendix C the extractor also finds there; every exchange is an obligation or permission of
    its senders, whose words name the messages and the receivers; every place that names a
    message with "the point that specifies it" cites a point that does.
  * Appendix B: every open point the text states is a row of Appendix B and every row of
    Appendix B is an open point of the text, requirements and testing procedures; the subpoints
    Appendix B prints are compared with those of the text (`tel4_appendix_b_subpoints`).
  * Licences, indexes of Appendix C, time limits: printed in the words, compared across points.
  * The articles: the parties the Annex binds where an article refers to it are those the
    article binds, but for one (`annex_bearers_within_articles`).

  Checks that scan the words (about 90 000 bytes) are `#guard` tests, evaluated by compiled
  code, not proofs: the kernel decodes strings too slowly (see `Specs.Tel.Articles`).

  Findings: TEL-4 (Appendix B), TEL-5 (point 2.3.4(5)), TEL-6 (point 4.4.1(5)), TEL-7 (point
  4.9(d)), TEL-8 (two message names), TEL-12 (Appendix A.2, point 2.4.4); TEL-9 (point
  4.2.2.2(a)) is in `Annex.Section4`, TEL-10 (point 1.5) in `Annex.Section1`, TEL-11 and TEL-13
  to TEL-15 in `Annex.Appendices`.  All are recorded in `defects/defects.json`.
-/

namespace LeanTsiRailways.Specs.Tel.Annex

open LeanTsiRailways.Core LeanTsiRailways.Register
open LeanTsiRailways.Specs.Tel.Articles (Actor Kind Provision)

/-- The provisions of the Annex: its five sections, then the appendices. -/
def provisions : List Provision :=
  section1 ++ section2 ++ section3 ++ section4 ++ section5 ++ appendixProvisions

def specs : List Spec := specs2 ++ specs3 ++ specs4

def exchanges : List Exchange := exchanges2 ++ exchanges3 ++ exchanges4

def timings : List Timing := timings2 ++ timings4

/-- The words of the provision at the point and part ("" if there is none). -/
def wordsAt (pt : PointNo) (part : String) : String :=
  ((at? provisions pt part).map (·.words)).getD ""

/-! ## Coverage -/

/-- The points of the Annex that are headings only: they have no words of their own, only
    sub-points. -/
def headingOnly : List PointNo :=
  [[1], [2, 1], [2, 3], [2, 4], [2, 5], [2, 6], [3, 1], [3, 2, 1], [3, 3], [3, 3, 4], [4],
   [4, 2], [4, 3], [4, 4], [4, 4, 3], [4, 5], [4, 7], [4, 7, 1], [5]]

/-- The points of the Annex in the layout of the act. -/
def annexPoints : List PointNo := Text.text.pointNos

/-- Every point of the Annex is translated, except the points that are headings only, each of
    which has sub-points; and every provision is a point or an appendix of the act. -/
theorem every_point_translated :
    annexPoints.filter (fun n => !provisions.any (·.target == .point n)) = headingOnly ∧
    headingOnly.all (fun h => annexPoints.any (·.parent == some h)) = true ∧
    provisions.all (·.located) = true := by
  decide +kernel

theorem provisions_filed : provisions.all (·.filed) = true := by decide +kernel

/-- A party limited to freight (or passenger) traffic is bound only in a section that concerns
    it. -/
theorem traffic_consistent :
    provisions.all (fun p => p.bearers.all fun a =>
      a.traffic.admits (sectionTraffic (section? p))) = true := by
  decide +kernel

/-- The kind's word is in the words read, and only obligations and permissions name bearers. -/
def kindsQuoted : Bool := provisions.all (·.kindQuoted)

/-- Every bearer is named in the words read (case and spaces ignored). -/
def bearersNamed : Bool := provisions.all (·.named)

#guard kindsQuoted
#guard bearersNamed

/-- Every party of the act binds or is permitted by some provision of the articles or of the
    Annex. -/
theorem every_actor_acts :
    Actor.all.all (fun a => Articles.provisions.any (·.bearers.contains a) ||
      provisions.any (·.bearers.contains a)) = true ∧
    Actor.onlyInAnnex.all (fun a => provisions.any (·.bearers.contains a)) = true := by
  decide +kernel

/-- The appendices (and parts of them) translated as tables: Appendix A (`aParts`, `aRows`), B
    (`appendixB`, `appendixBTesting`), C (`cTable`), F (`fRows`) and G (`milestones`). -/
def appendixTables : List String :=
  aParts.map (·.part) ++ ["B"] ++ cTable.map (·.1) ++ ["F", "G"]

/-- Every appendix (or part of one) is translated as provisions or as a table, but five, which
    are headings over their parts; Appendices F and G are both (the note under the table of F,
    and the two subpoints of G). -/
theorem every_appendix_translated :
    Text.text.appendixLabels.filter (fun a =>
      !provisions.any (·.target == .appendix a) && !appendixTables.contains a) =
      ["A", "C", "C.4", "D", "D.3"] ∧
    ["A", "C", "C.4", "D", "D.3"].all (fun h =>
      Text.text.appendixLabels.any fun a => opensWith (h ++ ".") a) = true ∧
    appendixTables.all Text.text.appendixLabels.contains = true := by
  decide +kernel

/-! ## Messages -/

/-- Every message is specified by a subpoint that is a requirement, citing an index of
    Appendix C that the act lists and that the extractor also finds cited in that point. -/
theorem specs_in_layout :
    Message.all.all (fun m => specs.any (·.messages.contains m)) = true ∧
    specs.all (fun s => (at? provisions s.point s.part).map (·.kind) == some .requirement) = true ∧
    specs.all (fun s => Text.text.indexes.contains s.index &&
      Text.text.refs.contains ({ src := .point s.point, target := .index s.index } : CrossRef))
      = true := by
  decide +kernel

/-- Every exchange is an obligation or a permission of its senders, and every party that takes
    part in it is limited to no other traffic than the messages'. -/
def exchangeBound (ps : List Provision) (e : Exchange) : Bool :=
  (at? ps e.point e.part).map (fun p =>
    (p.kind == .obligation || p.kind == .permission) && e.senders.all p.bearers.contains)
    == some true

theorem exchanges_bound :
    exchanges.all (exchangeBound provisions) = true ∧
    exchanges.all (fun e => (e.senders ++ e.receivers).all fun a =>
      e.messages.all fun m => a.traffic.admits m.traffic) = true := by
  decide +kernel

/-- The words of each specification name its messages, and those of each exchange its
    messages (unless it names them through a point) and its receivers. -/
def messagesNamed : Bool :=
  specs.all (fun s => s.messages.all (·.namedIn (wordsAt s.point s.part))) &&
  exchanges.all fun e =>
    let w := wordsAt e.point e.part
    (e.byReference || e.messages.all (·.namedIn w)) &&
      e.receivers.all fun a => (a.words :: a.alt).any fun n =>
        listOccursIn (foldCase n) (foldCase w)

#guard messagesNamed

/-- The places that name a message with the point that specifies it. -/
def citations : List Citation :=
  [ ⟨.pathRequest, [2, 3, 2], q "Annex, point 2.3.3(2)"
      "In response to a ‘PathRequestMessage’ received from an applicant in accordance with point 2.3.2"⟩,
    ⟨.pathDetails, [2, 3, 3], q "Annex, point 2.3.4(2)"
      "the ‘PathDetailsMessage’ referred to in point 2.3.3"⟩,
    ⟨.pathDetails, [2, 3, 3], q "Annex, point 2.3.7(3)"
      "send to the applicant a ‘PathDetailsMessage’ in accordance with point 2.3.3"⟩,
    ⟨.pathRequest, [2, 3, 2], q "Annex, point 2.3.7(3)(a)"
      "the applicant is not required to send a ‘PathRequestMessage’ under point 2.3.2"⟩,
    ⟨.consignmentNote, [3, 1, 1], q "Annex, point 2.3.1(9)"
      "the information contained in the ‘ConsignmentNoteMessage’ referred to in point 3.1.1"⟩,
    ⟨.trainRunningInformation, [2, 6, 3], q "Annex, point 2.6.1(2)(a)"
      "the ‘TrainRunningInformationMessage’ specified in point 2.6.3;"⟩,
    ⟨.trainRunningForecast, [2, 6, 4], q "Annex, point 2.6.1(2)(b)"
      "the ‘TrainRunningForecastMessage’ specified in point 2.6.4;"⟩,
    ⟨.trainDelayCause, [2, 6, 5], q "Annex, point 2.6.1(2)(c)"
      "the ‘TrainDelayCauseMessage’ specified in point 2.6.5;"⟩,
    ⟨.trainRunningInterruption, [2, 6, 6], q "Annex, point 2.6.1(2)(d)"
      "the ‘TrainRunningInterruptionMessage’ specified in point 2.6.6."⟩,
    ⟨.trainRunningForecast, [2, 6, 4], q "Annex, point 2.6.6(2)(b)(i)"
      "a ‘TrainRunningForecastMessage’ in accordance with point 2.6.4;"⟩,
    ⟨.trainDelayCause, [2, 6, 5], q "Annex, point 2.6.6(2)(b)(ii)"
      "a ‘TrainDelayCauseMessage’ in accordance with point 2.6.5."⟩,
    ⟨.pathDetails, [2, 3, 3], q "Annex, point 2.6.7(3)"
      "shall send a ‘PathDetailsMessage’, as referred to in point 2.3.3"⟩,
    ⟨.trainComposition, [2, 5, 1], q "Annex, point 3.1.1(5)"
      "where relevant in the ‘TrainCompositionMessage’ referred to in point 2.5.1"⟩,
    ⟨.trainRunningInformation, [2, 6, 3], q "Annex, point 3.2.1.3(3)"
      "‘TrainRunningInformationMessage’ referred to in point 2.6.1, subpoint (6), and in point 2.6.3"⟩,
    ⟨.pathDetails, [2, 3, 3], q "Annex, point 3.2.3(4)(a)(i)"
      "the ‘PathDetailsMessage’ specified in point 2.3.3;"⟩,
    ⟨.trainRunningInformation, [2, 6, 3], q "Annex, point 3.2.3(4)(a)(ii)"
      "the ‘TrainRunningInformationMessage’ specified in point 2.6.3;"⟩,
    ⟨.trainRunningForecast, [2, 6, 4], q "Annex, point 3.2.3(4)(a)(iii)"
      "the ‘TrainRunningForecastMessage’ specified in point 2.6.4;"⟩ ]

/-- The citation cites a point whose specification names the message. -/
def citationAgrees (ss : List Spec) (c : Citation) : Bool :=
  ss.any fun s => s.point == c.cites && s.messages.contains c.message

/-- Every place that names a message with a point cites a point that specifies the message. -/
theorem citations_agree : citations.all (citationAgrees specs) = true := by decide +kernel

/-- The words of each citation contain the message's name and the point. -/
def citationsQuoted : Bool :=
  citations.all fun c => occursIn c.message.name c.source.quote && occursIn c.cites.render c.source.quote

#guard citationsQuoted

/-- Observation: no exchange sends a train composition message to a station manager, though
    point 4.7.1.1(2)(b) has station managers integrate "train composition based on data
    contained in the messages received pursuant to point 2.5.1" and point 2.5.1(5) has
    infrastructure managers reuse train composition messages received "from station managers
    pursuant to point 4.7.1.1(3)".  Under point 2.5.1 a station manager can only receive the
    data through the access an infrastructure manager grants (point 2.5.1(4)), and under point
    4.7.1.1(3) it grants access to information, not messages.  Not recorded as a flaw: the
    reading that "messages received" covers access granted is open. -/
theorem composition_and_station_managers :
    exchanges.all (fun e =>
      !(e.messages.contains .trainComposition || e.messages.contains .passengerTrainComposition)
        || !e.receivers.contains .stationManager) = true ∧
    (at? provisions [4, 7, 1, 1] "(2)(b)").map (·.bearers.contains .stationManager) = some true ∧
    (at? provisions [2, 5, 1] "(4)").map (·.bearers) = some [.infrastructureManager] := by
  decide +kernel

#guard occursIn "from station managers pursuant to point 4.7.1.1(3)" (wordsAt [2, 5, 1] "(5)")
#guard occursIn "messages received pursuant to point 2.5.1" (wordsAt [4, 7, 1, 1] "(2)(b)")

/-! ## Open points and Appendix B -/

/-- The open points the requirements of the Annex state: the provision (point and part) and
    the numbered subpoint it stands in ("" for none). -/
def openPoints : List (PointNo × String × String) :=
  [ ([1, 1], "(3)", "(3)"),
    ([1, 7, 1], "", ""),
    ([1, 7, 2], "", ""),
    ([2, 1, 7], "(3)", "(3)"),
    ([2, 2], "", ""),
    ([2, 3, 1], "(4)", "(4)"),
    ([2, 3, 1], "(5), third subparagraph", "(5)"),
    ([2, 3, 1], "(8), second subparagraph", "(8)"),
    ([2, 3, 9], "", ""),
    ([2, 4, 1], "", ""),
    ([2, 4, 2], "", ""),
    ([2, 4, 3], "", ""),
    ([2, 6, 7], "(2)", "(2)"),
    ([3, 1, 2], "", ""),
    ([3, 2, 1, 1], "(2)", "(2)"),
    ([3, 2, 1, 3], "(4)", "(4)"),
    ([3, 2, 2], "", ""),
    ([4, 2, 2, 4], "", ""),
    ([4, 3, 2], "closing paragraph", ""),
    ([4, 5, 1], "(8)", "(8)"),
    ([4, 5, 1], "(9)", "(9)"),
    ([4, 6, 4, 2], "(2), second sentence", "(2)") ]

/-- The testing procedures Appendix D states as open points: the appendix and the subpoint. -/
def openTesting : List (String × String) := [("D.3.B", "(1)"), ("D.3.C", "(1)")]

/-- Every open point is a rule of the text whose words say "open point", and no other
    provision of the Annex says it. -/
theorem open_points_are_rules :
    openPoints.all (fun o => (at? provisions o.1 o.2.1).map (·.kind) == some .rule) = true ∧
    openTesting.all (fun o => (atA? provisions o.1 o.2).map (·.kind) == some .rule) = true := by
  decide +kernel

#guard (provisions.filter fun p => occursIn "open point" p.words).map (fun p => (p.target, p.part))
  == openPoints.map (fun o => (.point o.1, o.2.1)) ++ openTesting.map fun o => (.appendix o.1, o.2)

/-- A row of Appendix B for the requirements: the point and subpoint it prints, its words, the
    open point of the text it lists, and a `key` that names the same subject in the row and in
    the words of that open point or the heading of its point. -/
structure BRow where
  point : PointNo
  sub : String
  source : Source
  text : PointNo × String
  key : String
  deriving Repr

def qB (words : String) : Source := q "Annex, Appendix B" words

def appendixB : List BRow :=
  [ ⟨[1, 1], "",
      qB "1.1 Additional levels of integrity and dependability for data to be used for the safety of operations",
      ([1, 1], "(3)"), "additional levels of integrity and dependability"⟩,
    ⟨[1, 7, 1], "",
      qB "1.7.1 Web user interfaces for capacity management, train preparation, and traffic management",
      ([1, 7, 1], ""), "web user interfaces for capacity management"⟩,
    ⟨[1, 7, 2], "",
      qB "1.7.2 Web user interfaces for the management of freight wagons and their load",
      ([1, 7, 2], ""), "web user interfaces for the management of freight wagons"⟩,
    ⟨[2, 1, 7], "(3)", qB "2.1.7(3) Identification of shunting movements", ([2, 1, 7], "(3)"),
      "shunting movements"⟩,
    ⟨[2, 2], "", qB "2.2 Strategic management of infrastructure capacity", ([2, 2], ""),
      "strategic management of infrastructure capacity"⟩,
    ⟨[2, 3, 1], "(4)", qB "2.3.1(4) Planning of shunting movements and stabling",
      ([2, 3, 1], "(4)"), "shunting movements and stabling"⟩,
    ⟨[2, 3, 1], "(5)",
      qB "2.3.1(5) Coordination of multi-network processes in the area of capacity management",
      ([2, 3, 1], "(5), third subparagraph"), "multi-network processes"⟩,
    ⟨[2, 3, 1], "(8)",
      qB "2.3.1(8) Time threshold for ad hoc request for the allocation of infrastructure capacity",
      ([2, 3, 1], "(8), second subparagraph"), "time threshold"⟩,
    ⟨[2, 3, 9], "", qB "2.3.9 Capacity allocation coordination process", ([2, 3, 9], ""),
      "capacity allocation coordination process"⟩,
    ⟨[2, 4, 1], "", qB "2.4.1 Coordination of capacity restrictions", ([2, 4, 1], ""),
      "coordination of"⟩,
    ⟨[2, 4, 2], "", qB "2.4.2 Consultation of stakeholders affected by planned capacity restrictions",
      ([2, 4, 2], ""), "consultation of stakeholders affected"⟩,
    ⟨[2, 4, 3], "", qB "2.4.3 Publication of capacity restrictions", ([2, 4, 3], ""),
      "publication of"⟩,
    ⟨[2, 6, 7], "(2)", qB "2.6.7(2) Path section modification", ([2, 6, 7], "(2)"), "path"⟩,
    ⟨[3, 1, 2], "",
      qB "3.1.2 Reservation, payment and invoicing systems for freight rail transport services",
      ([3, 1, 2], ""), "invoicing"⟩,
    ⟨[3, 2, 1, 1], "(4)", qB "3.2.1.1(4) Geolocalisation-based positioning of freight wagons",
      ([3, 2, 1, 1], "(2)"), "positioning of freight wagons"⟩,
    ⟨[3, 2, 1, 3], "(5)", qB "3.2.1.3(5) Load ready for movement", ([3, 2, 1, 3], "(4)"),
      "ready for movement"⟩,
    ⟨[3, 2, 2], "", qB "3.2.2 Movement of intermodal loading units", ([3, 2, 2], ""),
      "movement of intermodal loading units"⟩,
    ⟨[4, 2, 2, 4], "",
      qB "4.2.2.4 Calculation of connection times and additional times for check-in",
      ([4, 2, 2, 4], ""), "calculation of connection time"⟩,
    ⟨[4, 3, 2], "(2)", qB "4.3.2(2) Management of rail ticketing and ticket check rules",
      ([4, 3, 2], "closing paragraph"), "management of r"⟩,
    ⟨[4, 5, 1], "(7)",
      qB "4.5.1(7) Combination of rail products by the distributor or the retailer, and communications between them",
      ([4, 5, 1], "(8)"), "combination of"⟩,
    ⟨[4, 5, 1], "(8)",
      qB "4.5.1(8) APIs used to distribute and sell a rail product, except to check its availability or reserve it",
      ([4, 5, 1], "(9)"), "APIs used to distribute and sell a rail product"⟩,
    ⟨[4, 6, 4, 2], "(2)", qB "4.6.4.2(2) Reimbursement or compensation requests",
      ([4, 6, 4, 2], "(2), second sentence"), "compensation request"⟩ ]

/- Each row's key names its subject in the row and in the open point it is paired with (its
    words or the heading of its point). -/
#guard appendixB.all fun r =>
  listOccursIn (foldCase r.key) (foldCase r.source.quote) &&
    (listOccursIn (foldCase r.key) (foldCase (wordsAt r.text.1 r.text.2)) ||
      listOccursIn (foldCase r.key) (foldCase (headingOf r.text.1)))

/-- The rows of Appendix B for the testing procedures: the appendix and subpoint it prints, and
    its words. -/
def appendixBTesting : List (String × String × Source) :=
  [ ("D.3.B", "(1)", qB "Appendix D.3.B(1) Testing procedures for tariff data"),
    ("D.3.C", "(1)", qB "Appendix D.3.C(1) Testing procedures for availability check and reservation") ]

/- Each testing row names the subject of its appendix part, whose heading it repeats in other
   words: "Tariffs", "Availability check and reservation". -/
#guard appendixBTesting.all fun t =>
  listOccursIn (foldCase "testing procedures") (foldCase (((atA? provisions t.1 t.2.1).map (·.words)).getD ""))

/-- The subpoint an open point of the text stands in. -/
def subOf (o : PointNo × String) : Option String :=
  (openPoints.find? fun x => x.1 == o.1 && x.2.1 == o.2).map (·.2.2)

/-- Appendix B and the text list the same open points, in the same order, each row at the point
    (or the part of an appendix) of its open point. -/
theorem appendix_b_lists_the_open_points :
    appendixB.map (·.text) = openPoints.map (fun o => (o.1, o.2.1)) ∧
    appendixB.all (fun r => r.point == r.text.1) = true ∧
    appendixBTesting.map (fun t => (t.1, t.2.1)) = openTesting := by
  decide +kernel

/-- The rows whose printed subpoint is not the one their open point stands in.  A row that
    prints no subpoint gives the point as a whole (point 1.1 for its subpoint (3)). -/
def bMismatches (rows : List BRow) : List (PointNo × String × Option String) :=
  (rows.filter fun r => r.sub != "" && subOf r.text != some r.sub).map
    fun r => (r.point, r.sub, subOf r.text)

/-- Finding (TEL-4): for four open points Appendix B prints a subpoint that does not state it.
    Points 3.2.1.1 and 3.2.1.3 have no subpoint (4) or (5): the open points are in subpoints (2)
    and (4).  Point 4.5.1(7), which Appendix B gives for the combination of rail products, is an
    obligation of distributors and retailers; that open point is subpoint (8), and the one
    Appendix B gives as 4.5.1(8) is subpoint (9).  A fifth difference is not a flaw on its own:
    the open point of point 4.3.2 stands in an unnumbered paragraph after subpoint (2), which
    Appendix B cites as 4.3.2(2). -/
theorem tel4_appendix_b_subpoints :
    bMismatches appendixB =
      [([3, 2, 1, 1], "(4)", some "(2)"), ([3, 2, 1, 3], "(5)", some "(4)"),
       ([4, 3, 2], "(2)", some ""), ([4, 5, 1], "(7)", some "(8)"),
       ([4, 5, 1], "(8)", some "(9)")] ∧
    (provisions.filter (·.target == .point [3, 2, 1, 1])).map (·.part) = ["(1)", "(2)"] ∧
    (provisions.filter (·.target == .point [3, 2, 1, 3])).map (·.part) =
      ["(1)", "(2)", "(3)", "(4)"] ∧
    (at? provisions [4, 5, 1] "(7)").map (fun p => (p.kind, p.bearers)) =
      some (.obligation, [.distributor, .retailer]) := by
  decide +kernel

/-- Finding (TEL-12): Appendix A.2 links the row "Temporary restrictions or modification" to
    "2.4.4 Publication of capacity restrictions".  That is the subject Appendix B gives to point
    2.4.3, "Publication of planned capacity restrictions" (an open point); point 2.4.4 is
    "Temporary changes to the nominal infrastructure characteristics resulting from a planned
    capacity restriction".  Point 2.4.4 refers to Appendix A and point 2.4.3 does not, so the
    number may be the intended one and the heading the slip, or the reverse. -/
theorem tel12_appendix_a_2_4_4 :
    aRows.any (fun r => r.part == "A.2" && r.tel.any (·.1 == .point [2, 4, 4])) = true ∧
    aRows.all (fun r => r.tel.all (·.1 != .point [2, 4, 3])) = true ∧
    Text.refs.contains ⟨.point [2, 4, 4], .appendix "A"⟩ = true ∧
    Text.refs.contains ⟨.point [2, 4, 3], .appendix "A"⟩ = false ∧
    (appendixB.find? (·.point == [2, 4, 3])).map (·.text) = some ([2, 4, 3], "") := by
  decide +kernel

#guard ((aRows.flatMap (·.tel)).find? (·.1 == .point [2, 4, 4])).map (·.2.2) ==
  some "Publication of capacity restrictions"
#guard (appendixB.find? (·.point == [2, 4, 3])).map (·.source.quote) ==
  some "2.4.3 Publication of capacity restrictions"
#guard headingOf [2, 4, 3] == "Publication of planned capacity restrictions"
/- Point 2.7, the historic record that Appendix A.2 gives as 2.6.8 (TEL-11), records the data
   "as referred to in Appendix A". -/
#guard occursIn "pursuant to OPE TSI, as referred to in Appendix A" (wordsAt [2, 7] "")
#guard headingOf [2, 4, 4] ==
  "Temporary changes to the nominal infrastructure characteristics resulting from a planned capacity restriction"

/-! ## Indexes of Appendix C -/

/-- The indexes of Appendix C cited in sections 3 and 4, with the provision that cites them. -/
def indexCites : List (PointNo × String × List String) :=
  [ ([3, 3, 2], "(1)", ["103"]),
    ([3, 3, 2], "(2)", ["103"]),
    ([3, 3, 3], "(1)", ["103", "1"]),
    ([3, 3, 4, 1], "(4)", ["102"]) ] ++ indexCites4

/-- Every index cited is in the act's table of referenced documents and is found cited at that
    point by the extractor too. -/
theorem index_cites_in_layout :
    indexCites.all (fun c => c.2.2.all fun i => Text.text.indexes.contains i &&
      Text.text.refs.contains ({ src := .point c.1, target := .index i } : CrossRef)) = true := by
  decide +kernel

#guard indexCites.all fun c => c.2.2.all fun i => occursIn s!"[{i}]" (wordsAt c.1 c.2.1)

/-! ## Licences -/

/-- The provisions that grant access to data under a named licence. -/
def grants : List Grant :=
  [ ⟨[1, 2], "(2)", .eupl⟩,
    ⟨[1, 4], "(1), second sentence", .eupl⟩,
    ⟨[2, 3, 10], "", .ccByNd⟩,
    ⟨[2, 5, 1], "(5)", .ccByNcNd⟩,
    ⟨[2, 6, 1], "(4)", .ccBySa⟩,
    ⟨[3, 2], "(4), second sentence", .ccByNcSa⟩,
    ⟨[3, 3, 1], "(3)", .ccByNd⟩,
    ⟨[3, 3, 2], "(4)", .ccByNd⟩,
    ⟨[3, 3, 3], "(4)", .ccByNd⟩,
    ⟨[4, 2, 1], "(3)", .ccByNcNd⟩,
    ⟨[4, 2, 2], "(3)", .ccByNcNd⟩,
    ⟨[4, 3, 1], "(4)", .ccByNd⟩,
    ⟨[4, 4, 1], "(2)", .ccByNcNd⟩,
    ⟨[4, 4, 3, 2], "(2), second sentence", .ccByNcNd⟩,
    ⟨[4, 7, 1, 1], "(3)", .ccByNd⟩,
    ⟨[4, 8], "(1)", .eupl⟩ ]

/- Each grant's licence is printed in its words, and no other provision of the Annex
    names a Creative Commons licence or the EUPL. -/
#guard grants.all fun g => occursIn g.licence.name (wordsAt g.point g.part)
#guard (provisions.filter fun p => occursIn "Creative Commons" p.words || occursIn "EUPL" p.words).map
    (fun p => (p.target, p.part)) == grants.map fun g => (.point g.point, g.part)

def licenceAt (pt : PointNo) (part : String) : Option Licence :=
  (grants.find? fun g => g.point == pt && g.part == part).map (·.licence)

/-- Observation: station managers integrate train traffic and train composition data (point
    4.7.1.1(2)), which infrastructure managers share under BY-SA (point 2.6.1(4)) and BY-NC-ND
    (point 2.5.1(5)), and grant access to the result under BY-ND (point 4.7.1.1(3)): a licence
    without the SA element of the first and without the NC element of the second.  Whether that
    matters depends on how the station manager received the data (under Article 4 or under the
    open licence), which the text does not say; not recorded as a flaw. -/
theorem station_information_licences :
    (licenceAt [2, 6, 1] "(4)", licenceAt [2, 5, 1] "(5)", licenceAt [4, 7, 1, 1] "(3)") =
      (some .ccBySa, some .ccByNcNd, some .ccByNd) ∧
    Licence.ccBySa.elements.contains "SA" && !Licence.ccByNd.elements.contains "SA" &&
      Licence.ccByNcNd.elements.contains "NC" && !Licence.ccByNd.elements.contains "NC" := by
  decide +kernel

/-! ## Time limits -/

/- Each time limit and its event are printed in the words of its provision. -/
#guard timings.all fun t => occursIn t.phrase (wordsAt t.point t.part) &&
  occursIn t.event (wordsAt t.point t.part)

/-! ## The articles and the Annex -/

/-- Article paragraphs and the Annex provisions that carry them out for the points the
    paragraph refers to. -/
def implementations : List (Target × PointNo × String) :=
  [ (.paragraph 5 1, [2, 3, 10], ""), (.paragraph 5 1, [2, 5, 1], "(4)"),
    (.paragraph 5 1, [2, 6, 1], "(3)(a)"), (.paragraph 5 1, [2, 7], ""),
    (.paragraph 6 1, [4, 2, 1], "(3)"), (.paragraph 6 1, [4, 4, 1], "(2)"),
    (.paragraph 6 2, [4, 2, 2], "(3)"), (.paragraph 6 3, [4, 3, 1], "(4)"),
    (.paragraph 6 4, [4, 5, 3], "(1)"), (.paragraph 15 1, [4, 2, 2, 1], "(1)"),
    (.paragraph 15 3, [4, 7, 1, 1], "(5)"),
    (.paragraph 7 2, [1, 3], "(a)"), (.paragraph 7 3, [1, 4], "(3)"),
    (.paragraph 8 4, [1, 2], "(2)"), (.paragraph 10 1, [1, 5], ""),
    (.paragraph 14 2, [1, 7], "(1)"), (.paragraph 18 2, [1, 6], "") ]

/-- The bearers of the first provision of the article paragraph. -/
def articleBearers (t : Target) : List Actor :=
  ((Articles.provisions.find? fun p => p.target == t && p.part == "").map (·.bearers)).getD []

/-- A bearer of the Annex is one of the article's, or, in section 4 (passenger services only),
    a railway undertaking where the article binds passenger railway undertakings. -/
def covered (bs : List Actor) (sec : Nat) (a : Actor) : Bool :=
  bs.contains a ||
    (sec == 4 && a == .railwayUndertaking && bs.contains .passengerRailwayUndertaking)

/-- Each article paragraph refers to the points of its implementations (as recorded in
    `Specs.Tel.Articles`), and the Annex binds no other party than the article, but in one
    place: point 2.6.1(3) binds "where relevant other data holders" to grant access to train
    traffic data, where Article 5(1) binds only infrastructure managers and operators of rail
    freight service facilities.  An addition, not a contradiction. -/
theorem annex_bearers_within_articles :
    implementations.all (fun i => Articles.provisions.any fun p => p.target == i.1 &&
      p.refs.any fun r => match r with
        | .point q => q.isPrefixOf i.2.1
        | _ => false) = true ∧
    (implementations.filterMap fun i =>
      let extra := (((at? provisions i.2.1 i.2.2).map (·.bearers)).getD []).filter
        fun a => !covered (articleBearers i.1) i.2.1.head! a
      if extra.isEmpty then none else some (i.2.1, i.2.2, extra)) =
      [([2, 6, 1], "(3)(a)", [.dataHolder])] := by
  decide +kernel

/-! ## Findings -/

/-- Finding (TEL-5): point 2.3.4(5) counts as allocated "a train path confirmed by the applicant
    in accordance with point (1)".  Point (1) only specifies the 'PathConfirmedMessage'; the
    applicant confirms under point (2). -/
theorem tel5_confirmation_is_point_2 :
    (exchanges.filter (·.messages.contains .pathConfirmed)).map (fun e => (e.point, e.part, e.senders)) =
      [([2, 3, 4], "(2)", [.applicant])] ∧
    (at? provisions [2, 3, 4] "(1)").map (fun p => (p.kind, p.bearers)) = some (.requirement, []) := by
  decide +kernel

#guard occursIn "confirmed by the applicant in accordance with point (1)" (wordsAt [2, 3, 4] "(5)")

/-- Finding (TEL-6): point 4.4.1(5) sets accessibility requirements for the "website and mobile
    applications used to display the conditions of carriage pursuant to points (4) and (5)",
    that is, to itself.  The provisions that make someone display the conditions are points (3)
    (railway undertakings, on their website) and (4) (retailers, on their website and mobile
    applications); point (5) binds no one. -/
theorem tel6_point_4_4_1_5_cites_itself :
    ["(3)", "(4)", "(5)"].map (fun x => (at? provisions [4, 4, 1] x).map (fun p => (p.kind, p.bearers))) =
      [some (.obligation, [.railwayUndertaking]), some (.obligation, [.retailer]),
       some (.requirement, [])] := by
  decide +kernel

#guard occursIn "display the conditions of carriage pursuant to points (4) and (5)" (wordsAt [4, 4, 1] "(5)")
#guard occursIn "display" (wordsAt [4, 4, 1] "(3)") && occursIn "display" (wordsAt [4, 4, 1] "(4)")

/-- Finding (TEL-7): point 4.9(d) bases the data shared with other modes on "the messages
    referred to in point 2.6.1(1)".  Point 2.6.1(1) refers to no message: the train traffic
    messages are listed in point 2.6.1(2). -/
theorem tel7_messages_are_in_point_2_6_1_2 :
    (specs.filter (·.point == [2, 6, 1])).map (·.part) = ["(2)"] ∧
    (at? provisions [2, 6, 1] "(1)").map (·.kind) = some .rule := by
  decide +kernel

#guard occursIn "messages referred to in point 2.6.1(1)." (wordsAt [4, 9] "(d)")
#guard !occursIn "essage" (wordsAt [2, 6, 1] "(1)")

/-- Finding (TEL-8): of the places where a message is sent, two print its name differently from
    its specification: point 2.6.5(2) "‘TrainDelay CauseMessage’", with a space, and point
    2.6.6(2)(a) "‘TrainRunningInterruptionMessage;", without the closing quotation mark.  The
    other exchanges print each name between quotation marks as specified, or use a collective
    name. -/
def misprintedIn (e : Exchange) : Bool :=
  !e.byReference && e.messages.any fun m =>
    !occursIn ("‘" ++ m.name ++ "’") (wordsAt e.point e.part) &&
      !m.alt.any (occursIn · (wordsAt e.point e.part))

def misprinted : List (PointNo × String) :=
  (exchanges.filter misprintedIn).map fun e => (e.point, e.part)

#guard misprinted == [([2, 6, 5], "(2)"), ([2, 6, 6], "(2)(a)")]

/-- The two misprints, in short quotes the kernel can read. -/
def qDelayCauseMisprint : Source :=
  q "Annex, point 2.6.5(2)" "shall send a ‘TrainDelay CauseMessage’ to provide information"

def qInterruptionMisprint : Source :=
  q "Annex, point 2.6.6(2)(a)"
    "where the length of the delay is not known: a ‘TrainRunningInterruptionMessage;"

/- The short quotes are words of the provisions recorded at those places. -/
#guard occursIn qDelayCauseMisprint.quote (wordsAt [2, 6, 5] "(2)") &&
  occursIn qInterruptionMisprint.quote (wordsAt [2, 6, 6] "(2)(a)")

/-- Finding (TEL-8), proved on the two places `misprinted` finds: point 2.6.5(2) prints the
    'TrainDelayCauseMessage' of point 2.6.5(1) with a space, point 2.6.6(2)(a) opens the
    quotation of the 'TrainRunningInterruptionMessage' and closes it with a semicolon. -/
theorem tel8_message_names_misprinted :
    occursIn "‘TrainDelay CauseMessage’" qDelayCauseMisprint.quote = true ∧
    occursIn ("‘" ++ Message.trainDelayCause.name ++ "’") qDelayCauseMisprint.quote = false ∧
    occursIn ("‘" ++ Message.trainRunningInterruption.name ++ ";") qInterruptionMisprint.quote
      = true ∧
    occursIn (Message.trainRunningInterruption.name ++ "’") qInterruptionMisprint.quote = false := by
  decide +kernel

/-! ## Sources -/

def sources : List Source :=
  provisions.flatMap (·.sources) ++ citations.map (·.source) ++ appendixB.map (·.source) ++
    appendixBTesting.map (·.2.2) ++ forecastEvents.map (·.2.2) ++ tableSources ++
    appendixTableSources ++ [qDelayCauseMisprint, qInterruptionMisprint]

theorem sources_filed : sources.all (·.file == fileTel.name) = true := by decide +kernel

end LeanTsiRailways.Specs.Tel.Annex
