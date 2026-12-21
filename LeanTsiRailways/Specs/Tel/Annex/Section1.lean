import LeanTsiRailways.Specs.Tel.Annex.Base

/-!
  # TEL TSI, Annex section 1: common requirements

  `LeanTsiRailways.Specs.Tel.Annex.Section1`: points 1 to 1.7.2 of the Annex to Implementing
  Regulation (EU) 2026/253, read in `sources/OJ_L_202600253_EN_TXT.pdf`, translated as
  sections 2 to 4 are (`Specs.Tel.Annex.Section2`): each subpoint is one or more provisions, with
  its kind, the parties it binds and the words read, cut from the text by a script and checked
  against it.

  Two points were translated before in their own terms, and are provisions here like the
  others: point 1.2.1(2), whose reservation of organisation codes is a dated obligation of
  `Specs.Tel` (defect TEL-2), and point 1.4, the ERA Ontology and the XSD model, in
  `Specs.Tel.DataPresentation`.

  On top of the provisions: the five data quality criteria of point 1.5, each with the subpoint
  that says how it is measured and the one that gives its nominal value (`criteria`; finding
  TEL-10), and the references by which section 1 and the articles name each other.
-/

namespace LeanTsiRailways.Specs.Tel.Annex

open LeanTsiRailways.Core LeanTsiRailways.Register
open LeanTsiRailways.Specs.Tel.Articles (Actor Kind Provision)

