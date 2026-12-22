import LeanTsiRailways.Register
import LeanTsiRailways.Related
import LeanTsiRailways.Specs.Tel
import LeanTsiRailways.Specs.Tel.DataPresentation
import LeanTsiRailways.Specs.Tel.Annex
import LeanTsiRailways.Specs.Ope
import LeanTsiRailways.Specs.Ccs
import LeanTsiRailways.Related.Rinf

/-!
  # Export for the web site

  `LeanTsiRailways.Export`: the register, the related acts, the dates and layout of the TEL TSI,
  the instructions of the 2023 amendment of the OPE TSI, the 2026 amendment of the CCS TSI and the
  Annexes it puts in place, the RINF Regulation in its consolidated version, the results of the
  checks, and every source with the words it quotes,
  as JSON.  Printed by `lake exe tsi-export`, read by
  `tools/build_site.py` (the site) and `tools/verify_sources.py` (which checks each quote against
  its file).  Both therefore use the very data the theorems are about, not a copy of it.
-/

namespace LeanTsiRailways.Export

open LeanTsiRailways.Core LeanTsiRailways.Register LeanTsiRailways.Related

/-- Minimal JSON values. -/
inductive J where
  | null
  | bool (b : Bool)
  | num (n : Nat)
  | str (s : String)
  | arr (xs : List J)
  | obj (kvs : List (String × J))

/-- Four lower-case hexadecimal digits, for `\uXXXX` escapes. -/
def hex4 (n : Nat) : String :=
  let digits := Nat.toDigits 16 n
  String.ofList (List.replicate (4 - digits.length) '0' ++ digits)

/-- JSON escape of one character (RFC 8259, section 7). -/
def escapeChar : Char → String
  | '"' => "\\\""
  | '\\' => "\\\\"
  | '\n' => "\\n"
  | '\r' => "\\r"
  | '\t' => "\\t"
  | c => if c.toNat < 0x20 then "\\u" ++ hex4 c.toNat else c.toString

/-- JSON string escaping, written over `List Char` so that the kernel can evaluate it in the
    tests (`String.foldl` is defined by well-founded recursion and does not reduce). -/
def escape (s : String) : String := String.join (s.toList.map escapeChar)

partial def J.render : J → String
  | .null => "null"
  | .bool b => if b then "true" else "false"
  | .num n => toString n
  | .str s => "\"" ++ escape s ++ "\""
  | .arr xs => "[" ++ ",".intercalate (xs.map J.render) ++ "]"
  | .obj kvs => "{" ++ ",".intercalate (kvs.map fun (k, v) => "\"" ++ escape k ++ "\":" ++ v.render) ++ "}"

def optStr : Option String → J
  | none => .null
  | some s => .str s

def actJ (a : ActId) : J :=
  .obj [("citation", .str a.citation), ("short", .str a.shortCitation), ("celex", .str a.celex),
        ("eli", .str a.eli), ("url", .str a.eurlexUrl), ("year", .num a.year),
        ("number", .num a.number)]

def evidenceName : Evidence → String
  | .primaryText => "primaryText"
  | .consolidatedText => "consolidatedText"
  | .officialTitle => "officialTitle"
  | .reported => "reported"
  | .draftText => "draftText"

def sourceJ (s : Source) : J :=
  .obj [("url", .str s.url), ("evidence", .str (evidenceName s.evidence)), ("note", .str s.note),
        ("file", .str s.file), ("quote", .str s.quote)]

def fileJ (f : SourceFile) : J :=
  .obj [("name", .str f.name), ("describes", .str f.describes), ("eli", .str f.eli),
        ("evidence", .str (evidenceName f.evidence))]

def relatedJ (r : RelatedAct) : J :=
  .obj [("name", .str r.name), ("act", actJ r.act), ("adopted", .str r.adopted.iso),
        ("relation", .str r.relation), ("amends", .arr (r.amends.map actJ)),
        ("repeals", .arr (r.repeals.map actJ)), ("amendedBy", .arr (r.amendedBy.map actJ)),
        ("sources", .arr (r.sources.map sourceJ))]

def targetLabel : Target → String
  | .article n => s!"Article {n}"
  | .paragraph n k => s!"Article {n}({k})"
  | .lettered n l => s!"Article {n}{l}"
  | .letteredParagraph n l k => s!"Article {n}{l}({k})"
  | .point p => s!"Annex, point {p.render}"
  | .appendix a => s!"Appendix {a}"
  | .index i => s!"index [{i}]"

