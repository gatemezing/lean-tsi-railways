import LeanTsiRailways.Specs.Tel.Articles

/-!
  # TEL TSI, the Annex: what the sections share

  `LeanTsiRailways.Specs.Tel.Annex.Base`: the vocabulary in which the Annex to Implementing
  Regulation (EU) 2026/253 is translated, its sections (`Annex.Section1` to `Annex.Section4`) and
  its appendices (`Annex.Appendices`).

  A point of the Annex is translated, like a paragraph of the articles, as one or more
  `Articles.Provision`s whose target is the point and whose part is the subpoint ("(2)",
  "(3)(b)", "(5), second subparagraph"); a numbered subpoint of an appendix likewise, with the
  appendix (or the part of one, "D.1") as target.  On top of the provisions, sections 2 to 4
  are read as:
  * `Spec`: a subpoint that says a message "shall be in accordance with the specifications
    referenced in Appendix C, index [i]";
  * `Exchange`: a provision under which named parties send a named message to named parties;
  * `Ack`: a provision under which the receipt of messages is acknowledged;
  * `Citation`: a place that names a message together with the point that specifies it;
  * `IndexCite`: a place that names indexes of Appendix C;
  * `Grant`: a provision that grants access under a named licence;
  * `Timing`: a time limit printed in a provision.

  Each record names the provision it reads by point and part, so the checks in
  `Specs.Tel.Annex` can hold it to the provision's bearers and words.
-/

namespace LeanTsiRailways.Specs.Tel.Annex

open LeanTsiRailways.Core LeanTsiRailways.Register
open LeanTsiRailways.Specs.Tel.Articles (Actor Kind Provision Traffic)

/-- Words read in the TEL TSI. -/
def q (place words : String) : Source := fileTel.quote place words

/-- The provision of `ps` at the point and part.  The point is compared first, so that the
    kernel compares the part's string only for the few provisions of that point. -/
def at? (ps : List Provision) (pt : PointNo) (part : String) : Option Provision :=
  ps.find? fun p => p.target == .point pt && p.part == part

/-- The provision of `ps` in the appendix (or part of one, "D.1") and part. -/
def atA? (ps : List Provision) (label part : String) : Option Provision :=
  ps.find? fun p => p.target == .appendix label && p.part == part

/-- The heading of a point in the layout. -/
def headingOf (pt : PointNo) : String :=
  ((Text.points.find? (·.no == pt)).map (·.heading)).getD ""

/-- The words read of the provisions of the articles at the target, joined. -/
def articleWords (t : Target) : String :=
  " ".intercalate ((Articles.provisions.filter (·.target == t)).map (·.words))

/-- The section of the Annex a provision belongs to (1 to 5; 0 for an appendix). -/
def section? (p : Provision) : Nat :=
  match p.target with
  | .point (n :: _) => n
  | _ => 0

/-- The traffic a section concerns: point 3 of the Annex lays down requirements for the
    processes of Article 2(1)(b) (freight), point 4.1(1) for those of Article 2(1)(c)
    (passenger), and point 2(1) for those of Article 2(1)(a) (both). -/
def sectionTraffic : Nat → Traffic
  | 3 => .freight
  | 4 => .passenger
  | _ => .both

/-! ## Messages -/

/-- The message types sections 2 to 4 name. -/
inductive Message where
  | pathRequest
  | pathDetails
  | pathConfirmed
  | pathDetailsRefused
  | pathCanceled
  | pathNotAvailable
  | receiptConfirmation
  | trainComposition
  | passengerTrainComposition
  | trainReady
  | trainRunningInformation
  | trainRunningForecast
  | trainDelayCause
  | trainRunningInterruption
  | consignmentNote
  | wagonStatus
  | wagonEtiEta
  | retrieveTicketRequest
  | retrieveTrainTicketRequest
  | addAnnotationRequest
  deriving DecidableEq, Repr

namespace Message

def all : List Message :=
  [.pathRequest, .pathDetails, .pathConfirmed, .pathDetailsRefused, .pathCanceled,
   .pathNotAvailable, .receiptConfirmation, .trainComposition, .passengerTrainComposition,
   .trainReady, .trainRunningInformation, .trainRunningForecast, .trainDelayCause,
   .trainRunningInterruption, .consignmentNote, .wagonStatus, .wagonEtiEta,
   .retrieveTicketRequest, .retrieveTrainTicketRequest, .addAnnotationRequest]

/-- The name printed between quotation marks. -/
def name : Message → String
  | .pathRequest => "PathRequestMessage"
  | .pathDetails => "PathDetailsMessage"
  | .pathConfirmed => "PathConfirmedMessage"
  | .pathDetailsRefused => "PathDetailsRefusedMessage"
  | .pathCanceled => "PathCanceledMessage"
  | .pathNotAvailable => "PathNotAvailableMessage"
  | .receiptConfirmation => "ReceiptConfirmationMessage"
  | .trainComposition => "TrainCompositionMessage"
  | .passengerTrainComposition => "PassengerTrainCompositionMessage"
  | .trainReady => "TrainReadyMessage"
  | .trainRunningInformation => "TrainRunningInformationMessage"
  | .trainRunningForecast => "TrainRunningForecastMessage"
  | .trainDelayCause => "TrainDelayCauseMessage"
  | .trainRunningInterruption => "TrainRunningInterruptionMessage"
  | .consignmentNote => "ConsignmentNoteMessage"
  | .wagonStatus => "WagonStatusMessage"
  | .wagonEtiEta => "WagonETI_ETAMessage"
  | .retrieveTicketRequest => "RetrieveTicketRequest"
  | .retrieveTrainTicketRequest => "RetrieveTrainTicketRequest"
  | .addAnnotationRequest => "AddAnnotationRequest"

