import LeanTsiRailways.Specs.Tel.Articles

/-!
  # TEL TSI: the ERA Ontology and the XSD data and message model (Annex, point 1.4)

  `LeanTsiRailways.Specs.Tel.DataPresentation` asks: must the Agency generate the XSD from the
  ERA Ontology to comply with the TEL TSI?  The answer, from the words of the act, is no.
  * Point 1.4(2) binds the Agency to ensure that the ERA Ontology "is compatible with" the data
    catalogue elements "and includes them as subsets".  For the processes of Article 2(1)(a)
    and (b), the catalogue element is the one referenced in Appendix C, index [105]:
    "ERA-TD-105 – Version 4, XSD Data and message model".  The obligation therefore runs from
    the XSD model to the ontology: the ontology must contain what the XSD model defines.
  * Generating the XSD model from the ontology is one way to meet the obligation: whatever a
    generator emits is in the ontology (`generated_complies`).
  * It is not required: any XSD model whose elements are all in the ontology complies,
    whoever wrote it (`handwritten_complies`, `generation_not_required`).  The act mentions
    XSD twice, and neither passage says that an XSD is generated or derived (`xsd_mentions`);
    Appendix D.1 speaks of "the SHACL or XSD files used to validate those messages".
  * What the act does require over time: the ontology must keep reflecting developments
    (Article 7(4)) under semantic versioning (point 1.4(1)), while Appendix C references one
    version of ERA-TD-105.  A change to the ontology can break point 1.4(2) for an XSD model
    that stays as it is (`change_can_break_fixed_xsd`); changes that only add elements cannot
    (`additions_keep_fixed_xsd`).  An XSD regenerated at each version stays compliant
    (`regenerated_complies_at_every_version`), but it is then a new ERA-TD-105, which Appendix
    C.0 lets the Agency issue as a minor or maintenance release, or as a new baseline pending
    a revision of the act.

  The model reads both the ontology and the XSD model as lists of data elements, each a name
  and its definition.  It does not model how an OWL class or an XSD complex type becomes such an
  element, nor what "compatible" means beyond "no name defined differently".
-/

namespace LeanTsiRailways.Specs.Tel.DataPresentation

open LeanTsiRailways.Core LeanTsiRailways.Register

def q (place words : String) : Source := fileTel.quote place words

/-! ## What the act says -/

def qDefinition : Source := q "Article 3, point (16)"
  "‘ERA Ontology’ means a technical document issued by the Agency pursuant to Article 4(8) of Directive (EU) 2016/797, setting out human-readable and machine-readable data definitions and presentations"
def qVersioning : Source := q "Annex, point 1.4(1)"
  "The Agency shall ensure semantic versioning of the ERA Ontology referred to in Article 7, the specifications of which are referenced in Appendix C, index [1]."
def qInclusion : Source := q "Annex, point 1.4(2)"
  "The Agency shall ensure through the change control management procedure referred to in Article 12 that the ERA Ontology is compatible with the following data catalogue elements and includes them as subsets:"
def qInclusionA : Source := q "Annex, point 1.4(2)(a)"
  "(a) the technical specifications referenced in Appendix C, index [105], for the purposes of the processes referred to in Article 2(1), points (a) and (b);"
def qInclusionB : Source := q "Annex, point 1.4(2)(b)"
  "(b) the technical specifications referenced in Appendix C, indexes [P.7], [B.5], [B.10], and [B.14], for the purposes of the processes referred to in Article 2(1), point (c)."
def qSerialisation : Source := q "Annex, point 1.4(3)"
  "Data, objects and messages shared pursuant to this Regulation shall be serialised in a format mutually agreed upon by the involved stakeholders that comply with the subsets listed in point 1.4(2), as included in the ERA Ontology."
def qIndex1 : Source := q "Appendix C, Table C.1, index [1]"
  "ERA Ontology – Version 4 Ontology of the rail system"
def qIndex105 : Source := q "Appendix C, Table C.1, index [105]"
  "ERA-TD-105 – Version 4 XSD Data and message model Data presentation 1.4(2)(a) Telematics_catalogue"
def qValidation : Source := q "Appendix D.1, point (1)(d)"
  "files of the serialised messages and associated structured data elements shared as well as the SHACL or XSD files used to validate those messages."
def qFormatValidity : Source := q "Annex, point 1.7(2)"
  "The specifications referenced in Appendix C, index [1], shall be used to ensure format validity, authenticity and integrity of received or transmitted data"
