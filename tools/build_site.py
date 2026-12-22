#!/usr/bin/env python3
"""Build the project's static web site (GitLab or GitHub Pages).

Inputs:
* the register and its checks, as printed by ``lake exe tsi-export`` (``--data``);
* the flaw reports, ``defects/defects.json`` (``--defects``);
* the Lean sources and ``coverage/*.md`` under ``--root``.

Output (``--out``, default ``public/``): ``index.html`` (overview), ``defects.html`` (the flaws,
with filters), ``specs.html`` (the TSIs, their acts and what is translated), ``coverage/*.html``,
and ``lean/`` (every Lean file with line anchors).

The build refuses a flaw entry whose Lean theorem is not in the sources, and checks every
internal link and anchor of the generated pages.  No third-party packages; no external
resources are loaded by the pages.
"""

from __future__ import annotations

import argparse
import datetime as dt
import html
import json
import os
import re
import shutil
import sys
from html.parser import HTMLParser
from pathlib import Path

KINDS = {
    "normative": ("Defect in normative text",
                  "A requirement that is contradictory, ambiguous or wrong, with an observable "
                  "consequence"),
    "minor": ("Minor flaw",
              "An ambiguity with a clearly intended reading, an error in informative text, or a "
              "defect of limited effect"),
    "known": ("Already reported",
              "Reported before, in a corrigendum, an amendment, an ERA technical document or an "
              "issue tracker"),
}
EFFECTS = {
    "real": "Seen in published data or user reports",
    "divergent": "Implementations disagree (constructed input)",
    "uniform": "All implementations repair it the same way",
    "follows": "Implementations follow the text",
    "none": "No effect found",
    "untestable": "Cannot be tested",
    "nottested": "Not tested",
    "na": "Not applicable",
}
EVIDENCE = {
    "primaryText": "Read in the Official Journal (the act, or its citation in another act); the quote is checked against the file",
    "consolidatedText": "Read in a consolidated version (EUR-Lex documentation tool, no legal effect); the quote is checked against the file",
    "officialTitle": "Verbatim title of an official catalogue entry",
    "reported": "Reported elsewhere, not yet checked against the act",
    "draftText": "Read in a draft (not adopted); the quote is checked against its text without the struck-through words",
}
REQUIRED = ("id", "tsi", "section", "title", "kind", "effect", "passage", "lean")

LEAN_GLOBS = ("LeanTsiRailways.lean", "LeanTsiRailways/**/*.lean", "LeanTsiRailwaysTests.lean",
              "LeanTsiRailwaysTests/**/*.lean", "Main.lean", "AuditAxioms.lean")

e = html.escape


# --- Lean sources -----------------------------------------------------------------------------

def lean_files(root: Path) -> list[Path]:
    seen: list[Path] = []
    for pattern in LEAN_GLOBS:
        for p in sorted(root.glob(pattern)):
            if p.is_file() and ".lake" not in p.parts and p not in seen:
                seen.append(p)
    return seen


THEOREM = re.compile(r"^\s*(?:private\s+|protected\s+)?theorem\s+([^\s:({\[]+)")


def theorem_index(root: Path) -> dict[str, dict]:
    """Full name -> {file, line, doc} for every theorem stated in the sources."""
    index: dict[str, dict] = {}
    for path in lean_files(root):
        rel = path.relative_to(root).as_posix()
        lines = path.read_text(encoding="utf-8").splitlines()
        stack: list[str] = []
        doc: str | None = None
        i = 0
        while i < len(lines):
            line = lines[i]
            stripped = line.strip()
            if stripped.startswith("/--"):
                buf = [stripped[3:]]
                while "-/" not in buf[-1] and i + 1 < len(lines):
                    i += 1
                    buf.append(lines[i].strip())
                doc = " ".join(buf).split("-/")[0].strip()
                i += 1
                continue
            m = re.match(r"^namespace\s+(\S+)", stripped)
            if m:
                stack.extend(m.group(1).split("."))
            m2 = re.match(r"^end\s+(\S+)", stripped)
            if m2:
                parts = m2.group(1).split(".")
                if stack[-len(parts):] == parts:
                    del stack[-len(parts):]
            m3 = THEOREM.match(line)
            if m3:
                name = ".".join(stack + [m3.group(1)])
                index[name] = {"file": rel, "line": i + 1, "doc": doc or ""}
                doc = None
            elif stripped and not stripped.startswith(("--", "@[")):
                doc = None  # the doc comment belonged to another declaration
            i += 1
    return index


def lean_href(rel: str, line: int | None = None, prefix: str = "") -> str:
    return f"{prefix}lean/{rel}.html" + (f"#L{line}" if line else "")


# --- Page frame -------------------------------------------------------------------------------

NAV = (("index.html", "Overview"), ("defects.html", "Flaws"), ("specs.html", "Specifications"),
       ("lean/index.html", "Lean source"))


def page(title: str, body: str, prefix: str = "", status: str = "", repo: str | None = None) -> str:
    nav = "".join(f'<a href="{prefix}{href}">{e(label)}</a>' for href, label in NAV)
    code = f' Code: <a href="{e(repo)}">{e(repo.removeprefix("https://"))}</a>.' if repo else ""
    return f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{e(title)}</title>
<link rel="stylesheet" href="{prefix}style.css">
</head>
<body>
<header class="top"><a class="brand" href="{prefix}index.html">Railway TSIs in Lean 4</a><nav>{nav}</nav></header>
<main>
{body}
</main>
<footer><p>Lean 4 translations of the EU Technical Specifications for Interoperability, after the method of
<a href="https://github.com/bio-ontology-research-group/lean-semantic-web">Lean Semantic Web</a>.{code}
Translations, proofs and reviews were produced with the help of AI agents; every fact records its source and how it was obtained.
Status: {e(status)}.</p></footer>
</body>
</html>
"""


# --- Index ------------------------------------------------------------------------------------

def stat(n, label: str) -> str:
    return f'<div class="stat"><span class="n">{e(str(n))}</span><span class="l">{e(label)}</span></div>'


def build_index(data: dict, defects: list[dict], thms: dict, ctx: dict) -> str:
    reg = data["register"]
    ev = data["evidence"]
    stated = sum(1 for n in thms if n.startswith("LeanTsiRailways."))
    translated = sum(1 for r in reg if r["translation"])
    normative = sum(1 for d in defects if d["kind"] == "normative")
    tel = next((r for r in reg if r["tsi"] == "TEL"), None)
    lay = (data.get("tel") or {}).get("layout")
    tel_status = (f': the layout of the TEL TSI ({lay["articles"]} articles, {lay["points"]} Annex points, '
                  f'{lay["references"]} cross-references) and its dates' if lay else "")
    tel_line = (f'The latest TSI is the TEL TSI, {e(tel["act"]["citation"])} '
                f'of {e(fmt_date(tel["adopted"]))}, which repeals the TAF and TAP TSIs.') if tel else ""
    body = f"""
<h1>Railway TSIs in Lean 4</h1>
<p class="lede">Lean 4 translations of the Technical Specifications for Interoperability (TSIs) of the rail
system of the European Union, used to find places where the texts are contradictory, ambiguous or
wrong. {tel_line}</p>
<p><strong>Status.</strong> The register of the {len(data["inForce"])} TSIs in force and the acts they replaced is in
Lean, with machine-checked facts about it. {translated} of {len(reg)} acts have their text translated so far{tel_status}.
Of the {sum(ev.values())} recorded sources, {ev["primaryText"]} quote the Official Journal,
{ev.get("consolidatedText", 0)} quote a consolidated version, {ev["officialTitle"]} are verbatim catalogue titles, and
{ev["reported"]} are reported by other pages and still to be checked.</p>
<div class="stats">
{stat(len(data["inForce"]), "TSIs in force")}
{stat(len(reg), "acts in the register")}
{stat(translated, "acts with text translated")}
{stat(ev["primaryText"], "facts checked against the act")}
{stat(stated, "theorems stated, all machine-checked")}
{stat(normative, "defects in normative text")}
</div>
<p class="buttons"><a class="button" href="defects.html">Browse the flaws</a>
<a class="button" href="specs.html">Specifications and coverage</a>
<a class="button" href="lean/index.html">Lean source</a>{
    f' <a class="button" href="{e(ctx["repo"])}">Code repository</a>' if ctx["repo"] else ""}</p>
