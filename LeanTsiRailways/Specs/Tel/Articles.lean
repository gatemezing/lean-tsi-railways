import LeanTsiRailways.Specs.Tel

/-!
  # TEL TSI: the articles

  `LeanTsiRailways.Specs.Tel.Articles`: the enacting terms of Implementing Regulation
  (EU) 2026/253, Articles 1 to 27, read in `sources/OJ_L_202600253_EN_TXT.pdf`.

  What is translated:
  * the scope (Article 2(1)): six processes, and the traffic each concerns;
  * the 47 defined terms of Article 3, by number;
  * every paragraph of every article as one or more `Provision`s: its kind (obligation,
    permission, requirement without a named bearer, exception, rule), who it binds, the
    processes it names, the provisions of the act it refers to, its deadline, the provisions
    whose output it needs, and the words read;
  * the date from which each provision applies (Article 27, point by point).

  Every structured fact is held to the words read: an obligation's words contain "shall", each
  bearer's name and each process's name occurs in them (case and spaces ignored), and each
  deadline is printed in them.  `tools/verify_sources.py` checks that the words are in the PDF.
  The references a provision makes are not checked against its words: they are checked, article
  by article, against the references `tools/oj_extract.py` found in the text
  (`refs_agree_with_layout`), so a reference is wrong only if the reading by hand and the
  extractor are wrong together.

  What the checks cannot catch: a bearer named in the words but in another role (the Agency as
  the one informed, not the one informing), and an action misread.  The words are given with
  every provision so that a reader can judge.

  Not translated: what the obligations require in substance (the data, the Annex points they
  refer to), and the subparagraphs and points that add no bearer, kind or date to their
  paragraph (listed in `coverage/tel.md`).
-/

namespace LeanTsiRailways.Specs.Tel.Articles

open LeanTsiRailways.Core LeanTsiRailways.Register

/-- Words read in the TEL TSI. -/
def q (place words : String) : Source := fileTel.quote place words

/-! ## Scope (Article 2(1)) -/

/-- The rail transport services a process of Article 2(1) concerns. -/
inductive Traffic where
  | both
  | freight
  | passenger
  deriving DecidableEq, Repr

/-- The processes of Article 2(1). -/
inductive Process where
  /-- Article 2(1)(a)(i). -/
  | capacityManagement
  /-- Article 2(1)(a)(ii). -/
  | trainPreparation
  /-- Article 2(1)(a)(iii). -/
  | trafficManagement
  /-- Article 2(1)(b). -/
  | freightWagons
  /-- Article 2(1)(c)(i). -/
  | ticketing
  /-- Article 2(1)(c)(ii). -/
  | travelInformation
  deriving DecidableEq, Repr

namespace Process

def all : List Process :=
  [.capacityManagement, .trainPreparation, .trafficManagement, .freightWagons, .ticketing,
   .travelInformation]

/-- The name the act gives the process. -/
def name : Process → String
  | .capacityManagement => "capacity management"
  | .trainPreparation => "train preparation"
  | .trafficManagement => "traffic management"
  | .freightWagons => "management of freight wagons and their load"
  | .ticketing => "rail ticketing"
  | .travelInformation => "rail passenger travel information"

def traffic : Process → Traffic
  | .capacityManagement | .trainPreparation | .trafficManagement => .both
  | .freightWagons => .freight
  | .ticketing | .travelInformation => .passenger

end Process

def qScope : Source := q "Article 2(1)"
  "This Regulation applies to ‘telematics applications for passenger and freight services’ referred to in point 1(b), third indent, of Annex II to Directive (EU) 2016/797"
def qScopeA : Source := q "Article 2(1)(a)"
  "(a) as regards both freight and passenger rail transport services: (i) capacity management; (ii) train preparation; (iii) traffic management;"
def qScopeB : Source := q "Article 2(1)(b)"
  "(b) as regards freight rail transport services only: management of freight wagons and their load;"
def qScopeC : Source := q "Article 2(1)(c)"
  "(c) as regards passenger rail transport services only:"
/-- The points (i) and (ii) of Article 2(1)(c), quoted apart: the text read puts the number
    of the next paragraph between them and the words before. -/
def qScopeC2 : Source := q "Article 2(1)(c)"
  "(i) rail ticketing; (ii) rail passenger travel information."

namespace Traffic

/-- The point of Article 2(1) that lists the processes of this traffic. -/
def sources : Traffic → List Source
  | .both => [qScopeA]
  | .freight => [qScopeB]
  | .passenger => [qScopeC, qScopeC2]

/-- The words of that point. -/
def text (t : Traffic) : String := " ".intercalate (t.sources.map (·.quote))

/-- The words of that point that say which traffic. -/
def words : Traffic → String
  | .both => "as regards both freight and passenger rail transport services"
  | .freight => "as regards freight rail transport services only"
  | .passenger => "as regards passenger rail transport services only"

/-- A party limited to this traffic takes part in a process of traffic `t`. -/
def admits : Traffic → Traffic → Bool
  | .both, _ => true
  | .freight, t => t != .passenger
  | .passenger, t => t != .freight

end Traffic

/-- Each process is listed, by name, in the point of Article 2(1) for its traffic. -/
theorem scope_quoted :
    Process.all.all (fun p =>
      occursIn p.name p.traffic.text && occursIn p.traffic.words p.traffic.text) = true := by
  decide +kernel

/-! ## Definitions (Article 3) -/

/-- Article 3: the number and the term of each definition.  Where a definition gives two terms
    or an abbreviation (points 22, 25, 46) the first term is recorded. -/
def definitions : List (Nat × String) :=
  [(1, "data"), (2, "data sharing"), (3, "rail ticketing"), (4, "rail product"), (5, "ticket"),
   (6, "reservation"), (7, "rail transport service"),
   (8, "operator of rail freight service facility"), (9, "telematics stakeholder"),
   (10, "Union bodies"), (11, "public sector body"), (12, "data holder"),
   (13, "data recipient"), (14, "access to data"), (15, "national access point"),
   (16, "ERA Ontology"), (17, "data element"), (18, "reference data"), (19, "metadata"),
   (20, "multi-network process"), (21, "direct rail transport service"),
   (22, "application programming interface"), (23, "station manager"),
   (24, "minimum connection time"), (25, "person with disabilities"), (26, "journey"),
   (27, "public departure time"), (28, "public arrival time"), (29, "working timetable"),
   (30, "meta station"), (31, "access node"), (32, "applicant"), (33, "passenger timetable"),
   (34, "shunting movement"), (35, "freight customer"), (36, "intermodal transport operator"),
   (37, "consignment note"), (38, "distributor"), (39, "journey planner"), (40, "issuer"),
   (41, "attributing system"), (42, "retailer"), (43, "tariff"), (44, "offer"),
   (45, "yielded price"), (46, "ticket control organisation"), (47, "data quality")]

/-- The words that open a definition: "(9) ‘telematics stakeholder’". -/
def definitionSource (d : Nat × String) : Source :=
  q s!"Article 3, point ({d.1})" s!"({d.1}) ‘{d.2}’"

/-- The definitions are numbered 1 to 47 without a gap, and no term is defined twice. -/
theorem definitions_numbered :
    definitions.map (·.1) = List.range' 1 47 ∧
    (definitions.map (·.2)).eraseDups.length = definitions.length := by
  decide +kernel

/-! ## Who the articles bind -/

/-- The parties the act binds or permits to act: those of the articles, then those that only
    the Annex names (from `applicant` on). -/
inductive Actor where
  | telematicsStakeholder
  | infrastructureManager
  | freightFacilityOperator
  | serviceFacilityOperator
  | railwayUndertaking
  | passengerRailwayUndertaking
  | freightRailwayUndertaking
  | leadRailwayUndertaking
  | stationManager
  | competentAuthority
  | dataHolder
  | passengerOrganisation
  | unionBody
  | publicSectorBody
  | agency
  | commission
  | memberState
  | nationalContactPoint
  | workingParty
  | databaseManager
  | applicant
  | allocationBody
  | vehicleKeeper
  | iluKeeper
  | wagonKeeper
  | distributor
  | retailer
  | issuer
  | ticketControlOrganisation
  | accessibilityEntity
  | dataRecipient
  deriving DecidableEq, Repr

namespace Actor

/-- The parties the articles bind or permit to act. -/
def inArticles : List Actor :=
  [.telematicsStakeholder, .infrastructureManager, .freightFacilityOperator,
   .serviceFacilityOperator, .railwayUndertaking, .passengerRailwayUndertaking,
   .freightRailwayUndertaking, .leadRailwayUndertaking, .stationManager, .competentAuthority,
   .dataHolder, .passengerOrganisation, .unionBody, .publicSectorBody, .agency, .commission,
   .memberState, .nationalContactPoint, .workingParty, .databaseManager]

/-- The parties that only the Annex binds or permits to act. -/
def onlyInAnnex : List Actor :=
  [.applicant, .allocationBody, .vehicleKeeper, .iluKeeper, .wagonKeeper, .distributor,
   .retailer, .issuer, .ticketControlOrganisation, .accessibilityEntity, .dataRecipient]

def all : List Actor := inArticles ++ onlyInAnnex

