import LeanTsiRailways.Core.Document

/-! Tests of the layout checks of `LeanTsiRailways.Core.Document` on small hand-made acts. -/

namespace LeanTsiRailwaysTests.Document

open LeanTsiRailways.Core

/-- A clean act: every reference resolves, numbering is complete, and the table of contents
    matches the body. -/
def clean : ActText :=
  { articles := [⟨1, "Subject matter", [], ""⟩, ⟨2, "Entry into force", [1, 2], ""⟩]
    points := [⟨[1], "INTRODUCTION", 2⟩, ⟨[1, 1], "Scope", 2⟩, ⟨[1, 2], "Content", 3⟩]
    appendices := [⟨"A", "LIST OF DOCUMENTS", 3⟩, ⟨"A.1", "Standards", 3⟩]
    indexes := ["1", "B.2"]
    toc := [⟨"1", "Introduction", 2⟩, ⟨"1.1", "Scope", 2⟩, ⟨"1.2", "Content", 3⟩,
            ⟨"A", "List of documents", 3⟩, ⟨"A.1", "Standards", 0⟩]
    refs := [⟨.article 1, .point [1, 2]⟩, ⟨.point [1, 1], .appendix "A.1"⟩,
             ⟨.article 2, .article 1⟩, ⟨.article 2, .paragraph 2 1⟩,
             ⟨.appendix "A", .index "B.2"⟩] }

example : clean.dangling = [] := by decide +kernel
example : clean.orphans = [] ∧ clean.siblingGaps = [] ∧ clean.duplicatePoints = [] := by
  decide +kernel
example : clean.articlesConsecutive = true ∧ clean.paragraphGaps = [] := by decide +kernel
example : clean.tocMissing = [] ∧ clean.tocExtra = [] := by decide +kernel
/-- Headings agree up to case, and a page printed as 0 (none) is not compared. -/
example : clean.tocHeadingMismatches = [] ∧ clean.tocPageMismatches = [] := by decide +kernel

/-- What `dangling_eq_nil_iff` gives for the clean act: every reference resolves. -/
example : ∀ r ∈ clean.refs, clean.resolves r.target = true :=
  (ActText.dangling_eq_nil_iff clean).mp (by decide +kernel)

/-- A faulty act: dangling references of every kind, an orphan, a gap, a duplicate, an article
    number skipped, paragraphs out of sequence, and a table of contents that disagrees with the
    body. -/
def faulty : ActText :=
  { articles := [⟨1, "Subject matter", [1, 3], ""⟩, ⟨3, "Entry into force", [1, 2], ""⟩]
    points := [⟨[1], "INTRODUCTION", 2⟩, ⟨[1, 2], "Content", 2⟩, ⟨[1, 2], "Content again", 3⟩,
               ⟨[2, 1, 1], "Deep", 4⟩]
    appendices := [⟨"A", "DOCUMENTS", 5⟩]
    indexes := ["1"]
    toc := [⟨"1", "Introduction", 2⟩, ⟨"1.2", "Contents of the act", 2⟩, ⟨"1.3", "Missing", 3⟩,
            ⟨"A", "Documents", 4⟩]
    refs := [⟨.article 1, .point [1, 1]⟩, ⟨.article 3, .article 1⟩, ⟨.point [1, 2], .appendix "B"⟩,
             ⟨.article 3, .paragraph 3 3⟩, ⟨.article 3, .paragraph 2 1⟩,
             ⟨.appendix "A", .index "2"⟩, ⟨.appendix "A", .index "1"⟩] }

example : faulty.dangling = [⟨.article 1, .point [1, 1]⟩, ⟨.point [1, 2], .appendix "B"⟩,
    ⟨.article 3, .paragraph 3 3⟩, ⟨.article 3, .paragraph 2 1⟩, ⟨.appendix "A", .index "2"⟩] := by
  decide +kernel
example : faulty.orphans = [[2, 1, 1]] := by decide +kernel
example : faulty.siblingGaps = [[1, 2], [1, 2]] := by decide +kernel
example : faulty.duplicatePoints = [[1, 2]] := by decide +kernel
example : faulty.articlesConsecutive = false := by decide +kernel
example : faulty.paragraphGaps = [(1, "")] := by decide +kernel
example : faulty.tocMissing = ["2.1.1"] := by decide +kernel
example : faulty.tocExtra = ["1.3"] := by decide +kernel
/-- "Content" is a prefix of "Contents of the act", so only the second "1.2" disagrees. -/
example : faulty.tocHeadingMismatches = ["1.2"] := by decide +kernel
example : faulty.tocPageMismatches = ["1.2", "A"] := by decide +kernel

/-- An amending draft: Article 2a is inserted after Article 2 and has paragraphs of its own;
    "Article 2" does not name it, nor "Article 2a" an article without a letter. -/
def amended : ActText :=
  { articles := [⟨1, "Subject matter", [], ""⟩, ⟨2, "Scope", [1, 2], ""⟩,
                 ⟨2, "Review", [1, 2, 1], "a"⟩, ⟨3, "Entry into force", [], ""⟩]
    points := [], appendices := [], indexes := [], toc := []
    refs := [⟨.article 1, .lettered 2 "a"⟩, ⟨.lettered 2 "a", .paragraph 2 2⟩,
             ⟨.article 3, .letteredParagraph 2 "a" 2⟩, ⟨.article 3, .letteredParagraph 2 "a" 3⟩,
             ⟨.article 3, .lettered 3 "a"⟩, ⟨.article 3, .paragraph 2 3⟩] }

-- The inserted article does not break the numbering of the others...
example : amended.articlesConsecutive = true := by decide +kernel
example : amended.articleNos = [1, 2, 3] := by decide +kernel
-- ...its paragraphs are checked like the others'...
example : amended.paragraphGaps = [(2, "a")] := by decide +kernel
-- ...and a reference to it resolves only to it.
example : amended.dangling = [⟨.article 3, .letteredParagraph 2 "a" 3⟩, ⟨.article 3, .lettered 3 "a"⟩,
    ⟨.article 3, .paragraph 2 3⟩] := by decide +kernel

/-- An act without a table of contents reports nothing missing from it. -/
example : ({ faulty with toc := [] } : ActText).tocMissing = [] := by decide +kernel

-- Headings.
example : headingsAgree "WAGON DEPARTURE" "Wagon depar ture from origin" = true := by decide +kernel
example : headingsAgree "Train arrivals" "Train departures" = false := by decide +kernel

-- Numbering helpers.
example : PointNo.render [4, 2, 1] = "4.2.1" := by decide +kernel
example : PointNo.parent [4, 2, 1] = some [4, 2] ∧ PointNo.parent [4] = none := by decide +kernel
example : PointNo.prevSibling [4, 2, 3] = some [4, 2, 2] ∧ PointNo.prevSibling [4, 2, 1] = none := by
  decide +kernel

end LeanTsiRailwaysTests.Document