<h2>Method</h2>
<ol>
<li>Each act is read from its Official Journal text and its layout (articles, Annex points, appendices,
cross-references) is generated as Lean data by <code>tools/oj_extract.py</code>, never typed by hand.</li>
<li>The normative content is translated item by item, each with its point number in the doc comment;
<code>coverage/</code> lists every normative item and how it is translated.</li>
<li>Theorems state what the text implies, including where it contradicts itself or points nowhere.
Every theorem is checked by Lean's kernel, and <code>AuditAxioms.lean</code> rejects any proof that uses
<code>sorry</code> or an axiom beyond Lean's three standard ones.</li>
<li>A flaw is published only with the passage, the Lean theorem that shows it, and how implementations behave.</li>
</ol>
<h2>Limits</h2>
<ul>
<li>The normative content of the TSIs (requirements, data exchanges) is not translated yet: what is checked
is the identity, dates, repeals and layout of the acts.</li>
<li>Most amendments come from pages that report them, and are marked as such until checked against the acts.
The lists of amending acts are those found, not all amendments.</li>
<li>The texts read are kept outside the repository; <code>tools/verify_sources.py</code> checks the quotes
where the files are present, and their SHA-256 is committed.</li>
<li>The layout extraction is heuristic: rejected heading candidates are listed for a reader to check.</li>
</ul>
"""
    return page("Railway TSIs in Lean 4", body, status=ctx["status"], repo=ctx["repo"])


MONTHS = ("January", "February", "March", "April", "May", "June", "July", "August", "September",
          "October", "November", "December")


def fmt_date(iso: str | None) -> str:
    """'2026-02-06' -> '6 February 2026' (independent of the locale)."""
    if not iso:
        return "date not recorded"
    d = dt.date.fromisoformat(iso)
    return f"{d.day} {MONTHS[d.month - 1]} {d.year}"


# --- Defects ----------------------------------------------------------------------------------

def validate_defects(defects: list[dict], thms: dict, tsis: set[str]) -> None:
    ids = set()
    for d in defects:
        missing = [k for k in REQUIRED if not d.get(k)]
        if missing:
            raise ValueError(f"flaw {d.get('id', '?')}: missing {', '.join(missing)}")
        if d["id"] in ids:
            raise ValueError(f"flaw {d['id']}: duplicate id")
        ids.add(d["id"])
        if d["kind"] not in KINDS:
            raise ValueError(f"flaw {d['id']}: unknown kind {d['kind']!r}")
        if d["effect"] not in EFFECTS:
            raise ValueError(f"flaw {d['id']}: unknown effect {d['effect']!r}")
        if d["tsi"] not in tsis:
            raise ValueError(f"flaw {d['id']}: unknown TSI {d['tsi']!r}")
        if not re.fullmatch(r"[A-Za-z0-9_-]+", d["id"]):
            raise ValueError(f"flaw {d['id']}: id must be letters, digits, '-' or '_'")
        if d["lean"] not in thms:
            raise ValueError(f"flaw {d['id']}: Lean theorem {d['lean']} is not in the sources")


def options(name: str, all_label: str, items: list[tuple[str, str, int]]) -> str:
    opts = "".join(f'<option value="{e(v)}">{e(label)} ({n})</option>' for v, label, n in items)
    return (f'<label>{e(all_label)}<select id="f-{name}" data-key="{name}">'
            f'<option value="">{e(all_label)}</option>{opts}</select></label>')


def build_defects(defects: list[dict], data: dict, thms: dict, ctx: dict) -> str:
    acts: dict[str, dict] = {}  # TSI -> the act in force, or the last act recorded
    for r in data["register"]:
        if r["inForce"] or not acts.get(r["tsi"], {}).get("inForce"):
            acts[r["tsi"]] = r
    rows = "".join(
        f"<tr><td>{e(label)}</td><td>{e(meaning)}</td>"
        f"<td class=\"num\">{sum(1 for d in defects if d['kind'] == k)}</td></tr>"
        for k, (label, meaning) in KINDS.items())
    count = lambda key, val: sum(1 for d in defects if d[key] == val)  # noqa: E731
    tsis = sorted({d["tsi"] for d in defects})
    filters = "".join([
        options("k", "Any kind", [(k, KINDS[k][0], count("kind", k)) for k in KINDS]),
        options("t", "Any TSI", [(t, t, count("tsi", t)) for t in tsis]),
        options("e", "Any effect on real systems", [(k, v, count("effect", k)) for k, v in EFFECTS.items()]),
    ])
    entries = "".join(defect_entry(d, acts, thms) for d in defects)
    if not defects:
        entries = ('<p class="empty">No flaws are published yet. A flaw is published with the passage of '
                   'the act, the Lean theorem that shows it and the evidence from implementations. No act text '
                   'is translated yet, so there is nothing to report. See <a href="specs.html">Specifications</a> '
                   'for the state of each TSI.</p>')
    body = f"""
<h1>Flaws in the TSIs</h1>
<p class="lede">Places where a TSI is contradictory, ambiguous or wrong, each with the passage, the Lean
theorem that shows it, earlier reports, and how real systems behave. Click an entry to open it.</p>
<table class="summary"><thead><tr><th>Kind</th><th>Meaning</th><th>Entries</th></tr></thead>
<tbody>{rows}</tbody></table>
<div class="filters">{filters}<button type="button" id="f-clear">Clear filters</button>
<span class="shown"><span id="f-count">{len(defects)}</span> shown</span></div>
<div id="entries">{entries}</div>
<script src="defects.js"></script>
"""
    return page("Flaws in the TSIs", body, status=ctx["status"], repo=ctx["repo"])


def defect_entry(d: dict, acts: dict, thms: dict) -> str:
    act = acts.get(d["tsi"])
    spec = (f'<a href="{e(act["act"]["url"])}">{e(d["tsi"])} TSI, {e(act["act"]["citation"])}</a>'
            if act else e(d["tsi"]))
    thm = thms[d["lean"]]
    analysis = "".join(f"<li>{e(a)}</li>" for a in d.get("analysis", []))
    tags = (f'<span class="badge kind-{e(d["kind"])}">{e(KINDS[d["kind"]][0])}</span>'
            f'<span class="badge effect">{e(EFFECTS[d["effect"]])}</span>')
    earlier = d.get("earlier_reports") or "None found"
    return f"""<details class="entry" id="{e(d["id"])}" data-k="{e(d["kind"])}" data-t="{e(d["tsi"])}" data-e="{e(d["effect"])}">
