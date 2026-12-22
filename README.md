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
| TEL TSI | Layout generated from the Official Journal text (27 articles, 138 Annex points, 743 cross-references), its dates (entry into force on 2 March 2026, application, deadlines) and repeals; the articles, provision by provision (126 provisions: who each binds, its kind, the processes it names, when it applies, its deadline, what it refers to and needs); Annex point 1.4 (the ERA Ontology and the XSD data and message model); the whole Annex, provision by provision (424 provisions in sections 1 to 5 and the numbered subpoints of the appendices; the data quality criteria, the messages and who sends them to whom, the wagon events, minimum connection times, time limits, licences, and the open points against Appendix B), and the tables of the appendices as data (the interfaces with six other TSIs, the referenced documents, the essential requirements, the implementation milestones). What each obligation requires is the words read, not translated ([`coverage/tel.md`](coverage/tel.md)) |
| OPE TSI | Its 2023 amendment, Implementing Regulation (EU) 2023/1693: its dates, the Articles 5a and 5b it inserts, and its 54 instructions (what each replaces, amends or deletes, in which order), generated from the text; the headings it gives, checked against the table of point 3.2, the TEL TSI and the CCS TSI; the new Appendix A's 159 headings, the European Instructions it cites against Appendix C2, and the 130 RINF parameters cited against the RINF Regulation. The OPE TSI itself (2019/773) is not in `sources/`, so it is not translated ([`coverage/ope.md`](coverage/ope.md)) |
| CCS TSI | Its 2026 amendment, Implementing Regulation (EU) 2026/693: its dates and the nine instructions of Article 1, and the points of Annex I that the amended articles cite; the two Annexes it puts in place in their entirety, their layout generated from the text (Annex I: 243 points, 17 appendices and parts, 127 table-of-contents entries, 427 cross-references, six of which name no point of it, all explained), and the tables of Appendix A as data (76 rows of Table A 1, 113 of Table A 2, 6 standards, and 164 citations of them), checked against each other. The articles of the CCS TSI (2023/1695) are not in `sources/` ([`coverage/ccs.md`](coverage/ccs.md)) |
| Register facts read in the Official Journal | The number, date of adoption and repeals of all 13 acts, and the titles of 11, each with the words read and the file they were read in ([`sources/`](sources/README.md)); three amendments. The other amendments are reported by other pages, and marked as such (`Register.Evidence`) |
| Related acts | RINF (2019/777), the capacity regulation (2026/1184), the TEN-T guidelines (2024/1679). The RINF Regulation is translated in its consolidated version of 28 September 2023 (as amended by 2023/1694): its dates, its articles provision by provision (22 provisions: kind, bearer, deadline, and which act wrote each), its layout, the 419 rows of Table 1 and the 24 entries of Appendix A, checked against each other, against the CCS TSI as amended in 2026, and against what the TEL and OPE TSIs say of it; ten observations, not recorded as flaws because a consolidated text has no legal effect ([`coverage/rinf.md`](coverage/rinf.md)) |
| Flaws reported | 22, not yet reviewed by a second reader ([`defects/`](defects/README.md)): TEL-1, Article 23(b) refers to a missing Article 11(5); TEL-2, a reservation of organisation codes ends before the act was adopted; TEL-3, Article 18(6) writes "telematic stakeholder" for the defined "telematics stakeholder"; TEL-4, Appendix B gives four open points under the wrong subpoint; TEL-5, TEL-6 and TEL-7, references to the wrong subpoint in Annex points 2.3.4(5), 4.4.1(5) and 4.9(d); TEL-8, two message names misprinted; TEL-9, a level of minimum connection time missing from the table of point 4.2.2.1; TEL-10, the data quality criterion of timeliness has no nominal value; TEL-11, Appendix A.2 names a point 2.6.8 that does not exist; TEL-12, Appendix A.2 gives point 2.4.4 under the heading of 2.4.3; TEL-13, Appendix E(5) and (7) refer to point (3) for what point (4) lays down; TEL-14, Appendix G(2) cites deadlines of Article 16(4), which sets none; TEL-15, a milestone of Appendix G falls before the act was adopted; TEL-16, Appendix A.2 cites point 4.8.1 of the OPE TSI under a heading that 2023/1693 replaced; OPE-A1, a footnote of 2023/1693 cites "2016/91" for 2016/919; OPE-A2, the table of point 3.2 gives point 4.2.1.2 another heading than the point has; OPE-A3, the footnote of the inserted Article 5a cuts the title of 2023/1693 short; OPE-A4, the text replacing Appendix I closes its quotation after part 1; OPE-A5, RINF parameter 1.1.1.3.4.2.2 is named "Minimum Input impedance" for the RINF's "Vehicle impedance"; CCS-A1, the 2026 amendment of the CCS TSI cites the OPE TSI as "repealing Decision" without its number |

