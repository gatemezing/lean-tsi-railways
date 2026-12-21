import LeanTsiRailways.Register
import LeanTsiRailways.Specs.Tel.Text

/-!
  # TEL TSI

  `LeanTsiRailways.Specs.Tel`: Commission Implementing Regulation (EU) 2026/253 of 6 February 2026,
  the technical specification for the telematics subsystem ("TEL TSI"), which repeals the TAP TSI
  (Regulation (EU) No 454/2011) and the TAF TSI (Regulation (EU) No 1305/2014).

  Read in `sources/OJ_L_202600253_EN_TXT.pdf` (the act as published, OJ L, 2026/253, 10.2.2026).
  What is translated so far:
  * the act's identity, title and repeals, checked against the register (`Register.tel`);
  * its layout, generated from the text by `tools/oj_extract.py`: articles and their paragraphs,
    the points and appendices of the Annex, the table of contents, and 740 cross-references
    (`LeanTsiRailways.Specs.Tel.Text`);
  * its dates: publication, entry into force (Article 27(1)), the dates from which provisions
    apply (Article 27(2) to (4)), and the dated obligations of the articles and the Annex.

  The provisions themselves are translated on top of this module: the articles in
  `Specs.Tel.Articles`, the Annex in `Specs.Tel.Annex`; see `coverage/tel.md`.

  Two defects follow from these facts (see `defects/defects.json`): Article 23(b) refers to an
  Article 11(5) that does not exist, and point 1.2.1(2) of the Annex reserves organisation codes
  "until 31 December 2025", a date before the act was adopted.
-/

namespace LeanTsiRailways.Specs.Tel

open LeanTsiRailways.Core LeanTsiRailways.Register

/-- The register entry of the TEL TSI. -/
def entry : TsiAct := Register.tel

/-- The title, verbatim, as the act is cited (Annex IX of Regulation (EU) 2026/1184). -/
def title : String := entry.title.getD ""

/-- CELEX and ELI of the act as published. -/
theorem identifiers :
    entry.act.celex = "32026R0253" ∧
    entry.act.eli = "http://data.europa.eu/eli/reg_impl/2026/253/oj" := by decide +kernel

/-- The title opens with the citation of the act and the date of adoption. -/
theorem title_opens_with_citation :
    opensWith "Commission Implementing Regulation (EU) 2026/253 of 6 February 2026" title = true := by
  decide +kernel

/-- The title names the act ‘TEL TSI’, and gives each repealed act with its TSI abbreviation:
    454/2011 is the TAP TSI, 1305/2014 the TAF TSI. -/
theorem title_names_tsis :
    occursIn "(‘TEL TSI’)" title = true ∧
    occursIn (Register.tap.act.shortCitation ++ " (‘TAP TSI’)") title = true ∧
    occursIn (Register.taf.act.shortCitation ++ " (‘TAF TSI’)") title = true := by
  decide +kernel

/-- The acts the register says the TEL TSI repeals are, in the title's order, the register
    entries of the TAP TSI and of the TAF TSI, and nothing else. -/
theorem repeals_as_titled :
    entry.repeals.map (fun a => (register.filter (·.act == a)).map (·.tsi)) =
      [[.tap], [.taf]] := by
  decide +kernel

/-! ## Dates -/

/-- A date the act gives, the provisions it concerns, and the words that give it. -/
structure Dated where
  /-- Where the date is printed: "Article 27(3)", "Annex, point 1.2.1(2)". -/
  place : String
  date : Date
  /-- The provisions the date is for: those that apply from it, or the one that sets it as a
      deadline.  Paragraphs, articles and Annex points, as `Core.Document` numbers them; the
      points (a), (c), (d) of Article 8(1) are read as Article 8(1). -/
  provisions : List Target
  source : Source
  deriving Repr

def qPublished : Source := fileTel.quote "page header" "OJ L, 10.2.2026"
def qEntryIntoForce : Source := fileTel.quote "Article 27(1)"
  "This Regulation shall enter into force on the twentieth day following that of its publication in the Official Journal of the European Union."

/-- Date of publication in the Official Journal (page header "OJ L, 10.2.2026"). -/
def published : Date := ⟨2026, 2, 10⟩

