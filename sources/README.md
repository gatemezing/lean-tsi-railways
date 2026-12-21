# Sources

The texts of the acts read for this project. The PDFs and their extracted text are kept locally
(`.gitignore`); `SHA256SUMS` records the SHA-256 of each file, and every fact taken from a file
names it and quotes the words read (`Register.Source`). `tools/verify_sources.py`, run by
`scripts/check.sh`, checks each quote against its file where the file is present, and fails if a
file present differs from its recorded SHA-256.

## Files read

Kept under the names EUR-Lex gives them when downloaded.

| File | Act | Version | Used for |
|---|---|---|---|
| `OJ_L_202600253_EN_TXT.pdf` | Implementing Regulation (EU) 2026/253 (TEL TSI) | As published, OJ L, 2026/253, 10.2.2026 | The TEL TSI: layout, dates, repeals; the titles of TAP, TAF, PRM, NOI, ENE, LOC&PAS, OPE and CCS as its footnotes cite them |
| `OJ_L_202600693_EN_TXT.pdf` | Implementing Regulation (EU) 2026/693 (amends the CCS TSI) | As published, OJ L, 2026/693, 15.4.2026 | The amendment of the CCS TSI; the titles of WAG, INF, SRT, the CCS TSI of 2016 and RINF as it cites them |
| `CELEX_32023R1693_EN_TXT.pdf` | Implementing Regulation (EU) 2023/1693 (amends the OPE TSI) | As published, OJ L 222, 8.9.2023 | The amendment of the OPE TSI; defect OPE-A1 |
| `OJ_L_202601184_EN_TXT.pdf` | Regulation (EU) 2026/1184 (use of railway infrastructure capacity) | As published, OJ L, 2026/1184, 10.6.2026 | The title of the TEL TSI as cited (Annex IX); the capacity regulation in `Related` |
| `CELEX_02019R0777-20230928_EN_TXT.pdf` | Implementing Regulation (EU) 2019/777 (RINF) | Consolidated version 02019R0777-20230928 (no legal effect) | RINF in `Related` |
| `DOC_1.pdf` | Regulation (EU) 2024/1679 (TEN-T guidelines) | Consolidated version 02024R1679-20240628 (no legal effect) | TEN-T in `Related` |

Facts read in a consolidated version are marked `consolidatedText`, not `primaryText`: EUR-Lex
says such a version "is meant purely as a documentation tool and has no legal effect".

## Adding a file

```bash
shasum -a 256 sources/<file>.pdf >> sources/SHA256SUMS
```

Then quote what you read with `SourceFile.quote` in Lean (see `fileTel` in `Register.lean`), and
run `scripts/check.sh`. To generate the layout of an act:

```bash
python3 tools/oj_extract.py sources/<file>.pdf \
  --namespace LeanTsiRailways.Specs.<Tsi>.Text --title "<TSI> TSI" \
  --lean LeanTsiRailways/Specs/<Tsi>/Text.lean --json build/<tsi>-layout.json
```

and check the report's `rejected` and `respaced` lists against the text.

The TSIs whose own text is not here yet (WAG, INF, PRM, ENE, LOC&PAS, SRT, NOI, CCS, OPE) are
known through their citations in the acts above. For a 2013 or 2014 TSI, which have been amended,
save both the act as published and its current consolidated version.

Reuse of EU legal texts is allowed under Commission Decision 2011/833/EU; the source is
EUR-Lex.
