# 1. The layout of a draft

The extractor reads the articles, the numbered points of the Annex, the appendices, the table of
contents and every cross-reference of an act, and checks that they fit together. It works on a
draft as well as on the published act.

## Prepare the draft

Save the draft as PDF (or as plain text). The extractor expects the layout of the Official
Journal:

- the enacting terms open after `HAS ADOPTED THIS REGULATION:` (if the draft has no such line,
  the text is read as articles from the start);
- each article starts with a line `Article 5`, followed by its heading on the next line, and its
  paragraphs start with `1.`, `2.`, ...;
- the Annex starts with a line `ANNEX`, its points are numbered with a final dot, `4.2.1.`, and
  the heading follows the number;
- appendices start with `Appendix A` on a line of its own; their parts are `A.1`, `C.4.B`;
- a table of contents, if any, starts with `TABLE OF CONTENTS` and gives each heading with its
  page number.

A point numbered without the final dot (`4.2.2 Path details`) is not read as a point; it is
listed under `rejected`, so that you see it.

## Run the extractor

```bash
python3 tools/oj_extract.py draft.pdf --namespace Draft.Text --title "Draft TSI" \
  --json build/draft.json
```

It prints a summary line, for example:

```
27 articles, 138 points, 26 appendices, 23 indexes, 164 toc entries, 743 internal and 193 external
references, 0 rejected; 2 dangling, 0 orphans, 0 gaps, 0 duplicates, paragraph gaps [], toc missing 0,
extra 0, heading 0, page 0
```

(this is the TEL TSI as published). The details are in the JSON report, under `checks`:

| Entry | Meaning | What to do |
|---|---|---|
| `dangling` | A reference to an article, paragraph, point, appendix or index that the draft does not contain, with the words around it | Correct the reference, or add what it refers to |
| `orphans` | A point whose parent is missing (a `4.2.1.` without a `4.2.`) | Add the parent, or renumber |
| `sibling_gaps` | A point without the one before it (a `4.2.3.` without a `4.2.2.`) | Renumber, or restore the missing point |
| `duplicates` | A number printed twice | Renumber |
| `articles_consecutive`, `paragraph_gaps` | Articles not numbered 1, 2, ..., or an article whose paragraphs skip a number | Renumber |
| `toc_missing`, `toc_extra` | A heading of the body absent from the table of contents, or the reverse | Regenerate the table of contents |
| `toc_heading_mismatches`, `toc_page_mismatches` | A table-of-contents entry whose heading or page differs from the body | Regenerate the table of contents |

Then read the two lists the extractor fills for you to check:

- `rejected`: lines that look like headings but were not taken (numbered lower than the point
  before, too long, a number without its final dot). Each is either a real heading the draft
  numbers wrongly, or not a heading at all.
- `respaced`: body headings that came out of the PDF with spaces inside words (letter-spaced
  print, "Wagon depar ture") and were matched to their table-of-contents entry.

## What the extractor treats as a reference into another act

A reference followed by "of Regulation ...", "of Directive ...", "of that Directive", "of the
Annex to Implementing Regulation ...", "of Appendix A to that Annex" and similar is a reference
into another act; it is listed under `external_refs` and not checked. So is a column of a table
headed "Reference in the OPE TSI" (or NOI, CCS, ...). If a reference into this act is wrongly
treated as external, or the reverse, the sentence is probably ambiguous for a reader too.

Ranges ("points 2.3.2 to 2.3.9") are checked at their two ends.

A placeholder for an act not yet named ("Article 12 of [ABC TSI]") is also a reference into
another act. Articles inserted by an amendment ("Article 2a") are read as articles of their own,
and a chain such as "Article 3, paragraph 2, subparagraph 2 of paragraph 3, and paragraph 4 to 6"
as references to paragraphs 2, 3, 4 and 6 of Article 3.

## A draft with its deletions struck through

A draft edited in a word processor often shows what it deletes struck through. `pdftotext` keeps
those words and drops the strike, so the extractor would read deleted text as part of the draft.
Give it `--drop-struck`:

```bash
python3 tools/oj_extract.py draft.pdf --drop-struck --namespace Draft.Text --title "Draft TSI" \
  --json build/draft.json
```

`tools/pdf_struck.py` finds the thin rectangles drawn through the middle of words (an underline,
drawn under the words, is not a strike), and the text is read without the words they cross. The
module lists what was left out (`deleted`), and the list numbers whose item is struck but which
are not struck themselves (`numbersLeft`): a reader of the clean text would see an empty numbered
item. Look at the pages with a strike before trusting the result (`pdftoppm -png -r 100
draft.pdf page`). The tool refuses a page it cannot read rather than guessing.

Inserted text is not marked in such PDFs, so what a draft adds is found by comparing it with the
version in force. Words of the draft that the version in force does not contain can be recorded
as absences (the `absences` list in the input of `tools/verify_sources.py`, sources in the form
of `Register.Source`), and the tool checks that they are indeed absent. A quote of a draft,
marked `draftText`, is checked against its text without the struck-through words.

## Example: the TEL TSI

On the TEL TSI as published, the only dangling reference is

```
['article', 23] ['paragraph', 11, 5] | ... positively assessed national rules referred to in Article 11(5) of this Regulation ...
```

Article 11 has four paragraphs. This is flaw TEL-1.

## Keep the result in Lean

To make the result part of the build, write the layout as a Lean module and import it:

```bash
python3 tools/oj_extract.py draft.pdf --namespace LeanTsiRailways.Specs.Draft.Text \
  --title "Draft TSI" --lean LeanTsiRailways/Specs/Draft/Text.lean
```

The module ends with theorems that state what the checks found, for example

```lean
theorem dangling_refs : text.dangling = [
    ⟨.article 23, .paragraph 11 5⟩] := by
  decide +kernel
```

Lean recomputes each of them when it builds the module. When you correct the draft and rerun the
extractor, the theorem changes (`text.dangling = []`), and the change shows in the version
history of the module: each revision of the draft leaves a record of which errors it fixed.