<summary><span class="id">{e(d["id"])}</span> <span class="where">{e(d["section"])}, {e(d["tsi"])} TSI</span>
<span class="title">{e(d["title"])}</span> {tags}</summary>
<dl><dt>Specification</dt><dd>{spec}</dd><dt>Section</dt><dd>{e(d["section"])}</dd>
<dt>Kind</dt><dd>{e(KINDS[d["kind"]][0])}</dd><dt>Earlier reports</dt><dd>{e(earlier)}</dd>
<dt>Real systems</dt><dd>{e(EFFECTS[d["effect"]])}</dd></dl>
<h4>Passage</h4><blockquote>{e(d["passage"])}</blockquote>
<h4>Lean proof</h4><p><a href="{lean_href(thm["file"], thm["line"])}"><code>{e(d["lean"])}</code></a>
{(" — " + e(thm["doc"])) if thm["doc"] else ""}</p>
{f"<h4>Analysis</h4><ul>{analysis}</ul>" if analysis else ""}
</details>
"""


DEFECTS_JS = """(function () {
  var selects = Array.prototype.slice.call(document.querySelectorAll('.filters select'));
  var count = document.getElementById('f-count');
  var params = new URLSearchParams(location.search);
  selects.forEach(function (s) {
    var v = params.get(s.dataset.key);
    if (v) { s.value = v; }
    s.addEventListener('change', apply);
  });
  document.getElementById('f-clear').addEventListener('click', function () {
    selects.forEach(function (s) { s.value = ''; });
    apply();
  });
  function apply() {
    var shown = 0;
    var q = new URLSearchParams();
    selects.forEach(function (s) { if (s.value) { q.set(s.dataset.key, s.value); } });
    document.querySelectorAll('.entry').forEach(function (el) {
      var ok = selects.every(function (s) { return !s.value || el.dataset[s.dataset.key] === s.value; });
      el.hidden = !ok;
      if (ok) { shown += 1; }
    });
    count.textContent = String(shown);
    var qs = q.toString();
    history.replaceState(null, '', qs ? '?' + qs : location.pathname + location.hash);
  }
  apply();
  if (location.hash) {
    var target = document.getElementById(location.hash.slice(1));
    if (target && target.tagName === 'DETAILS') { target.open = true; }
  }
})();
"""


# --- Specifications ---------------------------------------------------------------------------

def act_cell(a: dict) -> str:
    return f'<a href="{e(a["url"])}">{e(a["short"])}</a>'


def source_item(s: dict) -> str:
    quote = (f'<blockquote>{e(s["quote"])}</blockquote><span class="muted">{e(s["file"])}</span>'
             if s.get("quote") else "")
    return (f'<li><a href="{e(s["url"])}">{e(s["note"])}</a> <span class="muted">({e(s["evidence"])})</span>'
            f'{quote}</li>')


def dated_rows(items: list[dict]) -> str:
    return "".join(f'<tr><td>{e(d["place"])}</td><td>{e(fmt_date(d["date"]))}</td>'
                   f'<td>{e(", ".join(d["provisions"]))}</td><td><q>{e(d["quote"])}</q></td></tr>' for d in items)


def build_articles(tel: dict) -> str:
    """The provisions of the articles of the TEL TSI, as `Specs.Tel.Articles` records them."""
    provisions = tel.get("articles") or []
    if not provisions:
        return ""
    rows = "".join(
        f'<tr><td>{e(p["place"])}</td><td>{e(p["kind"])}</td><td>{e(", ".join(p["bearers"])) or "&mdash;"}</td>'
        f'<td>{e(", ".join(p["processes"]))}</td><td>{e(fmt_date(p["appliesFrom"]))}</td>'
        f'<td>{e(fmt_date(p["deadline"])) if p["deadline"] else ""}</td>'
        f'<td>{e(", ".join(p["refs"] + [r + " (needed)" for r in p["uses"] if r not in p["refs"]]))}</td>'
        f'<td><details><summary>Words read</summary>{"".join(f"<q>{e(q)}</q> " for q in p["quotes"])}</details></td></tr>'
        for p in provisions)
    tests = tel.get("tests", {})
    status = ("pass" if tests.get("kindsQuoted") and tests.get("bearersAndProcessesNamed") else "FAIL")
    variant = ", ".join(tests.get("variantStakeholder", [])) or "none"
    return f"""
<h3>The articles, provision by provision</h3>
<p>{len(provisions)} provisions cover every paragraph of Articles 1 to 27, in
<a href="{lean_href("LeanTsiRailways/Specs/Tel/Articles.lean")}"><code>Specs.Tel.Articles</code></a>: who each binds,
the processes of Article 2(1) it names, the date from which it applies (Article 27, point by point), its deadline,
and the provisions it refers to or needs. Theorems check the references against the layout, the dates against
Article 27 and against what each provision needs, and that freight-only or passenger-only parties get no process of
the other traffic. That each bearer, process and modal verb is in the words read is tested by evaluation, not proved:
{status}. Provisions writing &ldquo;telematic stakeholder&rdquo;: {e(variant)}.</p>
<div class="scroll"><table><thead><tr><th>Provision</th><th>Kind</th><th>Binds</th><th>Processes</th><th>Applies from</th>
<th>Deadline</th><th>Refers to</th><th>Evidence</th></tr></thead><tbody>{rows}</tbody></table></div>
<h3>The ERA Ontology and the XSD data and message model (Annex, point 1.4)</h3>
<p>Point 1.4(2) binds the Agency to ensure that the ERA Ontology is compatible with ERA-TD-105, the
&ldquo;XSD Data and message model&rdquo; of Appendix C, index [105], and includes it as a subset.
<a href="{lean_href("LeanTsiRailways/Specs/Tel/DataPresentation.lean")}"><code>Specs.Tel.DataPresentation</code></a>
proves that generating the XSD from the ontology meets this obligation, that it is not required (an XSD written
by hand complies when its elements are in the ontology), and that a change of the ontology can break the
obligation for an XSD that stays as it is, while additions cannot.</p>
"""


def build_annex(tel: dict) -> str:
    """The provisions of the Annex, the message exchanges of sections 2 to 4, the interfaces
    of Appendix A and the milestones of Appendix G, as `Specs.Tel.Annex` records them."""
    annex = tel.get("annex") or {}
    provisions = annex.get("provisions") or []
    if not provisions:
        return ""
    rows = "".join(
        f'<tr><td>{e(p["place"])}</td><td>{e(p["kind"])}</td><td>{e(", ".join(p["bearers"])) or "&mdash;"}</td>'
        f'<td><details><summary>Words read</summary>{"".join(f"<q>{e(q)}</q> " for q in p["quotes"])}</details></td></tr>'
        for p in provisions)
    xrows = "".join(
        f'<tr><td>{e(x["place"])}</td><td>{e(", ".join(x["senders"]))}</td><td>{e(", ".join(x["messages"]))}</td>'
        f'<td>{e(", ".join(x["receivers"])) or "&mdash;"}</td></tr>'
        for x in annex.get("exchanges", []))
    tests = annex.get("tests", {})
    status = ("pass" if all(tests.get(k) for k in ("kindsQuoted", "bearersNamed", "messagesNamed", "citationsQuoted"))
              else "FAIL")
    misprinted = ", ".join(tests.get("misprinted", [])) or "none"
    irows = "".join(
        f'<tr><td>{e(i["part"])}</td><td>{e(i["tsi"])}</td><td>{e(i["requirement"])}</td>'
        f'<td>{"<br>".join(e(t) for t in i["tel"])}</td><td>{"<br>".join(e(o) for o in i["other"])}</td></tr>'
        for i in annex.get("interfaces", []))
    mrows = "".join(
        f'<tr><td>{e(m["point"])}</td><td>{e(m["services"]) or "&mdash;"}</td>'
        f'<td>{fmt_date(m["date"]) if m.get("date") else "none"}</td><td><q>{e(m["quote"])}</q></td></tr>'
        for m in annex.get("milestones", []))
    interfaces = (f"""