## Layout

| Where | What |
|---|---|
| [`LeanTsiRailways/Core/LegalAct.lean`](LeanTsiRailways/Core/LegalAct.lean) | EU acts: citation, CELEX, ELI, dates |
| [`LeanTsiRailways/Core/Document.lean`](LeanTsiRailways/Core/Document.lean) | Layout of an act (articles, Annex points, appendices, cross-references) and its checks: dangling references, orphan points, numbering gaps, duplicates |
| [`LeanTsiRailways/Register.lean`](LeanTsiRailways/Register.lean) | The TSI acts, what repeals what, the source and evidence of each fact, and theorems about the register |
| [`LeanTsiRailways/Related.lean`](LeanTsiRailways/Related.lean) | Acts that bear on the TSIs: RINF, capacity, TEN-T; [`Related/Rinf.lean`](LeanTsiRailways/Related/Rinf.lean) is the RINF Regulation (consolidated version), with the cross-checks and observations; [`Related/Rinf/Text.lean`](LeanTsiRailways/Related/Rinf/Text.lean) is its layout and [`Related/RinfParameters.lean`](LeanTsiRailways/Related/RinfParameters.lean) its parameters, Table 1 and Appendix A, both generated from its text |
| [`LeanTsiRailways/Specs/Ope.lean`](LeanTsiRailways/Specs/Ope.lean) | OPE TSI: its 2023 amendment, provision by provision and instruction by instruction, with the cross-checks and defects; [`Specs/Ope/Text.lean`](LeanTsiRailways/Specs/Ope/Text.lean) is its instructions, generated from the text |
| [`LeanTsiRailways/Specs/Ccs.lean`](LeanTsiRailways/Specs/Ccs.lean) | CCS TSI: its 2026 amendment and the two Annexes it puts in place, with the cross-checks; [`Specs/Ccs/AnnexI.lean`](LeanTsiRailways/Specs/Ccs/AnnexI.lean), [`AnnexII.lean`](LeanTsiRailways/Specs/Ccs/AnnexII.lean) and [`Tables.lean`](LeanTsiRailways/Specs/Ccs/Tables.lean) are generated from the text |
| [`LeanTsiRailways/Specs/Tel.lean`](LeanTsiRailways/Specs/Tel.lean) | TEL TSI: identity, dates, defects; [`Specs/Tel/Text.lean`](LeanTsiRailways/Specs/Tel/Text.lean) is its layout, generated from the text; [`Specs/Tel/Articles.lean`](LeanTsiRailways/Specs/Tel/Articles.lean) its articles, provision by provision; [`Specs/Tel/DataPresentation.lean`](LeanTsiRailways/Specs/Tel/DataPresentation.lean) Annex point 1.4, the ERA Ontology and the XSD model; [`Specs/Tel/Annex.lean`](LeanTsiRailways/Specs/Tel/Annex.lean) the checks on the Annex, translated in [`Annex/Section1.lean`](LeanTsiRailways/Specs/Tel/Annex/Section1.lean) to [`Section4.lean`](LeanTsiRailways/Specs/Tel/Annex/Section4.lean) and [`Annex/Appendices.lean`](LeanTsiRailways/Specs/Tel/Annex/Appendices.lean) (section 5 and the appendices) |
| [`LeanTsiRailways/Export.lean`](LeanTsiRailways/Export.lean), [`Main.lean`](Main.lean) | `lake exe tsi-export`: the register, the checks and every quoted source as JSON, for the site and the source check |
| [`LeanTsiRailwaysTests/`](LeanTsiRailwaysTests/) | Lean tests, including mutation tests of the register checks and a module generated from a synthetic fixture |
| [`AuditAxioms.lean`](AuditAxioms.lean) | Fails if any theorem depends on `sorry`, `native_decide` or an axiom other than `propext`, `Classical.choice`, `Quot.sound` |
| [`tools/oj_extract.py`](tools/oj_extract.py) | Official Journal text → layout as Lean data and a JSON report; with `--drop-struck`, a draft without its struck-through deletions ([`tools/pdf_struck.py`](tools/pdf_struck.py)); with `--replaced-annex I`, the Annex I that an amending act puts in place; with `--consolidated`, a consolidated version on EUR-Lex without its cover, running headers and marks (`--omit-table` leaves a table to its own reader) |
| [`tools/ccs_tables.py`](tools/ccs_tables.py) | The tables of Appendix A of the CCS TSI's Annex I (Tables A 1 to A 4) and every citation of them, as Lean data |
| [`tools/amendment_extract.py`](tools/amendment_extract.py) | An amending act's text → its numbered instructions, the headings of the appendices it replaces, and the European Instructions and RINF parameters they cite, as Lean data |
| [`tools/rinf_parameters.py`](tools/rinf_parameters.py) | The RINF Regulation's text → the numbers of its parameters, the rows of Table 1 (title, definition, deadline, what each cites) and the entries of Appendix A, as Lean data |
| [`tools/verify_sources.py`](tools/verify_sources.py) | Checks every quote against its file in `sources/` (a draft's against its text without deletions; a letter-spaced heading with its spaces ignored, reported), every recorded word count (how many times the act says "XSD"), every recorded absence, and the file against `sources/SHA256SUMS` |
| [`tools/build_site.py`](tools/build_site.py) | The static site: overview, flaws (with filters), specifications, coverage, Lean sources with line anchors |
| [`coverage/`](coverage/README.md), [`defects/`](defects/README.md), [`sources/`](sources/README.md) | Coverage per act, flaw reports, the texts used |
| [`tests/`](tests/) | Python tests of the extractor, the source check and the site builder |
| [`howto/`](howto/README.md) | How to use these checks while drafting a new TSI or a revision |

## Build and check

Requires [`elan`](https://github.com/leanprover/elan), which installs the toolchain pinned in
[`lean-toolchain`](lean-toolchain) (`leanprover/lean4:v4.36.0`), and Python 3.10 or later. There
are no other dependencies (`pdftotext` from poppler for PDF input to the extractor).

```bash
scripts/check.sh
```

runs `lake build` (library, Lean tests, export tool), the axiom audit, the Python tests, the check
of every quote against `sources/` (skipped for files not present, as in CI), the check that the
committed TEL TSI layout is what the extractor makes of the text (when the PDF is present), and
builds the site into `public/`, failing on any broken internal link.

## Web site

`.gitlab-ci.yml` publishes `public/` with GitLab Pages from the default branch; on other branches
its `check` job runs the same checks and keeps `public/` as an artifact for a week.

On GitHub, `.github/workflows/ci.yml` runs the same checks on pull requests and pushes to `main`,
and uploads the site as an artifact named `site`. `.github/workflows/pages.yml` runs them again
on pushes to `main` and deploys `public/` to GitHub Pages; it needs Settings > Pages > Build and
deployment > Source set to "GitHub Actions".

Neither CI has the files of `sources/` (they are not committed), so the quotes are checked only
where the files are present.

## Adding an act

1. Save the Official Journal PDF under `sources/` and add its SHA-256 to `sources/SHA256SUMS`.
2. Generate its layout with `tools/oj_extract.py` (command in `sources/README.md`), check the
   report's `rejected` and `respaced` lists against the text, and import the module.
3. Declare the file as a `SourceFile` in `Register.lean`, quote what you read with
   `SourceFile.quote`, set the entry's `translation`, and start the coverage file.

For an act that amends a TSI, generate its instructions with `tools/amendment_extract.py`
instead (command in `scripts/check.sh`), as for Implementing Regulation (EU) 2023/1693 in
`Specs/Ope.lean`. `tools/oj_extract.py` reads the points of the replacement texts as points of
the amending act. For an act that replaces an Annex in its entirety, generate the layout of the
Annex it puts in place with `tools/oj_extract.py --replaced-annex I`, as for Implementing
Regulation (EU) 2026/693 in `Specs/Ccs.lean`.