/-- Article 27(1): "on the twentieth day following that of its publication". -/
def entryIntoForce : Date := published.addDays 20

/-- The TEL TSI entered into force on 2 March 2026. -/
theorem entry_into_force : entryIntoForce = ⟨2026, 3, 2⟩ := by decide +kernel

/-- The words read give the publication date and the twentieth day. -/
theorem entry_into_force_quoted :
    occursIn "10.2.2026" qPublished.quote ∧
    occursIn "the twentieth day following that of its publication" qEntryIntoForce.quote := by
  decide +kernel

/-- Article 27(2) to (4): the provisions that apply later than the entry into force. -/
def application : List Dated :=
  [ ⟨"Article 27(2)", ⟨2026, 9, 2⟩,
      [.paragraph 8 1, .paragraph 8 2, .paragraph 9 2, .paragraph 11 1, .paragraph 12 1],
      fileTel.quote "Article 27(2)" "The following Articles shall apply from 2 September 2026:"⟩,
    ⟨"Article 27(3)", ⟨2026, 3, 15⟩, [.paragraph 9 3, .paragraph 9 4, .paragraph 9 5, .paragraph 9 6],
      fileTel.quote "Article 27(3)" "Article 9(3) to (6) shall apply from 15 March 2026."⟩,
    ⟨"Article 27(4)", ⟨2027, 3, 2⟩, [.paragraph 8 1, .paragraph 9 1, .paragraph 17 1, .article 18],
      fileTel.quote "Article 27(4)" "The following Articles shall apply from 2 March 2027:"⟩ ]

/-- The dated obligations: "By 2 September 2026, ...", "Until 31 December 2025, ...". -/
def deadlines : List Dated :=
  [ ⟨"Article 9(7)", ⟨2026, 9, 2⟩, [.paragraph 9 7], fileTel.quote "Article 9(7)"
      "By 2 September 2026, each infrastructure manager"⟩,
    ⟨"Article 11(2)", ⟨2026, 12, 2⟩, [.paragraph 11 2], fileTel.quote "Article 11(2)"
      "By 2 December 2026, each infrastructure manager shall share with the Agency"⟩,
    ⟨"Article 16(2)", ⟨2029, 12, 9⟩, [.paragraph 16 2], fileTel.quote "Article 16(2)"
      "the working timetables for the year 2030 that apply from 9 December 2029."⟩,
    ⟨"Article 17(2)(a)", ⟨2027, 9, 2⟩, [.paragraph 17 2], fileTel.quote "Article 17(2)(a)"
      "no later than 2 September 2027, each infrastructure manager shall report in the following areas:"⟩,
    ⟨"Article 17(2)(b)", ⟨2028, 3, 2⟩, [.paragraph 17 2], fileTel.quote "Article 17(2)(b)"
      "no later than 2 March 2028:"⟩,
    ⟨"Article 20(4)", ⟨2026, 12, 2⟩, [.paragraph 20 4], fileTel.quote "Article 20(4)"
      "By 2 December 2026, each Member State shall communicate to the Agency the details of the designated NCP."⟩,
    ⟨"Article 21(4)", ⟨2027, 9, 30⟩, [.paragraph 21 4], fileTel.quote "Article 21(4)"
      "By 30 September 2027, infrastructure managers"⟩,
    ⟨"Article 23", ⟨2028, 12, 31⟩, [.article 23], fileTel.quote "Article 23"
      "By 31 December 2028, the Agency shall make"⟩,
    ⟨"Annex, point 1.2.1(2)", ⟨2025, 12, 31⟩, [.point [1, 2, 1]], fileTel.quote "Annex, point 1.2.1(2)"
      "Until 31 December 2025, a specific range of organisation codes shall be reserved for organisations falling within the scope of this Regulation."⟩ ]

/-- Every date exists, and the words read print it ("2 September 2026"). -/
def Dated.quoted (d : Dated) : Bool := d.date.valid && occursIn d.date.title d.source.quote

theorem dates_quoted : (application ++ deadlines).all (·.quoted) = true := by decide +kernel

