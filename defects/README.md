# Flaws in the TSIs

Each flaw found while translating a TSI is reported in `defects.json` and published on the site's
"Flaws" page. Twenty-two are reported: TEL-1 to TEL-16 (TEL TSI), OPE-A1 to OPE-A5 (the 2023
amendment of the OPE TSI) and CCS-A1 (the 2026 amendment of the CCS TSI). None has been reviewed
by a second reader yet, which their analysis says.

The `passage` of each entry is verbatim from the Official Journal text in `sources/`.

An entry is published only if its Lean theorem exists in the sources: `tools/build_site.py`
refuses an entry whose `lean` name is not a theorem stated in the Lean files.

## Fields

| Field | Content |
|---|---|
| `id` | `TEL-1`, `CCS-3`, ... (letters, digits, `-`, `_`) |
| `tsi` | Abbreviation as in the register: `TEL`, `CCS`, `OPE`, `WAG`, `INF`, `PRM`, `ENE`, `LOC&PAS`, `SRT`, `NOI` |
| `section` | Where in the act: `Article 5(2)`, `Annex, point 4.2.1` |
| `title` | One-line statement of the flaw |
| `kind` | `normative` (defect in normative text with an observable consequence), `minor` (ambiguity with a clearly intended reading, informative text, limited effect), `known` (already reported) |
| `effect` | `real`, `divergent`, `uniform`, `follows`, `none`, `untestable`, `nottested`, `na` (see the Flaws page) |
| `passage` | The passage, verbatim from the Official Journal text |
| `lean` | Full name of the theorem that shows the flaw |
| `earlier_reports` | Corrigenda, amendments, ERA technical documents or issues that report it, or empty |
| `analysis` | List of points: the reading chosen, the review, the inputs tested, the implementations |

## Verdicts

As in Lean Semantic Web, each observation is reviewed by someone who did not write the
translation. The reviewer tries to refute it against the text, the corrigenda and the amending
acts, and where behaviour can differ, tests it on real systems. Refuted observations are not
published.
