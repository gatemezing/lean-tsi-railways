import LeanTsiRailways.Register
import LeanTsiRailways.Specs.Tel

/-!
  # Export for the web site

  `LeanTsiRailways.Export`: the register and the results of its checks as JSON, printed by
  `lake exe tsi-export` and read by `tools/build_site.py`.  The site therefore shows the same
  data the theorems are about, not a copy of it.
-/

namespace LeanTsiRailways.Export

open LeanTsiRailways.Core LeanTsiRailways.Register

/-- Minimal JSON values. -/
inductive J where
  | null
  | bool (b : Bool)
  | num (n : Nat)
  | str (s : String)
  | arr (xs : List J)
  | obj (kvs : List (String × J))

/-- Four lower-case hexadecimal digits, for `\uXXXX` escapes. -/
def hex4 (n : Nat) : String :=
  let digits := Nat.toDigits 16 n
  String.ofList (List.replicate (4 - digits.length) '0' ++ digits)

/-- JSON escape of one character (RFC 8259, section 7). -/
def escapeChar : Char → String
  | '"' => "\\\""
  | '\\' => "\\\\"
  | '\n' => "\\n"
  | '\r' => "\\r"
  | '\t' => "\\t"
  | c => if c.toNat < 0x20 then "\\u" ++ hex4 c.toNat else c.toString

/-- JSON string escaping, written over `List Char` so that the kernel can evaluate it in the
    tests (`String.foldl` is defined by well-founded recursion and does not reduce). -/
def escape (s : String) : String := String.join (s.toList.map escapeChar)

partial def J.render : J → String
  | .null => "null"
  | .bool b => if b then "true" else "false"
  | .num n => toString n
  | .str s => "\"" ++ escape s ++ "\""
  | .arr xs => "[" ++ ",".intercalate (xs.map J.render) ++ "]"
  | .obj kvs => "{" ++ ",".intercalate (kvs.map fun (k, v) => "\"" ++ escape k ++ "\":" ++ v.render) ++ "}"

def optStr : Option String → J
  | none => .null
  | some s => .str s

def actJ (a : ActId) : J :=
  .obj [("citation", .str a.citation), ("short", .str a.shortCitation), ("celex", .str a.celex),
        ("eli", .str a.eli), ("url", .str a.eurlexUrl), ("year", .num a.year),
        ("number", .num a.number)]

def evidenceName : Evidence → String
  | .primaryText => "primaryText"
  | .officialTitle => "officialTitle"
  | .reported => "reported"

def sourceJ (s : Source) : J :=
  .obj [("url", .str s.url), ("evidence", .str (evidenceName s.evidence)), ("note", .str s.note)]

def entryJ (e : TsiAct) : J :=
  .obj [("tsi", .str e.tsi.abbrev), ("subject", .str e.tsi.subject), ("act", actJ e.act),
        ("adopted", optStr (e.adopted.map Date.iso)), ("title", optStr e.title),
        ("repeals", .arr (e.repeals.map actJ)), ("repealedBy", .arr ((repealedBy e.act).map actJ)),
        ("inForce", .bool e.inForce), ("amendedBy", .arr (e.amendedBy.map actJ)),
        ("translation", optStr e.translation), ("sources", .arr (e.sources.map sourceJ))]

/-- The checks of `Register`, by the theorem that proves each one `true`. -/
def checks : List (String × String × Bool) :=
  [ ("LeanTsiRailways.Register.celex_nodup", "No act is recorded twice", celexDistinct),
    ("LeanTsiRailways.Register.repealed_recorded", "Every repealed act is in the register",
      repealedRecorded),
    ("LeanTsiRailways.Register.repeals_earlier", "No act repeals an act adopted in a later year",
      repealsEarlier),
    ("LeanTsiRailways.Register.dates_valid",
      "Every recorded date of adoption exists and has the year in the act's number", datesValid),
    ("LeanTsiRailways.Register.titles_consistent",
      "Every recorded title agrees with the act's number, date and repeals", titlesConsistent),
    ("LeanTsiRailways.Register.one_act_per_tsi", "One act in force per TSI", oneActPerTsi) ]

def siteData : J :=
  .obj [("register", .arr (register.map entryJ)),
        ("inForce", .arr (inForce.map fun e => .str e.tsi.abbrev)),
        ("evidence", .obj [("primaryText", .num (evidenceCount .primaryText)),
                           ("officialTitle", .num (evidenceCount .officialTitle)),
                           ("reported", .num (evidenceCount .reported))]),
        ("checks", .arr (checks.map fun (n, d, b) =>
          .obj [("theorem", .str n), ("statement", .str d), ("holds", .bool b)]))]

end LeanTsiRailways.Export