/-- Every provision a date is for exists in the act's layout. -/
theorem provisions_exist :
    (application ++ deadlines).all (fun d => d.provisions.all Text.text.resolves) = true := by
  decide +kernel

/-- Every reference Article 27 makes, as the layout reads it, is one of the provisions of the
    application table: the table leaves nothing out.  (The layout reads "Article 9(3) to (6)"
    as its two ends.) -/
theorem application_covers_article27 :
    (Text.refs.filter (·.src == .article 27)).all
      (fun r => application.any (·.provisions.contains r.target)) = true := by
  decide +kernel

/-- No provision applies from a date before the entry into force. -/
theorem application_after_entry_into_force :
    application.all (fun d => entryIntoForce.onOrBefore d.date) = true := by decide +kernel

/-- The dated obligations that fall before the entry into force: only the reservation of
    organisation codes in point 1.2.1(2) of the Annex (defect TEL-2).  The milestones of
    Appendix G are not among these deadlines; one of them falls before the entry into force too
    (defect TEL-15, `Specs.Tel.Annex.tel15_milestone_before_entry_into_force`). -/
theorem deadlines_before_entry_into_force :
    (deadlines.filter fun d => d.date.before entryIntoForce).map (·.provisions) =
      [[.point [1, 2, 1]]] := by decide +kernel

/-! ## Defects -/

def qArticle23b : Source := fileTel.quote "Article 23, point (b)"
  "positively assessed national rules referred to in Article 11(5) of this Regulation"

/-- **TEL-1.** Article 23(b) refers to "Article 11(5)", and Article 11 has four paragraphs.  Of
    the references the layout reads, only one other has no target: the row of Appendix A.2 that
    names a point 2.6.8 (defect TEL-11, `Specs.Tel.Annex.tel11_appendix_a_names_missing_point`). -/
theorem tel1_article23_refers_to_missing_paragraph :
    occursIn "Article 11(5)" qArticle23b.quote ∧
    (Text.articles.find? (·.no == 11)).map (·.paragraphs) = some [1, 2, 3, 4] ∧
    Text.text.dangling = [⟨.appendix "A.2", .point [2, 6, 8]⟩, ⟨.article 23, .paragraph 11 5⟩] :=
  ⟨by decide +kernel, by decide +kernel, Text.dangling_refs⟩

/-- **TEL-2.** Point 1.2.1(2) of the Annex reserves a range of organisation codes "until
    31 December 2025": the period ended before the act was adopted (6 February 2026), let alone
    entered into force (2 March 2026), so the obligation never applies. -/
theorem tel2_reservation_ended_before_adoption :
    ∃ d ∈ deadlines, d.provisions = [.point [1, 2, 1]] ∧ occursIn "Until " d.source.quote ∧
      entry.adopted.any (d.date.before ·) ∧ d.date.before entryIntoForce := by
  decide +kernel

def qArticle11_2 : Source := fileTel.quote "Article 11(2)"
  "and a justification thereof using the template referred to in paragraph 1."

/-- Article 11(2) asks infrastructure managers to share their requirements by 2 December 2026
    "using the template referred to in paragraph 1"; Article 11(1), under which the Agency
    establishes the template, applies from 2 September 2026, earlier.  The order is consistent
    (nothing in the act says when the Agency must publish the template). -/
theorem article11_template_before_deadline :
    occursIn "the template referred to in paragraph 1" qArticle11_2.quote ∧
    ∃ a ∈ application, ∃ d ∈ deadlines,
      a.provisions.contains (.paragraph 11 1) ∧ d.provisions = [.paragraph 11 2] ∧
      a.date.before d.date := by
  decide +kernel

/-- Every source of the dates names the file of the TEL TSI. -/
theorem dates_filed :
    ([qPublished, qEntryIntoForce, qArticle23b, qArticle11_2] ++
      (application ++ deadlines).map (·.source)).all
      (·.file == fileTel.name) = true := by
  decide +kernel

/-- Every source quoted in this module. -/
def sources : List Source :=
  [qPublished, qEntryIntoForce, qArticle23b, qArticle11_2] ++ (application ++ deadlines).map (·.source)

end LeanTsiRailways.Specs.Tel
