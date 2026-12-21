# Using Lean while drafting a TSI

These guides are for the people who draft or revise a Technical Specification for
Interoperability (TSI) or the act that adopts it: the European Union Agency for Railways' working
parties, the Commission, and the experts who review drafts. They show how to run the checks of
this repository on a draft, before it is adopted, so that errors are fixed while they are still
cheap to fix.

You do not need to know Lean to run the first check. The other two ask you to write a few lines
of Lean, given in the guides; a build that fails tells you what is wrong.

| Guide | What it checks | What it would have caught in the TEL TSI |
|---|---|---|
| [1. The layout of a draft](01-layout.md) | References that point nowhere, numbering gaps and duplicates, the table of contents against the body | Article 23(b) refers to an Article 11(5) that does not exist (TEL-1) |
| [2. Dates](02-dates.md) | Entry into force, application dates and deadlines: none falls before the entry into force, dependent obligations come in order | Point 1.2.1(2) of the Annex reserves codes "until 31 December 2025", before the act was adopted (TEL-2) |
| [3. Citations of other acts](03-citations.md) | Every act the draft cites is cited with its number, date and title as recorded from the Official Journal | Footnote (5) of Regulation 2023/1693 cites the CCS TSI as repealing "2016/91" (OPE-A1) |
| [4. From a finding to a fix](04-findings.md) | Recording a finding, having it reviewed, publishing it | |

## What these checks do not do

- They do not check what a requirement means, whether it is technically right, or whether two
  requirements are compatible. That needs the requirement translated into Lean, point by point,
  which this repository has not done yet for any TSI (see [`coverage/`](../coverage/README.md)).
- The layout is read from the text by a heuristic extractor. It reports what it could not read
  (`rejected`), and a person has to look at that list.
- A check that passes says that the draft has none of the errors that check looks for, nothing
  more.

## Setting up

Install [`elan`](https://github.com/leanprover/elan) (it installs the Lean version this
repository pins), Python 3.10 or later, and `pdftotext` (part of poppler: `brew install poppler`
on macOS, `apt install poppler-utils` on Debian or Ubuntu). Then, in the repository:

```bash
scripts/check.sh
```

The first build takes a few minutes; later ones rebuild only what changed.