<h3>Interfaces with other TSIs (Appendix A)</h3>
<p>The points of the other TSIs are recorded as printed and not checked: their texts are not read here.</p>
<div class="scroll"><table><thead><tr><th>Part</th><th>TSI</th><th>Requirement</th><th>Telematics TSI</th><th>Other TSI</th></tr></thead>
<tbody>{irows}</tbody></table></div>""" if irows else "")
    milestones = (f"""
<h3>Implementation milestones (Appendix G)</h3>
<div class="scroll"><table><thead><tr><th>Basic parameter</th><th>Services</th><th>Milestone</th><th>Row as printed</th></tr></thead>
<tbody>{mrows}</tbody></table></div>""" if mrows else "")
    return f"""
<h3>The Annex, provision by provision</h3>
<p>{len(provisions)} provisions cover every point of the Annex that has words of its own: sections 1 (common
requirements), 2 (capacity management, train preparation, traffic management), 3 (freight wagons), 4 (rail ticketing
and passenger travel information) and 5 (specific cases, of which there are none), and the numbered subpoints of the
appendices, in <a href="{lean_href("LeanTsiRailways/Specs/Tel/Annex.lean")}"><code>Specs.Tel.Annex</code></a>. The
tables of the appendices are data checked against the layout of the act. Theorems check that every point and every
appendix is translated, that every message exchanged is specified and cites the index of Appendix C the layout finds
there, that replies go back to the sender, that the open points of the text are those of Appendix B, and that the
Annex binds the parties of the articles that refer to it. That each modal verb, bearer, message and receiver is in
the words read is tested by evaluation, not proved: {status}. Places that misprint a message name:
{e(misprinted)}.</p>
<div class="scroll"><table><thead><tr><th>Provision</th><th>Kind</th><th>Binds</th><th>Evidence</th></tr></thead>
<tbody>{rows}</tbody></table></div>
<h3>Who sends which message to whom</h3>
<div class="scroll"><table><thead><tr><th>Provision</th><th>Senders</th><th>Messages</th><th>Receivers</th></tr></thead>
<tbody>{xrows}</tbody></table></div>{interfaces}{milestones}
"""


def build_tel_section(tel: dict | None) -> str:
    if not tel:
        return ""
    lay = tel["layout"]
    dangling = "".join(f'<li>{e(r["from"])} refers to {e(r["to"])}, which the act does not contain</li>'
                       for r in lay["dangling"]) or "<li>None</li>"
    head = "<thead><tr><th>Where</th><th>Date</th><th>Provisions</th><th>Words read</th></tr></thead>"
    return f"""
<h2>TEL TSI: dates and layout</h2>
<p>Published on {e(fmt_date(tel["published"]))}; in force from {e(fmt_date(tel["entryIntoForce"]))}, the twentieth
day after publication (Article 27(1)). Computed in <a href="{lean_href("LeanTsiRailways/Specs/Tel.lean")}"><code>Specs.Tel</code></a>.</p>
<h3>Provisions applying later (Article 27)</h3>
<div class="scroll"><table>{head}<tbody>{dated_rows(tel["application"])}</tbody></table></div>
<h3>Dated obligations</h3>
<div class="scroll"><table>{head}<tbody>{dated_rows(tel["deadlines"])}</tbody></table></div>
<h3>Layout checks</h3>
<p>{lay["articles"]} articles, {lay["points"]} Annex points, {lay["appendices"]} appendices and parts,
{lay["indexes"]} referenced documents, {lay["tocEntries"]} table-of-contents entries and {lay["references"]}
cross-references, generated from the text in <a href="{lean_href("LeanTsiRailways/Specs/Tel/Text.lean")}"><code>Specs.Tel.Text</code></a>.
Orphan points: {lay["orphans"]}; numbering gaps: {lay["numberingGaps"]}; duplicate numbers: {lay["duplicates"]};
table of contents against the body: {lay["tocMismatches"]} differences. References that point nowhere:</p>
<ul>{dangling}</ul>
{build_articles(tel)}
{build_annex(tel)}"""


OPE_OP = {"replace": "replaced", "amend": "amended", "delete": "deleted"}


def build_ope_section(ope: dict | None, coverage: dict[str, str] | None = None) -> str:
    if not ope:
        return ""
    cov = (coverage or {}).get(ope["act"].get("celex", ""))
    cov_link = f' What is translated, and what is not: <a href="coverage/{e(cov)}.html">coverage</a>.' if cov else ""
    dated = "".join(
        f'<tr><td>{e(d["place"])}</td><td>{e(fmt_date(d["date"]))}</td>'
        f'<td>{"deleted by the act" if d["deleted"] else "set by the act"}</td><td><q>{e(d["quote"])}</q></td></tr>'
        for d in ope["dated"])
    inserted = "".join(
        f'<tr><td>Article {e(i["article"])}</td><td>{e(i["kind"])}</td><td>{e(", ".join(i["bearers"]) or "-")}</td>'
        f'<td>{e(fmt_date(i.get("deadline")))}</td><td><q>{e(i["quote"])}</q></td></tr>'
        for i in ope["inserted"])
    instr = "".join(
        f'<tr><td>({i["no"]})</td><td>{e(", ".join(i["targets"]))}</td>'
        f'<td>{e(OPE_OP[i["op"]])}{" (in part)" if i["part"] else ""}</td><td><q>{e(i["words"])}</q></td></tr>'
        for i in ope["instructions"])
    checks = "".join(
        f'<tr><td>{e(c["by"])}</td><td>{e(c["point"])}</td><td>{"agrees" if c["agrees"] else "DIFFERS"}</td></tr>'
        for c in ope["headingChecks"])
    order = ", ".join(f"({a}) before ({b})" for a, b in ope["outOfOrder"]) or "none"
    eis = ", ".join(str(n) for n in ope["europeanInstructionsInAppendixA"])
    return f"""
