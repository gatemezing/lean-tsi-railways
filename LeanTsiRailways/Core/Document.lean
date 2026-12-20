/-!
  # Structure of a legal act

  `LeanTsiRailways.Core.Document`: the parts of a TSI regulation that can be read off its layout:
  the articles of the enacting terms, the numbered points of the Annex, its appendices, and the
  cross-references between them.

  The checks find references that point nowhere, points whose parent point is missing, gaps in
  numbering and duplicate numbers.  These editorial defects are cheap to check by machine and easy
  to miss by eye, and a dangling reference in a normative text leaves a requirement without
  content.

  The data for an act is generated from its Official Journal text by `tools/oj_extract.py`, never
  typed by hand.  Core Lean 4 only.
-/

namespace LeanTsiRailways.Core

/-- Number of a point of an Annex, as printed: `4.2.1.` is `[4, 2, 1]`. -/
abbrev PointNo := List Nat

/-- `[4, 2, 1]` is rendered `4.2.1`. -/
def PointNo.render (p : PointNo) : String := ".".intercalate (p.map toString)

/-- The point that contains `p`: `4.2` for `4.2.1`; none for a chapter such as `4`. -/
def PointNo.parent (p : PointNo) : Option PointNo :=
  if p.length ≤ 1 then none else some p.dropLast

/-- The point printed just before `p` at the same level: `4.2.2` for `4.2.3`; none for a
    first point such as `4.2.1`. -/
def PointNo.prevSibling (p : PointNo) : Option PointNo :=
  match p.getLast? with
  | some (k + 2) => some (p.dropLast ++ [k + 1])
  | _ => none

/-- An article of the enacting terms, with its heading. -/
structure Article where
  no : Nat
  heading : String
  deriving DecidableEq, Repr

/-- A numbered point of the Annex, with its heading. -/
structure Point where
  no : PointNo
  heading : String
  deriving DecidableEq, Repr

/-- Where a cross-reference is made. -/
inductive Loc where
  | preamble
  | article (n : Nat)
  | point (p : PointNo)
  | appendix (a : String)
  deriving DecidableEq, Repr

/-- What a cross-reference names inside the same act ("point 4.2.1", "Article 5",
    "Appendix A").  References into other acts are not represented. -/
inductive Target where
  | article (n : Nat)
  | point (p : PointNo)
  | appendix (a : String)
  deriving DecidableEq, Repr

/-- A cross-reference: made at `src`, naming `target`. -/
structure CrossRef where
  src : Loc
  target : Target
  deriving DecidableEq, Repr

/-- The layout of one act: what it numbers and what it refers to. -/
structure ActText where
  articles : List Article
  points : List Point
  appendices : List String
  refs : List CrossRef
  deriving Repr

namespace ActText

variable (t : ActText)

def articleNos : List Nat := t.articles.map (·.no)

def pointNos : List PointNo := t.points.map (·.no)

/-- The target of a reference exists in the act. -/
def resolves : Target → Bool
  | .article n => t.articleNos.contains n
  | .point p => t.pointNos.contains p
  | .appendix a => t.appendices.contains a

/-- References whose target does not exist in the act, in document order. -/
def dangling : List CrossRef := t.refs.filter fun r => !t.resolves r.target

/-- The articles are numbered 1, 2, ..., n in order. -/
def articlesConsecutive : Bool :=
  t.articleNos == (List.range t.articles.length).map (· + 1)

/-- Point numbers printed more than once (each listed once, at its first occurrence). -/
def duplicatePoints : List PointNo :=
  (t.pointNos.filter fun p => t.pointNos.count p > 1).eraseDups

/-- Points whose parent point is not printed (a `4.2.1` without a `4.2`). -/
def orphans : List PointNo :=
  t.pointNos.filter fun p =>
    match p.parent with
    | none => false
    | some q => !t.pointNos.contains q

/-- Points printed without the point just before them at the same level (a `4.2.3` without a
    `4.2.2`). -/
def siblingGaps : List PointNo :=
  t.pointNos.filter fun p =>
    match p.prevSibling with
    | none => false
    | some q => !t.pointNos.contains q

/-! ### What the checks mean -/

/-- No reference dangles exactly when every reference resolves. -/
theorem dangling_eq_nil_iff :
    t.dangling = [] ↔ ∀ r ∈ t.refs, t.resolves r.target = true := by
  simp [dangling, List.filter_eq_nil_iff]

/-- A reference is reported exactly when it is made in the act and its target is absent. -/
theorem mem_dangling (r : CrossRef) :
    r ∈ t.dangling ↔ r ∈ t.refs ∧ t.resolves r.target = false := by
  simp [dangling, List.mem_filter]

/-- A reported orphan is a printed point whose parent is not printed. -/
theorem mem_orphans (p : PointNo) :
    p ∈ t.orphans ↔ p ∈ t.pointNos ∧
      (match p.parent with | none => false | some q => !t.pointNos.contains q) = true := by
  simp [orphans, List.mem_filter]

end ActText

end LeanTsiRailways.Core
