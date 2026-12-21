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

/-- An article of the enacting terms: its heading and the numbers of its paragraphs
    (`1.`, `2.`, ... at the start of a line; none for an article of one block).  An article
    inserted by an amendment, "Article 2a", has the number 2 and the letter "a"; the others have
    the letter "". -/
structure Article where
  no : Nat
  heading : String
  paragraphs : List Nat
  letter : String
  deriving DecidableEq, Repr

/-- A numbered point of the Annex: its heading and the page it is printed on. -/
structure Point where
  no : PointNo
  heading : String
  page : Nat
  deriving DecidableEq, Repr

/-- An appendix (`A`) or a part of one (`A.1`, `C.4.A`, `D.3.B`), with its heading and page. -/
structure Appendix where
  label : String
  heading : String
  page : Nat
  deriving DecidableEq, Repr

/-- An entry of the Annex's table of contents: the label of a point (`1.2.1`) or of an
    appendix (`A`, `A.1`), its heading and its page number, as printed in the table. -/
structure TocEntry where
  label : String
  heading : String
  page : Nat
  deriving DecidableEq, Repr

/-- Where a cross-reference is made. -/
inductive Loc where
  | preamble
  | article (n : Nat)
  /-- An inserted article: "Article 2a" is `.lettered 2 "a"`. -/
  | lettered (n : Nat) (letter : String)
  | point (p : PointNo)
  | appendix (a : String)
  deriving DecidableEq, Repr

/-- What a cross-reference names inside the same act: "Article 5", "Article 5(2)" or
    "paragraph 2" of the same article, "point 4.2.1" or "Section 4" of the Annex,
    "Appendix A" or "Appendix D.1", "Appendix C, index [103]".  References into other acts are
    not represented. -/
inductive Target where
  | article (n : Nat)
  | paragraph (n k : Nat)
  /-- "Article 6a" -/
  | lettered (n : Nat) (letter : String)
  /-- "Article 6a(3)" -/
  | letteredParagraph (n : Nat) (letter : String) (k : Nat)
  | point (p : PointNo)
  | appendix (a : String)
  | index (i : String)
  deriving DecidableEq, Repr

/-- A cross-reference: made at `src`, naming `target`. -/
structure CrossRef where
  src : Loc
  target : Target
  deriving DecidableEq, Repr

/-- The layout of one act: what it numbers, its table of contents, and what it refers to.
    `indexes` are the labels of the documents listed in the act's table of referenced
    standards and technical documents (`[1]`, `[103]`, `[P.2]`). -/
structure ActText where
  articles : List Article
  points : List Point
  appendices : List Appendix
  indexes : List String
  toc : List TocEntry
  refs : List CrossRef
  deriving Repr

/-- The UTF-8 bytes of a heading without spaces, ASCII capitals in lower case, for comparing a
    heading with its table-of-contents entry: chapter headings are printed in capitals in the
    body and not in the table, and letter-spaced headings come out of the PDF with spaces inside
    words ("depar ture").

    Bytes rather than characters, because the kernel decodes a string into characters slowly
    (68 s against 5 s for the 302 headings of the TEL TSI).  The result is the same: the bytes
    of a character outside ASCII are all 128 or more and are left as they are, and since UTF-8
    is prefix-free, one folded heading is a prefix of another as bytes exactly when it is one as
    characters. -/
def foldCase (s : String) : List UInt8 :=
  (s.toByteArray.data.toList.filter (· != 32)).map fun b => if 65 ≤ b ∧ b ≤ 90 then b + 32 else b

/-- Two headings agree when one is a prefix of the other up to case and spaces (a heading that
    runs over two lines is read as its first line). -/
def headingsAgree (a b : String) : Bool :=
  (foldCase a).isPrefixOf (foldCase b) || (foldCase b).isPrefixOf (foldCase a)

namespace ActText

variable (t : ActText)

def articleNos : List Nat := (t.articles.filter (·.letter == "")).map (·.no)

def pointNos : List PointNo := t.points.map (·.no)

def appendixLabels : List String := t.appendices.map (·.label)

/-- The target of a reference exists in the act. -/
def resolves : Target → Bool
  | .article n => t.articleNos.contains n
  | .paragraph n k => t.articles.any fun a => a.no == n && a.letter == "" && a.paragraphs.contains k
  | .lettered n s => t.articles.any fun a => a.no == n && a.letter == s
  | .letteredParagraph n s k => t.articles.any fun a => a.no == n && a.letter == s && a.paragraphs.contains k
  | .point p => t.pointNos.contains p
  | .appendix a => t.appendixLabels.contains a
  | .index i => t.indexes.contains i

/-- References whose target does not exist in the act, in document order. -/
def dangling : List CrossRef := t.refs.filter fun r => !t.resolves r.target

/-- The articles are numbered 1, 2, ..., n in order (inserted articles, "Article 2a", left
    out). -/
def articlesConsecutive : Bool :=
  t.articleNos == (List.range t.articleNos.length).map (· + 1)

/-- Articles whose paragraphs are not numbered 1, 2, ..., n: number and letter. -/
def paragraphGaps : List (Nat × String) :=
  (t.articles.filter fun a =>
    !a.paragraphs.isEmpty && a.paragraphs != (List.range a.paragraphs.length).map (· + 1)).map
    fun a => (a.no, a.letter)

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

/-! ### The table of contents against the body -/

/-- Labels, heading and page of everything the body numbers: points, then appendices. -/
def bodyEntries : List TocEntry :=
  t.points.map (fun p => ⟨p.no.render, p.heading, p.page⟩) ++
  t.appendices.map (fun a => ⟨a.label, a.heading, a.page⟩)

/-- Labels printed in the body but absent from the table of contents (empty if the act has
    no table of contents). -/
def tocMissing : List String :=
  if t.toc.isEmpty then [] else
  (t.bodyEntries.filter fun b => !(t.toc.map (·.label)).contains b.label).map (·.label)

/-- Labels in the table of contents that the body does not print. -/
def tocExtra : List String :=
  (t.toc.filter fun e => !(t.bodyEntries.map (·.label)).contains e.label).map (·.label)

/-- Table-of-contents entries whose heading disagrees with the body heading of the same label. -/
def tocHeadingMismatches : List String :=
  (t.toc.filter fun e =>
    t.bodyEntries.any fun b => b.label == e.label && !headingsAgree b.heading e.heading).map (·.label)

/-- Table-of-contents entries whose page number is not the page the body prints the heading on
    (entries without a page number, read as 0, are not compared). -/
def tocPageMismatches : List String :=
  (t.toc.filter fun e =>
    e.page != 0 && t.bodyEntries.any fun b => b.label == e.label && b.page != e.page).map (·.label)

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