/-- Points 1 to 1.7.2. -/
def section1 : List Provision := [
    { target := .point [1, 1], part := "(1)", kind := .rule,
      sources := [
        q "Annex, point 1.1(1)"
          "The essential requirements of the subsystem ‘telematics applications for passenger and freight services’ referred to in point 1 (b), third indent, of Annex II to Directive (EU) 2016/797 and described in point 2.6 of that Annex are laid down in Appendix F to this Annex in accordance with point 2.7 of Annex III to that Directive."] },
    { target := .point [1, 1], part := "(2)", kind := .permission, bearers := [.dataHolder, .dataRecipient],
      sources := [
        q "Annex, point 1.1(2)"
          "In addition to the levels of integrity and dependability set out in the specifications referenced in Appendix C, index [104], [1] and [106], for the storage or sharing of data pursuant to this Regulation as referred to in the column ‘Safety’ of Appendix F, data holders and data recipients may apply additional levels where such data is intended to be used for the safety of operations not covered by the control command and signalling subsystems."] },
    { target := .point [1, 1], part := "(3)", kind := .rule,
      sources := [
        q "Annex, point 1.1(3)"
          "Additional levels of integrity and dependability for data stored or shared pursuant to this Regulation intended to be used for the safety of operations are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B to this Annex."] },
    { target := .point [1, 1], part := "(3), second sentence", kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [
        q "Annex, point 1.1(3), second sentence"
          "Where data stored or shared pursuant to this Regulation is intended to be used in operation by telematics stakeholders for the safety of operations, suitable additional levels of integrity and dependability shall be set out in their safety management system based on common safety methods for risk evaluation and assessment and specified through agreement."] },
    { target := .point [1, 1], part := "(3), third sentence", kind := .requirement,
      sources := [
        q "Annex, point 1.1(3), third sentence"
          "Such an agreement shall not constitute an obstacle to access the network."] },
    { target := .point [1, 1], part := "(4)", kind := .requirement,
      sources := [
        q "Annex, point 1.1(4)"
          "Additional levels agreed by telematics stakeholders shall be delivered within the process managed by the Agency referred in Article 5 of Directive (EU) 2016/797."] },
    { target := .point [1, 2], part := "(1)", kind := .rule,
      sources := [
        q "Annex, point 1.2(1)"
          "The procedure for the assignment of codes referred to in Article 9 is set out in the specifications referenced in Appendix C, index [103]."] },
    { target := .point [1, 2], part := "(2)", kind := .obligation, bearers := [.agency],
      sources := [
        q "Annex, point 1.2(2)"
          "The Agency shall manage common reference data in accordance with Articles 8 and 9 and the specifications referenced in Appendix C, index [103] and grant access to those data for use under the conditions of the EUPL 1.2 licence."] },
    { target := .point [1, 2, 1], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 1.2.1(1)"
          "The data presentation of an organisation code shall comply with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [1, 2, 1], part := "(2)", kind := .requirement,
      sources := [
        q "Annex, point 1.2.1(2)"
          "Until 31 December 2025, a specific range of organisation codes shall be reserved for organisations falling within the scope of this Regulation."] },
    { target := .point [1, 2, 2], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 1.2.2(1)"
          "Any reference to a geographical point necessary for data sharing pursuant to this Regulation shall be identified with a single location code."] },
    { target := .point [1, 2, 2], part := "(2)", kind := .requirement,
      sources := [
        q "Annex, point 1.2.2(2)"
          "The data presentation of a location code shall comply with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [1, 3], part := "(a)", kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [
        q "Annex, point 1.3"
          "For the purposes of Article 7(2), each telematics stakeholder shall:",
        q "Annex, point 1.3(a)"
          "implement cybersecurity risk-management measures in accordance with Directives (EU) 2022/2555 (2) and (EU) 2022/2557 (3) of the European Parliament and of the Council;"] },
    { target := .point [1, 3], part := "(b)", kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [
        q "Annex, point 1.3"
          "For the purposes of Article 7(2), each telematics stakeholder shall:",
        q "Annex, point 1.3(b)"
          "use public key infrastructure (‘PKI’) in accordance with the specifications referenced in Appendix C, index [106];"] },
    { target := .point [1, 3], part := "(c)", kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [
        q "Annex, point 1.3"
          "For the purposes of Article 7(2), each telematics stakeholder shall:",
        q "Annex, point 1.3(c)"
          "use communication protocols belonging to the Transmission Control Protocol / Internet Protocol (TCP/IP) suite."] },
    { target := .point [1, 4], part := "(1)", kind := .obligation, bearers := [.agency],
      sources := [
        q "Annex, point 1.4(1)"
          "The Agency shall ensure semantic versioning of the ERA Ontology referred to in Article 7, the specifications of which are referenced in Appendix C, index [1]."] },
    { target := .point [1, 4], part := "(1), second sentence", kind := .obligation, bearers := [.agency],
      sources := [
        q "Annex, point 1.4(1), second sentence"
          "The Agency shall ensure access to all applicable versions for use under the conditions of the EUPL 1.2 licence."] },
    { target := .point [1, 4], part := "(2)(a)", kind := .obligation, bearers := [.agency],
      sources := [
        q "Annex, point 1.4(2)"
          "The Agency shall ensure through the change control management procedure referred to in Article 12 that the ERA Ontology is compatible with the following data catalogue elements and includes them as subsets:",
        q "Annex, point 1.4(2)(a)"
          "the technical specifications referenced in Appendix C, index [105], for the purposes of the processes referred to in Article 2(1), points (a) and (b);"] },
    { target := .point [1, 4], part := "(2)(b)", kind := .obligation, bearers := [.agency],
      sources := [
        q "Annex, point 1.4(2)"
          "The Agency shall ensure through the change control management procedure referred to in Article 12 that the ERA Ontology is compatible with the following data catalogue elements and includes them as subsets:",
        q "Annex, point 1.4(2)(b)"
          "the technical specifications referenced in Appendix C, indexes [P.7], [B.5], [B.10], and [B.14], for the purposes of the processes referred to in Article 2(1), point (c)."] },
    { target := .point [1, 4], part := "(3)", kind := .requirement,
      sources := [
        q "Annex, point 1.4(3)"
          "Data, objects and messages shared pursuant to this Regulation shall be serialised in a format mutually agreed upon by the involved stakeholders that comply with the subsets listed in point 1.4(2), as included in the ERA Ontology."] },
    { target := .point [1, 4], part := "(4)", kind := .requirement,
      sources := [
        q "Annex, point 1.4(4)"
          "The sequence of the messages to be exchanged pursuant this Regulation shall comply with the specifications referenced in Appendix C, index [100]."] },
    { target := .point [1, 5], kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [
        q "Annex, point 1.5"
          "For the purposes of identifying a deficiency in data quality as part of the quality assurance check referred to in Article 10, paragraphs (4) and (5), a telematics stakeholder shall measure the deviation of quality from the nominal value (%) set out for each criteria, and where relevant take corrective action aiming at meeting this value."] },
    { target := .point [1, 5, 1], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 1.5.1(1)"
          "Data shared pursuant to this Regulation shall be recorded once as primary data without any intermediate processing, transformation or aggregation by the data holder, that is to say the telematics stakeholder which generated the data."] },
    { target := .point [1, 5, 1], part := "(1), second sentence", kind := .requirement,
      sources := [
        q "Annex, point 1.5.1(1), second sentence"
          "Telematics stakeholders shall be given access to primary data in accordance with Article 4."] },
    { target := .point [1, 5, 1], part := "(2)", kind := .requirement,
      sources := [
        q "Annex, point 1.5.1(2)"
          "The accuracy of the data shall be measured as the percentage of the values stored as part of the reference data referred to in points 1.2, 3.3 and 4.8 that are correct in comparison with the actual value of the primary data."] },
    { target := .point [1, 5, 1], part := "(3)", kind := .rule,
      sources := [
        q "Annex, point 1.5.1(3)"
          "The nominal accuracy is 100 %."] },
    { target := .point [1, 5, 2], part := "(1)", kind := .obligation, bearers := [.dataHolder],
      sources := [
        q "Annex, point 1.5.2(1)"
          "Before sharing data, the data holder shall ensure that its telematics applications check the completeness and compliance of the data shared against the metadata referred to in Article 8."] },
    { target := .point [1, 5, 2], part := "(2)", kind := .obligation, bearers := [.dataRecipient],
      sources := [
        q "Annex, point 1.5.2(2)"
          "The data recipient, that is to say the telematics stakeholder using the data, shall ensure that its telematics applications check the completeness and compliance of the data used against the metadata."] },
    { target := .point [1, 5, 2], part := "(3)", kind := .requirement,
      sources := [
        q "Annex, point 1.5.2(3)"
          "The completeness of the data shall be measured as the percentage of mandatory data fields that contain values."] },
    { target := .point [1, 5, 2], part := "(4)", kind := .rule,
      sources := [
        q "Annex, point 1.5.2(4)"
          "The nominal completeness is 100 %."] },
    { target := .point [1, 5, 3], part := "(1)", kind := .obligation, bearers := [.dataHolder],
      sources := [
        q "Annex, point 1.5.3(1)"
          "The data holder shall ensure that its telematics applications operate in accordance with the business rules established by the data holder to guarantee data consistency."] },
    { target := .point [1, 5, 3], part := "(2)", kind := .obligation, bearers := [.dataHolder],
      sources := [
        q "Annex, point 1.5.3(2)"
          "Where data consistency needs to be checked against different sources and versions of the reference data referred to in points 1.2, 3.3 and 4.8, the data holder shall implement validation procedures before interface data are generated or a new data version becomes operational."] },
    { target := .point [1, 5, 3], part := "(2), second sentence", kind := .requirement,
      sources := [
        q "Annex, point 1.5.3(2), second sentence"
          "The data duplicated from the reference data shall be validated against the business rules."] },
    { target := .point [1, 5, 3], part := "(3)", kind := .requirement,
      sources := [
        q "Annex, point 1.5.3(3)"
          "The data holder shall be identified through its organisation code as part of the data it shares."] },
    { target := .point [1, 5, 3], part := "(4)", kind := .requirement,
      sources := [
        q "Annex, point 1.5.3(4)"
          "The consistency of the data shall be measured as the percentage of matching values across tables, and records, and across processes."] },
    { target := .point [1, 5, 3], part := "(5)", kind := .rule,
      sources := [
        q "Annex, point 1.5.3(5)"
          "The nominal consistency is 100 %."] },
    { target := .point [1, 5, 4], part := "(1)", kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [
        q "Annex, point 1.5.4(1)"
          "Telematics stakeholders shall share up-to-date data."] },
    { target := .point [1, 5, 4], part := "(2)", kind := .obligation, bearers := [.dataHolder],
      sources := [
        q "Annex, point 1.5.4(2)"
          "The data holder shall ensure that its telematics applications enable data updates as soon as they are available."] },
    { target := .point [1, 5, 4], part := "(2), second sentence", kind := .obligation, bearers := [.dataHolder],
      sources := [
        q "Annex, point 1.5.4(2), second sentence"
          "The data holder shall set out response times for enquiries and user types in the detailed specifications of its telematics applications."] },
    { target := .point [1, 5, 4], part := "(3)", kind := .requirement,
      sources := [
        q "Annex, point 1.5.4(3)"
          "The timeliness of the data shall be measured as the percentage of data shared within a specified threshold time frame."] },
    { target := .point [1, 5, 4], part := "(4)", kind := .requirement,
      sources := [
        q "Annex, point 1.5.4(4)"
          "Data timeliness shall comply with threshold requirements laid down for each function by the data holder without prejudice to applicable rules, in particular the rules for the transport of dangerous goods."] },
    { target := .point [1, 5, 5], part := "(1)", kind := .obligation, bearers := [.dataHolder],
      sources := [
        q "Annex, point 1.5.5(1)"
          "The data holder shall ensure that there are no duplicated records in the data shared."] },
    { target := .point [1, 5, 5], part := "(2)", kind := .requirement,
      sources := [
        q "Annex, point 1.5.5(2)"
          "The uniqueness of the data shall be measured as the complement of the percentage of duplicates across tables and records to 100 %."] },
    { target := .point [1, 5, 5], part := "(3)", kind := .rule,
      sources := [
        q "Annex, point 1.5.5(3)"
          "The nominal uniqueness is 100 %."] },
    { target := .point [1, 6], kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [
        q "Annex, point 1.6"
          "Pursuant to Article 18, telematics stakeholders shall self-assess, in relation to the data shared, the compliance of the telematics applications they use to implement this Regulation against the testing procedures and the evidence-based declaration set out in Appendix D."] },
    { target := .point [1, 7], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 1.7(1)"
          "Except for the processes referred to in Article 2(1), point (c), for which the specifications set out in Section 4 apply, the application programming interfaces (‘APIs’) and web user interfaces (‘web UIs’) referred to in Article 14 that are deployed by telematics stakeholders shall comply with the specifications for common interface referenced in Appendix C, index [104]."] },
    { target := .point [1, 7], part := "(2)", kind := .requirement,
      sources := [
        q "Annex, point 1.7(2)"
          "The specifications referenced in Appendix C, index [1], shall be used to ensure format validity, authenticity and integrity of received or transmitted data in relation to the information available in the common central repository referred to in Article 8."] },
    { target := .point [1, 7], part := "(2), second sentence", kind := .requirement,
      sources := [
        q "Annex, point 1.7(2), second sentence"
          "To that end, the data catalogue elements referred to in Article 7(3) and set out in point 1.4 (2) of this Annex shall be linked to the APIs and web UIs referred to in point (1)."] },
    { target := .point [1, 7, 1], kind := .rule,
      sources := [
        q "Annex, point 1.7.1"
          "Aspects relating to the interoperability of web UIs in the areas of capacity management, train preparation and traffic management, pursuant to Article 14 of this Regulation, are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B to this Annex."] },
    { target := .point [1, 7, 2], kind := .rule,
      sources := [
        q "Annex, point 1.7.2"
          "Aspects relating to the interoperability of web UIs in the area of the management of freight wagons and their load, pursuant to Article 14 of this Regulation, are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B to this Annex."] } ]

