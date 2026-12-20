/-!
  # Legal acts of the European Union

  `LeanTsiRailways.Core.LegalAct`: how the acts that lay down the TSIs are identified, and the
  CELEX and ELI identifiers derived from an act's form, year and number.  Core Lean 4 only.

  Conventions used here (EUR-Lex practice, not normative text of any TSI):
  * acts adopted before 2015 are cited "Regulation (EU) No N/YYYY", acts from 2015 on
    "Regulation (EU) YYYY/N";
  * the CELEX number of a regulation is `3`, the year, `R`, and the number padded to four
    digits (`32014R1305`, `32026R0253`);
  * the ELI of an act is `http://data.europa.eu/eli/<type>/<year>/<number>/oj`, with type
    `reg` for a regulation and `reg_impl` for an implementing regulation.

  Every TSI in force is a Commission Regulation or a Commission Implementing Regulation, so
  only those two forms are modelled.
-/

namespace LeanTsiRailways.Core

/-! ## Dates -/

/-- A calendar date, as printed in the title of an act ("of 6 February 2026"). -/
structure Date where
  year : Nat
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

/-- Gregorian leap year. -/
def Date.isLeap (y : Nat) : Bool := (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

/-- Number of days of month `m` of year `y` (0 for a month number outside 1..12). -/
def Date.daysInMonth (y m : Nat) : Nat :=
  match m with
  | 1 | 3 | 5 | 7 | 8 | 10 | 12 => 31
  | 4 | 6 | 9 | 11 => 30
  | 2 => if Date.isLeap y then 29 else 28
  | _ => 0

/-- The date exists in the Gregorian calendar. -/
def Date.valid (d : Date) : Bool :=
  1 ≤ d.month && d.month ≤ 12 && 1 ≤ d.day && d.day ≤ Date.daysInMonth d.year d.month

/-- English month names, as used in the titles of acts. -/
def monthName : Nat → String
  | 1 => "January" | 2 => "February" | 3 => "March" | 4 => "April" | 5 => "May"
  | 6 => "June" | 7 => "July" | 8 => "August" | 9 => "September" | 10 => "October"
  | 11 => "November" | 12 => "December" | _ => ""

/-- `n` rendered in decimal and padded with zeros on the left to `width` digits. -/
def padNat (width n : Nat) : String :=
  let s := toString n
  (List.replicate (width - s.length) "0").foldl (· ++ ·) "" ++ s

/-- "6 February 2026": the form a date takes in the title of an act. -/
def Date.title (d : Date) : String := s!"{d.day} {monthName d.month} {d.year}"

/-- "2026-02-06" (ISO 8601). -/
def Date.iso (d : Date) : String := s!"{padNat 4 d.year}-{padNat 2 d.month}-{padNat 2 d.day}"

/-! ## Acts -/

/-- The two forms of act in which TSIs are adopted. -/
inductive ActForm where
  /-- "Commission Regulation" (all TSIs adopted before 2016, and 2016/919). -/
  | regulation
  /-- "Commission Implementing Regulation". -/
  | implementingRegulation
  deriving DecidableEq, Repr

/-- An act of the European Union, by form, year and number. -/
structure ActId where
  form : ActForm
  year : Nat
  number : Nat
  deriving DecidableEq, Repr

/-- The words that open the citation of an act of each form. -/
def ActForm.title : ActForm → String
  | .regulation => "Commission Regulation"
  | .implementingRegulation => "Commission Implementing Regulation"

/-- The ELI type segment of each form. -/
def ActForm.eliType : ActForm → String
  | .regulation => "reg"
  | .implementingRegulation => "reg_impl"

/-- "(EU) No 1305/2014" for an act adopted before 2015, "(EU) 2026/253" from 2015 on. -/
def ActId.shortCitation (a : ActId) : String :=
  if 2015 ≤ a.year then s!"(EU) {a.year}/{a.number}" else s!"(EU) No {a.number}/{a.year}"

/-- "Commission Implementing Regulation (EU) 2026/253". -/
def ActId.citation (a : ActId) : String := s!"{a.form.title} {a.shortCitation}"

/-- CELEX number of the act as published: `32026R0253`. -/
def ActId.celex (a : ActId) : String := s!"3{a.year}R{padNat 4 a.number}"

/-- European Legislation Identifier of the act as published in the Official Journal. -/
def ActId.eli (a : ActId) : String :=
  s!"http://data.europa.eu/eli/{a.form.eliType}/{a.year}/{a.number}/oj"

/-- The EUR-Lex page of the act. -/
def ActId.eurlexUrl (a : ActId) : String :=
  s!"https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:{a.celex}"

/-! ## Text search

  Facts recorded about an act are compared with the act's own title.  `occursIn` is plain
  substring search, written over `List Char` so that `decide` evaluates it in the kernel. -/

/-- `p` is a contiguous part of `s` (as lists of characters). -/
def listOccursIn (p : List Char) : List Char → Bool
  | [] => p.isEmpty
  | c :: cs => p.isPrefixOf (c :: cs) || listOccursIn p cs

/-- `p` occurs in `s`. -/
def occursIn (p s : String) : Bool := listOccursIn p.toList s.toList

end LeanTsiRailways.Core
