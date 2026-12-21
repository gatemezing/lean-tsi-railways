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

-- Evidence: the facts of every entry are quoted from the Official Journal.
example : evidenceCount .primaryText > 0 ∧ evidenceCount .officialTitle = 1 := by decide +kernel
example : tel.quoted = true ∧ taf.quoted = true := by decide +kernel

-- `quoted` is not vacuous: a date, a title or a repeal that the words read do not give fails.
example : ({ taf with adopted := some ⟨2014, 12, 12⟩ } : TsiAct).quoted = false := by decide +kernel
example : ({ taf with title := some "Commission Regulation (EU) No 1305/2014 of 11 December 2014 on freight" } :
    TsiAct).quoted = false := by decide +kernel
example : ({ tel with repeals := tel.repeals ++ [ccs2016.act] } : TsiAct).quoted = false := by
  decide +kernel
-- Words from a reported or catalogue source do not count.
example : ({ taf with sources := [{ qTaf with evidence := .reported }] } : TsiAct).quoted = false := by
  decide +kernel

-- An amendment is quoted only when the words read name it.
example : srt.amendmentQuoted reg2019_776 = true ∧ wag.amendmentQuoted reg2019_776 = false := by
  decide +kernel

end LeanTsiRailwaysTests.Register
