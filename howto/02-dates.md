# 2. Dates

A TSI sets many dates: its entry into force, the dates from which some articles apply, and the
deadlines of its obligations. Lean computes the entry into force from the date of publication,
and checks the others against it. The checks are the ones `LeanTsiRailways/Specs/Tel.lean` makes
on the TEL TSI.

## Write the dates of the draft

Create a file, for example `LeanTsiRailways/Specs/Draft.lean`:

```lean
import LeanTsiRailways.Core.LegalAct

open LeanTsiRailways.Core

namespace MyDraft

/-- Planned date of publication in the Official Journal. -/
def published : Date := ⟨2027, 6, 15⟩

/-- "This Regulation shall enter into force on the twentieth day following that of its
    publication in the Official Journal of the European Union." -/
def entryIntoForce : Date := published.addDays 20

/-- Every dated obligation of the draft: where it is, and its date. -/
def deadlines : List (String × Date) :=
  [ ("Article 2(1)", ⟨2027, 12, 1⟩),
    ("Annex, point 1.2.1(2)", ⟨2026, 12, 31⟩) ]

#eval entryIntoForce
#eval (deadlines.filter fun (_, d) => d.before entryIntoForce).map (·.1)

/-- Fails to build while a deadline falls before the entry into force. -/
theorem deadlines_after_entry_into_force :
    deadlines.all (fun (_, d) => entryIntoForce.onOrBefore d) = true := by
  decide +kernel

end MyDraft
```

and check it with `lake env lean LeanTsiRailways/Specs/Draft.lean`. The output is

```
{ year := 2027, month := 7, day := 5 }
["Annex, point 1.2.1(2)"]
error: Tactic `decide` proved that the proposition
  (deadlines.all ...) = true
is false
```

The first line is the entry into force. The second lists the obligations whose date falls
before it, here the one in point 1.2.1(2). The theorem then fails, and keeps failing until the
date is corrected. This is the error the TEL TSI has (flaw TEL-2: "Until 31 December 2025" in an
act that entered into force on 2 March 2026).

`Date` provides `addDays`, `next`, `before`, `onOrBefore`, `valid`, and `title` (which prints
"2 September 2026", the form used in the acts).

## Checks worth writing

For each, the TEL TSI has a theorem you can copy (in `Specs/Tel.lean`):

| Check | Theorem in `Specs/Tel.lean` |
|---|---|
| The entry into force is what Article 27(1) says | `entry_into_force` |
| No provision applies from a date before the entry into force | `application_after_entry_into_force` |
| No deadline falls before the entry into force | `deadlines_before_entry_into_force` |
| The application table names every provision the application article refers to | `application_covers_article27` |
| An obligation that depends on another comes after it (Article 11(2) uses the template of Article 11(1), which applies earlier) | `article11_template_before_deadline` |
| Every date is a real date, and is printed in the words quoted | `dates_quoted` |

The last two need the provisions as `Target`s (`.paragraph 11 1`, `.point [1, 2, 1]`) and the
words of the draft, as in `Specs.Tel.Dated`; `provisions_exist` then checks that each provision a
date is for exists in the layout of guide 1.

## When the date of publication is not known

Leave `published` as a planned date and change it when the date is known: every check is rerun.
A draft that fixes dates relative to the entry into force ("24 months after the entry into force
of this Regulation") can write them as `entryIntoForce.addDays n` or with a helper of its own; the
checks stay the same.