/-! ## Data quality criteria (point 1.5) -/

/-- The data quality criteria, in the order of the sub-points of point 1.5. -/
inductive Criterion where
  | accuracy
  | completeness
  | consistency
  | timeliness
  | uniqueness
  deriving DecidableEq, Repr

/-- The criterion as the heading of its point names it. -/
def Criterion.name : Criterion → String
  | .accuracy => "Accuracy"
  | .completeness => "Completeness"
  | .consistency => "Consistency"
  | .timeliness => "Timeliness"
  | .uniqueness => "Uniqueness"

/-- A criterion, its point, the subpoint that says how it is measured, and the subpoint that
    gives its nominal value, with the value in per cent (`none`: no subpoint gives one). -/
structure CriterionRow where
  criterion : Criterion
  point : PointNo
  measure : String
  nominal : Option (String × Nat)
  deriving Repr

def criteria : List CriterionRow :=
  [ ⟨.accuracy, [1, 5, 1], "(2)", some ("(3)", 100)⟩,
    ⟨.completeness, [1, 5, 2], "(3)", some ("(4)", 100)⟩,
    ⟨.consistency, [1, 5, 3], "(4)", some ("(5)", 100)⟩,
    ⟨.timeliness, [1, 5, 4], "(3)", none⟩,
    ⟨.uniqueness, [1, 5, 5], "(2)", some ("(3)", 100)⟩ ]

