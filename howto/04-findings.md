# 4. From a finding to a fix

A check that fails on a draft is a finding, not yet a flaw. Before it is reported, someone who did
not make the check tries to refute it: is the reference perhaps to another act? Is the date
perhaps intended? Has a corrigendum or a later draft corrected it?

## Record it

For a draft, fix the text and rerun the checks: the failing theorem then passes, or the generated
theorem changes (guide 1), and the version history shows the fix.

For an adopted act, record the flaw in [`defects/defects.json`](../defects/README.md):

```json
{
  "id": "TEL-1", "tsi": "TEL", "section": "Article 23, point (b)",
  "title": "Article 23(b) refers to an Article 11(5) that does not exist",
  "kind": "normative", "effect": "na",
  "passage": "(b) converting the list of specific data requirements ...",
  "lean": "LeanTsiRailways.Specs.Tel.tel1_article23_refers_to_missing_paragraph",
  "earlier_reports": "...",
  "analysis": ["...", "Not yet reviewed by a second reader."]
}
```

- `passage` is verbatim from the Official Journal.
- `lean` names a theorem that shows the flaw; the site refuses an entry whose theorem does not
  exist.
- `kind` is `normative` (a requirement that is contradictory, ambiguous or wrong, with a
  consequence), `minor` (a clearly intended reading, an informative part, a limited effect) or
  `known` (already corrected or reported).
- `analysis` says which reading was chosen, who reviewed it, and how implementations behave,
  where that can be tested.

## Publish it

`scripts/check.sh` builds the site into `public/`, with the flaws on `defects.html`. The CI
publishes it: GitLab Pages from the default branch (`.gitlab-ci.yml`), GitHub Pages from `main`
(`.github/workflows/pages.yml`).

## Report it

A flaw in an adopted act is corrected by a corrigendum published in the Official Journal, or by
an amending act. For the TEL TSI, Article 23 asks the Agency to recommend an update of the act to
the Commission by 31 December 2028, and Articles 11 and 12 set a change control management
procedure run by the Agency: the entry in `defects.json`, with its passage and its theorem, is
what to send to them.