/-- The party, as the act names it (the term of Article 3 where it defines one). -/
def term : Actor → String
  | .telematicsStakeholder => "telematics stakeholder"
  | .infrastructureManager => "infrastructure manager"
  | .freightFacilityOperator => "operator of rail freight service facility"
  | .serviceFacilityOperator =>
      "operator of service facilities listed in point (2) of Annex II to Directive 2012/34/EU"
  | .railwayUndertaking => "railway undertaking"
  | .passengerRailwayUndertaking => "passenger railway undertaking"
  | .freightRailwayUndertaking => "freight railway undertaking"
  | .leadRailwayUndertaking => "lead railway undertaking"
  | .stationManager => "station manager"
  | .competentAuthority => "competent authority"
  | .dataHolder => "data holder"
  | .passengerOrganisation => "passenger organisation"
  | .unionBody => "Union bodies"
  | .publicSectorBody => "public sector body"
  | .agency => "Agency"
  | .commission => "Commission"
  | .memberState => "Member State"
  | .nationalContactPoint => "national contact point"
  | .workingParty => "working party"
  | .databaseManager => "stakeholder managing an existing database"
  | .applicant => "applicant"
  | .allocationBody => "allocation body"
  | .vehicleKeeper => "vehicle keeper"
  | .iluKeeper => "keeper of intermodal loading units"
  | .wagonKeeper => "keeper of freight wagons"
  | .distributor => "distributor"
  | .retailer => "retailer"
  | .issuer => "issuer"
  | .ticketControlOrganisation => "ticket control organisation"
  | .accessibilityEntity =>
      "entity in charge of collecting, maintaining and exchanging accessibility data"
  | .dataRecipient => "data recipient"