/-- The criteria are the sub-points of point 1.5, in order; each measure is a requirement and
    each nominal value a rule. -/
theorem criteria_are_the_subpoints_of_1_5 :
    criteria.map (·.point) = Text.text.pointNos.filter (·.parent == some [1, 5]) ∧
    criteria.all (fun c =>
      (at? section1 c.point c.measure).map (·.kind) == some .requirement) = true ∧
    criteria.all (fun c => c.nominal.all fun n =>
      (at? section1 c.point n.1).map (·.kind) == some .rule) = true := by
  decide +kernel

/-- The words of the provision of section 1 at the point and part. -/
def words1 (pt : PointNo) (part : String) : String :=
  ((at? section1 pt part).map (·.words)).getD ""

/- Each criterion is the heading of its point; the words of its measure say how it "shall be
   measured", those of its nominal value give the value. -/
#guard criteria.all fun c =>
  foldCase (headingOf c.point) == foldCase c.criterion.name &&
    listOccursIn (foldCase "shall be measured as") (foldCase (words1 c.point c.measure)) &&
    c.nominal.all fun n =>
      listOccursIn (foldCase s!"The nominal {c.criterion.name} is {n.2} %") (foldCase (words1 c.point n.1))

/-- Finding (TEL-10): point 1.5 has telematics stakeholders measure "the deviation of quality
    from the nominal value (%) set out for each criteria", Article 10(1) has reference data
    comply with "the data quality criteria and nominal values set out in point 1.5", and Article
    10(2) has shared data comply with the nominal values "with a margin of tolerance of 5% for
    each of the data quality criteria".  Four criteria have a nominal value, of 100 %;
    timeliness (point 1.5.4) has none: its data "shall comply with threshold requirements laid
    down for each function by the data holder" (point 1.5.4(4)), which are not a percentage set
    out in point 1.5. -/
