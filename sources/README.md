# Sources

The texts of the acts, as published in the Official Journal of the European Union. The PDFs and
their extracted text are kept locally (`.gitignore`); `SHA256SUMS` records which file each
generated Lean module was made from.

Name each file by its CELEX number:

| TSI | CELEX | File | EUR-Lex |
|---|---|---|---|
| TEL | 32026R0253 | `32026R0253.pdf` | https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32026R0253 |
| CCS | 32023R1695 | `32023R1695.pdf` | https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32023R1695 |
| OPE | 32019R0773 | `32019R0773.pdf` | https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32019R0773 |
| WAG | 32013R0321 | `32013R0321.pdf` | https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32013R0321 |
| INF | 32014R1299 | `32014R1299.pdf` | https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32014R1299 |
| PRM | 32014R1300 | `32014R1300.pdf` | https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32014R1300 |
| ENE | 32014R1301 | `32014R1301.pdf` | https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32014R1301 |
| LOC&PAS | 32014R1302 | `32014R1302.pdf` | https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32014R1302 |
| SRT | 32014R1303 | `32014R1303.pdf` | https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32014R1303 |
| NOI | 32014R1304 | `32014R1304.pdf` | https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32014R1304 |

The acts of 2013 and 2014 have been amended. For them, also save the current consolidated
version (EUR-Lex, "Current consolidated version"), named `0YYYYRNNNN-YYYYMMDD.pdf` after its
consolidated CELEX, and say in the coverage file which version a translation follows.

After saving a file:

```bash
shasum -a 256 sources/32026R0253.pdf >> sources/SHA256SUMS
python3 tools/oj_extract.py sources/32026R0253.pdf \
  --namespace LeanTsiRailways.Specs.Tel.Text --title "TEL TSI" \
  --lean LeanTsiRailways/Specs/Tel/Text.lean --json build/tel-layout.json
```

Reuse of EU legal texts is allowed under Commission Decision 2011/833/EU; the source is
EUR-Lex.
