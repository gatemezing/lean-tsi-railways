import LeanTsiRailways.Specs.Tel.Annex.Base

/-!
  # TEL TSI, Annex section 2: capacity management, train preparation, traffic management

  `LeanTsiRailways.Specs.Tel.Annex.Section2`: points 2 to 2.8 of the Annex to Implementing
  Regulation (EU) 2026/253, read in `sources/OJ_L_202600253_EN_TXT.pdf`.

  Every numbered subpoint is one or more `Provision`s (a lettered item or a later sentence is a
  provision of its own when it adds a bearer or a kind).  The words of each provision were cut
  from the text of the point by a script, at the end of the first sentence (or 450 characters,
  at a word), and checked against the PDF by `tools/verify_sources.py`; the kind and the
  bearers are a reading by hand, held to the words by the checks of `Specs.Tel.Annex`.

  On top of the provisions: the messages the section specifies (`specs2`), who sends them to
  whom (`exchanges2`), how their receipt is acknowledged (`acks2`), the object identifiers of
  point 2.1 (`objects`) and the time limits (`timings2`).
-/

namespace LeanTsiRailways.Specs.Tel.Annex

open LeanTsiRailways.Core LeanTsiRailways.Register
open LeanTsiRailways.Specs.Tel.Articles (Actor Kind Provision)