<h2>OPE TSI amendment: {act_cell(ope["act"])}</h2>
<p>The amending act, read instruction by instruction in <a href="{lean_href("LeanTsiRailways/Specs/Ope.lean")}">
<code>Specs.Ope</code></a>. Published on {e(fmt_date(ope["published"]))}; in force from
{e(fmt_date(ope["entryIntoForce"]))}, the twentieth day after publication (Article 2). The OPE TSI itself,
Implementing Regulation (EU) 2019/773, is not among the sources: only what the amendment says is checked.{cov_link}</p>
<h3>Articles inserted into the OPE TSI (Article 1(1))</h3>
<div class="scroll"><table><thead><tr><th>Article</th><th>Kind</th><th>Bearers</th><th>Deadline</th><th>Words read</th></tr></thead>
<tbody>{inserted}</tbody></table></div>
<h3>Dates</h3>
<div class="scroll"><table><thead><tr><th>Where</th><th>Date</th><th>Effect</th><th>Words read</th></tr></thead>
<tbody>{dated}</tbody></table></div>
<h3>Amending instructions (Article 1(2) and the Annex)</h3>
<p>{len(ope["instructions"])} instructions, numbered without a gap, generated from the text in
<a href="{lean_href("LeanTsiRailways/Specs/Ope/Text.lean")}"><code>Specs.Ope.Text</code></a>. Out of order: {e(order)}.</p>
<details><summary>All instructions</summary><div class="scroll"><table>
<thead><tr><th>No</th><th>Point</th><th>Effect</th><th>Words read</th></tr></thead><tbody>{instr}</tbody></table></div></details>
<h3>Headings as other texts cite them</h3>
<table><thead><tr><th>Cited by</th><th>Point</th><th>Against the heading the amendment gives</th></tr></thead><tbody>{checks}</tbody></table>
<h3>Cross-checks</h3>
<ul>
<li>Appendix A, as replaced: {ope["appendixAHeadings"]} headings, numbered without a gap or a duplicate.</li>
<li>European Instructions cited in Appendix A: {e(eis)}, all among those that Appendix C2 sets out.</li>
<li>RINF parameters cited: {ope["rinfParametersCited"]} distinct numbers, all among the {ope["rinfParametersDefined"]}
parameters of the consolidated RINF Regulation.</li>
</ul>"""


CCS_OP = OPE_OP


def ccs_layout(name: str, lay: dict) -> str:
    """One line of layout checks for an Annex that the CCS amendment puts in place."""
    if lay["tocMissing"] != lay["tocMissingBelowLevel3"]:
        other = f' ({lay["tocMissing"] - lay["tocMissingBelowLevel3"]} of them of the first three levels)'
    elif lay["tocMissing"]:
        other = " (all of the fourth level or below, which the table does not list)"
    else:
        other = ""
    return (f'<li>{e(name)}: {lay["points"]} points, {lay["appendices"]} appendices and parts, '
            f'{lay["tocEntries"]} table-of-contents entries, {lay["references"]} cross-references. '
            f'Orphan points: {lay["orphans"]}; numbering gaps: {lay["numberingGaps"]}; '
            f'duplicate numbers: {lay["duplicates"]}; points left out of the table of contents: '
            f'{lay["tocMissing"]}{e(other)}; other differences between the table and the body: '
            f'{lay["tocOther"]}; references that point nowhere: {len(lay["dangling"])}.</li>')


def build_ccs_section(ccs: dict | None, coverage: dict[str, str] | None = None) -> str:
    if not ccs:
        return ""
    cov = (coverage or {}).get(ccs["act"].get("celex", ""))
    cov_link = f' What is translated, and what is not: <a href="coverage/{e(cov)}.html">coverage</a>.' if cov else ""
    instr = "".join(
        f'<tr><td>{e(i["no"])}</td><td>{e(i["target"])}</td><td>{e(CCS_OP[i["op"]])}</td>'
        f'<td><q>{e(i["quote"])}</q></td></tr>' for i in ccs["instructions"])
    cites = "".join(
        f'<tr><td>{e(c["in"])}</td><td>{e(c["point"])}</td>'
        f'<td>{"yes" if c["exists"] else "NO"}</td><td><q>{e(c["quote"])}</q></td></tr>'
        for c in ccs["articleCitations"])
    dangling = "".join(f'<li>{e(d["from"])} cites {e(d["to"])}</li>' for d in ccs["annexI"]["dangling"]) or "<li>none</li>"
    t = ccs["tables"]
    reserved = ", ".join(f'{r["row"]} (index {r["index"]})' for r in t["toReserved"]) or "none"
    return f"""
<h2>CCS TSI amendment: {act_cell(ccs["act"])}</h2>
<p>The amending act, read in <a href="{lean_href("LeanTsiRailways/Specs/Ccs.lean")}"><code>Specs.Ccs</code></a>.
Adopted on {e(fmt_date(ccs["adopted"]))}, published on {e(fmt_date(ccs["published"]))}; in force from
{e(fmt_date(ccs["entryIntoForce"]))}, the twentieth day after publication (Article 3). It replaces both Annexes of
the CCS TSI in their entirety, so the file holds the whole of Annex I and Annex II as they now read. The articles of
the CCS TSI, Implementing Regulation (EU) 2023/1695, are not among the sources.{cov_link}</p>
<h3>Instructions (Article 1)</h3>
<div class="scroll"><table><thead><tr><th>No</th><th>Of 2023/1695</th><th>Effect</th><th>Words read</th></tr></thead>
<tbody>{instr}</tbody></table></div>
<h3>Points of Annex I that the amended articles cite</h3>
<div class="scroll"><table><thead><tr><th>Article</th><th>Point</th><th>In the new Annex I</th><th>Words read</th></tr></thead>
<tbody>{cites}</tbody></table></div>
<h3>Layout of the Annexes</h3>
<p>Generated from the text by <code>tools/oj_extract.py --replaced-annex</code> in
<a href="{lean_href("LeanTsiRailways/Specs/Ccs/AnnexI.lean")}"><code>Specs.Ccs.AnnexI</code></a> and
<a href="{lean_href("LeanTsiRailways/Specs/Ccs/AnnexII.lean")}"><code>Specs.Ccs.AnnexII</code></a>.</p>
<ul>{ccs_layout("Annex I", ccs["annexI"])}{ccs_layout("Annex II", ccs["annexII"])}</ul>
<p>References of Annex I that name no point of it. Why each is not a defect is stated with the proof in
<a href="{lean_href("LeanTsiRailways/Specs/Ccs.lean")}"><code>annex1_dangling_explained</code></a>.</p>
<ul>{dangling}</ul>
<h3>Appendix A: the tables of specifications</h3>
<p>Generated by <code>tools/ccs_tables.py</code> in <a href="{lean_href("LeanTsiRailways/Specs/Ccs/Tables.lean")}">
<code>Specs.Ccs.Tables</code></a>.</p>
<ul>
<li>Table A 1: {t["a1Rows"]} rows, of which {len(t["a1Deleted"])} read "Intentionally deleted"
({e(", ".join(t["a1Deleted"]) or "none")}). Indexes it lists that are not a row of Table A 2, or a deleted one:
{t["unresolved"]}. Rows that list a specification still reserved: {e(reserved)}.</li>
<li>Table A 2: {t["a2Rows"]} rows, of which {t["a2Deleted"]} deleted and {len(t["a2Reserved"])} reserved
({e(", ".join(t["a2Reserved"]) or "none")}). Specifications no row of Table A 1 lists: {t["unlisted"]}.</li>
<li>Tables A 3 and A 4: {t["standards"]} standards.</li>
<li>Citations of a row of Table A 1 in the Annex: {t["rowCitations"]}, of which {t["citationsUnresolved"]} name no
row or a deleted one; rows not deleted that none cites: {t["uncited"]}.</li>
<li>Citations of an index of Table A 2 elsewhere in the Annex: {t["indexCitations"]}, of which
{t["indexCitationsUnresolved"]} name no specification.</li>
</ul>"""


def build_rinf_section(rinf: dict | None, thms: dict, coverage: dict[str, str] | None = None) -> str:
    if not rinf:
        return ""
    cov = (coverage or {}).get(rinf["act"].get("celex", ""))
    cov_link = f' What is translated, and what is not: <a href="coverage/{e(cov)}.html">coverage</a>.' if cov else ""
    provs = "".join(
        f'<tr><td>{e(p["place"])}</td><td>{e(p["kind"])}</td><td>{e(", ".join(p["bearers"]) or "none")}</td>'
        f'<td>{e(fmt_date(p["deadline"]) if p["deadline"] else "")}</td><td>{e(p["origin"])}</td>'
        f'<td><q>{e(p["quote"])}</q></td></tr>' for p in rinf["provisions"])
    lay, t1, app = rinf["layout"], rinf["table1"], rinf["appendixA"]
    order = "; ".join(f'{o["row"]} before {o["before"]}' for o in t1["outOfOrder"]) or "none"
    missing = "; ".join(f'[{m["entry"]}] cites {m["point"]}' for m in app["pointsMissing"]) or "none"
    ccs = "".join(
        f'<tr><td>[{e(c["entry"])}]</td><td>{e(c["index"])}</td><td>{e(c["reference"] or "no row")}</td>'
        f'<td>{e(c["version"] or "")}</td></tr>' for c in app["ccsIndexes"])
    obs = []
    for o in rinf["observations"]:
        t = thms.get(o["theorem"])
        if t is None:
            raise SystemExit(f"RINF observation names {o['theorem']}, which is not a theorem of the Lean sources")
        obs.append(f'<li>{e(o["statement"])} (<a href="{lean_href(t["file"], t["line"])}">'
                   f'<code>{e(o["theorem"].split(".")[-1])}</code></a>)</li>')
    return f"""
