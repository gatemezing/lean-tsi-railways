import LeanTsiRailways.Specs.Tel.DataPresentation

/-! Tests of `Specs.Tel.Articles` and `Specs.Tel.DataPresentation`.  The mutation tests use short
    made-up words, not words of the act, to show that each check fails on what it should catch,
    so that the checks on the real provisions are not vacuous. -/

namespace LeanTsiRailwaysTests.Articles

open LeanTsiRailways.Core LeanTsiRailways.Register LeanTsiRailways.Specs.Tel
open LeanTsiRailways.Specs.Tel.Articles

/-- A made-up provision (its words are not quoted from the act). -/
def syn (words : String) (k : Kind) (b : List Actor) (ps : List Process := [])
    (d : Option Date := none) : Provision :=
  { target := .paragraph 9 7, kind := k, bearers := b, processes := ps, deadline := d,
    sources := [fileTel.quote "test" words] }

/-! ### Words read against the record -/

-- An obligation passes when its words say "shall" and name its bearer.
example : (syn "Each infrastructure manager shall report." .obligation
    [.infrastructureManager]).kindQuoted = true := by decide +kernel
example : (syn "Each infrastructure manager shall report." .obligation
    [.infrastructureManager]).named = true := by decide +kernel
-- Case and spaces are ignored, and the plural names the party.
example : (syn "Infrastructure managers shall report." .obligation
    [.infrastructureManager]).named = true := by decide +kernel
example : (syn "Operators of rail freight service facilities may act." .permission
    [.freightFacilityOperator]).named = true := by decide +kernel
-- An obligation whose words do not say "shall".
example : (syn "Each infrastructure manager may report." .obligation
    [.infrastructureManager]).kindQuoted = false := by decide +kernel
-- A permission recorded without a bearer, a rule recorded with one.
example : (syn "Each infrastructure manager may report." .permission []).kindQuoted = false := by
  decide +kernel
example : (syn "This applies." .rule [.agency]).kindQuoted = false := by decide +kernel
-- A bearer the words do not name.
example : (syn "Each infrastructure manager shall report." .obligation
    [.stationManager]).named = false := by decide +kernel
-- A process the words do not name.
example : (syn "Each infrastructure manager shall report on traffic management." .obligation
    [.infrastructureManager] [.capacityManagement]).named = false := by decide +kernel
-- A deadline the words do not print, and one they do.
example : (syn "By 2 December 2026, each Member State shall act." .obligation [.memberState] []
    (some ⟨2026, 12, 3⟩)).deadlineQuoted = false := by decide +kernel
example : (syn "By 2 December 2026, each Member State shall act." .obligation [.memberState] []
    (some ⟨2026, 12, 2⟩)).deadlineQuoted = true := by decide +kernel
-- A date that does not exist.
example : (syn "By 31 November 2026, each Member State shall act." .obligation [.memberState] []
    (some ⟨2026, 11, 31⟩)).deadlineQuoted = false := by decide +kernel

/-! ### Traffic -/

-- A freight-only party given a passenger-only process is caught.
example : (syn "Each freight railway undertaking shall report on rail ticketing." .obligation
    [.freightRailwayUndertaking] [.ticketing]).trafficConsistent = false := by decide +kernel
-- A party not limited by its term may take part in any process.
example : (syn "Each station manager shall report on rail ticketing." .obligation
    [.stationManager] [.ticketing]).trafficConsistent = true := by decide +kernel

/-! ### Dates of application (Article 27, point by point) -/

example : (at? "Article 8(1)(a)").map appliesFrom = some ⟨2026, 9, 2⟩ := by decide +kernel
example : (at? "Article 8(1)(b)").map appliesFrom = some ⟨2027, 3, 2⟩ := by decide +kernel
-- Article 27(4)(d) names the whole of Article 18.
example : (at? "Article 18(5)").map appliesFrom = some ⟨2027, 3, 2⟩ := by decide +kernel
-- A provision Article 27(2) to (4) does not name applies from the entry into force.
example : (at? "Article 4(1)").map appliesFrom = some entryIntoForce := by decide +kernel

-- Had Article 11(2) set 1 September 2026, the template of 11(1) would not have been ready.
example : (at? "Article 11(1)").map (fun r => (appliesFrom r).onOrBefore ⟨2026, 9, 1⟩) =
    some false := by decide +kernel

/-! ### References against the layout -/

example : sameRefs (recordedRefs 21) (layoutRefs 21) = true := by decide +kernel
-- A reference added by hand that the text does not make is caught.
example : sameRefs (recordedRefs 21 ++ [.paragraph 14 4]) (layoutRefs 21) = false := by
  decide +kernel
-- A reference of the text left out by hand is caught (references are compared as sets, so
-- every mention of Article 14(6) is removed).
example : sameRefs ((recordedRefs 21).filter (· != .paragraph 14 6)) (layoutRefs 21) = false := by
  decide +kernel

/-! ### Point 1.4: the model of the ERA Ontology and the XSD model -/

open LeanTsiRailways.Specs.Tel.DataPresentation

/-- A generator that keeps the elements whose name passes a test: sound by construction. -/
def keep (f : Nat → Bool) : Generator Nat Nat :=
  ⟨fun o => o.filter (f ·.1), fun _ _ h => (List.mem_filter.mp h).1⟩

theorem small_functional : Functional ([(1, 10), (2, 20)] : Model Nat Nat) := by
  intro n d d' h1 h2
  simp at h1 h2
  omega

example : Complies [(1, 10), (2, 20)] ((keep (· == 1)).gen [(1, 10), (2, 20)]) :=
  generated_complies _ small_functional

-- An XSD element the ontology lacks breaks point 1.4(2).
example : ¬ Complies ([(1, 10)] : Model Nat Nat) [(1, 10), (2, 20)] := fun ⟨_, hi⟩ => by
  have := hi (2, 20) (by simp)
  simp at this

-- An element the ontology defines differently breaks compatibility.
example : ¬ Compatible ([(1, 10)] : Model Nat Nat) [(1, 11)] := fun h => by
  have := h 1 11 10 (by simp) (by simp)
  omega

-- The count of "XSD" is not vacuous: a third mention would not be accounted for.
example : ({ xsdOccurrences with count := 3 } : Occurrences).accounted = false := by decide +kernel

end LeanTsiRailwaysTests.Articles
