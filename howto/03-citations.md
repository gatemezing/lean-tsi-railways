# 3. Citations of other acts

A TSI cites many acts: the TSIs it interfaces with, the acts it repeals or amends, Directive
(EU) 2016/797. The register (`LeanTsiRailways/Register.lean`) records the number, form, date of
adoption and repeals of every TSI, and the title of all but two (SRT, CCS of 2016), each read in
the Official Journal and quoted. A draft's
citations can be checked against it.

## Check a citation

Paste the citation from the draft into a Lean file:

```lean
import LeanTsiRailways.Register

open LeanTsiRailways.Core LeanTsiRailways.Register

namespace MyDraft

/-- Footnote (5) of the draft, pasted from the draft. -/
def footnote5 : String :=
  "Commission Implementing Regulation (EU) 2023/1695 of 10 August 2023 on the technical specification for interoperability relating to the control-command and signalling subsystems of the rail system in the European Union and repealing Regulation (EU) 2016/91 (see page 380 of this Official Journal)."

/-- The footnote cites the CCS TSI with the title the register records. -/
theorem footnote5_cites_ccs : occursIn (ccs.title.getD "") footnote5 = true := by
  decide +kernel

end MyDraft
```

`lake env lean` on this file fails: the register's title of the CCS TSI ends "repealing
Regulation (EU) 2016/919", and the footnote says "2016/91". This is the footnote printed in
Implementing Regulation (EU) 2023/1693 (flaw OPE-A1). With "2016/919" it builds.

The entries of the register are `wag`, `inf`, `prm`, `ene`, `locPas`, `srt`, `noi`, `ccs`, `ope`,
`tel`, and the repealed `taf`, `tap`, `ccs2016`. For each, `act.citation` is "Commission
Regulation (EU) No 1301/2014", `adopted` its date of adoption, and `title` its full title as the
acts cite it. A citation of the form "Commission Regulation (EU) No 1301/2014 of 18 November
2014" is checked with

```lean
def draftText : String := "... Commission Regulation (EU) No 1301/2014 of 18 November 2014 ..."

example : occursIn (ene.act.citation ++ " of " ++ (ene.adopted.map Date.title).getD "") draftText = true := by
  decide +kernel
```

## Add the draft to the register

When the draft replaces a TSI, add it to the register with what it repeals:

```lean
def telRevision : TsiAct :=
  { tsi := .tel, act := ⟨.implementingRegulation, 2028, 1⟩, adopted := none, title := none,
    repeals := [tel.act], amendedBy := [], translation := none, sources := [] }
```

and append it to `register`, in a working copy. Building `LeanTsiRailways.Register` then shows:

- with `repeals := [tel.act]`, two theorems fail, as they should: `taf_tap_replaced_by_tel`
  (the TEL TSI of 2026 is no longer in force) and `all_quoted` (the repeal of 2026/253 is not yet
  quoted from the Official Journal; it will be once the revision is published);
- with `repeals := []`, the revision forgets the act it replaces, and `one_act_per_tsi` and
  `in_force_tsis` fail: two acts would lay down the TEL TSI.

The other checks still apply: every repealed act is recorded (`repealed_recorded`), no act repeals
a later one (`repeals_earlier`), no act is recorded twice (`celex_nodup`). Once the act is adopted
and published, give it its title and date, and quote the Official Journal as the other entries do
(`SourceFile.quote`); `all_quoted` then checks that the words read give them.

## Quotes are checked against the files

Every fact of the register names the file it was read in, under `sources/`, and quotes the words.
`tools/verify_sources.py` (run by `scripts/check.sh`) checks that the words are in the file and
that the file is the one recorded in `sources/SHA256SUMS`. A fact typed from memory, or a quote
edited by hand, fails that check where the files are present.