def qMinorRelease : Source := q "Appendix C, point C.0(1)"
  "While only baseline versions of technical documents are listed below, where the maintenance of a technical document triggers a minor or a maintenance release, it may be issued by the Agency as an acceptable means of compliance in accordance with Article 12(2)."
def qNewBaseline : Source := q "Appendix C, point C.0(2)"
  "Where an update of a technical document triggers a new baseline, that update shall include an indicative transition period for application pending further revision of this Regulation updating the references listed in Tables C.1 to C.4."

/-- The words read say: ERA-TD-105, Version 4, is the XSD data and message model, the data
    catalogue element of point 1.4(2)(a); the Agency must ensure that the ERA Ontology is
    compatible with it and includes it as a subset; messages are serialised in a format that
    complies with the subsets as included in the ontology. -/
theorem what_the_act_says :
    occursIn "XSD Data and message model" qIndex105.quote ∧
    occursIn "1.4(2)(a)" qIndex105.quote ∧ occursIn "Version 4" qIndex105.quote ∧
    occursIn "index [105]" qInclusionA.quote ∧
    occursIn "The Agency shall ensure" qInclusion.quote ∧
    occursIn "the ERA Ontology is compatible with" qInclusion.quote ∧
    occursIn "includes them as subsets" qInclusion.quote ∧
    occursIn "as included in the ERA Ontology" qSerialisation.quote ∧
    occursIn "ERA Ontology – Version 4" qIndex1.quote := by
  decide +kernel

/-- The articles agree: the Agency keeps the ontology up to date (Article 7(4)), stakeholders
    comply with the catalogue elements "as subsets of the ERA Ontology" (Article 7(3)), and the
    repository holds them "as a subset of the ERA Ontology" (Article 8(1)(a)). -/
theorem the_articles_agree :
    (Articles.at? "Article 7(4)").map (·.bearers) = some [.agency] ∧
    (Articles.at? "Article 7(3)").any (occursIn "as subsets of the ERA Ontology" ·.words) ∧
    (Articles.at? "Article 8(1)(a)").any (occursIn "as a subset of the ERA Ontology" ·.words) ∧
    (Articles.at? "Article 8(1)(a)").map (·.bearers) = some [.agency] := by
  decide +kernel

/-- The act mentions XSD twice: in Appendix C, index [105], and in Appendix D.1, point (1)(d).
    `tools/verify_sources.py` counts the word in the file; this theorem checks that the two
    passages quoted account for the count, and that neither says the XSD is generated or
    derived from anything. -/
def xsdOccurrences : Occurrences := ⟨fileTel.name, "XSD", 2, [qIndex105, qValidation]⟩

theorem xsd_mentions :
    xsdOccurrences.accounted = true ∧
    xsdOccurrences.places.all (fun s => !occursIn "generat" s.quote && !occursIn "deriv" s.quote) =
      true ∧
    occursIn "SHACL or XSD" qValidation.quote = true := by
  decide +kernel

/-! ## The obligation, in a model -/

/-- A data model: the data elements it defines, each a name with its definition. -/
abbrev Model (N D : Type) := List (N × D)

variable {N D : Type}

/-- Point 1.4(2), "includes them as subsets": every element of the XSD model is an element of
    the ontology. -/
def Includes (onto xsd : Model N D) : Prop := ∀ e, e ∈ xsd → e ∈ onto

/-- Point 1.4(2), "is compatible with": no name is defined one way in the XSD model and another
    in the ontology. -/
def Compatible (onto xsd : Model N D) : Prop :=
  ∀ n d d', (n, d) ∈ xsd → (n, d') ∈ onto → d = d'

/-- The ontology defines each name once. -/
def Functional (onto : Model N D) : Prop :=
  ∀ n d d', (n, d) ∈ onto → (n, d') ∈ onto → d = d'

/-- What point 1.4(2) asks of the Agency, for one data catalogue element. -/
def Complies (onto xsd : Model N D) : Prop := Compatible onto xsd ∧ Includes onto xsd

/-- In an ontology that defines each name once, inclusion gives compatibility. -/
theorem includes_compatible {onto xsd : Model N D} (h : Functional onto)
    (hi : Includes onto xsd) : Compatible onto xsd :=
  fun n d d' hx ho => h n d d' (hi _ hx) ho