def datedJ (d : Specs.Tel.Dated) : J :=
  .obj [("place", .str d.place), ("date", .str d.date.iso),
        ("provisions", .arr (d.provisions.map fun t => .str (targetLabel t))),
        ("quote", .str d.source.quote)]

def locLabel : Loc → String
  | .preamble => "preamble"
  | .article n => s!"Article {n}"
  | .lettered n l => s!"Article {n}{l}"
  | .point p => s!"Annex, point {p.render}"
  | .appendix a => s!"Appendix {a}"

/-- One provision of the articles of the TEL TSI. -/
def provisionJ (p : Specs.Tel.Articles.Provision) : J :=
  .obj [("place", .str p.place), ("kind", .str p.kind.name),
        ("bearers", .arr (p.bearers.map fun a => .str a.term)),
        ("processes", .arr (p.processes.map fun x => .str x.name)),
        ("refs", .arr (p.refs.map fun t => .str (targetLabel t))),
        ("appliesFrom", .str (Specs.Tel.Articles.appliesFrom p).iso),
        ("deadline", optStr (p.deadline.map Date.iso)),
        ("uses", .arr (p.uses.map fun t => .str (targetLabel t))),
        ("quotes", .arr (p.sources.map fun s => .str s.quote))]

/-- One provision of the Annex (Article 27 gives no date to any point of the Annex, so no date
    of application is given). -/
def annexProvisionJ (p : Specs.Tel.Articles.Provision) : J :=
  .obj [("place", .str p.place), ("kind", .str p.kind.name),
        ("bearers", .arr (p.bearers.map fun a => .str a.term)),
        ("quotes", .arr (p.sources.map fun s => .str s.quote))]

/-- One exchange of messages of sections 2 to 4 of the Annex. -/
def exchangeJ (x : Specs.Tel.Annex.Exchange) : J :=
  let place := ((Specs.Tel.Annex.at? Specs.Tel.Annex.provisions x.point x.part).map
    (·.place)).getD s!"point {x.point.render}"
  .obj [("place", .str place), ("senders", .arr (x.senders.map fun a => .str a.term)),
        ("messages", .arr (x.messages.map fun m => .str m.name)),
        ("receivers", .arr (x.receivers.map fun a => .str a.term))]

/-- One row of a table of Appendix A: the other TSI, the requirement, the places of the
    Telematics TSI with the headings printed beside them, and the points of the other TSI. -/
def interfaceJ (r : Specs.Tel.Annex.ARow) : J :=
  let tsi := ((Specs.Tel.Annex.aParts.find? (·.part == r.part)).map (·.tsi.tsi.abbrev)).getD ""
  .obj [("part", .str r.part), ("tsi", .str tsi), ("requirement", .str r.requirement),
        ("tel", .arr (r.tel.map fun t => .str s!"{targetLabel t.1}{t.2.1} {t.2.2}")),
        ("other", .arr (r.other.map fun o => .str s!"{o.1} {o.2}"))]

/-- One implementation milestone of Appendix G. -/
def milestoneJ (m : Specs.Tel.Annex.Milestone) : J :=
  .obj [("point", .str s!"Annex, point {m.point.render}"), ("services", .str m.services),
        ("date", optStr (m.date.map Date.iso)), ("quote", .str m.source.quote)]

/-- The Annex of the TEL TSI. -/
def annexJ : J :=
  .obj [("provisions", .arr (Specs.Tel.Annex.provisions.map annexProvisionJ)),
        ("exchanges", .arr (Specs.Tel.Annex.exchanges.map exchangeJ)),
        ("interfaces", .arr (Specs.Tel.Annex.aRows.map interfaceJ)),
        ("milestones", .arr (Specs.Tel.Annex.milestones.map milestoneJ)),
        ("tests", .obj [
          ("kindsQuoted", .bool Specs.Tel.Annex.kindsQuoted),
          ("bearersNamed", .bool Specs.Tel.Annex.bearersNamed),
          ("messagesNamed", .bool Specs.Tel.Annex.messagesNamed),
          ("citationsQuoted", .bool Specs.Tel.Annex.citationsQuoted),
          ("misprinted", .arr (Specs.Tel.Annex.misprinted.map fun m =>
            .str s!"point {m.1.render}{m.2}"))])]