theorem tel10_timeliness_has_no_nominal_value :
    (criteria.filter (·.nominal.isNone)).map (·.criterion) = [.timeliness] ∧
    criteria.all (fun c => c.nominal.all (·.2 == 100)) = true ∧
    (at? section1 [1, 5] "").map (·.kind) = some .obligation ∧
    [Target.paragraph 10 1, .paragraph 10 2].all (fun t =>
      Articles.provisions.any fun p => p.target == t && p.refs.contains (.point [1, 5])) = true := by
  decide +kernel

#guard occursIn "from the nominal value (%) set out for each criteria" (words1 [1, 5] "")
#guard occursIn "comply with the data quality criteria and nominal values set out in point 1.5"
  (articleWords (.paragraph 10 1))
#guard occursIn "with a margin of tolerance of 5% for each of the data quality criteria"
  (articleWords (.paragraph 10 2))
#guard occursIn "threshold requirements laid down for each function by the data holder"
  (words1 [1, 5, 4] "(4)")

/-! ## Section 1 and the articles -/

/-- The articles and the points of section 1 that name each other. -/
def mutualRefs : List (Nat × PointNo) :=
  [(7, [1, 3]), (7, [1, 4]), (8, [1, 2]), (9, [1, 2]), (10, [1, 5]), (14, [1, 7]), (18, [1, 6])]

/-- The target is the article or one of its paragraphs. -/
def inArticle (n : Nat) : Target → Bool
  | .article m => m == n
  | .paragraph m _ => m == n
  | _ => false

/-- Each pair names each other in the layout of the act: the article refers to the point, and
    the point to the article or to one of its paragraphs (point 1.3 to Article 7(2), whose
    cybersecurity measures it sets out). -/
theorem section1_and_articles_name_each_other :
    mutualRefs.all (fun m =>
      Text.refs.any (fun r => r.src == .article m.1 && r.target == .point m.2) &&
      Text.refs.any (fun r => r.src == .point m.2 && inArticle m.1 r.target)) = true ∧
    Text.refs.contains ⟨.point [1, 3], .paragraph 7 2⟩ = true := by
  decide +kernel

end LeanTsiRailways.Specs.Tel.Annex