/-- Points 2 to 2.8. -/
def section2 : List Provision := [
    { target := .point [2], part := "(1)", kind := .rule,
      sources := [
        q "Annex, point 2(1)"
          "Section 2 lays down the requirements for interoperable data sharing required to carry out the processes referred to in Article 2(1), point (a)."] },
    { target := .point [2], part := "(2)", kind := .requirement,
      sources := [
        q "Annex, point 2(2)"
          "Data in the areas of capacity management, train preparation, and traffic management, shall be shared by means of an API or a web UI in accordance with Article 14 and point 1.7."] },
    { target := .point [2], part := "(3)", kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [
        q "Annex, point 2(3)"
          "In the areas of capacity management, train preparation, and traffic management of a rail transport service, telematics stakeholders subject to Article 4 shall mutually share, grant access and use, for operational and non-commercial purposes, all free-of-charge, data relating to the trains that are part of this rail transport service."] },
    { target := .point [2, 1, 1], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 2.1.1(1)"
          "The main object identifiers set out in points 2.1.2 to 2.1.7 shall be shared between the different telematics stakeholders involved in a rail transport service, and consistently used by them."] },
    { target := .point [2, 1, 1], part := "(2)", kind := .requirement,
      sources := [
        q "Annex, point 2.1.1(2)"
          "Object identifiers shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [2, 1, 2], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 2.1.2(1)"
          "The objects referred to in points 2.1.3 to 2.1.7 shall be embedded in messages exchanged pursuant to points 2.2 to 2.8, using a unique and stable identifier of the train, that is the reference train identifier (object type ‘TR’, as part of the ‘PlannedTransportIdentifier’) for the complete lifecycle of the train and the related objects across networks."] },
    { target := .point [2, 1, 2], part := "(2)", kind := .obligation, bearers := [.leadRailwayUndertaking],
      sources := [
        q "Annex, point 2.1.2(2)"
          "The lead railway undertaking shall specify the reference train identifier."] },
    { target := .point [2, 1, 2], part := "(3)", kind := .requirement,
      sources := [
        q "Annex, point 2.1.2(3)"
          "The reference train identifier shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [2, 1, 2], part := "(4)", kind := .obligation, bearers := [.leadRailwayUndertaking],
      sources := [
        q "Annex, point 2.1.2(4)"
          "Where a rail transport service is operated or intended to be operated by several railway undertakings along that service, the lead railway undertaking shall coordinate the railway undertakings operating that service by integrating the objects referred to in points 2.1.3 to 2.1.7."] },
    { target := .point [2, 1, 3], part := "(1)", kind := .obligation, bearers := [.leadRailwayUndertaking],
      sources := [
        q "Annex, point 2.1.3(1)"
          "The train object (‘TrainID’), linked to the reference train identifier referred to in point 2.1.2, shall be specified by the lead railway undertaking."] },
    { target := .point [2, 1, 3], part := "(2)", kind := .obligation, bearers := [.applicant],
      sources := [
        q "Annex, point 2.1.3(2)"
          "Once consistently integrated by the lead railway undertaking responsible for coordinating the applicants for the same rail transport service, the corresponding ‘TrainID’ shall be sent by each applicant to the infrastructure managers involved along the route of that service by means of the following elements:"] },
    { target := .point [2, 1, 3], part := "(3)", kind := .rule,
      sources := [
        q "Annex, point 2.1.3(3)"
          "The ‘TrainID’ describes the planned train for a rail transport service and its entire route."] },
    { target := .point [2, 1, 4], part := "(1)", kind := .obligation, bearers := [.leadRailwayUndertaking],
      sources := [
        q "Annex, point 2.1.4(1)"
          "The path request object (‘PathRequestID’), linked to the reference train identifier referred to in point 2.1.2, shall be specified by the lead railway undertaking."] },
    { target := .point [2, 1, 4], part := "(2)", kind := .obligation, bearers := [.applicant],
      sources := [
        q "Annex, point 2.1.4(2)"
          "Once consistently integrated by the lead railway undertaking responsible for coordinating the applicants for the same rail transport service, the corresponding path request object shall be sent by each applicant to the infrastructure managers involved along the route of that service."] },
    { target := .point [2, 1, 4], part := "(3)", kind := .requirement,
      sources := [
        q "Annex, point 2.1.4(3)"
          "The path request object describes the details of the path requested for the planned train on the network.",
        q "Annex, point 2.1.4(3)"
          "It shall contain, as attribute, the identifier of the lead railway undertaking."] },
    { target := .point [2, 1, 5], part := "(1)", kind := .obligation, bearers := [.infrastructureManager],
      sources := [
        q "Annex, point 2.1.5(1)"
          "The path object (object type ‘PA’, as part of the ‘PlannedTransportIdentifier’) shall be specified by the infrastructure manager which is responsible for corresponding path on its network."] },
    { target := .point [2, 1, 5], part := "(2)", kind := .obligation, bearers := [.infrastructureManager],
      sources := [
        q "Annex, point 2.1.5(2)"
          "The path object shall be sent by the infrastructure manager to the applicant."] },
    { target := .point [2, 1, 5], part := "(3)", kind := .rule,
      sources := [
        q "Annex, point 2.1.5(3)"
          "The path object describes the details of the path allocated for a train."] },
    { target := .point [2, 1, 5], part := "(3), second sentence", kind := .obligation, bearers := [.infrastructureManager],
      sources := [
        q "Annex, point 2.1.5(3), second sentence"
          "Infrastructure managers involved along the route of that train shall coordinate between themselves the path objects."] },
    { target := .point [2, 1, 5], part := "(4)", kind := .requirement,
      sources := [
        q "Annex, point 2.1.5(4)"
          "Where a specific train number is specified by the applicant as part of the path request object referred to in point 2.1.4(3), the path object sent by the infrastructure manager to the applicant shall contain, as attribute, the train number assigned, which may change along the lifecycle of the path or the linked train."] },
    { target := .point [2, 1, 6], part := "(1)", kind := .obligation, bearers := [.leadRailwayUndertaking],
      sources := [
        q "Annex, point 2.1.6(1)"
          "The route object (object type ‘RO’, as part of the ‘PlannedTransportIdentifier’) shall be specified by the lead railway undertaking."] },
    { target := .point [2, 1, 6], part := "(2)", kind := .obligation, bearers := [.applicant],
      sources := [
        q "Annex, point 2.1.6(2)"
          "Once consistently integrated by the lead railway undertaking responsible for coordinating the applicants for a single rail transport service, the route object shall be sent by the applicant to all infrastructure managers involved along the route of that service."] },
    { target := .point [2, 1, 6], part := "(3)", kind := .rule,
      sources := [
        q "Annex, point 2.1.6(3)"
          "The route object describes the minimum information about the entire route for which an infrastructure manager needs to perform its duties including the analysis of the ‘path request’."] },
    { target := .point [2, 1, 6], part := "(4)", kind := .requirement,
      sources := [
        q "Annex, point 2.1.6(4)"
          "The route object shall contain at least the following information:"] },
    { target := .point [2, 1, 7], part := "(1)", kind := .obligation, bearers := [.dataHolder],
      sources := [
        q "Annex, point 2.1.7(1)"
          "The case reference object (object type ‘CR’, as part of the ‘PlannedTransportIdentifier’) shall be specified by the holder of that data."] },
    { target := .point [2, 1, 7], part := "(2)", kind := .requirement,
      sources := [
        q "Annex, point 2.1.7(2)"
          "Where a specific object or data are used or intended to be used by a telematics stakeholder, they shall be part of a dedicated ‘case reference object’ subject to the process referred to in Article 11."] },
    { target := .point [2, 1, 7], part := "(3)", kind := .rule,
      sources := [
        q "Annex, point 2.1.7(3)"
          "Except for block trains referred to in point 2.6.1 (6), aspects relating to the interoperability of data sharing for the identification of shunting movements, including in rail freight service facilities, are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B to this Annex."] },
    { target := .point [2, 2], kind := .rule,
      sources := [
        q "Annex, point 2.2"
          "Aspects relating to the interoperability of data sharing for the strategic management of infrastructure capacity are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B to this Annex."] },
    { target := .point [2, 3, 1], part := "(1)", kind := .rule,
      sources := [
        q "Annex, point 2.3.1(1)"
          "The data required and allocated pursuant to the Annex to Implementing Regulation (EU) 2019/773 (‘OPE TSI’), as referred to in Appendix A to this Annex, in relation to the capacity rights and the characteristics of the train for each section of these rights, including the sections in rail freight service facilities, are designated hereafter as ‘path’."] },
    { target := .point [2, 3, 1], part := "(1), second subparagraph", kind := .rule,
      sources := [
        q "Annex, point 2.3.1(1), second subparagraph"
          "The first paragraph of this point is without prejudice to the definition of ‘train path’ in Article 3, point (27), of Directive 2012/34/EU in relation to a rail transport service, and the definition of ‘service facility capacity’ in Article 3, point (4), of Implementing Regulation (EU) 2017/2177, solely in relation to the sections of that rail transport service operated in a rail freight service facility."] },
    { target := .point [2, 3, 1], part := "(2)", kind := .obligation, bearers := [.applicant, .infrastructureManager, .allocationBody],
      sources := [
        q "Annex, point 2.3.1(2)"
          "Where allocating infrastructure capacity referred to in Section 3 of Chapter IV of Directive 2012/34/EU, the messages referred to in points 2.3.2 to 2.3.9 of this Annex shall be exchanged between the applicant and the infrastructure manager or the allocation body designated in accordance with Article 7a (3) of that Directive using an API or a web UI referred to in Article 14 and point 1.7 of the Annex to this Regulation."] },
    { target := .point [2, 3, 1], part := "(3)", kind := .obligation, bearers := [.applicant, .infrastructureManager, .allocationBody],
      sources := [
        q "Annex, point 2.3.1(3)"
          "Where allocating capacity in rail freight service facilities referred to in Article 13 of Directive 2012/34/EU and Articles 7, 8 and 9 of Implementing Regulation (EU) 2017/2177, solely in relation to the sections of a freight rail transport service subject to the allocation of a path, the messages referred to in points 2.3.2 to 2.3.9 of this Annex shall be exchanged between the applicant and the infrastructure manager or the allocation body",
        q "Annex, point 2.3.1(3)"
          "the messages referred to in points 2.3.2 to 2.3.9 of this Annex shall be exchanged between the applicant and the infrastructure manager or the allocation body designated for the network connected to those rail freight service facilities using an API or a web UI referred to in Article 14 and point 1.7 of the Annex to this Regulation."] },
    { target := .point [2, 3, 1], part := "(4)", kind := .rule,
      sources := [
        q "Annex, point 2.3.1(4)"
          "Aspects relating to the interoperability of data sharing for the planning of shunting movements and stabling are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B to this Annex."] },
    { target := .point [2, 3, 1], part := "(5)", kind := .obligation, bearers := [.infrastructureManager, .freightFacilityOperator],
      sources := [
        q "Annex, point 2.3.1(5)"
          "In the case of multi-network processes in the area of capacity allocation that involve more than one infrastructure manager or operator of rail freight service facilities along a train route, the infrastructure managers and operators of rail freight service facilities involved shall, pursuant to Article 40(1) of Directive 2012/34/EU, coordinate their allocation processes to ensure consistency of corresponding outcomes."] },
    { target := .point [2, 3, 1], part := "(5), second subparagraph", kind := .permission, bearers := [.applicant],
      sources := [
        q "Annex, point 2.3.1(5), second subparagraph"
          "Applicants for capacity across multiple networks may use the common Union API or a common Union web UI referred to in Article 14(5) of this Regulation."] },
    { target := .point [2, 3, 1], part := "(5), third subparagraph", kind := .rule,
      sources := [
        q "Annex, point 2.3.1(5), third subparagraph"
          "Aspects relating to the interoperability of data sharing for the coordination of multi-network processes in the area of capacity management are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B to this Annex."] },
    { target := .point [2, 3, 1], part := "(6)", kind := .permission, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 2.3.1(6)"
          "Where more than one railway undertaking operates a rail transport service, the railway undertakings involved may designate the lead railway undertaking as the applicant for the overall route of that service."] },
    { target := .point [2, 3, 1], part := "(6), second sentence", kind := .obligation, bearers := [.leadRailwayUndertaking],
      sources := [
        q "Annex, point 2.3.1(6), second sentence"
          "The lead railway undertaking shall at least ensure the coordination of the applicants and their allocation processes pursuant to Article 13(1), point (b), integrating the object identifiers referred to in point 2.1 for the overall route of that service."] },
    { target := .point [2, 3, 1], part := "(7)", kind := .permission, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 2.3.1(7)"
          "In the case of an intermodal transport service, the railway undertakings involved may delegate the role of lead railway undertaking or applicant to an intermodal transport operator for the overall route of corresponding freight rail transport service."] },
    { target := .point [2, 3, 1], part := "(8)", kind := .requirement,
      sources := [
        q "Annex, point 2.3.1(8)"
          "In case of a short-notice request for the allocation of infrastructure capacity close to departure or during real-time operations, information relating to corresponding path shall be communicated as part of a path section modification in accordance with point 2.6.7."] },
    { target := .point [2, 3, 1], part := "(8), second subparagraph", kind := .rule,
      sources := [
        q "Annex, point 2.3.1(8), second subparagraph"
          "The time threshold related to the remaining time until the departure of a train at the time of the request for capacity allocation from which this request is to be considered ad hoc is identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B to this Annex."] },
    { target := .point [2, 3, 1], part := "(9)", kind := .requirement,
      sources := [
        q "Annex, point 2.3.1(9)"
          "In the case of a freight rail transport service where the actual characteristics of the consignment require the path allocated to be adapted, the information contained in the ‘ConsignmentNoteMessage’ referred to in point 3.1.1 shall be used as part of a path section modification in accordance with point 2.6.7."] },
    { target := .point [2, 3, 1], part := "(10)", kind := .requirement,
      sources := [
        q "Annex, point 2.3.1(10)"
          "Messages exchanged for the allocation of a path relating to a freight rail transport service shall contain information identifying quieter routes intended for operation, if any, in accordance with the Annex to Regulation (EU) No 1304/2014 (NOI TSI), as referred to in Appendix A to this Annex."] },
    { target := .point [2, 3, 1], part := "(11)", kind := .requirement,
      sources := [
        q "Annex, point 2.3.1(11)"
          "In the case of an intermodal transport service, the messages exchanged in accordance with points (2) and (3) for the allocation of paths for corresponding freight rail transport service shall contain information relating to the maximum profile of the intermodal loading units intended to be used for that service."] },
    { target := .point [2, 3, 1], part := "(12)", kind := .rule,
      sources := [
        q "Annex, point 2.3.1(12)"
          "The working timetable reflects the paths that are confirmed as allocated."] },
    { target := .point [2, 3, 2], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 2.3.2(1)"
          "The ‘PathRequestMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [2, 3, 2], part := "(2)", kind := .obligation, bearers := [.applicant],
      sources := [
        q "Annex, point 2.3.2(2)"
          "To request a path, the applicant shall send a ‘PathRequestMessage’ to the infrastructure managers concerned."] },
    { target := .point [2, 3, 3], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 2.3.3(1)"
          "The ‘PathDetailsMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [2, 3, 3], part := "(2)", kind := .obligation, bearers := [.infrastructureManager],
      sources := [
        q "Annex, point 2.3.3(2)"
          "In response to a ‘PathRequestMessage’ received from an applicant in accordance with point 2.3.2, each infrastructure manager shall send a ‘PathDetailsMessage’ to specify the details of the path offered to the applicant."] },
    { target := .point [2, 3, 4], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 2.3.4(1)"
          "The ‘PathConfirmedMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [2, 3, 4], part := "(2)", kind := .obligation, bearers := [.applicant],
      sources := [
        q "Annex, point 2.3.4(2)"
          "To confirm the allocation of the path offered by an infrastructure manager in the ‘PathDetailsMessage’ referred to in point 2.3.3, the applicant shall send back the ‘PathConfirmedMessage’."] },
    { target := .point [2, 3, 4], part := "(3)", kind := .obligation, bearers := [.infrastructureManager],
      sources := [
        q "Annex, point 2.3.4(3)"
          "Upon receipt of the ‘PathConfirmedMessage’, the receiving infrastructure manager shall acknowledge its receipt by sending the originating applicant a ‘PathDetailsMessage’ confirming the booking and integrate the corresponding path in its working timetable."] },
    { target := .point [2, 3, 4], part := "(4)", kind := .obligation, bearers := [.applicant],
      sources := [
        q "Annex, point 2.3.4(4)"
          "Upon receipt of the ‘PathDetailsMessage’ confirming the booking, the applicant shall also send this message to the railway undertakings involved in that path and to the lead railway undertaking."] },
    { target := .point [2, 3, 4], part := "(4), second sentence", kind := .obligation, bearers := [.leadRailwayUndertaking],
      sources := [
        q "Annex, point 2.3.4(4), second sentence"
          "In the case of a freight rail transport service, the lead railway undertaking shall forward the confirmation to freight customers."] },
    { target := .point [2, 3, 4], part := "(5)", kind := .rule,
      sources := [
        q "Annex, point 2.3.4(5)"
          "A train path confirmed by the applicant in accordance with point (1) whose confirmation of receipt has been acknowledged by the receiving infrastructure manager in accordance with point (3) is considered as allocated and corresponding capacity rights are to be considered by both parties as granted."] },
    { target := .point [2, 3, 5], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 2.3.5(1)"
          "The ‘PathDetailsRefusedMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [2, 3, 5], part := "(2)", kind := .obligation, bearers := [.applicant],
      sources := [
        q "Annex, point 2.3.5(2)"
          "Where the path offered by the infrastructure manager in accordance with point 2.3.3 is refused, the applicant shall send back a ‘PathDetailsRefusedMessage’."] },
    { target := .point [2, 3, 6], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 2.3.6(1)"
          "The ‘PathCanceledMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [2, 3, 6], part := "(2)", kind := .obligation, bearers := [.applicant],
      sources := [
        q "Annex, point 2.3.6(2)"
          "To cancel all or part of a path that has been confirmed in accordance with point 2.3.4, the applicant shall send a ‘PathCanceledMessage’ to the infrastructure manager which is responsible for the capacity rights granted."] },
    { target := .point [2, 3, 7], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 2.3.7(1)"
          "The ‘PathNotAvailableMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [2, 3, 7], part := "(2)", kind := .obligation, bearers := [.infrastructureManager],
      sources := [
        q "Annex, point 2.3.7(2)"
          "Where a path allocated is no longer available or has been changed, the infrastructure manager responsible for the path allocated shall send a ‘PathNotAvailableMessage’ to the applicant as soon as it becomes aware of such a change."] },
    { target := .point [2, 3, 7], part := "(3)", kind := .obligation, bearers := [.infrastructureManager],
      sources := [
        q "Annex, point 2.3.7(3)"
          "Where an alternative to a path that is no longer available or has been changed is available, each infrastructure manager responsible for the path allocated, or part of it, shall offer that alternative and send to the applicant a ‘PathDetailsMessage’ in accordance with point 2.3.3, which shall be read alongside the ‘PathNotAvailableMessage’ referred to in point (2)."] },
    { target := .point [2, 3, 7], part := "(3)(a)", kind := .rule,
      sources := [
        q "Annex, point 2.3.7(3)"
          "Where an alternative to a path that is no longer available or has been changed is available, each infrastructure manager responsible for the path allocated, or part of it, shall offer that alternative and send to the applicant a ‘PathDetailsMessage’ in accordance with point 2.3.3, which shall be read alongside the ‘PathNotAvailableMessage’ referred to in point (2).",
        q "Annex, point 2.3.7(3)(a)"
          "where such an alternative is offered, the applicant is not required to send a ‘PathRequestMessage’ under point 2.3.2;"] },
    { target := .point [2, 3, 7], part := "(3)(b)", kind := .obligation, bearers := [.infrastructureManager],
      sources := [
        q "Annex, point 2.3.7(3)"
          "Where an alternative to a path that is no longer available or has been changed is available, each infrastructure manager responsible for the path allocated, or part of it, shall offer that alternative and send to the applicant a ‘PathDetailsMessage’ in accordance with point 2.3.3, which shall be read alongside the ‘PathNotAvailableMessage’ referred to in point (2).",
        q "Annex, point 2.3.7(3)(b)"
          "where such an alternative is not available, each infrastructure manager responsible for the path allocated, or part of it, shall immediately send the applicant a ‘PathNotAvailableMessage’."] },
    { target := .point [2, 3, 8], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 2.3.8(1)"
          "The ‘ReceiptConfirmationMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [2, 3, 8], part := "(2)", kind := .requirement,
      sources := [
        q "Annex, point 2.3.8(2)"
          "The recipient of the messages referred to in points 2.3.2, 2.3.3, 2.3.5, 2.3.6, and 2.3.7 shall acknowledge receipt by sending a ‘ReceiptConfirmationMessage’ to the telematics stakeholder which sent the original message."] },
    { target := .point [2, 3, 9], kind := .rule,
      sources := [
        q "Annex, point 2.3.9"
          "Aspects relating to the interoperability of data for the electronic form of the information disclosed in case of conflict resolution referred to in Article 46 of Directive 2012/34/EU are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B to this Annex."] },
    { target := .point [2, 3, 10], kind := .obligation, bearers := [.infrastructureManager],
      sources := [
        q "Annex, point 2.3.10"
          "Each infrastructure manager shall integrate the paths that are considered as allocated in accordance with point 2.3.4, points (3) and (5), and make them available as part of its working timetable data in accordance with Article 5 under the conditions of the Creative Commons BY-ND 4.0 licence or any other equivalent or less restrictive open licence or any other equivalent or less restrictive access conditions mutually agreed upon by the involved"] },
    { target := .point [2, 4, 1], kind := .rule,
      sources := [
        q "Annex, point 2.4.1"
          "Aspects relating to the interoperability of data sharing for to the coordination of planned capacity restrictions are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B to this Annex."] },
    { target := .point [2, 4, 2], kind := .rule,
      sources := [
        q "Annex, point 2.4.2"
          "Aspects relating to the interoperability of data sharing for the consultation of stakeholders affected by planned capacity restrictions in accordance with Articles 43 and 53 of Directive 2012/34/EU are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B to this Annex."] },
    { target := .point [2, 4, 3], kind := .rule,
      sources := [
        q "Annex, point 2.4.3"
          "Aspects relating to the interoperability of data sharing for the publication of planned capacity restrictions in accordance with Articles 43 and 53 of Directive 2012/34/EU are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B to this Annex."] },
    { target := .point [2, 4, 4], kind := .rule,
      sources := [
        q "Annex, point 2.4.4"
          "The publication of temporary changes of nominal infrastructure characteristics through temporary values of the network parameters in the RINF pursuant to OPE TSI, as referred to in Appendix A to this Annex, may be automated through a common European API used to share data relating to temporary capacity restrictions in accordance with points 2.4.1, 2.4.2, and 2.4.3."] },
    { target := .point [2, 5, 1], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 2.5.1(1)"
          "The ‘TrainCompositionMessage’ for freight rail transport services and the ‘PassengerTrainCompositionMessage’ for passenger rail transport services, referred hereafter as ‘train composition messages’, shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [2, 5, 1], part := "(2)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 2.5.1(2)"
          "Any railway undertaking responsible for the operation of a train shall send a train composition message to confirm that the composed train is in running order pursuant to OPE TSI, as referred to in Appendix A, to the infrastructure manager responsible for the network of departure solely in relation to the sections of the path where the train is to run."] },
    { target := .point [2, 5, 1], part := "(3)", kind := .obligation, bearers := [.freightRailwayUndertaking],
      sources := [
        q "Annex, point 2.5.1(3)"
          "In the case of an intermodal transport service, the freight railway undertaking responsible for the operation of a train that is part of a path arriving at a rail freight service facility where the composed train is to be unloaded shall send a ‘TrainCompositionMessage’ to the operator of that rail freight service facility."] },
    { target := .point [2, 5, 1], part := "(4)", kind := .obligation, bearers := [.infrastructureManager],
      sources := [
        q "Annex, point 2.5.1(4)"
          "Each infrastructure manager, solely in relation to the sections of the rail transport service operated on its network according to a path, shall grant access pursuant to Articles 4 and 5 to train composition data it receives."] },
    { target := .point [2, 5, 1], part := "(5)", kind := .obligation, bearers := [.infrastructureManager],
      sources := [
        q "Annex, point 2.5.1(5)"
          "Where an infrastructure manager grants access to train composition data pursuant to Articles 4 and 5, it shall consistently reuse the information contained in ‘train composition messages’ received from railway undertakings pursuant to point (2) of that point and from station managers pursuant to point 4.7.1.1(3), and grant access to that data for use under the conditions of the Creative Commons BY-NC-ND 4.0 licence or any other equivalent or"] },
    { target := .point [2, 5, 1], part := "(6)", kind := .permission, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 2.5.1(6)"
          "Where a railway undertaking shares train composition data with an infrastructure manager or an operator of rail freight service facilities in accordance with points (2) or (3), it may request that the commercial use of that data is subject to a contractual agreement unless such use is covered by the open licence used by the infrastructure manager sharing that data pursuant to Article 5 and point 2.5.1(5)."] },
    { target := .point [2, 5, 1], part := "(7)", kind := .obligation, bearers := [.infrastructureManager],
      sources := [
        q "Annex, point 2.5.1(7)"
          "Where access to train composition data is restricted from the public pursuant to Article 5, paragraphs (3) or (4), each infrastructure manager shall ensure that other telematics stakeholders can access that data pursuant to Article 4 through the common Union web UI referred in Article 5(1)."] },
    { target := .point [2, 5, 1], part := "(8)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 2.5.1(8)"
          "In the cases referred to in Article 5(6), train composition data shall only be sent bilaterally by the railway undertaking to relevant telematics stakeholders pursuant to Article 4."] },
    { target := .point [2, 5, 1], part := "(9)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 2.5.1(9)"
          "Where, before or after departure, the composition of a train has been modified, the railway undertaking responsible for the operation of that train shall send an updated ‘train composition message’ with a reference to the location where the composition changed."] },
    { target := .point [2, 5, 1], part := "(10)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 2.5.1(10)"
          "Where disruption or emergencies arising during train operation entail a change in the parameters of the train composition, with possible repercussions on the train traffic data referred to in point 2.6, the railway undertaking responsible for that train shall send a new ‘train composition message’ or communicates the new train composition in accordance with Appendix C to the OPE TSI."] },
    { target := .point [2, 5, 1], part := "(11)", kind := .requirement,
      sources := [
        q "Annex, point 2.5.1(11)"
          "The ‘TrainCompositionMessage’ shall contain parameters providing for compliance of the composition of the train with the specific rules for the operation of freight wagons on quieter routes pursuant to NOI TSI, as referred to in Appendix A to this Annex."] },
    { target := .point [2, 5, 1], part := "(12)", kind := .requirement,
      sources := [
        q "Annex, point 2.5.1(12)"
          "The ‘TrainCompositionMessage’ shall make it possible to identify any intermodal loading unit loaded on freight wagons."] },
    { target := .point [2, 5, 1], part := "(13)", kind := .requirement,
      sources := [
        q "Annex, point 2.5.1(13)"
          "The ‘TrainCompositionMessage’ shall make it possible to identify freight wagons transporting dangerous goods."] },
    { target := .point [2, 5, 1], part := "(13), second sentence", kind := .requirement,
      sources := [
        q "Annex, point 2.5.1(13), second sentence"
          "Where at least one freight wagon is part of a train that transports dangerous goods, the access to the train composition data shall be restricted from the public pursuant to Article 5(3) for this entire train."] },
    { target := .point [2, 5, 1], part := "(14)", kind := .requirement,
      sources := [
        q "Annex, point 2.5.1(14)"
          "The ‘train composition message’ shall allow to identify where a rail transport service is operated for the armed forces, if relevant."] },
    { target := .point [2, 5, 1], part := "(15)", kind := .requirement,
      sources := [
        q "Annex, point 2.5.1(15)"
          "The ‘PassengerTrainCompositionMessage’ shall include seating maps, at least for trains where it is possible to reserve a seat, and the location of on-board facilities such as classes, coaches accessible to PRM and bike spaces, where available."] },
    { target := .point [2, 5, 1], part := "(15), second subparagraph", kind := .requirement,
      sources := [
        q "Annex, point 2.5.1(15), second subparagraph"
          "The ‘PassengerTrainCompositionMessage’ shall constitute an appropriate format and technical means respectively within the meaning of Articles 9(3) and 10(4) of Regulation (EU) 2021/782 to grant digital access to information related to on-board services and facilities as part of information during the journey referred to in the Part II of Annex II to that Regulation and meeting corresponding obligations under Articles 9(2) and 10(5) of that"] },
    { target := .point [2, 5, 1], part := "(16)", kind := .requirement,
      sources := [
        q "Annex, point 2.5.1(16)"
          "The ‘train composition messages’ shall include the information required to support the energy settlement process pursuant to Regulation (EU) No 1301/2014 (‘ENE TSI’), as referred to in Appendix A."] },
    { target := .point [2, 5, 1], part := "(16), third sentence", kind := .requirement,
      sources := [
        q "Annex, point 2.5.1(16), third sentence"
          "This information shall be part of the train composition message at departure time pursuant to paragraph (2), or at the latest 48 hours after departure in case of anomaly."] },
    { target := .point [2, 5, 1], part := "(16), last sentence", kind := .obligation, bearers := [.infrastructureManager],
      sources := [
        q "Annex, point 2.5.1(16), last sentence"
          "The infrastructure manager shall share that data with relevant energy settlement systems pursuant to ENE TSI."] },
    { target := .point [2, 5, 1], part := "(17)", kind := .requirement,
      sources := [
        q "Annex, point 2.5.1(17)"
          "Where the recipient of a ‘train composition message’ use the data contained in that message for the safety of operations in accordance with point 1.1, paragraphs (2) and (3), or where agreed with the data holder of that message, the recipient shall acknowledge its reception by sending a ‘ReceiptConfirmationMessage’ in accordance with the specifications referenced in Appendix C, index [1], to the original sender."] },
    { target := .point [2, 5, 2], part := "(1)", kind := .rule,
      sources := [
        q "Annex, point 2.5.2(1)"
          "Where a railway undertaking responsible for the movement of a train is ready to timely access the network in accordance with the working timetable and associated allocated path, including when this path has been modified by the infrastructure manager upon request of this railway undertaking pursuant to point 2.3.1(8), the obligations laid down in this point shall be deemed to have been fulfilled."] },
    { target := .point [2, 5, 2], part := "(2)", kind := .rule,
      sources := [
        q "Annex, point 2.5.2(2)"
          "Where either Railway Mobile Radio (RMR) systems or ‘Start of mission’ procedure in ETCS L2 in accordance with the Annex to Implementing Regulation (EU) 2023/1695 (‘CCS TSI’), as referred to in Appendix A, are available as reported in the RINF and mandated for use by the infrastructure manager responsible for the network of departure through its network statement, the obligations laid down in point 2.5.2 shall be deemed to have been fulfilled."] },
    { target := .point [2, 5, 2], part := "(3)", kind := .permission, bearers := [.infrastructureManager],
      sources := [
        q "Annex, point 2.5.2(3)"
          "alternatives means to the obligations laid down in points (6), (7) and (8) may be mandated for use by the infrastructure manager responsible for the network of departure through its network statement."] },
    { target := .point [2, 5, 2], part := "(4)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 2.5.2(4)"
          "Where a railway undertaking responsible for the movement of a train is ready to access the network following a delay compared to the working timetable and associated allocated path, it shall inform the infrastructure manager responsible for the network of departure in accordance with points (6), (7) and (8)."] },
    { target := .point [2, 5, 2], part := "(5)", kind := .permission, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 2.5.2(5)"
          "Where a railway undertaking responsible for the movement of a train is ready to access the network in advance of the working timetable and associated allocated path, it may inform the infrastructure manager responsible for the network of departure in accordance with points (6), (7) and (8)."] },
    { target := .point [2, 5, 2], part := "(6)", kind := .requirement,
      sources := [
        q "Annex, point 2.5.2(6)"
          "The ‘TrainReadyMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [2, 5, 2], part := "(7)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 2.5.2(7)"
          "Where a railway undertaking responsible for the movement of a train is to inform the infrastructure manager pursuant to OPE TSI, as referred to in Appendix A, about the status of that train in terms of its readiness to access the network, this railway undertaking shall send a ‘TrainReadyMessage’ before departure to the infrastructure manager responsible for the network of departure."] },
    { target := .point [2, 5, 2], part := "(8)", kind := .obligation, bearers := [.infrastructureManager],
      sources := [
        q "Annex, point 2.5.2(8)"
          "Where the infrastructure manager receiving a ‘TrainReadyMessage’ pursuant to paragraph (4) uses the data contained in that message for the safety of operations in accordance with point 1.1, paragraph (3), or for energy settlement purposes, or where agreed with the sending undertaking, the infrastructure manager shall acknowledge receipt."] },
    { target := .point [2, 5, 3], part := "(1)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 2.5.3(1)"
          "Where a railway undertaking is not ready to start a train according to the working timetable or its allocated path, including when this path has been modified by the infrastructure manager upon request of this railway undertaking pursuant to point 2.3.1(8), or is delayed due to any anomaly affecting that train or its operation having possible repercussions on the train’s running prior to departure, it shall, in order to provide forecast",
        q "Annex, point 2.5.3(1)"
          "it shall, in order to provide forecast information about its readiness to access the network, send to the infrastructure manager responsible for the network of departure a ‘TrainReadyMessage’ bearing the status ‘NotReady’, including:"] },
    { target := .point [2, 5, 3], part := "(2)", kind := .requirement,
      sources := [
        q "Annex, point 2.5.3(2)"
          "A new ‘TrainReadyMessage’ shall be sent as soon as new or updated information is available."] },
    { target := .point [2, 5, 3], part := "(3)", kind := .obligation, bearers := [.infrastructureManager],
      sources := [
        q "Annex, point 2.5.3(3)"
          "Where the infrastructure manager receiving a ‘TrainReadyMessage’ pursuant to paragraph (1) uses it for the safety of operations in accordance with point 1.1, paragraph (3), or where agreed with the sending undertaking, the infrastructure manager shall acknowledge receipt."] },
    { target := .point [2, 6, 1], part := "(1)", kind := .rule,
      sources := [
        q "Annex, point 2.6.1(1)"
          "Whereas working timetable data reflects the paths allocated and confirmed pursuant to point 2.3, train traffic data, including information about train running and train forecast, contains the data necessary to dynamically update the working timetable."] },
    { target := .point [2, 6, 1], part := "(2)", kind := .requirement,
      sources := [
        q "Annex, point 2.6.1(2)"
          "The following messages containing train traffic data, referred to hereafter as ‘train traffic messages’, shall be in accordance with the specifications referenced in Appendix C, index [1]:"] },
    { target := .point [2, 6, 1], part := "(3)(a)", kind := .obligation, bearers := [.infrastructureManager, .freightFacilityOperator, .dataHolder],
      sources := [
        q "Annex, point 2.6.1(3)"
          "Infrastructure managers and operators of rail freight service facilities, solely in relation to the sections of each rail transport service operated on their network according to a path, and where relevant other data holders:",
        q "Annex, point 2.6.1(3)(a)"
          "shall grant access pursuant to Articles 4 and 5 to train traffic data based on the information contained in ‘train traffic messages’;"] },
    { target := .point [2, 6, 1], part := "(3)(b)", kind := .obligation, bearers := [.infrastructureManager, .freightFacilityOperator, .dataHolder],
      sources := [
        q "Annex, point 2.6.1(3)"
          "Infrastructure managers and operators of rail freight service facilities, solely in relation to the sections of each rail transport service operated on their network according to a path, and where relevant other data holders:",
        q "Annex, point 2.6.1(3)(b)"
          "unless not required by and bilaterally agreed with a railway undertaking, shall send ‘train traffic messages’ to railway undertakings in relation to the rail transport services they operate;"] },
    { target := .point [2, 6, 1], part := "(3)(c)", kind := .obligation, bearers := [.infrastructureManager, .freightFacilityOperator, .dataHolder],
      sources := [
        q "Annex, point 2.6.1(3)"
          "Infrastructure managers and operators of rail freight service facilities, solely in relation to the sections of each rail transport service operated on their network according to a path, and where relevant other data holders:",
        q "Annex, point 2.6.1(3)(c)"
          "shall send ‘train traffic messages’ to other infrastructure managers in accordance with Article 4 in the case of a rail transport service subject to multi-network processes;"] },
    { target := .point [2, 6, 1], part := "(3)(d)", kind := .permission, bearers := [.infrastructureManager, .freightFacilityOperator, .dataHolder],
      sources := [
        q "Annex, point 2.6.1(3)"
          "Infrastructure managers and operators of rail freight service facilities, solely in relation to the sections of each rail transport service operated on their network according to a path, and where relevant other data holders:",
        q "Annex, point 2.6.1(3)(d)"
          "may send ‘train traffic messages’ to other telematics stakeholders in accordance with Article 4, upon request of that stakeholder and where bilaterally agreed as a service."] },
    { target := .point [2, 6, 1], part := "(3), last subparagraph", kind := .exception,
      sources := [
        q "Annex, point 2.6.1(3), last subparagraph"
          "In the cases referred to in Article 5(5), the subpoint (a) of this point shall not apply and subpoint (b) of this point shall be mandatory to apply."] },
    { target := .point [2, 6, 1], part := "(4)", kind := .obligation, bearers := [.infrastructureManager, .freightFacilityOperator],
      sources := [
        q "Annex, point 2.6.1(4)"
          "Where an infrastructure manager or an operator of rail freight service facilities grants access to train traffic data pursuant to Article 5, it shall consistently reuse the information contained in ‘train traffic messages’ and grant access to that data under conditions of the Creative Commons BY-SA 4.0 licence or any other equivalent or less restrictive open licence or any other equivalent or less restrictive access conditions mutually agreed"] },
    { target := .point [2, 6, 1], part := "(5)", kind := .requirement,
      sources := [
        q "Annex, point 2.6.1(5)"
          "Where the shunting and stabling of freight wagons is performed as single wagonload transport in a rail freight service facility, train traffic data shall be shared pursuant to Articles 4 and in accordance with point 3.2.1."] },
    { target := .point [2, 6, 1], part := "(6)", kind := .obligation, bearers := [.freightFacilityOperator],
      sources := [
        q "Annex, point 2.6.1(6)"
          "Where freight wagons are operated as a block train in a rail freight service facility, the operator of that facility shall share train traffic data pursuant to Articles 4 and 5 based on ‘train traffic messages’ referred in point (2)."] },
    { target := .point [2, 6, 1], part := "(7)", kind := .requirement,
      sources := [
        q "Annex, point 2.6.1(7)"
          "‘Train traffic messages’ shall constitute appropriate technical means within the meaning of Article 10(4) of Regulation (EU) 2021/782, of meeting the obligations under Article 10 of Regulation (EU) 2021/782, and of providing traffic and travel information of passenger rail transport services."] },
    { target := .point [2, 6, 1], part := "(8)", kind := .obligation, bearers := [.infrastructureManager, .passengerRailwayUndertaking],
      sources := [
        q "Annex, point 2.6.1(8)"
          "Where an infrastructure manager or a passenger railway undertaking shares via national access points dynamic travel and traffic data in accordance with Article 5 of Commission Delegated Regulation (EU) 2017/1926, it shall consistently reuse the data contained in ‘train traffic messages’ and apply the specifications set out in point 4.9 (d)."] },
    { target := .point [2, 6, 2], kind := .requirement,
      sources := [
        q "Annex, point 2.6.2"
          "Messages containing train traffic data, shall be sent at least at the following reporting points, and at any other point where the train is passing through, as agreed between the infrastructure manager or the operator of rail freight service facilities, and the railway undertaking or the intermodal transport operator in relation to a train:"] },
    { target := .point [2, 6, 3], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 2.6.3(1)"
          "The ‘TrainRunningInformationMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [2, 6, 3], part := "(2)", kind := .obligation, bearers := [.infrastructureManager, .freightFacilityOperator],
      sources := [
        q "Annex, point 2.6.3(2)"
          "To report about the train position in real time pursuant to OPE TSI, as referred to in Appendix A, the infrastructure manager or the operator of rail freight service facilities shall send a ‘TrainRunningInformationMessage’ upon departure from and arrival of a train at reporting points."] },
    { target := .point [2, 6, 4], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 2.6.4(1)"
          "The ‘TrainRunningForecastMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [2, 6, 4], part := "(2)", kind := .obligation, bearers := [.infrastructureManager, .freightFacilityOperator],
      sources := [
        q "Annex, point 2.6.4(2)"
          "To provide information about deviations from scheduled dates and times whenever they occur pursuant to OPE TSI, as referred to in Appendix A, and therefore to provide an estimate of the date and time of departure or arrival of a train from or at a reporting point, the infrastructure manager or operator of rail freight service facilities shall send a ‘TrainRunningForecastMessage’.",
        q "Annex, point 2.6.4(2)"
          "the infrastructure manager or operator of rail freight service facilities shall send a ‘TrainRunningForecastMessage’."] },
    { target := .point [2, 6, 4], part := "(3)", kind := .requirement,
      sources := [
        q "Annex, point 2.6.4(3)"
          "For delays at departure point or additional delays between two reporting points that are estimated to last more than 15 minutes for freight trains or more than 5 minutes for passenger trains, or as otherwise required by the performance monitoring regime pursuant to OPE TSI, as referred to in Appendix A, a new ‘TrainRunningForecastMessage’ shall be sent."] },
    { target := .point [2, 6, 4], part := "(4)", kind := .requirement,
      sources := [
        q "Annex, point 2.6.4(4)"
          "‘TrainRunningForecastMessage’ shall make it possible to gauge, ex post, the accuracy of the estimate made by means of this forecast and shall include its expected accuracy in accordance with the methodology set out in Appendix E."] },
    { target := .point [2, 6, 5], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 2.6.5(1)"
          "The ‘TrainDelayCauseMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [2, 6, 5], part := "(2)", kind := .obligation, bearers := [.infrastructureManager, .freightFacilityOperator],
      sources := [
        q "Annex, point 2.6.5(2)"
          "As soon as the cause of delay is known, including in the case of a first assumption, and where there is an update on the cause of delay, the infrastructure manager or the operator of rail freight service facilities shall send a ‘TrainDelay CauseMessage’ to provide information about deviations from scheduled times pursuant to OPE TSI, as referred to in Appendix A, whenever they occur for that train."] },
    { target := .point [2, 6, 6], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 2.6.6(1)"
          "The ‘TrainRunningInterruptionMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [2, 6, 6], part := "(2)", kind := .obligation, bearers := [.infrastructureManager, .freightFacilityOperator],
      sources := [
        q "Annex, point 2.6.6(2)"
          "To provide information about disruption to a rail transport service (‘service disruption’) due to an unplanned stop, and describing this disruption and its location pursuant to OPE TSI, as referred to in Appendix A, the infrastructure manager or operator of rail freight service facilities shall send the following messages:"] },
    { target := .point [2, 6, 6], part := "(2)(a)", kind := .obligation, bearers := [.infrastructureManager, .freightFacilityOperator],
      sources := [
        q "Annex, point 2.6.6(2)"
          "To provide information about disruption to a rail transport service (‘service disruption’) due to an unplanned stop, and describing this disruption and its location pursuant to OPE TSI, as referred to in Appendix A, the infrastructure manager or operator of rail freight service facilities shall send the following messages:",
        q "Annex, point 2.6.6(2)(a)"
          "where the length of the delay is not known: a ‘TrainRunningInterruptionMessage;"] },
    { target := .point [2, 6, 6], part := "(2)(b)(i)", kind := .obligation, bearers := [.infrastructureManager, .freightFacilityOperator],
      sources := [
        q "Annex, point 2.6.6(2)"
          "To provide information about disruption to a rail transport service (‘service disruption’) due to an unplanned stop, and describing this disruption and its location pursuant to OPE TSI, as referred to in Appendix A, the infrastructure manager or operator of rail freight service facilities shall send the following messages:",
        q "Annex, point 2.6.6(2)(b)(i)"
          "a ‘TrainRunningForecastMessage’ in accordance with point 2.6.4;"] },
    { target := .point [2, 6, 6], part := "(2)(b)(ii)", kind := .obligation, bearers := [.infrastructureManager, .freightFacilityOperator],
      sources := [
        q "Annex, point 2.6.6(2)"
          "To provide information about disruption to a rail transport service (‘service disruption’) due to an unplanned stop, and describing this disruption and its location pursuant to OPE TSI, as referred to in Appendix A, the infrastructure manager or operator of rail freight service facilities shall send the following messages:",
        q "Annex, point 2.6.6(2)(b)(ii)"
          "a ‘TrainDelayCauseMessage’ in accordance with point 2.6.5."] },
    { target := .point [2, 6, 6], part := "(3)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 2.6.6(3)"
          "To provide information about service disruption arising from the operation of a train, the railway undertaking responsible for that train shall send the messages referred to in point (2) (a) and (b) to the infrastructure manager or operator of rail freight service facilities responsible for the network where the service disruption occurred."] },
    { target := .point [2, 6, 6], part := "(3), second sentence", kind := .obligation, bearers := [.infrastructureManager, .freightFacilityOperator],
      sources := [
        q "Annex, point 2.6.6(3), second sentence"
          "Where relevant, the receiving infrastructure manager or operator of rail freight service facilities shall send updated information in accordance with point 2.6.1."] },
    { target := .point [2, 6, 7], part := "(1)", kind := .obligation, bearers := [.infrastructureManager, .freightFacilityOperator],
      sources := [
        q "Annex, point 2.6.7(1)"
          "In the event of modifications to a path beyond the threshold referred to in point 2.3.1(8), the infrastructure managers or operators of rail freight service facilities responsible for this path shall notify the railway undertakings concerned about the intended modifications of that path on their respective network."] },
    { target := .point [2, 6, 7], part := "(2)", kind := .rule,
      sources := [
        q "Annex, point 2.6.7(2)"
          "Without prejudice to point (3), aspects relating to the interoperability of data sharing in relation to the information referred to in point (1) are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B."] },
    { target := .point [2, 6, 7], part := "(3)", kind := .obligation, bearers := [.infrastructureManager],
      sources := [
        q "Annex, point 2.6.7(3)"
          "If the agreed continuation of a passenger rail transport service involves the rerouting via a different route, its partial cancellation, or the removal or addition of intermediate stops, the infrastructure manager responsible for that rail transport service shall send a ‘PathDetailsMessage’, as referred to in point 2.3.3, containing information relating to the path section modification in accordance with point 2.6.1."] },
    { target := .point [2, 7], kind := .obligation, bearers := [.infrastructureManager, .freightFacilityOperator],
      sources := [
        q "Annex, point 2.7"
          "To record data pertaining to the running of both passenger and freight trains pursuant to OPE TSI, as referred to in Appendix A, after train arrival at destination, each infrastructure manager and each operator of rail freight service facilities shall grant access to an historic record of the following data pursuant to Articles 4 and 5 via a common Union web user interface (‘web UI’), at the latest from 24 hours and for at least 12 months:",
        q "Annex, point 2.7"
          "each infrastructure manager and each operator of rail freight service facilities shall grant access to an historic record of the following data pursuant to Articles 4 and 5 via a common Union web user interface (‘web UI’), at the latest from 24 hours and for at least 12 months:"] },
    { target := .point [2, 8], kind := .obligation, bearers := [.infrastructureManager, .freightFacilityOperator, .railwayUndertaking],
      sources := [
        q "Annex, point 2.8"
          "Infrastructure managers, operators of rail freight service facilities and railway undertakings shall share data in accordance with Article 4 and the requirements laid down in Section 2 of this Annex with other telematics stakeholders responsible for managing connections with other modes of transport."] } ]