def occurrencesJ (o : Occurrences) : J :=
  .obj [("file", .str o.file), ("word", .str o.word), ("count", .num o.count),
        ("places", .arr (o.places.map fun s => .str s.note))]

/-- The TEL TSI: dates, and what the layout checks find. -/
def telJ : J :=
  let t := Specs.Tel.Text.text
  .obj [("published", .str Specs.Tel.published.iso),
        ("entryIntoForce", .str Specs.Tel.entryIntoForce.iso),
        ("application", .arr (Specs.Tel.application.map datedJ)),
        ("deadlines", .arr (Specs.Tel.deadlines.map datedJ)),
        ("articles", .arr (Specs.Tel.Articles.provisions.map provisionJ)),
        ("annex", annexJ),
        ("tests", .obj [
          ("kindsQuoted", .bool Specs.Tel.Articles.kindsQuoted),
          ("bearersAndProcessesNamed", .bool Specs.Tel.Articles.bearersAndProcessesNamed),
          ("variantStakeholder", .arr (Specs.Tel.Articles.variantStakeholder.map .str))]),
        ("layout", .obj [
          ("articles", .num t.articles.length), ("points", .num t.points.length),
          ("appendices", .num t.appendices.length), ("indexes", .num t.indexes.length),
          ("tocEntries", .num t.toc.length), ("references", .num t.refs.length),
          ("dangling", .arr (t.dangling.map fun r =>
            .obj [("from", .str (locLabel r.src)), ("to", .str (targetLabel r.target))])),
          ("orphans", .num t.orphans.length), ("numberingGaps", .num t.siblingGaps.length),
          ("duplicates", .num t.duplicatePoints.length),
          ("tocMismatches", .num (t.tocMissing.length + t.tocExtra.length +
            t.tocHeadingMismatches.length + t.tocPageMismatches.length))])]

/-! ## The 2023 amendment of the OPE TSI -/

def opOpeName : Specs.Ope.Op → String
  | .replace => "replace"
  | .amend => "amend"
  | .delete => "delete"

def opeJ : J :=
  .obj [("act", actJ Specs.Ope.act),
        ("published", .str Specs.Ope.published.iso),
        ("entryIntoForce", .str Specs.Ope.entryIntoForce.iso),
        ("dated", .arr (Specs.Ope.dated.map fun d =>
          .obj [("place", .str d.place), ("date", .str d.date.iso), ("deleted", .bool d.deleted),
                ("quote", .str d.source.quote)])),
        ("inserted", .arr (Specs.Ope.inserted.map fun p =>
          .obj [("article", .str p.article),
                ("kind", .str (match p.kind with | .obligation => "obligation" | .rule => "rule")),
                ("bearers", .arr (p.bearers.map .str)), ("deadline", optStr (p.deadline.map Date.iso)),
                ("quote", .str p.source.quote)])),
        ("instructions", .arr (Specs.Ope.instructions.map fun i =>
          .obj [("no", .num i.no), ("op", .str (opOpeName i.op)),
                ("targets", .arr (i.targets.map fun t => .str t.render)), ("part", .bool i.part),
                ("words", .str (Specs.Ope.words i.no))])),
        ("headings", .arr (Specs.Ope.headings.map fun h =>
          .obj [("instruction", .num h.instruction), ("point", .str h.point.render),
                ("heading", .str h.heading)])),
        ("headingChecks", .arr (
          (Specs.Ope.table32Agrees.map fun (p, b) =>
            .obj [("by", .str "Table of point 3.2 (instruction (3))"), ("point", .str p.render),
                  ("agrees", .bool b)]) ++
          (Specs.Ope.telA2Agrees.map fun (p, b) =>
            .obj [("by", .str "TEL TSI, Appendix A.2"), ("point", .str p), ("agrees", .bool b)]))),
        ("appendixAHeadings", .num Specs.Ope.headingsA.length),
        ("europeanInstructionsInAppendixA", .arr (Specs.Ope.citedInA.map .num)),
        ("rinfParametersCited",
          .num (Specs.Ope.Text.rinfParameters.flatMap (·.2)).eraseDups.length),
        ("rinfParametersDefined", .num Related.RinfParameters.parameters.length),
        ("outOfOrder", .arr (Specs.Ope.outOfOrder Specs.Ope.instructions |>.map fun (a, b) =>
          .arr [.num a, .num b]))]

/-! ## The 2026 amendment of the CCS TSI -/

