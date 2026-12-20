# TEL TSI: Lean translation coverage

## Document

- Commission Implementing Regulation (EU) 2026/253 of 6 February 2026 on a technical
  specification relating to the telematics subsystem of the rail system in the European Union
  for interoperability of data sharing in rail transport (TEL TSI) and repealing Regulations (EU)
  No 454/2011 (TAP TSI) and (EU) No 1305/2014 (TAF TSI).
- CELEX: `32026R0253`. ELI: http://data.europa.eu/eli/reg_impl/2026/253/oj
- Text used: none yet. The title is taken verbatim from the catalogue entry of the Publications
  Office. The Official Journal text has to be saved as `sources/32026R0253.pdf` (see
  `sources/README.md`).

Lean files: [`LeanTsiRailways/Specs/Tel.lean`](../LeanTsiRailways/Specs/Tel.lean), register entry in
[`LeanTsiRailways/Register.lean`](../LeanTsiRailways/Register.lean).

## Summary

3 rows: 3 full, 0 simplified, 0 parameter, 0 omitted. The enacting terms and the Annex are not yet
translated, so the normative items of the act are not yet counted.

## Coverage table

| Part | Item | Lean declaration | Status | Note |
|---|---|---|---|---|
| Title | Number, form, date of adoption | `Register.tel`, `Specs.Tel.title_opens_with_citation`, `Register.titles_consistent` | full | Checked against the verbatim title. |
| Title | Repeals Regulation (EU) No 454/2011 (TAP TSI) and (EU) No 1305/2014 (TAF TSI) | `Register.tel`, `Specs.Tel.title_names_tsis`, `Specs.Tel.repeals_as_titled`, `Register.taf_tap_replaced_by_tel` | full | The repeal is read from the title; the article that repeals them, and its date of effect, are not yet translated. |
| Title | The act is the "TEL TSI" | `Specs.Tel.title_names_tsis` | full | |
| Articles | Enacting terms | | not yet | Needs the Official Journal text. |
| Annex | Technical specification | | not yet | Needs the Official Journal text. |

## Next steps

1. Save the Official Journal PDF as `sources/32026R0253.pdf` and record its SHA-256 in
   `sources/SHA256SUMS`.
2. Generate the layout:
   `python3 tools/oj_extract.py sources/32026R0253.pdf --namespace LeanTsiRailways.Specs.Tel.Text --title "TEL TSI" --lean LeanTsiRailways/Specs/Tel/Text.lean --json build/tel-layout.json`,
   check the `rejected` list of the JSON report against the text, and import the module.
3. Translate the enacting terms and the Annex point by point, adding one row per normative item
   here.