/-- What the words of a provision that binds the party contain, case and spaces ignored: the
    term, or the part of it that singular and plural share ("rail freight service facilit"
    for "operator of rail freight service facility" and "operators of rail freight service
    facilities"). -/
def words : Actor → String
  | .freightFacilityOperator => "rail freight service facilit"
  | .serviceFacilityOperator => "Operators of service facilities"
  | .unionBody => "Union bod"
  | .publicSectorBody => "public sector bod"
  | .nationalContactPoint => "NCP"
  | .workingParty => "working part"
  | .databaseManager => "stakeholders managing those databases"
  | .allocationBody => "allocation bod"
  | .accessibilityEntity => "entity in charge of collecting"
  | a => a.term

/-- Other forms the Annex uses for the party: "holder of that data" (point 2.1.7(1)), "the
    originator of such a forecast" (Appendix E(2), which E(5) calls "a data holder, that is to say
    the originator of the data"), "ILU keepers", and two misprints, "Stations managers" (point 4.2.2.1(1)) and "railways
    undertaking" (point 3.2.3(4)), so that the misprints do not hide the bearer. -/
def alt : Actor → List String
  | .dataHolder => ["holder of", "originator"]
  | .iluKeeper => ["ILU keeper", "keeper of ILUs", "keepers of ILUs"]
  | .stationManager => ["Stations manager"]
  | .railwayUndertaking => ["railways undertaking"]
  | _ => []

/-- The point of Article 3 that defines the term, if any. -/
def defined : Actor → Option Nat
  | .telematicsStakeholder => some 9
  | .freightFacilityOperator => some 8
  | .unionBody => some 10
  | .publicSectorBody => some 11
  | .dataHolder => some 12
  | .stationManager => some 23
  | .applicant => some 32
  | .distributor => some 38
  | .issuer => some 40
  | .retailer => some 42
  | .ticketControlOrganisation => some 46
  | .dataRecipient => some 13
  | _ => none

/-- The traffic the term itself limits the party to. -/
def traffic : Actor → Traffic
  | .freightFacilityOperator | .freightRailwayUndertaking => .freight
  | .passengerRailwayUndertaking | .passengerOrganisation => .passenger
  | .iluKeeper | .wagonKeeper => .freight
  | .distributor | .retailer | .issuer | .ticketControlOrganisation => .passenger
  | _ => .both

end Actor

/-- Every term recorded as defined in Article 3 is the term of that point. -/
theorem defined_terms :
    Actor.all.all (fun a => a.defined.all fun n => definitions.lookup n == some a.term) = true := by
  decide +kernel

/-! ## Provisions -/

/-- What a provision does. -/
inductive Kind where
  /-- "shall": the named parties must act. -/
  | obligation
  /-- "may": the named parties can choose to act. -/
  | permission
  /-- "shall", with no party named: "Access ... shall be public". -/
  | requirement
  /-- Limits where other provisions apply: "shall not apply", "shall only apply". -/
  | exception
  /-- Subject matter, scope, definitions, effects, repeal, dates. -/
  | rule
  deriving DecidableEq, Repr

namespace Kind

/-- A word the provision's words must contain. -/
def word : Kind → String
  | .obligation | .requirement => "shall"
  | .permission => "may"
  | .exception => "apply"
  | .rule => ""

def name : Kind → String
  | .obligation => "obligation"
  | .permission => "permission"
  | .requirement => "requirement"
  | .exception => "exception"
  | .rule => "rule"

end Kind

/-- One provision of the articles: a paragraph, or a part of one. -/
structure Provision where
  /-- The paragraph; the article, when it has no numbered paragraphs. -/
  target : Target
  /-- The part of the paragraph, when the provision is not the whole of it: "(a)", "(b)(ii)",
      "second subparagraph".  Empty for the whole paragraph. -/
  part : String := ""
  kind : Kind
  /-- The parties bound or permitted.  Empty for requirements, exceptions and rules. -/
  bearers : List Actor := []
  /-- The processes of Article 2(1) the words name. -/
  processes : List Process := []
  /-- The provisions of this act the provision refers to (the references of all its
      subparagraphs and points are recorded on the provision of the whole paragraph, or on its
      first part). -/
  refs : List Target := []
  /-- The date printed as the deadline ("By 2 December 2026"). -/
  deadline : Option Date := none
  /-- Provisions whose output this one needs (the template of Article 11(1) for 11(2)). -/
  uses : List Target := []
  /-- The words read: the paragraph's opening words for a part of it, then the part's words. -/
  sources : List Source
  deriving Repr

namespace Provision

variable (p : Provision)

def article : Nat :=
  match p.target with
  | .article n | .paragraph n _ => n
  | _ => 0

/-- "Article 17(2)(b)(ii)", "Article 22", "point 2.3.4(2)". -/
def place : String :=
  let base := match p.target with
    | .paragraph n k => s!"Article {n}({k})"
    | .article n => s!"Article {n}"
    | .point n => s!"point {n.render}"
    | .appendix a => s!"Appendix {a}"
    | _ => "?"
  if (bytes p.part).isEmpty then base
  else if (bytes p.part).head? == some 40 then base ++ p.part else base ++ ", " ++ p.part

/-- All the words read for the provision. -/
def words : String := " ".intercalate (p.sources.map (·.quote))

/-- The kind's word is in the words read, and only obligations and permissions name bearers. -/
def kindQuoted : Bool :=
  occursIn p.kind.word p.words &&
    match p.kind with
    | .obligation | .permission => !p.bearers.isEmpty
    | _ => p.bearers.isEmpty

/-- Every bearer and every process is named in the words read (case and spaces ignored). -/
def named : Bool :=
  p.bearers.all (fun a => (a.words :: a.alt).any fun w => listOccursIn (foldCase w) (foldCase p.words)) &&
    p.processes.all (fun x => listOccursIn (foldCase x.name) (foldCase p.words))

/-- The deadline exists and is printed in the words read ("2 December 2026"). -/
def deadlineQuoted : Bool :=
  p.deadline.all fun d => d.valid && occursIn d.title p.words

/-- The words read come from the file of the TEL TSI.  (That each quote is non-empty and in
    the file is checked by `tools/verify_sources.py`.) -/
def filed : Bool :=
  !p.sources.isEmpty && p.sources.all fun s => s.file == fileTel.name

/-- A bearer limited to one traffic is only given processes of that traffic. -/
def trafficConsistent : Bool :=
  p.bearers.all fun a => p.processes.all fun x => a.traffic.admits x.traffic

/-- The provision is a paragraph, or an article without numbered paragraphs, or a point or an
    appendix (or part of one) of the Annex, of the act. -/
def located : Bool :=
  match p.target with
  | .paragraph n k => Text.text.resolves (.paragraph n k)
  | .article n => Text.articles.any fun a => a.no == n && a.paragraphs.isEmpty
  | .point n => Text.text.resolves (.point n)
  | .appendix a => Text.text.resolves (.appendix a)
  | _ => false

/-- `u` names this provision: its paragraph, or its article. -/
def isNamedBy (u : Target) : Bool :=
  p.target == u || u == .article p.article

end Provision

/-! ### Chapter 1: general provisions (Articles 1 to 3) -/

/-- Articles 1 to 3. -/
def chapter1 : List Provision :=
  [ { target := .article 1, kind := .rule,
      sources := [q "Article 1"
        "This Regulation lays down common, specific and interface requirements for the interoperability of data sharing in rail transport"] },
    { target := .paragraph 2 1, kind := .rule, processes := Process.all,
      sources := [qScope, qScopeA, qScopeB, qScopeC, qScopeC2] },
    { target := .paragraph 2 2, kind := .rule,
      sources := [q "Article 2(2)"
        "This Regulation applies to the Union rail system as defined in Article 2, point (1), of Directive (EU) 2016/797."] },
    { target := .paragraph 2 3, kind := .exception,
      sources := [q "Article 2(3)"
        "This Regulation does not apply to rail transport services leaving or entering the Union to or from a third country which are not subject to similar rules under an international agreement."] },
    { target := .paragraph 2 3, part := "second sentence", kind := .permission,
      bearers := [.telematicsStakeholder],
      sources := [q "Article 2(3)"
        "However, telematics stakeholders may apply alternative measures between the border and the border station designated for cross-border operations."] },
    { target := .article 3, kind := .rule, refs := [.paragraph 2 1, .point [2], .point [4]],
      sources := [q "Article 3" "For the purposes of this Regulation, the following definitions apply:"] } ]

/-! ### Chapter 2: general rules and principles (Articles 4 to 15) -/

def q8_1 : Source := q "Article 8(1)"
  "The Agency shall maintain a common central repository as a single source of common Union rail data for telematics. The repository shall be made available to the public and shall store all the following information:"

def q14_5 : Source := q "Article 14(5)"
  "For multi-network processes in the areas of capacity management, train preparation and traffic management:"

/-- Articles 4 to 7: data sharing, access to data, cybersecurity and data format. -/
def articles4to7 : List Provision :=
  [ { target := .paragraph 4 1, kind := .obligation, bearers := [.telematicsStakeholder],
      refs := [.paragraph 2 1],
      sources := [q "Article 4(1)"
        "Where telematics stakeholders involved in the same rail transport services and related processes referred to in Article 2(1) have rights or obligations deriving from legal or contractual provisions for those processes, they shall grant each other access for use or share the data specified in the Annex that are necessary to carry out those processes."] },
    { target := .paragraph 4 1, part := "second subparagraph", kind := .rule,
      sources := [q "Article 4(1), second subparagraph"
        "Except for the processes referred to in Article 2(1), point (c)(i), the rights and obligations referred to in the first subparagraph may also result from the operational responsibility in those processes, of any entity involved."] },
    { target := .paragraph 4 2, kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [q "Article 4(2)"
        "Upon reasoned request of the Commission, a Union body or a public sector body, telematics stakeholders that hold data specified in the Annex shall grant free of charge direct access to specific raw data for one of the following purposes:"] },
    { target := .paragraph 5 1, kind := .obligation,
      bearers := [.infrastructureManager, .freightFacilityOperator],
      processes := [.trafficManagement],
      refs := [.article 4, .paragraph 4 1, .paragraph 14 5, .point [2, 3, 10], .point [2, 5, 1],
               .point [2, 6], .point [2, 7]],
      sources := [q "Article 5(1)"
        "In addition to the obligations set out in Article 4 of this Regulation, each infrastructure manager or, where relevant, an operator of rail freight service facilities shall grant telematics stakeholders pursuant to Article 4(1) access via a common Union web user interface (‘web UI’) in the area of traffic management referred to in Article 14(5) of this Regulation"] },
    { target := .paragraph 5 2, kind := .requirement, refs := [.paragraph 5 1],
      sources := [q "Article 5(2)"
        "Access to the data referred to in paragraph 1 shall be public and free of charge via a publicly accessible common Union web UI."] },
    { target := .paragraph 5 3, kind := .exception, refs := [.paragraph 5 2],
      sources := [q "Article 5(3)"
        "Paragraph 2 shall not apply to transport of dangerous goods subject to the provisions of Directive 2008/68/EC"] },
    { target := .paragraph 5 4, kind := .exception, refs := [.paragraph 5 2, .paragraph 5 1],
      sources := [q "Article 5(4)"
        "In the case of freight rail transport services, paragraph 2 shall only apply where a freight railway undertaking chooses",
        q "Article 5(4)"
        "to disclose the data referred to in paragraph 1 in respect of some or all of its transport services on a voluntary basis."] },
    { target := .paragraph 5 5, kind := .requirement, refs := [.paragraph 5 1],
      sources := [q "Article 5(5)"
        "The common Union web UI referred to in paragraph 1 shall ensure an automated implementation of the access",
        q "Article 5(5)"
        "restrictions and limitations referred to in this Article as specified by the data holder."] },
    { target := .paragraph 5 6, kind := .exception,
      sources := [q "Article 5(6)"
        "The provisions of this Article shall neither apply to rail transport services for the armed forces nor to other rail transport services subject to security measures adopted by a Member State where such services are operated."] },
    { target := .paragraph 6 1, kind := .obligation,
      bearers := [.passengerRailwayUndertaking, .competentAuthority, .dataHolder],
      refs := [.point [4, 2, 1], .point [4, 4]],
      sources := [q "Article 6(1)"
        "Each passenger railway undertaking, or, where relevant, the competent authority as defined in Article 2, point (b), of Regulation (EC) No 1370/2007",
        q "Article 6(1)"
        "or the data holder, shall grant public and free of charge access to data specified in points 4.2.1 and 4.4 of the Annex regarding the passenger timetable of the rail transport service that it operates and for corresponding conditions of carriage, respectively."] },
    { target := .paragraph 6 1, part := "second subparagraph", kind := .requirement,
      sources := [q "Article 6(1), second subparagraph"
        "Access shall be granted at least via the national access points in accordance with the specifications and access conditions set out in the Annex."] },
    { target := .paragraph 6 2, kind := .obligation,
      bearers := [.stationManager, .infrastructureManager, .dataHolder],
      refs := [.point [4, 2, 2]],
      sources := [q "Article 6(2)"
        "Each station manager, or, where relevant, the infrastructure manager or another entity designated by one of them or by the Member State, as data holder, shall grant public and free of charge access to data specified in point 4.2.2 of the Annex regarding connection times between access nodes."] },
    { target := .paragraph 6 2, part := "second subparagraph", kind := .requirement,
      sources := [q "Article 6(2), second subparagraph"
        "Access shall be granted at least via the national access points in accordance with the specifications and access conditions set out in the Annex."] },
    { target := .paragraph 6 3, kind := .obligation,
      bearers := [.passengerRailwayUndertaking, .dataHolder], refs := [.point [4, 3]],
      sources := [q "Article 6(3)"
        "Where a passenger railway undertaking, or where relevant the data holder, has rights or obligations deriving from contractual provisions to grant access to its tariff data that access shall be granted to all its tariffs at least via the national access points in accordance with the specifications and access conditions set out in point 4.3 of the Annex."] },
    { target := .paragraph 6 3, part := "second subparagraph", kind := .rule,
      sources := [q "Article 6(3), second subparagraph"
        "Additional terms and conditions for direct access to and commercial use of that data may be agreed on a contractual basis."] },
    { target := .paragraph 6 4, kind := .obligation, bearers := [.passengerRailwayUndertaking],
      refs := [.point [4, 5]],
      sources := [q "Article 6(4)"
        "Where a distributor has rights or obligations deriving from contractual provisions to access availability and reservation data of the rail products of a passenger railway undertaking, including for yielded prices, that access shall be granted by that railway undertaking at least through a direct connection to its attributing system in accordance with the specifications set out in point 4.5 of the Annex."] },
    { target := .paragraph 6 4, part := "second subparagraph", kind := .requirement,
      sources := [q "Article 6(4), second subparagraph"
        "Additional terms and conditions for direct access to and use of that data shall be agreed on a contractual basis."] },
    { target := .paragraph 6 5, kind := .rule, refs := [.article 4],
      sources := [q "Article 6(5)" "This Article shall apply in addition to the obligations set out in Article 4."] },
    { target := .paragraph 7 1, kind := .obligation,
      bearers := [.telematicsStakeholder, .unionBody, .publicSectorBody], refs := [.article 9],
      sources := [q "Article 7(1)"
        "Telematics stakeholders, Union bodies and public sector bodies involved in the implementation of this Regulation shall be identified through a single identifier of their organisation assigned and validated in accordance with Article 9."] },
    { target := .paragraph 7 2, kind := .obligation, bearers := [.telematicsStakeholder],
      refs := [.point [1, 3]],
      sources := [q "Article 7(2)"
        "Where a telematics stakeholder shares and grants access to data pursuant to this Regulation, it shall ensure that the communication networks and protocols, systems, interfaces or databases it uses comply with the cybersecurity measures set out in point 1.3 of the Annex."] },
    { target := .paragraph 7 3, kind := .obligation, bearers := [.telematicsStakeholder],
      refs := [.point [1, 4]],
      sources := [q "Article 7(3)"
        "Where a telematics stakeholder shares and grants access to data pursuant to this Regulation, it shall comply with the semantics specified in the data catalogue elements as subsets of the ERA Ontology and the data sequence referred to in point 1.4 of the Annex."] },
    { target := .paragraph 7 4, kind := .obligation, bearers := [.agency],
      sources := [q "Article 7(4)"
        "The Agency shall ensure that the ERA Ontology and associated specific data catalogue elements reflect regulatory and technical developments affecting the Union rail system."] } ]

/-- Articles 8 to 10: the common central repository, common reference data, data quality.
    Article 8(1) is split into its points, which apply from different dates (Article 27(2)(a)
    and 27(4)(a)). -/
def articles8to10 : List Provision :=
  [ { target := .paragraph 8 1, part := "(a)", kind := .obligation, bearers := [.agency],
      refs := [.point [1, 4]],
      sources := [q8_1, q "Article 8(1)(a)"
        "(a) metadata and associated specific data catalogue elements, that are referred to in point 1.4 of the Annex as a subset of the ERA Ontology, specifying the content and the structure of the data;"] },
    { target := .paragraph 8 1, part := "(b)", kind := .obligation, bearers := [.agency],
      refs := [.point [1, 3]],
      sources := [q8_1, q "Article 8(1)(b)"
        "(b) a list of certification authorities for public key infrastructure (‘PKI’) established in accordance with the requirements set out in point 1.3 of the Annex;"] },
    { target := .paragraph 8 1, part := "(c)", kind := .obligation, bearers := [.agency],
      refs := [.article 9],
      sources := [q8_1, q "Article 8(1)(c)" "(c) common reference data, referred to in Article 9, managed by the Agency;"] },
    { target := .paragraph 8 1, part := "(d)", kind := .obligation, bearers := [.agency],
      refs := [.point [3, 3]],
      sources := [q8_1, q "Article 8(1)(d)"
        "(d) a link to access the source of freight specific reference data, referred to in point 3.3 of the Annex, managed by the rail sector."] },
    { target := .paragraph 8 2, kind := .obligation, bearers := [.agency],
      sources := [q "Article 8(2)"
        "The Agency shall enable any telematics stakeholder to subscribe to automated notifications regarding any update to the information associated with the common central repository."] },
    { target := .paragraph 8 3, kind := .permission, bearers := [.telematicsStakeholder],
      sources := [q "Article 8(3)"
        "A telematics stakeholder may replicate for its own operational use the data available in the common central repository."] },
    { target := .paragraph 8 4, kind := .obligation, bearers := [.agency, .telematicsStakeholder],
      refs := [.point [1, 2], .point [4, 8]],
      sources := [q "Article 8(4)"
        "The Agency and each telematics stakeholder responsible for common reference data in accordance with points 1.2, and 4.8 of the Annex shall take the following steps:"] },
    { target := .paragraph 9 1, kind := .obligation, bearers := [.agency],
      sources := [q "Article 9(1)"
        "The Agency shall provide telematics stakeholders with web applications to allow them to submit requests for the assignment of codes and the updating of associated data elements."] },
    { target := .paragraph 9 1, part := "second subparagraph", kind := .obligation,
      bearers := [.agency],
      sources := [q "Article 9(1), second subparagraph"
        "The Agency shall define and publish a user manual describing the different functions of the web applications."] },
    { target := .paragraph 9 2, kind := .obligation, bearers := [.agency],
      sources := [q "Article 9(2)"
        "The Agency shall define, publish and apply the procedures for managing requests to assign codes and update of associated data elements, including associated language arrangements in accordance with Article 74 of Regulation (EU) 2016/796 and deadlines."] },
    { target := .paragraph 9 3, kind := .obligation, bearers := [.agency],
      refs := [.article 2, .point [1, 2, 1], .point [1, 2, 2], .point [4, 8]],
      sources := [q "Article 9(3)"
        "The Agency shall manage and assign common reference data in the form of single reference identifiers (‘codes’), used or intended to be used by telematics stakeholders in respect of the processes referred to in Article 2 (1) to identify the following data elements:"] },
    { target := .paragraph 9 4, kind := .obligation, bearers := [.telematicsStakeholder],
      refs := [.point [1, 2]],
      sources := [q "Article 9(4)"
        "A telematics stakeholder shall submit to the Agency requests for the assignment of codes. The request shall be in accordance with the specifications for common reference data set out in point 1.2 of the Annex."] },
    { target := .paragraph 9 5, kind := .obligation, bearers := [.agency],
      sources := [q "Article 9(5)"
        "the Agency shall assign a location code as a virtual extension of the rail network (‘virtual location code’) in the following cases:"] },
    { target := .paragraph 9 6, kind := .obligation, bearers := [.agency],
      sources := [q "Article 9(6)"
        "The Agency shall ensure that the position of the location codes assigned is specified in relation to the relevant infrastructure data available in the register of the railway infrastructure (the ‘RINF’)"] },
    { target := .paragraph 9 7, kind := .obligation,
      bearers := [.infrastructureManager, .freightFacilityOperator], deadline := some ⟨2026, 9, 2⟩,
      sources := [q "Article 9(7)"
        "By 2 September 2026, each infrastructure manager and each operator of rail freight service facilities, or another competent entity established in the Union designated by either, shall specify the position of the location codes, assigned to them before the entry into force of this Regulation, relative to the relevant infrastructure data available in the RINF."] },
    { target := .paragraph 9 8, kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [q "Article 9(8)"
        "Where, for passenger rail transport services, a telematics stakeholder refers to an access node or a data holder via national access points, it shall use the common reference data managed and assigned by the Agency pursuant this Article as European identifiers (‘EU-Ids’)."] },
    { target := .paragraph 10 1, kind := .obligation, bearers := [.agency, .telematicsStakeholder],
      refs := [.point [1, 5]],
      sources := [q "Article 10(1)"
        "The Agency and each telematics stakeholder shall ensure that their reference data comply with the data quality criteria and nominal values set out in point 1.5 of the Annex and meet an appropriate level of integrity and reliability."] },
    { target := .paragraph 10 2, kind := .obligation, bearers := [.telematicsStakeholder],
      refs := [.paragraph 10 1, .point [1, 5]],
      sources := [q "Article 10(2)"
        "Where a telematics stakeholder shares or grants access to data pursuant to this Regulation, it shall ensure that that data meets an appropriate level of integrity and reliability and contains the reference data referred to in paragraph 1.",
        q "Article 10(2)"
        "It shall also endeavour to comply with the nominal values set out in point 1.5 of the Annex with a margin of tolerance of 5% for each of the data quality criteria set out in that point."] },
    { target := .paragraph 10 3, kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [q "Article 10(3)"
        "Each telematics stakeholder shall ensure that data replicated from the common central repository preserves the same quality level."] },
    { target := .paragraph 10 4, kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [q "Article 10(4)"
        "Where a telematics stakeholder shares or grants access to data pursuant to this Regulation, it shall perform quality assurance checks. Any deficiencies identified in the data quality shall be corrected as soon as possible."] },
    { target := .paragraph 10 5, kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [q "Article 10(5)"
        "Each telematics stakeholder shall establish processes for recurrent quality assurance checks against each of the data quality criteria, for at least a selection of routes and locations of reference."] } ]

/-- Articles 11 to 15: network-specific requirements, updates to specifications, the lead
    railway undertaking, telematics applications, stations. -/
def articles11to15 : List Provision :=
  [ { target := .paragraph 11 1, kind := .obligation, bearers := [.agency],
      refs := [.paragraph 12 1],
      sources := [q "Article 11(1)"
        "The Agency shall establish and publish a template to collect non harmonised data requirements applied or intended to be applied by telematics stakeholders, as part of the change control management procedure referred to in Article 12(1)."] },
    { target := .paragraph 11 2, kind := .obligation, bearers := [.infrastructureManager],
      refs := [.paragraph 12 1, .paragraph 11 1], deadline := some ⟨2026, 12, 2⟩,
      uses := [.paragraph 11 1, .paragraph 12 1],
      sources := [q "Article 11(2)"
        "By 2 December 2026, each infrastructure manager shall share with the Agency, as part of the change control management procedure referred to in Article 12(1), the network-specific data requirements it applies or intends to apply and a justification thereof using the template referred to in paragraph 1."] },
    { target := .paragraph 11 2, part := "second subparagraph", kind := .obligation,
      bearers := [.memberState],
      sources := [q "Article 11(2), second subparagraph"
        "Each Member State shall ensure that infrastructure managers under its responsibility comply with the provisions set out in the first subparagraph."] },
    { target := .paragraph 11 3, kind := .obligation, bearers := [.agency],
      refs := [.paragraph 12 1, .appendix "C", .point [5]],
      sources := [q "Article 11(3)"
        "As part of the change control management procedure referred to in Article 12(1) of this Regulation and based on the information collected, the Agency shall, where justified, update the corresponding harmonised specifications referenced in Appendix C of the Annex to this Regulation or recommend to the Commission"] },
    { target := .paragraph 11 4, kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [q "Article 11(4)"
        "Telematics stakeholders shall only apply data requirements that are harmonised pursuant to this Regulation or listed as a specific case."] },
    { target := .paragraph 12 1, kind := .obligation, bearers := [.agency], refs := [.appendix "C"],
      sources := [q "Article 12(1)"
        "The Agency shall establish, publish and apply a change control management procedure to update and maintain the harmonised specifications referenced in Appendix C of the Annex."] },
    { target := .paragraph 12 2, kind := .obligation, bearers := [.agency],
      sources := [q "Article 12(2)"
        "Where the Agency issues opinions pursuant to Article 10, paragraphs 2 and 3, or Article 19(1), point (d), of Regulation (EU) 2016/796 identifying changes constituting acceptable means of compliance, it shall, where relevant, propose implementation dates for their application."] },
    { target := .paragraph 12 3, kind := .obligation, bearers := [.agency], refs := [.paragraph 12 2],
      sources := [q "Article 12(3)"
        "The Agency shall keep Member States informed of its activities pursuant to paragraph 2 of this Article through the committee referred to in Article 51(1) of Directive (EU) 2016/797."] },
    { target := .paragraph 13 1, kind := .obligation, bearers := [.railwayUndertaking],
      refs := [.paragraph 2 1, .point [2, 1], .point [2, 3], .point [4, 2], .point [3, 2],
               .point [3, 1, 1]],
      sources := [q "Article 13(1)"
        "Where a direct rail transport service is operated or intended to be operated by several railway undertakings, those undertakings shall designate one of them, or another competent entity established in the Union, to be a lead railway undertaking, for the entire service for the following tasks that are part of the processes referred to in Article 2(1):"] },
    { target := .paragraph 13 2, kind := .permission, bearers := [.railwayUndertaking],
      refs := [.paragraph 13 1],
      sources := [q "Article 13(2)"
        "The railway undertakings referred to in paragraph 1 may distribute the tasks referred to in paragraph 1 or part of them to more than one undertaking or competent entity, each acting as the lead railway undertaking in relation to one or more tasks it is responsible for."] },
    { target := .paragraph 13 3, kind := .rule,
      sources := [q "Article 13(3)"
        "Where a direct rail transport service, with or without intermediate stops, is operated or intended to be operated by a single railway undertaking, that undertaking shall be the lead railway undertaking."] },
    { target := .paragraph 13 4, kind := .obligation, bearers := [.leadRailwayUndertaking],
      refs := [.paragraph 13 1],
      sources := [q "Article 13(4)"
        "A lead railway undertaking responsible for the tasks referred to in paragraph 1, shall act as single point of contact for ensuring the consistency and the integration of the data that is shared or made accessible pursuant to this Regulation by the relevant data holders."] },
    { target := .paragraph 14 1, kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [q "Article 14(1)"
        "Where a telematics stakeholder shares or grants access to data pursuant to this Regulation, it shall use a telematics application."] },
    { target := .paragraph 14 2, kind := .obligation, bearers := [.telematicsStakeholder],
      refs := [.point [1, 7]],
      sources := [q "Article 14(2)"
        "Each telematics stakeholder shall ensure that the telematics applications it uses or to which it provides access for use comply with the specifications set out in point 1.7 of the Annex and ensures non-discriminatory data sharing."] },
    { target := .paragraph 14 3, kind := .permission, bearers := [.telematicsStakeholder],
      sources := [q "Article 14(3)"
        "Two or more telematics stakeholders may jointly use or jointly provide access for use to one telematics application."] },
    { target := .paragraph 14 4, kind := .obligation, bearers := [.infrastructureManager],
      processes := [.capacityManagement, .trainPreparation, .trafficManagement],
      refs := [.paragraph 14 5],
      sources := [q "Article 14(4)"
        "In the areas of capacity management, train preparation and traffic management, each infrastructure manager shall both use an API and provide access for use to web UIs for its network"] },
    { target := .paragraph 14 4, part := "second subparagraph", kind := .permission,
      bearers := [.memberState],
      sources := [q "Article 14(4), second subparagraph"
        "Where there is more than one infrastructure manager in a Member State, that Member State may require those infrastructure managers to jointly use such an API and jointly provide access for use to web UIs for their networks."] },
    { target := .paragraph 14 4, part := "second subparagraph, second sentence",
      kind := .obligation, bearers := [.memberState],
      sources := [q "Article 14(4), second subparagraph"
        "In that case, the Member State concerned shall appoint one infrastructure manager responsible for the joint deployment of those telematics applications."] },
    { target := .paragraph 14 4, part := "third subparagraph", kind := .rule,
      sources := [q "Article 14(4), third subparagraph"
        "The API and web UIs referred to in the first subparagraph of this paragraph may also be the common Union applications required for multi-network processes pursuant to paragraph 5."] },
    { target := .paragraph 14 5, part := "(a)", kind := .obligation,
      bearers := [.infrastructureManager],
      processes := [.capacityManagement, .trainPreparation, .trafficManagement],
      sources := [q14_5, q "Article 14(5)(a)"
        "(a) infrastructure managers shall jointly use a common Union API and jointly provide access for use to common Union web UIs;"] },
    { target := .paragraph 14 5, part := "(b)", kind := .permission,
      bearers := [.freightFacilityOperator],
      processes := [.capacityManagement, .trainPreparation, .trafficManagement],
      sources := [q14_5, q "Article 14(5)(b)"
        "(b) operators of rail freight service facilities may jointly use a common Union API and jointly provide access for use to common Union web UIs."] },
    { target := .paragraph 14 6, kind := .permission, bearers := [.freightRailwayUndertaking],
      processes := [.freightWagons],
      sources := [q "Article 14(6)"
        "In the area of the management of freight wagons and their load, freight railway undertakings may jointly use a common Union API and provide access for use to common Union web UIs."] },
    { target := .paragraph 15 1, kind := .obligation,
      bearers := [.stationManager, .infrastructureManager, .dataHolder],
      refs := [.point [4, 2, 2, 1]],
      sources := [q "Article 15(1)"
        "Each station manager, or where relevant the infrastructure manager or another entity designated by one of them, or by the Member State, as the data holder, shall, for the stations under its responsibility, establish",
        q "Article 15(1)"
        "the following minimum connection times in accordance with the requirements set out in point 4.2.2.1 of the Annex"] },
    { target := .paragraph 15 2, kind := .obligation,
      bearers := [.stationManager, .infrastructureManager, .dataHolder],
      sources := [q "Article 15(2)"
        "Each station manager, or where relevant the infrastructure manager or the data holder, shall, for the stations under its responsibility, define the applicable means to connect transport services"] },
    { target := .paragraph 15 3, kind := .obligation,
      bearers := [.stationManager, .infrastructureManager, .dataHolder],
      refs := [.point [4, 7, 1]],
      sources := [q "Article 15(3)"
        "Each station manager, or where relevant the infrastructure manager or the data holder, shall, for the stations under its responsibility, establish in a neutral and non-discriminatory manner, the most appropriate information system to be installed in the station"] },
    { target := .paragraph 15 4, kind := .obligation,
      bearers := [.passengerRailwayUndertaking, .passengerOrganisation, .stationManager,
                  .infrastructureManager, .competentAuthority, .dataHolder],
      refs := [.paragraph 15 1, .paragraph 15 2, .paragraph 15 3],
      sources := [q "Article 15(4)"
        "For the purposes of paragraphs 1, 2 and 3 of this Article, passenger railway undertakings, passenger organisations, station managers, infrastructure managers and, where appropriate, the competent authority as defined in Article 2, point (b), of Regulation (EC) No 1370/2007, or where relevant the data holder, shall cooperate with a station manager"] } ]

/-! ### Chapter 3: implementation (Articles 16 to 23) -/

def qArticle18_6Full : Source := q "Article 18(6)"
  "In the case a justified alleged non-compliance of a telematics application used by a telematic stakeholder, or where there is justified doubt, the Agency shall, on its own initiative or upon request of the Commission, a Union body, a public sector body or a telematics stakeholder, evaluate the correctness of the self-assessment"

def q17_2 : Source := q "Article 17(2)"
  "Until proof of compliance of their telematics applications is provided pursuant to Article 18, telematics stakeholders shall report to the Agency, using the automated web application referred to in paragraph 1"

def q17_2b : Source := q "Article 17(2)(b)" "no later than 2 March 2028:"

/-- Articles 16 to 19: deadlines, monitoring, compliance assessment, innovative solutions.
    Article 17(2) is split into its points, which set different deadlines for different
    parties. -/
def articles16to19 : List Provision :=
  [ { target := .paragraph 16 1, kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [q "Article 16(1)"
        "Each telematics stakeholder shall ensure that any new telematics applications it deploys after the entry into force of this Regulation comply with this Regulation."] },
    { target := .paragraph 16 2, kind := .obligation, bearers := [.telematicsStakeholder],
      refs := [.appendix "G", .paragraph 2 1], deadline := some ⟨2029, 12, 9⟩,
      sources := [q "Article 16(2)"
        "For its existing telematics applications, each telematics stakeholder shall follow the milestones set out in Appendix G of the Annex",
        q "Article 16(2)" "the working timetables for the year 2030 that apply from 9 December 2029."] },
    { target := .paragraph 16 3, kind := .rule, refs := [.paragraph 16 2],
      sources := [q "Article 16(3)"
        "For the purposes of paragraph 2, operators of rail freight service facilities shall benefit from an additional transitional period of 12 months."] },
    { target := .paragraph 16 4, kind := .permission, bearers := [.serviceFacilityOperator],
      sources := [q "Article 16(4)"
        "Operators of service facilities listed in point (2) of Annex II to Directive 2012/34/EU not referred to in other paragraphs of this Article may choose to apply this Regulation on a voluntary basis."] },
    { target := .paragraph 16 5, kind := .rule, refs := [.paragraph 16 2, .paragraph 16 3],
      sources := [q "Article 16(5)" "the deadlines set out in paragraphs 2 and 3 may be extended by 12 months."] },
    { target := .paragraph 17 1, kind := .obligation, bearers := [.agency],
      sources := [q "Article 17(1)"
        "The Agency shall provide a web application supporting telematics stakeholders’ reporting."] },
    { target := .paragraph 17 2, part := "(a)", kind := .obligation,
      bearers := [.infrastructureManager],
      processes := [.capacityManagement, .trainPreparation, .trafficManagement],
      refs := [.article 18, .paragraph 17 1, .appendix "G"], deadline := some ⟨2027, 9, 2⟩,
      uses := [.paragraph 17 1],
      sources := [q17_2, q "Article 17(2)(a)"
        "no later than 2 September 2027, each infrastructure manager shall report in the following areas: (i) capacity management; (ii) train preparation; (iii) traffic management;"] },
    { target := .paragraph 17 2, part := "(b)(i)", kind := .obligation,
      bearers := [.freightRailwayUndertaking], processes := [.trainPreparation, .freightWagons],
      deadline := some ⟨2028, 3, 2⟩, uses := [.paragraph 17 1],
      sources := [q17_2, q17_2b, q "Article 17(2)(b)(i)"
        "(i) each freight railway undertaking shall report in the areas of train preparation and the management of freight wagons and their load;"] },
    { target := .paragraph 17 2, part := "(b)(ii)", kind := .obligation,
      bearers := [.freightFacilityOperator], processes := [.trafficManagement],
      deadline := some ⟨2028, 3, 2⟩, uses := [.paragraph 17 1],
      sources := [q17_2, q17_2b, q "Article 17(2)(b)(ii)"
        "(ii) each operator of rail freight service facilities shall report in the area of traffic management;"] },
    { target := .paragraph 17 2, part := "(b)(iii)", kind := .obligation,
      bearers := [.stationManager], processes := [.ticketing, .travelInformation],
      deadline := some ⟨2028, 3, 2⟩, uses := [.paragraph 17 1],
      sources := [q17_2, q17_2b, q "Article 17(2)(b)(iii)"
        "(iii) each station manager shall report in the area of rail ticketing and rail passenger travel information;"] },
    { target := .paragraph 17 2, part := "(b)(iv)", kind := .obligation,
      bearers := [.passengerRailwayUndertaking],
      processes := [.trainPreparation, .ticketing, .travelInformation],
      deadline := some ⟨2028, 3, 2⟩, uses := [.paragraph 17 1],
      sources := [q17_2, q17_2b, q "Article 17(2)(b)(iv)"
        "(iv) each passenger railway undertaking shall report in the areas of train preparation, rail ticketing and rail passenger travel information."] },
    { target := .paragraph 17 3, kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [q "Article 17(3)"
        "Telematics stakeholders shall coordinate their efforts in drawing up their implementation plans."] },
    { target := .paragraph 17 3, part := "second sentence", kind := .obligation,
      bearers := [.memberState],
      sources := [q "Article 17(3)"
        "Each Member State shall support national coordination or delegate the task to the national contact point."] },
    { target := .paragraph 17 4, kind := .obligation, bearers := [.agency],
      sources := [q "Article 17(4)"
        "The Agency shall publish aggregated figures about the status of the implementation and the implementation plans per Member State and at Union level"] },
    { target := .paragraph 18 1, kind := .obligation, bearers := [.agency],
      sources := [q "Article 18(1)"
        "The Agency shall provide a web application enabling telematics stakeholders to automatically self-assess individual messages."] },
    { target := .paragraph 18 1, part := "second subparagraph", kind := .obligation,
      bearers := [.agency],
      sources := [q "Article 18(1), second subparagraph"
        "The Agency shall publish a user manual describing the different functions of the web applications."] },
    { target := .paragraph 18 2, kind := .obligation, bearers := [.telematicsStakeholder],
      refs := [.article 17, .paragraph 18 1, .article 16, .point [1, 6], .appendix "D.1"],
      uses := [.paragraph 18 1],
      sources := [q "Article 18(2)"
        "Each telematics stakeholder subject to reporting obligations pursuant to Article 17 shall self-assess the compliance of its telematics applications only in relation to the data shared using the web application referred to in paragraph 1 before the implementation deadlines set out in Article 16."] },
    { target := .paragraph 18 3, kind := .requirement, refs := [.paragraph 18 1, .appendix "D.1"],
      sources := [q "Article 18(3)"
        "Where self-assessment results are positive, the web application referred to in paragraph 1 shall automatically perform all the following functions:"] },
    { target := .paragraph 18 4, kind := .rule,
      sources := [q "Article 18(4)"
        "Where a telematics application has received a positive compliance assessment delivered and published by the Agency before the date of entry into force of this Regulation, such an assessment shall remain valid unless changes are made to it."] },
    { target := .paragraph 18 5, kind := .requirement, refs := [.paragraph 7 3, .paragraph 7 2],
      sources := [q "Article 18(5)"
        "Changes to a telematics application shall be self-assessed where such changes have an impact on any of the following matters:"] },
    { target := .paragraph 18 6, kind := .obligation, bearers := [.agency],
      refs := [.paragraph 18 3, .appendix "D.2"],
      sources := [qArticle18_6Full] },
    { target := .paragraph 18 7, kind := .obligation, bearers := [.agency],
      sources := [q "Article 18(7)"
        "The Agency shall inform the requesting entity and the telematics stakeholder using the telematics applications evaluated of the result, of its evaluation that may be used for follow-up actions"] },
    { target := .paragraph 18 8, kind := .obligation, bearers := [.agency], refs := [.paragraph 18 3],
      sources := [q "Article 18(8)"
        "The Agency shall also evaluate the correctness of the self-assessment on the basis of the information compiled in accordance with paragraph 3(b) for projects of telematics applications where an application for Union financial support has been submitted."] },
    { target := .paragraph 18 8, part := "second subparagraph", kind := .permission,
      bearers := [.agency],
      sources := [q "Article 18(8), second subparagraph"
        "Upon request, the Agency may also perform such evaluation for projects not subject to Union financial support"] },
    { target := .paragraph 18 9, kind := .obligation, bearers := [.agency],
      refs := [.paragraph 18 6, .paragraph 18 7, .paragraph 18 8],
      sources := [q "Article 18(9)"
        "The Agency shall set out, publish and apply the procedures and deadlines to evaluate the correctness of the",
        q "Article 18(9)" "assessment for the purposes of paragraphs 6, 7 and 8."] },
    { target := .paragraph 19 1, kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [q "Article 19(1)"
        "Where a telematics stakeholder intends to use an innovative solution for a telematics application not envisaged by this Regulation, it shall submit the technical file associated with the proposed innovative solution to the Commission for analysis"] },
    { target := .paragraph 19 1, part := "second subparagraph", kind := .obligation,
      bearers := [.commission],
      sources := [q "Article 19(1), second subparagraph"
        "The Commission shall request the opinion of the Agency pursuant to Article 10(2) of Regulation (EU) 2016/796 on the proposed innovative solution."] },
    { target := .paragraph 19 2, kind := .rule,
      sources := [q "Article 19(2)"
        "Where the Agency’s opinion is negative, the innovative solution proposed cannot be applied."] },
    { target := .paragraph 19 3, kind := .requirement,
      sources := [q "Article 19(3)"
        "Where the Agency’s opinion is positive, the appropriate functional and interface specification and the testing procedure to allow the use of such innovative solution shall be developed"] },
    { target := .paragraph 19 4, kind := .permission, bearers := [.agency], refs := [.paragraph 19 3],
      sources := [q "Article 19(4)"
        "In addition to paragraph 3, the Agency may consider in its positive opinion that the innovative solution constitutes an acceptable means of compliance"] } ]

/-- Articles 20 to 23: national contact points, cooperation, the working party, future
    developments. -/
def articles20to23 : List Provision :=
  [ { target := .paragraph 20 1, kind := .obligation, bearers := [.memberState],
      sources := [q "Article 20(1)"
        "Member States shall designate a national contact point (‘NCP’), independent from railway undertakings or other applicants, among the representatives of either a public sector body or an infrastructure manager and ensure appropriate resources."] },
    { target := .paragraph 20 2, kind := .obligation, bearers := [.nationalContactPoint],
      refs := [.paragraph 2 1, .paragraph 20 3],
      sources := [q "Article 20(2)"
        "Where a Member State decides to appoint different actors in relation to the processes referred to in Article 2(1) and the tasks referred to in paragraph 3 of this Article, the designated NCP shall ensure coordination of those actors at national level"] },
    { target := .paragraph 20 3, kind := .obligation, bearers := [.nationalContactPoint],
      refs := [.article 22, .article 17],
      sources := [q "Article 20(3)" "The NCP shall carry out the following tasks:"] },
    { target := .paragraph 20 4, kind := .obligation, bearers := [.memberState],
      deadline := some ⟨2026, 12, 2⟩, uses := [.paragraph 20 1],
      sources := [q "Article 20(4)"
        "By 2 December 2026, each Member State shall communicate to the Agency the details of the designated NCP."] },
    { target := .paragraph 20 4, part := "second sentence", kind := .obligation,
      bearers := [.agency],
      sources := [q "Article 20(4)" "The Agency shall publish those details."] },
    { target := .paragraph 21 1, kind := .obligation, bearers := [.infrastructureManager],
      refs := [.paragraph 14 5],
      sources := [q "Article 21(1)"
        "Infrastructure managers shall cooperate within the European network of infrastructure managers, referred to in Article 7f of Directive 2012/34/EU and in consultation with operators of rail freight service facilities, railway undertakings and other telematics stakeholders to coordinate the following:",
        q "Article 21(1)(a)"
        "(a) the development of common sector specifications for a common Union API and common Union web user interfaces referred to in Article 14(5), point (a), of this Regulation;"] },
    { target := .paragraph 21 2, kind := .obligation, bearers := [.freightRailwayUndertaking],
      refs := [.paragraph 14 6],
      sources := [q "Article 21(2)"
        "Freight railway undertakings shall cooperate on the development of a common sector specification for a common Union API and common Union web user interfaces referred to in Article 14(6)."] },
    { target := .paragraph 21 3, kind := .obligation, bearers := [.freightFacilityOperator],
      refs := [.paragraph 14 5],
      sources := [q "Article 21(3)"
        "Operators of rail freight service facilities shall cooperate on the development of a common sector specification for a common Union API and common Union web user interfaces referred to in Article 14(5), point (b)."] },
    { target := .paragraph 21 4, kind := .obligation,
      bearers := [.infrastructureManager, .freightRailwayUndertaking, .freightFacilityOperator],
      refs := [.paragraph 21 1, .paragraph 21 2, .paragraph 21 3], deadline := some ⟨2027, 9, 30⟩,
      uses := [.paragraph 21 1, .paragraph 21 2, .paragraph 21 3],
      sources := [q "Article 21(4)"
        "By 30 September 2027, infrastructure managers, freight railway undertakings and operators of rail freight service facilities shall deliver within the process managed by the Agency referred in Article 5 of Directive (EU) 2016/797 their respective common sector specifications resulting from their tasks under paragraphs 1, 2 and 3 of this Article"] },
    { target := .article 22, kind := .obligation, bearers := [.workingParty],
      refs := [.paragraph 9 3, .paragraph 9 1, .paragraph 9 2, .paragraph 11 3, .paragraph 12 1,
               .article 12, .article 21, .article 17, .point [1, 6], .appendix "D.1",
               .article 23, .article 24],
      sources := [q "Article 22"
        "The working party or parties established by the Agency pursuant to Chapter 2 of Regulation (EU) 2016/796 shall assist the Agency in applying and further developing the functional and technical specifications set out in this Regulation"] },
    { target := .article 23, kind := .obligation, bearers := [.agency],
      refs := [.paragraph 21 4, .paragraph 11 5, .appendix "B", .article 12, .appendix "C"],
      deadline := some ⟨2028, 12, 31⟩, uses := [.paragraph 21 4],
      sources := [q "Article 23"
        "By 31 December 2028, the Agency shall make, taking into account the work of the Europe’s Rail Joint Undertaking established in Title IV of Regulation (EU) 2021/2085 and the common specifications referred to in Article 21(4) of this Regulation, a recommendation to the Commission"] } ]

/-! ### Chapter 4: transitional and final provisions (Articles 24 to 27) -/

def qArticle26 : Source := q "Article 26"
  "Until the Agency provides the web applications referred to in Article 9(1), it shall assign codes through existing databases managed jointly by infrastructure managers, or by operators of rail freight service facilities or by a group of railway undertakings."

def qArticle27_2a : Source := q "Article 27(2)(a)"
  "(a) Article 8(1), points (a), (c) and (d), and Article 8(2);"

def qArticle27_4a : Source := q "Article 27(4)(a)" "(a) Article 8(1)(b);"

/-- Articles 24 to 27: report, repeal, transitional measures, entry into force. -/
def chapter4 : List Provision :=
  [ { target := .paragraph 24 1, kind := .obligation, bearers := [.agency],
      sources := [q "Article 24(1)"
        "The report submitted by the Agency pursuant to Article 35(4) of Regulation (EU) 2016/796 shall include an analysis of the effectiveness of this Regulation"] },
    { target := .paragraph 24 2, kind := .requirement, refs := [.article 17],
      sources := [q "Article 24(2)"
        "Reporting on implementation shall be based on information collected by the Agency pursuant to Article 17 of this Regulation."] },
    { target := .paragraph 24 3, kind := .obligation, bearers := [.agency],
      sources := [q "Article 24(3)"
        "For the purposes of Article 40(2) of Regulation (EU) 2016/796, the Agency shall publish an overview of Union"] },
    { target := .paragraph 25 1, kind := .rule,
      sources := [q "Article 25(1)" "Regulations (EU) No 454/2011 and (EU) No 1305/2014 are repealed."] },
    { target := .paragraph 25 2, kind := .rule,
      sources := [q "Article 25(2)"
        "References to the repealed Regulations shall be construed as references to this Regulation."] },
    { target := .article 26, kind := .obligation, bearers := [.agency, .databaseManager],
      refs := [.paragraph 9 1],
      sources := [qArticle26, q "Article 26"
        "For that purpose, the stakeholders managing those databases shall grant the Agency access to those databases for use."] },
    { target := .paragraph 27 1, kind := .rule, sources := [qEntryIntoForce] },
    { target := .paragraph 27 2, kind := .rule,
      refs := [.paragraph 8 1, .paragraph 8 2, .paragraph 9 2, .paragraph 11 1, .paragraph 12 1],
      sources := [q "Article 27(2)" "The following Articles shall apply from 2 September 2026:",
                  qArticle27_2a] },
    { target := .paragraph 27 3, kind := .rule, refs := [.paragraph 9 3, .paragraph 9 6],
      sources := [q "Article 27(3)" "Article 9(3) to (6) shall apply from 15 March 2026."] },
    { target := .paragraph 27 4, kind := .rule,
      refs := [.paragraph 8 1, .paragraph 9 1, .paragraph 17 1, .article 18],
      sources := [q "Article 27(4)" "The following Articles shall apply from 2 March 2027:",
                  qArticle27_4a] } ]

/-- The provisions of Articles 1 to 27, in the order of the act. -/
def provisions : List Provision :=
  chapter1 ++ articles4to7 ++ articles8to10 ++ articles11to15 ++ articles16to19 ++
    articles20to23 ++ chapter4

/-! ## What the provisions are checked against -/

/-- Every paragraph of every article, and every article without numbered paragraphs, has a
    provision, and every provision is one of them. -/
theorem every_paragraph_translated :
    (Text.articles.all (fun a =>
      if a.paragraphs.isEmpty then provisions.any (·.target == .article a.no)
      else a.paragraphs.all fun k => provisions.any (·.target == .paragraph a.no k)) &&
    provisions.all (·.located)) = true := by
  decide +kernel

/-! The next two checks scan all the words read, some 30 000 bytes.  The kernel turns a string
    literal into its bytes at about 5 ms a byte, so as theorems they would take many minutes;
    they are tests instead, evaluated by `#guard` with compiled code, and the build fails if
    one is false.  `Export.checks` reports them as evaluated, not proved. -/

/-- Each provision's words contain the word of its kind, and only obligations and
    permissions name bearers. -/
def kindsQuoted : Bool := provisions.all (·.kindQuoted)

/-- Each bearer and each process is named in the words read. -/
def bearersAndProcessesNamed : Bool := provisions.all (·.named)

/-- The provisions whose words write "telematic stakeholder" (case and spaces ignored). -/
def variantStakeholder : List String :=
  (provisions.filter fun p =>
    listOccursIn (foldCase "telematic stakeholder") (foldCase p.words)).map (·.place)

#guard kindsQuoted
#guard bearersAndProcessesNamed
#guard variantStakeholder == ["Article 18(6)"]

/-- Each deadline exists and is printed in the words read. -/
theorem deadlines_quoted : provisions.all (·.deadlineQuoted) = true := by decide +kernel

/-- Every provision quotes words of the TEL TSI file. -/
theorem provisions_filed : provisions.all (·.filed) = true := by decide +kernel

/-- A party the term limits to freight (or to passengers) is given no process of the other
    traffic: the reporting areas of Article 17(2), for instance, match the parties. -/
theorem traffic_consistent : provisions.all (·.trafficConsistent) = true := by decide +kernel

/-- The references the layout found in an article. -/
def layoutRefs (n : Nat) : List Target :=
  (Text.refs.filter (·.src == .article n)).map (·.target)

/-- The references recorded on the provisions of an article. -/
def recordedRefs (n : Nat) : List Target :=
  (provisions.filter (·.article == n)).flatMap (·.refs)

/-- Two lists of references name the same provisions. -/
def sameRefs (a b : List Target) : Bool := a.all b.contains && b.all a.contains

/-- Article by article, the references recorded by hand are those the extractor found in the
    text: neither reading has one the other lacks. -/
theorem refs_agree_with_layout :
    Text.articles.all (fun a => sameRefs (recordedRefs a.no) (layoutRefs a.no)) = true := by
  decide +kernel

/-- Every reference and every dependency resolves, except one: Article 23's reference to
    Article 11(5) (defect TEL-1), found again by the reading by hand. -/
theorem refs_resolve_but_tel1 :
    ((provisions.flatMap fun p => p.refs ++ p.uses).filter (!Text.text.resolves ·)) =
      [.paragraph 11 5] := by
  decide +kernel

/-! ## When the provisions apply (Article 27) -/

/-- Article 27(2) to (4), point by point: the provision, its part ("" for all of it), the date.
    An article applies from the date in all its paragraphs. -/
def applicationByPart : List (Target × String × Date) :=
  [ (.paragraph 8 1, "(a)", ⟨2026, 9, 2⟩), (.paragraph 8 1, "(c)", ⟨2026, 9, 2⟩),
    (.paragraph 8 1, "(d)", ⟨2026, 9, 2⟩), (.paragraph 8 2, "", ⟨2026, 9, 2⟩),
    (.paragraph 9 2, "", ⟨2026, 9, 2⟩), (.paragraph 11 1, "", ⟨2026, 9, 2⟩),
    (.paragraph 12 1, "", ⟨2026, 9, 2⟩),
    (.paragraph 9 3, "", ⟨2026, 3, 15⟩), (.paragraph 9 4, "", ⟨2026, 3, 15⟩),
    (.paragraph 9 5, "", ⟨2026, 3, 15⟩), (.paragraph 9 6, "", ⟨2026, 3, 15⟩),
    (.paragraph 8 1, "(b)", ⟨2027, 3, 2⟩), (.paragraph 9 1, "", ⟨2027, 3, 2⟩),
    (.paragraph 17 1, "", ⟨2027, 3, 2⟩), (.article 18, "", ⟨2027, 3, 2⟩) ]

/-- The entry `e` of Article 27 concerns the provision `p`. -/
def concerns (e : Target × String × Date) (p : Provision) : Bool :=
  match e.1 with
  | .article n => p.article == n
  | t => t == p.target && ((bytes e.2.1).isEmpty || bytes e.2.1 == bytes p.part)

/-- The date from which a provision applies: the one Article 27 gives it, or the entry into
    force (Article 27(1)). -/
def appliesFrom (p : Provision) : Date :=
  match applicationByPart.find? (concerns · p) with
  | some e => e.2.2
  | none => entryIntoForce

/-- The table, read paragraph by paragraph, is the table of `Specs.Tel.application`; and the
    parts it names are those Article 27(2)(a) and 27(4)(a) print. -/
theorem application_by_part_agrees :
    (applicationByPart.all (fun e =>
      application.any fun d => d.date == e.2.2 && d.provisions.contains e.1) &&
    application.all (fun d => d.provisions.all fun t =>
      applicationByPart.any fun e => e.1 == t && e.2.2 == d.date) &&
    occursIn "Article 8(1), points (a), (c) and (d)" qArticle27_2a.quote &&
    occursIn "Article 8(1)(b)" qArticle27_4a.quote) = true := by
  decide +kernel

/-- No provision gets two dates, and every part the table names is a provision. -/
theorem application_unambiguous :
    (provisions.all (fun p => (applicationByPart.filter (concerns · p)).length ≤ 1) &&
    applicationByPart.all (fun e => provisions.any (concerns e))) = true := by
  decide +kernel

/-- Every dated provision applies on or before its deadline. -/
theorem deadlines_after_application :
    provisions.all (fun p => p.deadline.all (appliesFrom p).onOrBefore) = true := by
  decide +kernel

/-- The provisions `u` names. -/
def namedBy (u : Target) : List Provision := provisions.filter (·.isNamedBy u)

/-- What a dated provision needs is there in time: every provision it uses applies, and meets
    its own deadline, on or before the deadline of the one that uses it.  (The template of
    Article 11(1) and the procedure of 12(1) before the 11(2) deadline; the web application of
    17(1) before the reports of 17(2); the specifications of 21(4) before the recommendation of
    Article 23.) -/
theorem uses_ready_in_time :
    provisions.all (fun p => p.deadline.all fun d => p.uses.all fun u =>
      !(namedBy u).isEmpty &&
      (namedBy u).all fun r => (appliesFrom r).onOrBefore d && r.deadline.all (·.onOrBefore d)) =
      true := by
  decide +kernel

/-- The deadlines recorded on the provisions are those of `Specs.Tel.deadlines` that fall on
    an article (the other one is in the Annex). -/
theorem deadlines_agree :
    (provisions.filterMap fun p => p.deadline.map fun d => (p.target, d)).eraseDups =
      (deadlines.flatMap fun d => (d.provisions.filter fun
        | .paragraph .. | .article _ => true
        | _ => false).map (·, d.date)) := by
  decide +kernel

/-! ## Findings -/

/-- The provision at `place`. -/
def at? (place : String) : Option Provision := provisions.find? (·.place == place)

/-- Article 9(3) to (6) (the Agency assigns codes, telematics stakeholders request them) apply
    from 15 March 2026, almost a year before Article 9(1) (the web applications to request
    them) on 2 March 2027.  Article 26 covers the time between: until the web applications
    exist, codes are assigned through the existing databases. -/
theorem article26_bridges_code_requests :
    (at? "Article 9(3)").map appliesFrom = some ⟨2026, 3, 15⟩ ∧
    (at? "Article 9(4)").map appliesFrom = some ⟨2026, 3, 15⟩ ∧
    (at? "Article 9(1)").map appliesFrom = some ⟨2027, 3, 2⟩ ∧
    occursIn "Until the Agency provides the web applications referred to in Article 9(1)"
      qArticle26.quote = true := by
  decide +kernel

/-- Article 18(2) asks for self-assessment with the web application of 18(1) "before the
    implementation deadlines set out in Article 16"; 18(1) applies from 2 March 2027, before
    the 9 December 2029 of Article 16(2). -/
theorem self_assessment_tool_before_deadline :
    (at? "Article 18(2)").map (·.uses) = some [.paragraph 18 1] ∧
    (at? "Article 18(1)").map (fun p => (appliesFrom p).before ⟨2029, 12, 9⟩) = some true := by
  decide +kernel

/-- Article 21 asks each group to cooperate on the specification of the common application
    Article 14 gives it: infrastructure managers on 14(5)(a), freight railway undertakings on
    14(6), operators of rail freight service facilities on 14(5)(b); and 21(4) binds exactly
    these three groups. -/
theorem cooperation_matches_applications :
    ([("Article 21(1)", "Article 14(5)(a)", Target.paragraph 14 5),
     ("Article 21(2)", "Article 14(6)", .paragraph 14 6),
     ("Article 21(3)", "Article 14(5)(b)", .paragraph 14 5)].all (fun (c, a, t) =>
      match at? c, at? a with
      | some pc, some pa => pc.bearers == pa.bearers && pc.refs.contains t
      | _, _ => false) &&
    (at? "Article 21(4)").map (·.bearers) ==
      some (["Article 21(1)", "Article 21(2)", "Article 21(3)"].flatMap fun c =>
        ((at? c).map (·.bearers)).getD [])) = true := by
  decide +kernel

/-- Every party of the articles binds or is permitted by some provision of the articles (the
    parties only the Annex names are checked in `Specs.Tel.Annex`). -/
theorem every_actor_acts :
    Actor.inArticles.all (fun a => provisions.any (·.bearers.contains a)) = true := by
  decide +kernel

/-- The parties the articles bind whose term Article 3 does not define.  Their meaning comes
    from elsewhere (other acts; Article 13 for the lead railway undertaking, Article 20(1) for
    the NCP), which is not checked here. -/
theorem bearers_without_definition :
    (Actor.all.filter fun a => a.defined.isNone && provisions.any (·.bearers.contains a)).map
        (·.term) =
      ["infrastructure manager",
       "operator of service facilities listed in point (2) of Annex II to Directive 2012/34/EU",
       "railway undertaking", "passenger railway undertaking", "freight railway undertaking",
       "lead railway undertaking", "competent authority", "passenger organisation", "Agency",
       "Commission", "Member State", "national contact point", "working party",
       "stakeholder managing an existing database"] := by
  decide +kernel

def qArticle18_6 : Source := q "Article 18(6)"
  "In the case a justified alleged non-compliance of a telematics application used by a telematic stakeholder"

/-- **TEL-3.** Article 18(6) writes "a telematic stakeholder", not the term Article 3(9)
    defines, ‘telematics stakeholder’.  (Of the words read for all the provisions, those of
    18(6) are the only ones with that form: `variantStakeholder`, checked by `#guard`.) -/
theorem tel3_telematic_stakeholder :
    occursIn "used by a telematic stakeholder" qArticle18_6.quote = true ∧
    definitions.lookup 9 = some "telematics stakeholder" ∧
    (at? "Article 18(6)").any (·.sources.any fun s => opensWith qArticle18_6.quote s.quote) =
      true := by
  decide +kernel

/-- Every source quoted in this module. -/
def sources : List Source :=
  definitions.map definitionSource ++ [qArticle18_6] ++
    provisions.flatMap (·.sources)

/-- Every source quoted in this module names the file of the TEL TSI. -/
theorem sources_filed : sources.all (·.file == fileTel.name) = true := by decide +kernel

end LeanTsiRailways.Specs.Tel.Articles