/-- So, there, complying is being included. -/
theorem complies_iff_includes {onto xsd : Model N D} (h : Functional onto) :
    Complies onto xsd ↔ Includes onto xsd :=
  ⟨And.right, fun hi => ⟨includes_compatible h hi, hi⟩⟩

/-- A generator of XSD models from ontologies emits only elements the ontology defines. -/
structure Generator (N D : Type) where
  gen : Model N D → Model N D
  sound : ∀ onto e, e ∈ gen onto → e ∈ onto

/-- **Sufficient.** An XSD model generated from the ontology complies with point 1.4(2). -/
theorem generated_complies (g : Generator N D) {onto : Model N D} (h : Functional onto) :
    Complies onto (g.gen onto) :=
  (complies_iff_includes h).mpr (g.sound onto)

/-- **Not necessary.** An XSD model written by hand complies as soon as its elements are in the
    ontology: point 1.4(2) is about what the XSD model contains, not how it was made. -/
theorem handwritten_complies {onto xsd : Model N D} (h : Functional onto)
    (hi : Includes onto xsd) : Complies onto xsd :=
  (complies_iff_includes h).mpr hi

/-- **Not necessary**, again: for any generator and any ontology that defines something, an XSD
    model other than the generated one complies too.  Point 1.4(2) does not single out the
    generated model, so it cannot require it. -/
theorem generation_not_required (g : Generator N D) {onto : Model N D} (h : Functional onto)
    (hne : onto ≠ []) : ∃ xsd, Complies onto xsd ∧ xsd ≠ g.gen onto := by
  by_cases hg : g.gen onto = []
  · exact ⟨onto, handwritten_complies h (fun _ he => he), by rw [hg]; exact hne⟩
  · exact ⟨[], handwritten_complies h (fun _ he => nomatch he), fun he => hg he.symm⟩

/-- **Why the question arises.** The ontology must change (Article 7(4)), while Appendix C
    references one version of ERA-TD-105: a change of the ontology can break point 1.4(2) for an
    XSD model that stays as it is. -/
theorem change_can_break_fixed_xsd :
    ∃ onto onto' xsd : Model Nat Nat, Complies onto xsd ∧ ¬ Complies onto' xsd := by
  refine ⟨[(1, 1)], [(1, 2)], [(1, 1)], ?_, ?_⟩
  · refine handwritten_complies ?_ (fun _ he => he)
    intro n d d' h1 h2
    simp at h1 h2
    omega
  · intro ⟨_, hi⟩
    have := hi (1, 1) (by simp)
    simp at this

/-- A change that only adds elements to the ontology, and keeps each name defined once, keeps
    a fixed XSD model compliant. -/
theorem additions_keep_fixed_xsd {onto onto' xsd : Model N D} (hadd : Includes onto' onto)
    (h' : Functional onto') (hc : Complies onto xsd) : Complies onto' xsd :=
  handwritten_complies h' (fun e he => hadd e (hc.2 e he))

/-- Regenerating the XSD model at each version of the ontology keeps every version compliant;
    each regenerated model is then a new release of ERA-TD-105 (Appendix C.0). -/
theorem regenerated_complies_at_every_version (g : Generator N D) (versions : List (Model N D))
    (h : ∀ o ∈ versions, Functional o) : ∀ o ∈ versions, Complies o (g.gen o) :=
  fun o ho => generated_complies g (h o ho)

/-- For the XSD model Appendix C references (`td105`), compliance at every version of the
    ontology is exactly inclusion at every version: the obligation constrains how the ontology
    may change, whatever produced the XSD model. -/
theorem referenced_model_complies_iff (td105 : Model N D) (versions : List (Model N D))
    (h : ∀ o ∈ versions, Functional o) :
    (∀ o ∈ versions, Complies o td105) ↔ (∀ o ∈ versions, Includes o td105) :=
  ⟨fun hc o ho => (hc o ho).2, fun hi o ho => handwritten_complies (h o ho) (hi o ho)⟩

/-- Every source quoted in this module. -/
def sources : List Source :=
  [qDefinition, qVersioning, qInclusion, qInclusionA, qInclusionB, qSerialisation, qIndex1,
   qIndex105, qValidation, qFormatValidity, qMinorRelease, qNewBaseline]

theorem sources_filed : sources.all (·.file == fileTel.name) = true := by decide +kernel

end LeanTsiRailways.Specs.Tel.DataPresentation