/-! ## Messages -/

/-- The subpoints of section 2 that specify messages, all by Appendix C, index [1]. -/
def specs2 : List Spec :=
  [ ⟨[2, 3, 2], "(1)", [.pathRequest], "1"⟩,
    ⟨[2, 3, 3], "(1)", [.pathDetails], "1"⟩,
    ⟨[2, 3, 4], "(1)", [.pathConfirmed], "1"⟩,
    ⟨[2, 3, 5], "(1)", [.pathDetailsRefused], "1"⟩,
    ⟨[2, 3, 6], "(1)", [.pathCanceled], "1"⟩,
    ⟨[2, 3, 7], "(1)", [.pathNotAvailable], "1"⟩,
    ⟨[2, 3, 8], "(1)", [.receiptConfirmation], "1"⟩,
    ⟨[2, 5, 1], "(1)", [.trainComposition, .passengerTrainComposition], "1"⟩,
    ⟨[2, 5, 2], "(6)", [.trainReady], "1"⟩,
    ⟨[2, 6, 1], "(2)",
      [.trainRunningInformation, .trainRunningForecast, .trainDelayCause,
       .trainRunningInterruption], "1"⟩,
    ⟨[2, 6, 3], "(1)", [.trainRunningInformation], "1"⟩,
    ⟨[2, 6, 4], "(1)", [.trainRunningForecast], "1"⟩,
    ⟨[2, 6, 5], "(1)", [.trainDelayCause], "1"⟩,
    ⟨[2, 6, 6], "(1)", [.trainRunningInterruption], "1"⟩ ]