/-- The collective names point 2.5.1(1) and point 2.6.1(2) introduce. -/
def alt : Message → List String
  | .trainComposition | .passengerTrainComposition => ["train composition message"]
  | .trainRunningInformation | .trainRunningForecast | .trainDelayCause
  | .trainRunningInterruption => ["train traffic messages"]
  | _ => []

/-- The traffic the message serves: point 2.5.1(1) gives the 'TrainCompositionMessage' to
    freight and the 'PassengerTrainCompositionMessage' to passenger services; the messages of
    section 3 serve freight, those of section 4 passenger services. -/
def traffic : Message → Traffic
  | .trainComposition | .consignmentNote | .wagonStatus | .wagonEtiEta => .freight
  | .passengerTrainComposition | .retrieveTicketRequest | .retrieveTrainTicketRequest
  | .addAnnotationRequest => .passenger
  | _ => .both

/-- The message is named in the words, by its name or a collective name (case and spaces
    ignored). -/
def namedIn (m : Message) (w : String) : Bool :=
  (m.name :: m.alt).any fun n => listOccursIn (foldCase n) (foldCase w)

end Message

/-- "The 'X' shall be in accordance with the specifications referenced in Appendix C, index
    [i]": the subpoint, the messages it specifies and the index. -/
structure Spec where
  point : PointNo
  part : String
  messages : List Message
  index : String
  deriving Repr

/-- Under the provision at `point`/`part`, `senders` send `messages` to `receivers`
    (empty when the provision names no receiver).  `replyTo` is the message this one answers
    ("In response to", "send back").  `byReference` is set when the words name the messages
    only through the point that lists them ("the messages referred to in point (2)"). -/
structure Exchange where
  point : PointNo
  part : String
  senders : List Actor
  messages : List Message
  receivers : List Actor := []
  replyTo : Option Message := none
  byReference : Bool := false
  deriving Repr

/-- Under the provision at `point`/`part`, the receipt of messages `of` is acknowledged, by
    the message `ackBy` when the provision names one; `conditional` when the provision applies
    only in some cases ("Where the recipient ... uses the data"). -/
structure Ack where
  point : PointNo
  part : String
  of : List Message
  ackBy : Option Message
  conditional : Bool
  deriving Repr

/-- A place that names `message` together with the point `cites` that specifies it ("the
    'PathDetailsMessage' specified in point 2.3.3"), in the words `source`. -/
structure Citation where
  message : Message
  cites : PointNo
  source : Source
  deriving Repr

/-- A place in `point` that names indexes of Appendix C, in the words `source`. -/
structure IndexCite where
  point : PointNo
  indexes : List String
  source : Source
  deriving Repr

/-! ## Licences and time limits -/

/-- The licences the sections grant access under.  Each grant adds "or any other equivalent
    or less restrictive open licence", most add mutually agreed access conditions; neither is
    represented. -/
inductive Licence where
  | ccByNd
  | ccByNcNd
  | ccBySa
  | ccByNcSa
  | eupl
  deriving DecidableEq, Repr

namespace Licence

def name : Licence → String
  | .ccByNd => "Creative Commons BY-ND 4.0"
  | .ccByNcNd => "Creative Commons BY-NC-ND 4.0"
  | .ccBySa => "Creative Commons BY-SA 4.0"
  | .ccByNcSa => "Creative Commons BY-NC-SA 4.0"
  | .eupl => "EUPL 1.2"

/-- The elements of the name: NC, ND, SA.  What each element permits is Creative Commons'
    definition, not the act's, and is not represented. -/
def elements : Licence → List String
  | .ccByNd => ["BY", "ND"]
  | .ccByNcNd => ["BY", "NC", "ND"]
  | .ccBySa => ["BY", "SA"]
  | .ccByNcSa => ["BY", "NC", "SA"]
  | .eupl => []

end Licence

/-- The provision at `point`/`part` grants access to data under `licence`. -/
structure Grant where
  point : PointNo
  part : String
  licence : Licence
  deriving Repr

inductive TimeUnit where
  | minutes
  | hours
  | days
  | weeks
  | months
  | years
  deriving DecidableEq, Repr

/-- A time limit printed in the provision at `point`/`part`: `phrase` as printed ("one week",
    "12 months"), its value, whether it runs `before` or after the event, and the event as
    named in the words. -/
structure Timing where
  point : PointNo
  part : String
  phrase : String
  amount : Nat
  unit : TimeUnit
  before : Bool
  event : String
  deriving Repr

end LeanTsiRailways.Specs.Tel.Annex