<h2>RINF Regulation: {act_cell(rinf["act"])}</h2>
<p>The common specifications for the register of railway infrastructure, read in
<a href="{lean_href("LeanTsiRailways/Related/Rinf.lean")}"><code>Related.Rinf</code></a> in the consolidated version of
{e(fmt_date(rinf["consolidated"]))}: the act as amended by Implementing Regulation (EU) 2023/1694, published on
{e(fmt_date(rinf["m1Published"]))}. A consolidated version has no legal effect, and the texts of 2019/777 and 2023/1694
as published are not among the sources, so what is found here is recorded as observations, not as flaws.
Adopted on {e(fmt_date(rinf["adopted"]))}, published on {e(fmt_date(rinf["published"]))}, in force from
{e(fmt_date(rinf["entryIntoForce"]))} and applicable from {e(fmt_date(rinf["appliesFrom"]))}.{cov_link}</p>
<h3>Provisions of the articles</h3>
<div class="scroll"><table><thead><tr><th>Where</th><th>Kind</th><th>Bearers</th><th>Deadline</th><th>Written by</th><th>Words read</th></tr></thead>
<tbody>{provs}</tbody></table></div>
<h3>Layout, Table 1 and Appendix A</h3>
<p>Generated by <code>tools/oj_extract.py --consolidated</code> in
<a href="{lean_href("LeanTsiRailways/Related/Rinf/Text.lean")}"><code>Related.Rinf.Text</code></a> and by
<code>tools/rinf_parameters.py</code> in <a href="{lean_href("LeanTsiRailways/Related/RinfParameters.lean")}">
<code>Related.RinfParameters</code></a>.</p>
<ul>
<li>{lay["articles"]} articles, {lay["points"]} points of the Annex, {lay["appendices"]} appendix and parts,
{lay["indexes"]} indexes; {lay["references"]} references inside the act, of which {lay["dangling"]} name nothing in it.</li>
<li>Table 1: {t1["rows"]} rows, {t1["parameters"]} of them parameters or groups of three parts or more. Out of order:
{e(order)}. Rows printed without the row of their group: {len(t1["orphans"])}. Rows with no member and no deadline:
{e(", ".join(t1["leavesWithoutDeadline"]) or "none")}.</li>
<li>Indexes of Appendix A that Table 1 cites: {e(", ".join(t1["citedIndexes"]))}, of which {t1["unresolvedIndexes"]}
are not an entry of that part. What of the CCS TSI it cites: {e(", ".join(t1["ccsCited"]) or "nothing")}.</li>
<li>Appendix A: {app["entries"]} entries. Parameters cited that are not rows of Table 1: {e(missing)}.</li>
</ul>
<p>Specifications that Appendix A-1 names by their index in Appendix A of the CCS TSI, against Table A 2 as
Implementing Regulation (EU) 2026/693 puts it in place ({app["ccsMismatches"]} mismatches of reference):</p>
<div class="scroll"><table><thead><tr><th>Entry</th><th>CCS index</th><th>Reference in Table A 2</th><th>Version in Table A 2</th></tr></thead>
<tbody>{ccs}</tbody></table></div>
<h3>Observations</h3>
<ul>{"".join(obs)}</ul>"""


def build_related(related: list[dict]) -> str:
    if not related:
        return ""
    rows = "".join(
        f'<tr><td><strong>{e(r["name"])}</strong></td><td>{act_cell(r["act"])}</td>'
        f'<td>{e(fmt_date(r["adopted"]))}</td><td>{e(r["relation"])}</td>'
        f'<td><details><summary>Sources</summary><ul>{"".join(source_item(s) for s in r["sources"])}</ul></details></td></tr>'
        for r in related)
    return f"""
<h2>Related acts</h2>
<p>Acts that are not TSIs but bear on them, recorded in <a href="{lean_href("LeanTsiRailways/Related.lean")}">
<code>LeanTsiRailways.Related</code></a>.</p>
<div class="scroll"><table><thead><tr><th>Act</th><th>Number</th><th>Adopted</th><th>Relation to the TSIs</th><th>Evidence</th></tr></thead>
<tbody>{rows}</tbody></table></div>
"""


def build_specs(data: dict, thms: dict, coverage: dict[str, str], ctx: dict) -> str:
    rows = []
    for r in data["register"]:
        status = ("In force" if r["inForce"] else
                  "Repealed by " + ", ".join(act_cell(a) for a in r["repealedBy"]))
        quoted = {q["act"] for q in data.get("amendmentsQuoted", []) if q["tsi"] == r["tsi"]}
        amended = ", ".join(act_cell(a) + ("" if a["short"] in quoted else
                                           ' <span class="badge ev-reported" title="Reported, not read">reported</span>')
                            for a in r["amendedBy"]) or "None recorded"
        cov = coverage.get(r["act"]["celex"])
        text = (f'<a href="coverage/{e(cov)}.html">{e(r["translation"] or "Coverage")}</a>'
                if cov else (e(r["translation"]) if r["translation"] else "Not yet"))
        ev = sorted({s["evidence"] for s in r["sources"]})
        evid = "".join(f'<span class="badge ev-{e(x)}" title="{e(EVIDENCE[x])}">{e(x)}</span>' for x in ev)
        srcs = "".join(source_item(s) for s in r["sources"])
        rows.append(f"""<tr class="{'' if r['inForce'] else 'repealed'}">
<td><strong>{e(r["tsi"])}</strong><br><span class="muted">{e(r["subject"])}</span></td>
<td>{act_cell(r["act"])}<br><span class="muted">{e(r["act"]["citation"])}</span></td>
<td>{e(fmt_date(r["adopted"]))}</td><td>{status}</td><td>{amended}</td><td>{text}</td>
<td>{evid}<details><summary>Sources</summary><ul>{srcs}</ul></details></td></tr>""")
    checks = "".join(
        f'<tr><td>{e(c["statement"])}</td><td><a href="{lean_href(thms[c["theorem"]]["file"], thms[c["theorem"]]["line"])}">'
        f'<code>{e(c["theorem"].split(".")[-1])}</code></a></td><td>{"holds" if c["holds"] else "FAILS"}</td></tr>'
        for c in data["checks"])
    stated = sorted((n, t) for n, t in thms.items() if n.startswith("LeanTsiRailways."))
    thm_rows = "".join(
        f'<tr><td><a href="{lean_href(t["file"], t["line"])}"><code>{e(n.removeprefix("LeanTsiRailways."))}</code></a></td>'
        f'<td>{e(t["doc"])}</td></tr>' for n, t in stated)
    legend = "".join(f'<li><span class="badge ev-{e(k)}">{e(k)}</span> {e(v)}</li>' for k, v in EVIDENCE.items())
    body = f"""
