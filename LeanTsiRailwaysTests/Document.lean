import LeanTsiRailways.Core.Document

/-! Tests of the layout checks of `LeanTsiRailways.Core.Document` on small hand-made acts. -/

namespace LeanTsiRailwaysTests.Document

open LeanTsiRailways.Core

/-- A clean act: every reference resolves, numbering is complete. -/
def clean : ActText :=
  { articles := [⟨1, "Subject matter"⟩, ⟨2, "Entry into force"⟩]
    points := [⟨[1], "INTRODUCTION"⟩, ⟨[1, 1], "Scope"⟩, ⟨[1, 2], "Content"⟩]
    appendices := ["A"]
    refs := [⟨.article 1, .point [1, 2]⟩, ⟨.point [1, 1], .appendix "A"⟩,
             ⟨.article 2, .article 1⟩] }

example : clean.dangling = [] := by decide +kernel
example : clean.orphans = [] ∧ clean.siblingGaps = [] ∧ clean.duplicatePoints = [] := by
  decide +kernel
example : clean.articlesConsecutive = true := by decide +kernel

/-- What `dangling_eq_nil_iff` gives for the clean act: every reference resolves. -/
example : ∀ r ∈ clean.refs, clean.resolves r.target = true :=
  (ActText.dangling_eq_nil_iff clean).mp (by decide +kernel)

/-- A faulty act: a dangling point reference, an orphan, a gap, a duplicate, and an article
    number skipped. -/
def faulty : ActText :=
  { articles := [⟨1, "Subject matter"⟩, ⟨3, "Entry into force"⟩]
    points := [⟨[1], "INTRODUCTION"⟩, ⟨[1, 2], "Content"⟩, ⟨[1, 2], "Content again"⟩,
               ⟨[2, 1, 1], "Deep"⟩]
    appendices := []
    refs := [⟨.article 1, .point [1, 1]⟩, ⟨.article 3, .article 1⟩, ⟨.point [1, 2], .appendix "A"⟩] }

example : faulty.dangling = [⟨.article 1, .point [1, 1]⟩, ⟨.point [1, 2], .appendix "A"⟩] := by
  decide +kernel
example : faulty.orphans = [[2, 1, 1]] := by decide +kernel
example : faulty.siblingGaps = [[1, 2], [1, 2]] := by decide +kernel
example : faulty.duplicatePoints = [[1, 2]] := by decide +kernel
example : faulty.articlesConsecutive = false := by decide +kernel

-- Numbering helpers.
example : PointNo.render [4, 2, 1] = "4.2.1" := by decide +kernel
example : PointNo.parent [4, 2, 1] = some [4, 2] ∧ PointNo.parent [4] = none := by decide +kernel
example : PointNo.prevSibling [4, 2, 3] = some [4, 2, 2] ∧ PointNo.prevSibling [4, 2, 1] = none := by
  decide +kernel

end LeanTsiRailwaysTests.Document