/-- Who sends which message to whom in section 2.  Point 2.3.4(4), second sentence ("the lead
    railway undertaking shall forward the confirmation to freight customers") is not an
    exchange: it names no message. -/
def exchanges2 : List Exchange :=
  [ { point := [2, 3, 2], part := "(2)", senders := [.applicant], messages := [.pathRequest],
      receivers := [.infrastructureManager] },
    { point := [2, 3, 3], part := "(2)", senders := [.infrastructureManager],
      messages := [.pathDetails], receivers := [.applicant], replyTo := some .pathRequest },
    { point := [2, 3, 4], part := "(2)", senders := [.applicant], messages := [.pathConfirmed],
      receivers := [.infrastructureManager], replyTo := some .pathDetails },
    { point := [2, 3, 4], part := "(3)", senders := [.infrastructureManager],
      messages := [.pathDetails], receivers := [.applicant], replyTo := some .pathConfirmed },
    { point := [2, 3, 4], part := "(4)", senders := [.applicant], messages := [.pathDetails],
      receivers := [.railwayUndertaking, .leadRailwayUndertaking] },
    { point := [2, 3, 5], part := "(2)", senders := [.applicant],
      messages := [.pathDetailsRefused], receivers := [.infrastructureManager],
      replyTo := some .pathDetails },
    { point := [2, 3, 6], part := "(2)", senders := [.applicant], messages := [.pathCanceled],
      receivers := [.infrastructureManager] },
    { point := [2, 3, 7], part := "(2)", senders := [.infrastructureManager],
      messages := [.pathNotAvailable], receivers := [.applicant] },
    { point := [2, 3, 7], part := "(3)", senders := [.infrastructureManager],
      messages := [.pathDetails], receivers := [.applicant] },
    { point := [2, 3, 7], part := "(3)(b)", senders := [.infrastructureManager],
      messages := [.pathNotAvailable], receivers := [.applicant] },
    { point := [2, 5, 1], part := "(2)", senders := [.railwayUndertaking],
      messages := [.trainComposition, .passengerTrainComposition],
      receivers := [.infrastructureManager] },
    { point := [2, 5, 1], part := "(3)", senders := [.freightRailwayUndertaking],
      messages := [.trainComposition], receivers := [.freightFacilityOperator] },
    { point := [2, 5, 1], part := "(9)", senders := [.railwayUndertaking],
      messages := [.trainComposition, .passengerTrainComposition] },
    { point := [2, 5, 1], part := "(10)", senders := [.railwayUndertaking],
      messages := [.trainComposition, .passengerTrainComposition] },
    { point := [2, 5, 2], part := "(7)", senders := [.railwayUndertaking],
      messages := [.trainReady], receivers := [.infrastructureManager] },
    { point := [2, 5, 3], part := "(1)", senders := [.railwayUndertaking],
      messages := [.trainReady], receivers := [.infrastructureManager] },
    { point := [2, 6, 1], part := "(3)(b)",
      senders := [.infrastructureManager, .freightFacilityOperator, .dataHolder],
      messages := [.trainRunningInformation, .trainRunningForecast, .trainDelayCause,
                   .trainRunningInterruption],
      receivers := [.railwayUndertaking] },
    { point := [2, 6, 1], part := "(3)(c)",
      senders := [.infrastructureManager, .freightFacilityOperator, .dataHolder],
      messages := [.trainRunningInformation, .trainRunningForecast, .trainDelayCause,
                   .trainRunningInterruption],
      receivers := [.infrastructureManager] },
    { point := [2, 6, 1], part := "(3)(d)",
      senders := [.infrastructureManager, .freightFacilityOperator, .dataHolder],
      messages := [.trainRunningInformation, .trainRunningForecast, .trainDelayCause,
                   .trainRunningInterruption],
      receivers := [.telematicsStakeholder] },
    { point := [2, 6, 3], part := "(2)",
      senders := [.infrastructureManager, .freightFacilityOperator],
      messages := [.trainRunningInformation] },
    { point := [2, 6, 4], part := "(2)",
      senders := [.infrastructureManager, .freightFacilityOperator],
      messages := [.trainRunningForecast] },
    { point := [2, 6, 5], part := "(2)",
      senders := [.infrastructureManager, .freightFacilityOperator],
      messages := [.trainDelayCause] },
    { point := [2, 6, 6], part := "(2)(a)",
      senders := [.infrastructureManager, .freightFacilityOperator],
      messages := [.trainRunningInterruption] },
    { point := [2, 6, 6], part := "(2)(b)(i)",
      senders := [.infrastructureManager, .freightFacilityOperator],
      messages := [.trainRunningForecast] },
    { point := [2, 6, 6], part := "(2)(b)(ii)",
      senders := [.infrastructureManager, .freightFacilityOperator],
      messages := [.trainDelayCause] },
    { point := [2, 6, 6], part := "(3)", senders := [.railwayUndertaking],
      messages := [.trainRunningInterruption, .trainRunningForecast, .trainDelayCause],
      receivers := [.infrastructureManager, .freightFacilityOperator], byReference := true },
    { point := [2, 6, 7], part := "(3)", senders := [.infrastructureManager],
      messages := [.pathDetails] } ]

/-- How the receipt of messages is acknowledged in section 2.  The messages of point 2.3.8(2)
    are those of the points it lists (2.3.2, 2.3.3, 2.3.5, 2.3.6 and 2.3.7), see
    `receipt_confirmation_points`. -/
def acks2 : List Ack :=
  [ ⟨[2, 3, 8], "(2)",
      [.pathRequest, .pathDetails, .pathDetailsRefused, .pathCanceled, .pathNotAvailable],
      some .receiptConfirmation, false⟩,
    ⟨[2, 3, 4], "(3)", [.pathConfirmed], some .pathDetails, false⟩,
    ⟨[2, 5, 1], "(17)", [.trainComposition, .passengerTrainComposition],
      some .receiptConfirmation, true⟩,
    ⟨[2, 5, 2], "(8)", [.trainReady], none, true⟩,
    ⟨[2, 5, 3], "(3)", [.trainReady], none, true⟩ ]

/-- The points point 2.3.8(2) lists. -/
def receiptConfirmationPoints : List PointNo :=
  [[2, 3, 2], [2, 3, 3], [2, 3, 5], [2, 3, 6], [2, 3, 7]]

/-- The messages a list of points specifies (by `specs2`). -/
def specifiedAt (pts : List PointNo) : List Message :=
  pts.flatMap fun pt => (specs2.filter (·.point == pt)).flatMap (·.messages)

/-- Point 2.3.8(2) names, through the points it lists, exactly the messages recorded as
    acknowledged by a 'ReceiptConfirmationMessage' there. -/
theorem receipt_confirmation_points :
    specifiedAt receiptConfirmationPoints =
      [.pathRequest, .pathDetails, .pathDetailsRefused, .pathCanceled, .pathNotAvailable] ∧
    (acks2.find? (·.point == [2, 3, 8])).map (·.of) =
      some (specifiedAt receiptConfirmationPoints) := by
  decide +kernel

/-- The messages of capacity allocation (points 2.3.2 to 2.3.7). -/
def pathMessages : List Message :=
  specifiedAt [[2, 3, 2], [2, 3, 3], [2, 3, 4], [2, 3, 5], [2, 3, 6], [2, 3, 7]]

/-- Every message of capacity allocation has its receipt acknowledged, unconditionally: all
    but one by a 'ReceiptConfirmationMessage' (point 2.3.8), the 'PathConfirmedMessage' by a
    'PathDetailsMessage' confirming the booking (point 2.3.4(3)), which is not among the
    messages point 2.3.8(2) lists for a 'ReceiptConfirmationMessage'.  No acknowledgement of
    an acknowledgement is required beyond that: the 'PathDetailsMessage' of point 2.3.4(3) is
    itself acknowledged under point 2.3.8, the 'ReceiptConfirmationMessage' by nothing. -/
theorem path_messages_acknowledged :
    pathMessages.all (fun m => acks2.any fun a => !a.conditional && a.of.contains m) = true ∧
    (acks2.filter (·.of.contains .pathConfirmed)).map (·.ackBy) = [some .pathDetails] ∧
    !(acks2.any (·.of.contains .receiptConfirmation)) = true := by
  decide +kernel

/-- Every reply goes back the way the message it answers came: the receivers of the answered
    message's exchange include the reply's senders, and the reply's receivers include its
    senders. -/
def repliesSwap (xs : List Exchange) : Bool :=
  xs.all fun e => e.replyTo.all fun m =>
    xs.any fun o => o.messages.contains m &&
      e.senders.all o.receivers.contains && e.receivers.all o.senders.contains

theorem replies_swap : repliesSwap exchanges2 = true := by decide +kernel

/-- Point 2.6.6(3) names the messages a railway undertaking sends by reference to point
    (2)(a) and (b): they are the messages of those items. -/
theorem disruption_messages_by_reference :
    ((exchanges2.find? fun e => e.point == [2, 6, 6] && e.part == "(3)").map (·.messages)) =
      some ((exchanges2.filter fun e => e.point == [2, 6, 6] &&
        (e.part == "(2)(a)" || e.part == "(2)(b)(i)" || e.part == "(2)(b)(ii)")).flatMap
          (·.messages)) := by
  decide +kernel

/-! ## Object identifiers (points 2.1.2 to 2.1.7) -/

/-- An object identifier: its label as printed, the point that defines it, the subpoint and
    party that specify it, and, where the point says so, the subpoint and parties that send
    it. -/
structure ObjectRule where
  label : String
  point : PointNo
  specifiedAt : String
  specifiedBy : Actor
  sentAt : Option String := none
  sentBy : Option Actor := none
  sentTo : Option Actor := none
  deriving Repr

def objects : List ObjectRule :=
  [ { label := "TR", point := [2, 1, 2], specifiedAt := "(2)",
      specifiedBy := .leadRailwayUndertaking },
    { label := "TrainID", point := [2, 1, 3], specifiedAt := "(1)",
      specifiedBy := .leadRailwayUndertaking, sentAt := some "(2)", sentBy := some .applicant,
      sentTo := some .infrastructureManager },
    { label := "PathRequestID", point := [2, 1, 4], specifiedAt := "(1)",
      specifiedBy := .leadRailwayUndertaking, sentAt := some "(2)", sentBy := some .applicant,
      sentTo := some .infrastructureManager },
    { label := "PA", point := [2, 1, 5], specifiedAt := "(1)",
      specifiedBy := .infrastructureManager, sentAt := some "(2)",
      sentBy := some .infrastructureManager, sentTo := some .applicant },
    { label := "RO", point := [2, 1, 6], specifiedAt := "(1)",
      specifiedBy := .leadRailwayUndertaking, sentAt := some "(2)", sentBy := some .applicant,
      sentTo := some .infrastructureManager },
    { label := "CR", point := [2, 1, 7], specifiedAt := "(1)", specifiedBy := .dataHolder } ]

/-- Who specifies and who sends each object is a bearer of the provision recorded for it. -/
theorem objects_bound :
    objects.all (fun o =>
      ((at? section2 o.point o.specifiedAt).map (·.bearers.contains o.specifiedBy)) == some true &&
      (o.sentAt.all fun pt => o.sentBy.all fun a =>
        (at? section2 o.point pt).map (·.bearers.contains a) == some true)) = true := by
  decide +kernel

/-- The objects follow one flow: what the infrastructure manager specifies (the path) it sends
    to the applicant; what the lead railway undertaking specifies the applicant sends to the
    infrastructure managers.  And point 2.1.2(1) "the objects referred to in points 2.1.3 to
    2.1.7" are the objects other than the reference train identifier. -/
theorem objects_flow :
    objects.all (fun o => o.sentTo.all fun r =>
      (o.specifiedBy == .infrastructureManager) == (r == .applicant)) = true ∧
    (objects.filter (·.label != "TR")).map (·.point) =
      (List.range' 3 5).map fun k => [2, 1, k] := by
  decide +kernel

/-! ## Time limits -/

def timings2 : List Timing :=
  [ ⟨[2, 5, 1], "(16), third sentence", "48 hours", 48, .hours, false, "after departure"⟩,
    ⟨[2, 6, 4], "(3)", "15 minutes", 15, .minutes, false, "freight trains"⟩,
    ⟨[2, 6, 4], "(3)", "5 minutes", 5, .minutes, false, "passenger trains"⟩,
    ⟨[2, 7], "", "24 hours", 24, .hours, false, "at the latest from"⟩,
    ⟨[2, 7], "", "12 months", 12, .months, false, "for at least"⟩ ]

end LeanTsiRailways.Specs.Tel.Annex