def opCcsName : Specs.Ccs.Op → String
  | .replace => "replace"
  | .amend => "amend"
  | .delete => "delete"

/-- What the layout checks find in an Annex the amendment puts in place. -/
def ccsLayoutJ (annex : String) (t : ActText) : J :=
  .obj [("points", .num t.points.length), ("appendices", .num t.appendices.length),
        ("tocEntries", .num t.toc.length), ("references", .num t.refs.length),
        ("tocMissing", .num t.tocMissing.length),
        ("tocMissingBelowLevel3", .num (t.points.filter fun p => 4 ≤ p.no.length).length),
        ("tocOther", .num (t.tocExtra.length + t.tocHeadingMismatches.length + t.tocPageMismatches.length)),
        ("dangling", .arr (t.dangling.map fun r =>
          .obj [("from", .str s!"{annex}, {(locLabel r.src).replace "Annex, " ""}"),
                ("to", .str ((targetLabel r.target).replace "Annex," (annex ++ ",")))])),
        ("orphans", .num t.orphans.length), ("numberingGaps", .num t.siblingGaps.length),
        ("duplicates", .num t.duplicatePoints.length)]

def ccsJ : J :=
  let a1 := Specs.Ccs.Tables.tableA1
  let a2 := Specs.Ccs.Tables.tableA2
  .obj [("act", actJ Specs.Ccs.act),
        ("published", .str Specs.Ccs.published.iso),
        ("adopted", .str Specs.Ccs.adopted.iso),
        ("entryIntoForce", .str Specs.Ccs.entryIntoForce.iso),
        ("instructions", .arr (Specs.Ccs.instructions.map fun i =>
          .obj [("no", .str i.no), ("target", .str i.target), ("op", .str (opCcsName i.op)),
                ("quote", .str i.source.quote)])),
        ("articleCitations", .arr (Specs.Ccs.articleCitations.map fun (w, p, src) =>
          .obj [("in", .str w), ("point", .str p.render),
                ("exists", .bool (Specs.Ccs.AnnexI.text.pointNos.contains p)),
                ("quote", .str src.quote)])),
        ("annexI", ccsLayoutJ "Annex I" Specs.Ccs.AnnexI.text),
        ("annexII", ccsLayoutJ "Annex II" Specs.Ccs.AnnexII.text),
        ("tables", .obj [
          ("a1Rows", .num a1.length),
          ("a1Deleted", .arr ((a1.filter (·.indexes.isNone)).map fun r => .str r.label)),
          ("a2Rows", .num a2.length),
          ("a2Reserved", .arr ((a2.filter (·.status == .reserved)).map fun r => .str r.index)),
          ("a2Deleted", .num (a2.filter (·.status == .deleted)).length),
          ("standards", .num Specs.Ccs.Tables.standards.length),
          ("rowCitations", .num Specs.Ccs.Tables.rowCitations.length),
          ("indexCitations", .num Specs.Ccs.Tables.indexCitations.length),
          ("unresolved", .num (Specs.Ccs.unresolved a1 a2).length),
          ("toReserved", .arr ((Specs.Ccs.toReserved a1 a2).map fun (r, i) =>
            .obj [("row", .str r), ("index", .str i)])),
          ("unlisted", .num (Specs.Ccs.unlisted a1 a2).length),
          ("citationsUnresolved",
            .num (Specs.Ccs.citationsUnresolved Specs.Ccs.Tables.rowCitations a1).length),
          ("uncited", .num (Specs.Ccs.uncited a1 Specs.Ccs.Tables.rowCitations).length),
          ("indexCitationsUnresolved",
            .num (Specs.Ccs.indexCitationsUnresolved Specs.Ccs.Tables.indexCitations a2).length)])]

def rinfKindName : Related.Rinf.Kind → String
  | .obligation => "obligation"
  | .permission => "permission"
  | .right => "right"
  | .definition => "definition"
  | .rule => "rule"

def rinfBearerName : Related.Rinf.Bearer → String
  | .agency => "Agency"
  | .memberStates => "Member States"
  | .infrastructureManagers => "infrastructure managers"
  | .nationalRegistrationEntities => "national registration entities"

def rinfOriginName : Related.Rinf.Origin → String
  | .original => "2019/777"
  | .m1 => "2023/1694"
  | .originalWithM1Words => "2019/777, words replaced by 2023/1694"

