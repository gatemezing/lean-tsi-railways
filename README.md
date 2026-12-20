# Railway TSIs in Lean 4

Lean 4 translations of the Technical Specifications for Interoperability (TSIs) of the rail system
of the European Union, used to find places where the texts are contradictory, ambiguous or wrong.
The method is that of [Lean Semantic Web](https://github.com/bio-ontology-research-group/lean-semantic-web):

- every normative item is a Lean declaration that gives its article or point in its doc comment;
- a coverage file per act lists every item as full, simplified, parameter or omitted;
- every flaw is stated as a theorem, and a reviewer tries to refute it before it is published;
- all theorems are checked by Lean's kernel and audited for axioms.

## Status

| | |
|---|---|
| TSIs in the register | 10 in force (WAG, INF, PRM, ENE, LOC&PAS, SRT, NOI, CCS, OPE, TEL), 3 repealed acts (TAF, TAP, CCS 2016) |
| Latest TSI | TEL TSI, Commission Implementing Regulation (EU) 2026/253 of 6 February 2026, which repeals the TAP TSI (Regulation (EU) No 454/2011) and the TAF TSI (Regulation (EU) No 1305/2014) |
| Acts with text translated | 0: the Official Journal texts still have to be saved under [`sources/`](sources/README.md) |
| Facts checked against the act | 0. The TEL TSI title is the verbatim catalogue title; the other register facts are reported by other pages, and each is marked as such (`Register.Evidence`) |
| Flaws published | 0 |

The register, the layout model and the extractor are ready. The work on the acts themselves
starts with the TEL TSI once its text is in `sources/`; see [`coverage/tel.md`](coverage/tel.md).

## Layout

| Where | What |
|---|---|
| [`LeanTsiRailways/Core/LegalAct.lean`](LeanTsiRailways/Core/LegalAct.lean) | EU acts: citation, CELEX, ELI, dates |
| [`LeanTsiRailways/Core/Document.lean`](LeanTsiRailways/Core/Document.lean) | Layout of an act (articles, Annex points, appendices, cross-references) and its checks: dangling references, orphan points, numbering gaps, duplicates |
| [`LeanTsiRailways/Register.lean`](LeanTsiRailways/Register.lean) | The TSI acts, what repeals what, the source and evidence of each fact, and theorems about the register |
| [`LeanTsiRailways/Specs/Tel.lean`](LeanTsiRailways/Specs/Tel.lean) | TEL TSI: identity and title so far; `Specs/Tel/Text.lean` is generated from the text |
| [`LeanTsiRailways/Export.lean`](LeanTsiRailways/Export.lean), [`Main.lean`](Main.lean) | `lake exe tsi-export`: the register and its checks as JSON, for the site |
| [`LeanTsiRailwaysTests/`](LeanTsiRailwaysTests/) | Lean tests, including mutation tests of the register checks and a module generated from a synthetic fixture |
| [`AuditAxioms.lean`](AuditAxioms.lean) | Fails if any theorem depends on `sorry`, `native_decide` or an axiom other than `propext`, `Classical.choice`, `Quot.sound` |
| [`tools/oj_extract.py`](tools/oj_extract.py) | Official Journal text → layout as Lean data and a JSON report |
| [`tools/build_site.py`](tools/build_site.py) | The static site: overview, flaws (with filters), specifications, coverage, Lean sources with line anchors |
| [`coverage/`](coverage/README.md), [`defects/`](defects/README.md), [`sources/`](sources/README.md) | Coverage per act, flaw reports, the texts used |
| [`tests/`](tests/) | Python tests of the extractor and the site builder |

## Build and check

Requires [`elan`](https://github.com/leanprover/elan), which installs the toolchain pinned in
[`lean-toolchain`](lean-toolchain) (`leanprover/lean4:v4.36.0`), and Python 3.10 or later. There
are no other dependencies (`pdftotext` from poppler for PDF input to the extractor).

```bash
scripts/check.sh
```

runs `lake build` (library, Lean tests, export tool), the axiom audit, the Python tests, and
builds the site into `public/`, failing on any broken internal link.

## Web site

`.gitlab-ci.yml` publishes `public/` with GitLab Pages from the default branch.
`.github/workflows/ci.yml` runs the same checks on GitHub and uploads the site as an artifact.

## Adding an act

1. Save the Official Journal PDF as `sources/<CELEX>.pdf` and add its SHA-256 to `sources/SHA256SUMS`.
2. Generate its layout with `tools/oj_extract.py` (command in `sources/README.md`), check the
   report's `rejected` list against the text, and import the module.
3. Set the entry's `translation` in `Register.lean`, add facts read in the text with
   `Evidence.primaryText`, and start the coverage file.
