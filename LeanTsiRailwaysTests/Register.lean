import LeanTsiRailways.Register

/-! Tests of `LeanTsiRailways.Register`, including mutation tests: a register entry with a wrong
    number, date or repeal must fail the title check, so `titles_consistent` is not vacuous. -/

namespace LeanTsiRailwaysTests.Register

open LeanTsiRailways.Core LeanTsiRailways.Register

-- The real TEL entry passes.
example : tel.titleConsistent = true := by decide +kernel

-- Wrong date of adoption.
example : ({ tel with adopted := some ⟨2026, 2, 7⟩ } : TsiAct).titleConsistent = false := by
  decide +kernel

-- Wrong act number.
example : ({ tel with act := ⟨.implementingRegulation, 2026, 235⟩ } : TsiAct).titleConsistent = false := by
  decide +kernel

-- Wrong form of act (the TEL TSI is an implementing regulation).
example : ({ tel with act := ⟨.regulation, 2026, 253⟩ } : TsiAct).titleConsistent = false := by
  decide +kernel

-- A repeal the title does not mention.
example : ({ tel with repeals := tel.repeals ++ [ccs2016.act] } : TsiAct).titleConsistent = false := by
  decide +kernel

-- An entry without a recorded title is not checked against one.
example : ({ tel with title := none, adopted := some ⟨2026, 2, 7⟩ } : TsiAct).titleConsistent = true := by
  decide +kernel

-- Repeal is what takes an act out of force.
example : ccs2016.inForce = false ∧ ccs.inForce = true ∧ wag.inForce = true := by decide +kernel
example : inForce.length = 10 ∧ register.length = 13 := by decide +kernel

-- Evidence: nothing in the register is checked against the Official Journal text yet.
example : evidenceCount .primaryText = 0 := by decide +kernel
example : evidenceCount .officialTitle > 0 := by decide +kernel

end LeanTsiRailwaysTests.Register