def pnoJ (n : List Nat) : J := .str (PointNo.render n)

/-- The observations of `Related.Rinf`, by the theorem that states each one. -/
def rinfObservations : List (String × String) :=
  [ ("article5_cited_for_data",
      "Article 2(5) and points 3.3.3 and 4.4 cite Article 5 (national registration entity) for submitting or updating data, which Article 4 governs"),
    ("route_book_reference",
      "Point 2.1(h) cites Article 6(2) for the Route Book; Article 6(2) of this act does not mention it"),
    ("table1_order", "Row 1.1.1.3.7.1.1 is printed under group 1.1.1.3.4"),
    ("table1_groups", "Fourteen rows are printed without the row of their group; groups 1.1.1.3.7 and 1.1.1.3.12 have neither members nor a deadline"),
    ("table1_march_2019", "Two rows set 16 March 2019, before the act's adoption, without naming Implementing Decision 2014/880/EU"),
    ("table1_wording", "“Artcile” twice, “adoption” of the Article 7 Guide for its publication twice, “realased” in Appendix A-1"),
    ("c8_cites_missing_parameter", "Appendix A-1 [C.8] cites parameter 1.1.1.3.3.13, which Table 1 does not have; “Radio Network ID” is 1.1.1.3.3.12"),
    ("d_version_differs", "Appendix A-1 [D] names version 5.0 of ERA/ERTMS/033281; the CCS TSI as amended in 2026 has 5.1"),
    ("ontology_and_vocabulary", "The TEL TSI defines the “ERA Ontology” and this act the “ERA Vocabulary”, on the same legal basis; neither uses the other's name"),
    ("ccs_cites_title_without_implementing", "The CCS TSI cites this act's title as “repealing Decision 2014/880/EU”; the heading reads “Implementing Decision”") ]

def rinfJ : J :=
  let rows := RinfParameters.rows
  let app := RinfParameters.appendixA
  .obj [("act", actJ Related.Rinf.act),
        ("adopted", .str Related.Rinf.adopted.iso),
        ("published", .str Related.Rinf.published.iso),
        ("entryIntoForce", .str Related.Rinf.entryIntoForce.iso),
        ("appliesFrom", .str Related.Rinf.appliesFrom.iso),
        ("consolidated", .str Related.Rinf.consolidated.iso),
        ("m1Published", .str Related.Rinf.m1Published.iso),
        ("provisions", .arr (Related.Rinf.provisions.map fun p =>
          .obj [("place", .str (targetLabel p.target)), ("kind", .str (rinfKindName p.kind)),
                ("bearers", .arr (p.bearers.map fun b => .str (rinfBearerName b))),
                ("deadline", optStr (p.deadline.map Date.iso)), ("origin", .str (rinfOriginName p.origin)),
                ("quote", .str p.source.quote)])),
        ("layout", .obj [("articles", .num Related.Rinf.Text.articles.length),
                         ("points", .num Related.Rinf.Text.points.length),
                         ("appendices", .num Related.Rinf.Text.appendices.length),
                         ("indexes", .num Related.Rinf.Text.indexes.length),
                         ("references", .num Related.Rinf.Text.refs.length),
                         ("dangling", .num Related.Rinf.Text.text.dangling.length)]),
        ("table1", .obj [("rows", .num rows.length),
                         ("parameters", .num (rows.filter (3 ≤ ·.no.length)).length),
                         ("outOfOrder", .arr ((Related.Rinf.outOfOrder rows).map fun (a, b) =>
                            .obj [("row", pnoJ a), ("before", pnoJ b)])),
                         ("orphans", .arr ((Related.Rinf.orphans rows).map pnoJ)),
                         ("leavesWithoutDeadline", .arr ((Related.Rinf.leavesWithoutDeadline rows).map pnoJ)),
                         ("citedIndexes", .arr ((Related.Rinf.citedIndexes rows).map fun (p, l) => .str s!"{p} [{l}]")),
                         ("unresolvedIndexes", .num (Related.Rinf.unresolvedIndexes rows app).length),
                         ("ccsCited", .arr ((Related.Rinf.ccsCited rows).map .str))]),
        ("appendixA", .obj [("entries", .num app.length),
                            ("pointsMissing", .arr ((Related.Rinf.appendixPointsMissing app rows).map fun (l, n) =>
                               .obj [("entry", .str l), ("point", pnoJ n)])),
                            ("ccsIndexes", .arr ((Related.Rinf.ccsIndexes app).map fun (l, i) =>
                               .obj [("entry", .str l), ("index", .str i),
                                     ("reference", optStr ((Specs.Ccs.a2 i).map (·.reference))),
                                     ("version", optStr ((Specs.Ccs.a2 i).map (·.version)))])),
                            ("ccsMismatches", .num (Related.Rinf.ccsIndexMismatches app Specs.Ccs.Tables.tableA2).length)]),
        ("observations", .arr (rinfObservations.map fun (n, d) =>
          .obj [("theorem", .str ("LeanTsiRailways.Related.Rinf." ++ n)), ("statement", .str d)]))]