<h1>Specifications and coverage</h1>
<p class="lede">The acts that lay down the TSIs, as recorded in <a href="{lean_href("LeanTsiRailways/Register.lean")}">
<code>LeanTsiRailways.Register</code></a>. Repealed acts are kept, so that the replacement of TAF and TAP by the
TEL TSI, and of the 2016 CCS TSI by the 2023 one, can be checked.</p>
<ul class="legend">{legend}</ul>
<div class="scroll"><table class="register">
<thead><tr><th>TSI</th><th>Act</th><th>Adopted</th><th>Status</th><th>Amended by (found)</th><th>Text in Lean</th><th>Evidence</th></tr></thead>
<tbody>{"".join(rows)}</tbody></table></div>
{build_related(data.get("related", []))}
{build_tel_section(data.get("tel"))}
{build_ope_section(data.get("ope"), coverage)}
{build_ccs_section(data.get("ccs"), coverage)}
{build_rinf_section(data.get("rinf"), thms, coverage)}
<h2>Checks on the register</h2>
<table><thead><tr><th>Statement</th><th>Theorem</th><th>Value</th></tr></thead><tbody>{checks}</tbody></table>
<h2>Theorems</h2>
<p>Every theorem stated in the library, with its doc comment. All are checked by Lean's kernel and audited for axioms.</p>
<div class="scroll"><table><thead><tr><th>Theorem</th><th>Statement</th></tr></thead><tbody>{thm_rows}</tbody></table></div>
"""
    return page("Specifications and coverage", body, status=ctx["status"], repo=ctx["repo"])


# --- Coverage pages (minimal Markdown) --------------------------------------------------------

def inline_md(s: str) -> str:
    out = e(s)
    out = re.sub(r"`([^`]+)`", r"<code>\1</code>", out)
    out = re.sub(r"\*\*([^*]+)\*\*", r"<strong>\1</strong>", out)

    def link(m: re.Match) -> str:
        href = m.group(2)
        if href.endswith(".md") and "://" not in href:
            href = href[:-3] + ".html"
        return f'<a href="{href}">{m.group(1)}</a>'
    return re.sub(r"\[([^\]]+)\]\(([^)\s]+)\)", link, out)


def markdown(text: str) -> str:
    out: list[str] = []
    lines = text.splitlines()
    i = 0
    while i < len(lines):
        line = lines[i]
        if not line.strip():
            i += 1
            continue
        m = re.match(r"^(#{1,4})\s+(.*)$", line)
        if m:
            n = len(m.group(1))
            out.append(f"<h{n}>{inline_md(m.group(2))}</h{n}>")
            i += 1
            continue
        if line.startswith("|"):
            rows = []
            while i < len(lines) and lines[i].startswith("|"):
                rows.append([c.strip() for c in lines[i].strip().strip("|").split("|")])
                i += 1
            head, body = rows[0], rows[2:]  # rows[1] is the |---| separator
            out.append("<div class=\"scroll\"><table><thead><tr>" + "".join(f"<th>{inline_md(c)}</th>" for c in head)
                       + "</tr></thead><tbody>" + "".join(
                           "<tr>" + "".join(f"<td>{inline_md(c)}</td>" for c in r) + "</tr>" for r in body)
                       + "</tbody></table></div>")
            continue
        if re.match(r"^\s*(?:[-*]|\d+\.)\s+", line):
            ordered = bool(re.match(r"^\s*\d+\.", line))
            items = []
            while i < len(lines) and re.match(r"^\s*(?:[-*]|\d+\.)\s+", lines[i]):
                items.append(re.sub(r"^\s*(?:[-*]|\d+\.)\s+", "", lines[i]))
                i += 1
                while i < len(lines) and lines[i].startswith("  ") and lines[i].strip():
                    items[-1] += " " + lines[i].strip()
                    i += 1
            tag = "ol" if ordered else "ul"
            out.append(f"<{tag}>" + "".join(f"<li>{inline_md(x)}</li>" for x in items) + f"</{tag}>")
            continue
        para = [line]
        i += 1
        while i < len(lines) and lines[i].strip() and not re.match(r"^(#|\||\s*(?:[-*]|\d+\.)\s)", lines[i]):
            para.append(lines[i])
            i += 1
        out.append(f"<p>{inline_md(' '.join(x.strip() for x in para))}</p>")
    return "\n".join(out)


def build_coverage(root: Path, out: Path, ctx: dict) -> dict[str, str]:
    """Render coverage/*.md; returns CELEX -> page name for files that name a CELEX number."""
    found: dict[str, str] = {}
    src = root / "coverage"
    if not src.is_dir():
        return found
    (out / "coverage").mkdir(parents=True, exist_ok=True)
    for md in sorted(src.glob("*.md")):
        text = md.read_text(encoding="utf-8")
        m = re.search(r"CELEX:\s*`?(\d{5}R\d{4})`?", text)
        if m:
            found[m.group(1)] = md.stem
        title = re.search(r"^#\s+(.*)$", text, re.M)
        body = markdown(text)
        # Links from the coverage pages to Lean files go to the rendered sources.
        body = re.sub(r'href="(?:\.\./)?(LeanTsiRailways[^"#]*\.lean)"', r'href="../lean/\1.html"', body)
        (out / "coverage" / f"{md.stem}.html").write_text(
            page_with_prefix(title.group(1) if title else md.stem, body, "../", ctx), encoding="utf-8")
    return found


def page_with_prefix(title: str, body: str, prefix: str, ctx: dict) -> str:
    return page(title, body, prefix=prefix, status=ctx["status"], repo=ctx["repo"])


# --- Lean source pages ------------------------------------------------------------------------

def build_lean(root: Path, out: Path, thms: dict, ctx: dict) -> None:
    files = lean_files(root)
    items = []
    for path in files:
        rel = path.relative_to(root).as_posix()
        depth = rel.count("/") + 1  # lean/ plus the file's own folders
        prefix = "../" * depth
        src = path.read_text(encoding="utf-8").splitlines()
        rows = "".join(f'<tr id="L{n}"><td class="ln"><a href="#L{n}">{n}</a></td><td><pre>{e(line)}</pre></td></tr>'
                       for n, line in enumerate(src, start=1))
        n_thm = sum(1 for t in thms.values() if t["file"] == rel)
        body = (f'<h1><code>{e(rel)}</code></h1><p class="muted">{len(src)} lines, {n_thm} theorems. '
                f'<a href="{prefix}lean/index.html">All files</a></p>'
                f'<table class="code">{rows}</table>')
        target = out / "lean" / f"{rel}.html"
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(page(rel, body, prefix=prefix, status=ctx["status"], repo=ctx["repo"]), encoding="utf-8")
        items.append(f'<tr><td><a href="{e(rel)}.html"><code>{e(rel)}</code></a></td>'
                     f'<td class="num">{len(src)}</td><td class="num">{n_thm}</td></tr>')
    body = ("<h1>Lean source</h1><p class=\"lede\">Every Lean file of the project, with line anchors.</p>"
            "<table><thead><tr><th>File</th><th>Lines</th><th>Theorems</th></tr></thead><tbody>"
            + "".join(items) + "</tbody></table>")
    (out / "lean").mkdir(parents=True, exist_ok=True)
    (out / "lean" / "index.html").write_text(page("Lean source", body, prefix="../", status=ctx["status"],
                                                  repo=ctx["repo"]), encoding="utf-8")


# --- Link check -------------------------------------------------------------------------------

class _Links(HTMLParser):
    def __init__(self) -> None:
        super().__init__()
        self.ids: set[str] = set()
        self.links: list[str] = []

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if "id" in a:
            self.ids.add(a["id"])
        for key in ("href", "src"):
            if a.get(key):
                self.links.append(a[key])


def check_links(out: Path) -> list[str]:
    """Broken internal links and anchors in the generated site."""
    parsed: dict[Path, _Links] = {}
    for f in out.rglob("*.html"):
        p = _Links()
        p.feed(f.read_text(encoding="utf-8"))
        parsed[f.resolve()] = p
    broken = []
    for f, p in parsed.items():
        for link in p.links:
            if re.match(r"^[a-z][a-z0-9+.-]*:", link):
                continue  # absolute URL
            path, _, frag = link.partition("#")
            target = (f.parent / path).resolve() if path else f
            if path and not target.exists():
                broken.append(f"{f.relative_to(out.resolve())}: {link}")
            elif frag and target.suffix == ".html" and frag not in parsed[target].ids:
                broken.append(f"{f.relative_to(out.resolve())}: {link} (no anchor)")
    return broken


# --- Main -------------------------------------------------------------------------------------

def build(data: dict, defects: list[dict], root: Path, out: Path, status: str, repo: str | None) -> None:
    thms = theorem_index(root)
    for c in data["checks"]:
        if c["theorem"] not in thms:
            raise ValueError(f"check {c['theorem']} has no theorem in the sources")
    validate_defects(defects, thms, {r["tsi"] for r in data["register"]})
    if out.exists():
        shutil.rmtree(out)
    out.mkdir(parents=True)
    ctx = {"status": status, "repo": repo}
    (out / "style.css").write_text(STYLE, encoding="utf-8")
    (out / "defects.js").write_text(DEFECTS_JS, encoding="utf-8")
    coverage = build_coverage(root, out, ctx)
    (out / "index.html").write_text(build_index(data, defects, thms, ctx), encoding="utf-8")
    (out / "defects.html").write_text(build_defects(defects, data, thms, ctx), encoding="utf-8")
    (out / "specs.html").write_text(build_specs(data, thms, coverage, ctx), encoding="utf-8")
    build_lean(root, out, thms, ctx)
    broken = check_links(out)
    if broken:
        raise ValueError("broken internal links:\n  " + "\n  ".join(broken))


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--data", type=Path, required=True, help="JSON printed by `lake exe tsi-export`")
    ap.add_argument("--defects", type=Path, default=Path("defects/defects.json"))
    ap.add_argument("--root", type=Path, default=Path("."))
    ap.add_argument("--out", type=Path, default=Path("public"))
    ap.add_argument("--status-date", default=dt.date.today().isoformat())
    ap.add_argument("--repo-url", default=os.environ.get("REPO_URL"))
    args = ap.parse_args(argv)
    data = json.loads(args.data.read_text(encoding="utf-8"))
    defects = json.loads(args.defects.read_text(encoding="utf-8")) if args.defects.exists() else []
    try:
        build(data, defects, args.root, args.out, fmt_date(args.status_date), args.repo_url)
    except ValueError as err:
        print(f"build_site: {err}", file=sys.stderr)
        return 1
    print(f"site written to {args.out}/", file=sys.stderr)
    return 0


STYLE = """:root { --fg: #1d2330; --muted: #5d6678; --bg: #ffffff; --panel: #f4f6f9; --line: #d9dee7;
  --accent: #1f5fbf; --red: #a3262a; --amber: #8a5a00; --green: #1c6e3d; --gray: #4b5262; }
@media (prefers-color-scheme: dark) {
  :root { --fg: #e3e7ee; --muted: #a2abbb; --bg: #12151b; --panel: #1b2029; --line: #313848;
    --accent: #7fb0ff; --red: #ff8a8e; --amber: #f0c060; --green: #7fd8a0; --gray: #b8bfcc; } }
* { box-sizing: border-box; }
body { margin: 0; color: var(--fg); background: var(--bg);
  font: 16px/1.55 system-ui, -apple-system, "Segoe UI", Roboto, sans-serif; }
a { color: var(--accent); }
code, pre { font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; font-size: 0.9em; }
header.top { display: flex; flex-wrap: wrap; align-items: center; gap: 1rem 2rem; padding: 0.8rem 1.5rem;
  border-bottom: 1px solid var(--line); background: var(--panel); }
header.top .brand { font-weight: 700; text-decoration: none; color: var(--fg); }
header.top nav { display: flex; gap: 1.2rem; flex-wrap: wrap; }
header.top nav a { text-decoration: none; }
main { max-width: 76rem; margin: 0 auto; padding: 1.5rem; }
footer { max-width: 76rem; margin: 2rem auto 0; padding: 1rem 1.5rem 2rem; color: var(--muted);
  border-top: 1px solid var(--line); font-size: 0.9rem; }
h1 { font-size: 1.9rem; line-height: 1.2; margin: 0.5rem 0 0.8rem; }
.lede { font-size: 1.1rem; color: var(--muted); max-width: 60rem; }
.muted { color: var(--muted); font-size: 0.9em; }
.stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(10rem, 1fr)); gap: 0.8rem; margin: 1.2rem 0; }
.stat { background: var(--panel); border: 1px solid var(--line); border-radius: 8px; padding: 0.8rem 1rem; }
.stat .n { display: block; font-size: 1.8rem; font-weight: 700; }
.stat .l { color: var(--muted); font-size: 0.9rem; }
.buttons { display: flex; flex-wrap: wrap; gap: 0.6rem; }
.button { display: inline-block; padding: 0.45rem 0.9rem; border: 1px solid var(--accent); border-radius: 6px;
  text-decoration: none; }
table { border-collapse: collapse; width: 100%; margin: 0.8rem 0 1.4rem; font-size: 0.95rem; }
th, td { text-align: left; vertical-align: top; padding: 0.45rem 0.6rem; border-bottom: 1px solid var(--line); }
th { background: var(--panel); }
td.num, th.num { text-align: right; font-variant-numeric: tabular-nums; }
.scroll { overflow-x: auto; }
tr.repealed td { color: var(--muted); }
.badge { display: inline-block; font-size: 0.75rem; padding: 0.05rem 0.45rem; margin: 0 0.25rem 0.15rem 0;
  border-radius: 999px; border: 1px solid currentColor; white-space: nowrap; }
.kind-normative { color: var(--red); } .kind-minor { color: var(--amber); } .kind-known { color: var(--gray); }
.effect { color: var(--accent); }
.ev-primaryText { color: var(--green); } .ev-consolidatedText { color: var(--green); }
.ev-officialTitle { color: var(--accent); } .ev-reported { color: var(--amber); }
ul.legend { list-style: none; padding: 0; } ul.legend li { margin: 0.2rem 0; }
.filters { display: flex; flex-wrap: wrap; gap: 0.6rem 1rem; align-items: end; padding: 0.8rem;
  background: var(--panel); border: 1px solid var(--line); border-radius: 8px; margin: 1rem 0; }
.filters label { display: flex; flex-direction: column; font-size: 0.8rem; color: var(--muted); }
.filters select, .filters button { font: inherit; padding: 0.25rem 0.4rem; }
.shown { margin-left: auto; color: var(--muted); }
details.entry { border: 1px solid var(--line); border-radius: 8px; padding: 0.6rem 0.9rem; margin: 0.6rem 0; }
details.entry > summary { cursor: pointer; }
details.entry .id { font-weight: 700; font-family: ui-monospace, Menlo, monospace; }
details.entry .where { color: var(--muted); font-size: 0.9rem; }
details.entry .title { display: block; margin: 0.2rem 0; }
details.entry dl { display: grid; grid-template-columns: max-content 1fr; gap: 0.2rem 1rem; }
details.entry dt { color: var(--muted); }
details.entry dd { margin: 0; }
blockquote { margin: 0.4rem 0; padding: 0.4rem 0.9rem; border-left: 3px solid var(--line); background: var(--panel); }
.empty { padding: 1rem; background: var(--panel); border-radius: 8px; }
table.code { font-size: 0.85rem; border: 1px solid var(--line); }
table.code td { border: 0; padding: 0 0.5rem; }
table.code td.ln { text-align: right; user-select: none; width: 1%; }
table.code td.ln a { color: var(--muted); text-decoration: none; }
table.code pre { margin: 0; white-space: pre-wrap; }
table.code tr:target { background: color-mix(in srgb, var(--accent) 18%, transparent); }
"""

if __name__ == "__main__":
    sys.exit(main())
