import LeanTsiRailways.Specs.Tel.Annex

/-! Tests of `Specs.Tel.Annex`.  The mutation tests use made-up provisions, exchanges and words,
    not words of the act, to show that each check fails on what it should catch, so that the
    checks on the real sections are not vacuous. -/

namespace LeanTsiRailwaysTests.Annex

open LeanTsiRailways.Core LeanTsiRailways.Register LeanTsiRailways.Specs.Tel
open LeanTsiRailways.Specs.Tel.Articles (Actor Kind Provision)
open LeanTsiRailways.Specs.Tel.Annex

/-- A made-up provision of the Annex (its words are not quoted from the act). -/
def synP (pt : PointNo) (part : String) (k : Kind) (b : List Actor) (words : String := "x") :
    Provision :=
  { target := .point pt, part := part, kind := k, bearers := b,
    sources := [fileTel.quote "test" words] }

def synX (senders : List Actor) (m : Message) (receivers : List Actor := [])
    (replyTo : Option Message := none) : Exchange :=
  { point := [2, 3, 2], part := "(2)", senders := senders, messages := [m],
    receivers := receivers, replyTo := replyTo }

/-! ### Exchanges against the provisions -/

-- The sender is a bearer of the obligation at that place.
theorem bound_sender : exchangeBound [synP [2, 3, 2] "(2)" .obligation [.applicant]]
    (synX [.applicant] .pathRequest) = true := by decide +kernel
-- A sender the provision does not bind.
theorem unbound_sender : exchangeBound [synP [2, 3, 2] "(2)" .obligation [.applicant]]
    (synX [.infrastructureManager] .pathRequest) = false := by decide +kernel
-- A provision that is a requirement, not an obligation of anyone.
theorem requirement_binds_no_sender : exchangeBound [synP [2, 3, 2] "(2)" .requirement []]
    (synX [.applicant] .pathRequest) = false := by decide +kernel
-- No provision at that subpoint.
theorem missing_subpoint : exchangeBound [synP [2, 3, 2] "(1)" .obligation [.applicant]]
    (synX [.applicant] .pathRequest) = false := by decide +kernel

/-! ### Replies -/

-- A reply to the sender of the message it answers.
theorem reply_to_sender : repliesSwap [synX [.applicant] .pathRequest [.infrastructureManager],
    synX [.infrastructureManager] .pathDetails [.applicant] (some .pathRequest)] = true := by
  decide +kernel
-- A reply sent to someone else.
theorem reply_elsewhere : repliesSwap [synX [.applicant] .pathRequest [.infrastructureManager],
    synX [.infrastructureManager] .pathDetails [.railwayUndertaking] (some .pathRequest)] = false := by
  decide +kernel
-- A reply to a message nobody sends.
theorem reply_to_nothing : repliesSwap [synX [.infrastructureManager] .pathDetails [.applicant]
    (some .pathRequest)] = false := by decide +kernel

/-! ### Citations of messages -/

theorem citation_right_point : citationAgrees specs ⟨.pathDetails, [2, 3, 3], fileTel.quote "test" "x"⟩ = true := by
  decide +kernel
-- The point cited specifies another message.
theorem citation_wrong_point : citationAgrees specs ⟨.pathDetails, [2, 3, 2], fileTel.quote "test" "x"⟩ = false := by
  decide +kernel

/-! ### Appendix B -/

-- A row that prints the subpoint of its open point is not reported...
theorem row_right_subpoint : bMismatches [⟨[3, 2, 1, 1], "(2)", qB "x", ([3, 2, 1, 1], "(2)"), "x"⟩] = [] := by
  decide +kernel
-- ...a row that prints another one is.
theorem row_wrong_subpoint : bMismatches [⟨[3, 2, 1, 1], "(4)", qB "x", ([3, 2, 1, 1], "(2)"), "x"⟩] =
    [([3, 2, 1, 1], "(4)", some "(2)")] := by decide +kernel

/-! ### Minimum connection times -/

-- The first level established applies.
theorem first_level_applies : applied withinRule [.type, .default] = some .type := by decide
theorem service_pair_first : applied withinRule [.servicePair, .type] = some .servicePair := by decide
-- Between two stations a service-pair time is not a level of the rule.
theorem no_service_pair_between : applied betweenRule [.servicePair] = none := by decide

/-! ### Parties and traffic -/

-- A railway undertaking in section 4 counts as the passenger railway undertaking of an article.
theorem ru_covers_passenger_ru : covered [.passengerRailwayUndertaking] 4 .railwayUndertaking = true := by decide
theorem ru_not_covered_outside_section_4 : covered [.passengerRailwayUndertaking] 2 .railwayUndertaking = false := by decide
-- A freight-only party bound in the passenger section.
theorem freight_party_in_section_4 : (synP [4, 1] "(1)" .obligation [.freightRailwayUndertaking]).bearers.all
    (fun a => a.traffic.admits (sectionTraffic (section? (synP [4, 1] "(1)" .obligation [])))) =
    false := by decide +kernel

/-! ### Words (evaluated) -/

-- The misprint "Stations managers" still names the station manager, but no other party.
#guard (synP [4, 2, 2, 1] "(1)" .obligation [.stationManager]
  "Stations managers shall establish").named
#guard !(synP [4, 2, 2, 1] "(1)" .obligation [.issuer] "Stations managers shall establish").named
-- A message is named with spaces and case ignored, not by a description.
#guard Message.trainDelayCause.namedIn "send a ‘TrainDelay CauseMessage’"
#guard !Message.pathRequest.namedIn "send a request for a path"
-- The exact name between quotation marks is what the misprint check looks for.
#guard !occursIn "‘TrainDelayCauseMessage’" "send a ‘TrainDelay CauseMessage’"

end LeanTsiRailwaysTests.Annex