/-- Every source quoted anywhere, for `tools/verify_sources.py`. -/
def allSources : List Source :=
  register.flatMap (·.sources) ++ related.flatMap (·.sources) ++ Specs.Tel.sources ++
    Specs.Tel.Articles.sources ++ Specs.Tel.DataPresentation.sources ++ Specs.Tel.Annex.sources ++
    Specs.Ope.sources ++ Specs.Ope.instructionSources ++ Specs.Ccs.sources ++ Related.Rinf.sources ++
    defectSources

def entryJ (e : TsiAct) : J :=
  .obj [("tsi", .str e.tsi.abbrev), ("subject", .str e.tsi.subject), ("act", actJ e.act),
        ("adopted", optStr (e.adopted.map Date.iso)), ("title", optStr e.title),
        ("repeals", .arr (e.repeals.map actJ)), ("repealedBy", .arr ((repealedBy e.act).map actJ)),
        ("inForce", .bool e.inForce), ("amendedBy", .arr (e.amendedBy.map actJ)),
        ("translation", optStr e.translation), ("sources", .arr (e.sources.map sourceJ))]

/-- The checks of `Register`, by the theorem that proves each one `true`. -/
def checks : List (String × String × Bool) :=
  [ ("LeanTsiRailways.Register.celex_nodup", "No act is recorded twice", celexDistinct),
    ("LeanTsiRailways.Register.repealed_recorded", "Every repealed act is in the register",
      repealedRecorded),
    ("LeanTsiRailways.Register.repeals_earlier", "No act repeals an act adopted in a later year",
      repealsEarlier),
    ("LeanTsiRailways.Register.dates_valid",
      "Every recorded date of adoption exists and has the year in the act's number", datesValid),
    ("LeanTsiRailways.Register.titles_consistent",
      "Every recorded title agrees with the act's number, date and repeals", titlesConsistent),
    ("LeanTsiRailways.Register.one_act_per_tsi", "One act in force per TSI", oneActPerTsi),
    ("LeanTsiRailways.Register.all_quoted",
      "Every act's number, date of adoption, recorded title and repeals are in words read in the Official Journal",
      allQuoted),
    ("LeanTsiRailways.Register.quotes_filed",
      "Every source read names a file in sources/ and quotes the words read", quotesFiled) ]

def siteData : J :=
  .obj [("register", .arr (register.map entryJ)),
        ("inForce", .arr (inForce.map fun e => .str e.tsi.abbrev)),
        ("evidence", .obj [("primaryText", .num (evidenceCount .primaryText)),
                           ("consolidatedText", .num (evidenceCount .consolidatedText)),
                           ("officialTitle", .num (evidenceCount .officialTitle)),
                           ("reported", .num (evidenceCount .reported))]),
        ("amendmentsQuoted", .arr (register.flatMap fun e =>
          (e.amendedBy.filter (e.amendmentQuoted ·)).map fun a =>
            .obj [("tsi", .str e.tsi.abbrev), ("act", .str a.shortCitation)])),
        ("related", .arr (related.map relatedJ)),
        ("tel", telJ),
        ("ope", opeJ),
        ("ccs", ccsJ),
        ("rinf", rinfJ),
        ("files", .arr (sourceFiles.map fileJ)),
        ("sources", .arr (allSources.eraseDups.map sourceJ)),
        ("absences", .arr ((Specs.Ope.absences ++ Related.Rinf.absences).map sourceJ)),
        ("occurrences", .arr [occurrencesJ Specs.Tel.DataPresentation.xsdOccurrences]),
        ("checks", .arr (checks.map fun (n, d, b) =>
          .obj [("theorem", .str n), ("statement", .str d), ("holds", .bool b)]))]

end LeanTsiRailways.Export
