import LeanTsiRailways.Specs.Tel.Annex.Base

/-!
  # TEL TSI, Annex section 3: management of freight wagons and their load

  `LeanTsiRailways.Specs.Tel.Annex.Section3`: points 3 to 3.4 of the Annex to Implementing
  Regulation (EU) 2026/253, read in `sources/OJ_L_202600253_EN_TXT.pdf`, translated as
  section 2 is (`Specs.Tel.Annex.Section2`).

  On top of the provisions: the messages the section specifies (`specs3`), who sends them
  (`exchanges3`), the eleven event types of the 'WagonStatusMessage' and who reports each
  (`events`, points 3.2.1.3 to 3.2.1.13), and the statuses railway undertakings register in
  the WIMO databases (`statuses`, points 3.3.4.2 to 3.3.4.6).
-/

namespace LeanTsiRailways.Specs.Tel.Annex

open LeanTsiRailways.Core LeanTsiRailways.Register
open LeanTsiRailways.Specs.Tel.Articles (Actor Kind Provision)

/-- Points 3 to 3.4. -/
def section3 : List Provision := [
    { target := .point [3], kind := .rule,
      sources := [
        q "Annex, point 3"
          "The provisions of this Section lay down the requirements for interoperable data sharing required to carry out the processes referred to in Article 2(1), point (b)."] },
    { target := .point [3, 1, 1], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 3.1.1(1)"
          "The ‘ConsignmentNoteMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [3, 1, 1], part := "(2)", kind := .rule,
      sources := [
        q "Annex, point 3.1.1(2)"
          "A consignment note exchanged electronically by means of a ‘ConsignmentNoteMessage’ signed using means that comply with the requirements for qualified electronic seals in accordance with Regulation (EU) No 910/2014 of the European Parliament and of the Council (4) shall be considered as an electronic record of data, that is an electronic consignment note (‘eCN’), equivalent to a paper-based consignment note."] },
    { target := .point [3, 1, 1], part := "(3)(a)", kind := .obligation, bearers := [.leadRailwayUndertaking],
      sources := [
        q "Annex, point 3.1.1(3)"
          "The electronic consignment note shall be exchanged as follows:",
        q "Annex, point 3.1.1(3)(a)"
          "based on consignment information provided by the freight customer to the lead railway undertaking as single point of contact, the lead railway undertaking shall send a ‘ConsignmentNoteMessage’ to all railway undertakings involved in the rail transport service,"] },
    { target := .point [3, 1, 1], part := "(3)(b)", kind := .permission, bearers := [.leadRailwayUndertaking],
      sources := [
        q "Annex, point 3.1.1(3)"
          "The electronic consignment note shall be exchanged as follows:",
        q "Annex, point 3.1.1(3)(b)"
          "the lead railway undertaking may share the information contained in the ‘ConsignmentNoteMessage’ with the relevant telematics stakeholders pursuant to Article 4."] },
    { target := .point [3, 1, 1], part := "(4)", kind := .rule,
      sources := [
        q "Annex, point 3.1.1(4)"
          "An electronic consignment note sent pursuant to point (3) is considered sufficient for the recipients to be able to perform their parts of the contract of carriage until arrival at destination or interchange with the next stakeholder."] },
    { target := .point [3, 1, 1], part := "(5)", kind := .obligation, bearers := [.leadRailwayUndertaking],
      sources := [
        q "Annex, point 3.1.1(5)"
          "Where the lead railway undertaking sends data to the competent authorities pursuant to Article 4 of Regulation (EU) 2020/1056, it shall consistently reuse the data contained in the ‘ConsignmentNoteMessage’ referred to in this point, and where relevant in the ‘TrainCompositionMessage’ referred to in point 2.5.1."] },
    { target := .point [3, 1, 2], kind := .rule,
      sources := [
        q "Annex, point 3.1.2"
          "Aspects relating to the interoperability of data sharing and associated systems for the reservation, payment and invoicing of freight rail transport services, including services based on intermodal oriented timetable integrating buffer times and milestones in multi-modal freight terminals, are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B."] },
    { target := .point [3, 2], part := "(1)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.2(1)"
          "Railway undertakings involved in the same freight rail transport service operated as single wagonload transport shall mutually exchange information and individually ensure the monitoring of the location and status of the freight wagons, or set of freight wagons, for which they are responsible for the data relating to the movements of freight wagons and their load set out in points 3.2.1 to 3.2.3."] },
    { target := .point [3, 2], part := "(2)", kind := .obligation, bearers := [.leadRailwayUndertaking],
      sources := [
        q "Annex, point 3.2(2)"
          "The lead railway undertaking shall have an overview of the current location and status of the freight wagons or set of freight wagons, and their load, using the information provided by the railway undertakings involved in the same freight rail transport service operated as single wagonload transport."] },
    { target := .point [3, 2], part := "(3)", kind := .requirement,
      sources := [
        q "Annex, point 3.2(3)"
          "The current location and status of the load, intermodal loading units in particular, shall be monitored based on the location and status of the freight wagons onto which the load is positioned."] },
    { target := .point [3, 2], part := "(4)", kind := .permission, bearers := [.freightRailwayUndertaking],
      sources := [
        q "Annex, point 3.2(4)"
          "Freight railway undertakings may contribute to the development of common Union web UIs referred to in Article 14(6) and Article 21 for granting access to data relating to the movements of freight wagons and their load."] },
    { target := .point [3, 2], part := "(4), second sentence", kind := .requirement,
      sources := [
        q "Annex, point 3.2(4), second sentence"
          "Where a group of freight railway undertakings jointly provide for use such common Union web UIs, that application shall grant access to data relating to the movements of freight wagons and their load to relevant telematics stakeholders pursuant to Article 4 and for use of that data under the conditions of the Creative Commons BY-NC-SA 4.0 licence or any other equivalent or less restrictive open licence or any other equivalent or less restrictive"] },
    { target := .point [3, 2, 1, 1], part := "(1)", kind := .obligation, bearers := [.dataHolder],
      sources := [
        q "Annex, point 3.2.1.1(1)"
          "Where geo-localisation devices are fitted on freight wagons, the data holder of geo-localisation based positioning data shall grant access to that data to other telematics stakeholders using these freight wagons, or where relevant other telematics stakeholders, pursuant to Article 4."] },
    { target := .point [3, 2, 1, 1], part := "(2)", kind := .rule,
      sources := [
        q "Annex, point 3.2.1.1(2)"
          "Aspects relating to the interoperability of data sharing in relation to the geo-localisation-based positioning of freight wagons are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B to this Annex."] },
    { target := .point [3, 2, 1, 2], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 3.2.1.2(1)"
          "The ‘WagonStatusMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [3, 2, 1, 2], part := "(2)(a)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.2.1.2(2)"
          "For telematics stakeholders involved in a freight rail transport service operated as single wagonload transport to have continuous knowledge of the current location and status of freight wagons:",
        q "Annex, point 3.2.1.2(2)(a)"
          "the railway undertaking responsible for the movement of a freight wagon or set of freight wagons shall send a ‘WagonStatusMessage’ to the lead railway undertaking;"] },
    { target := .point [3, 2, 1, 2], part := "(2)(b)", kind := .obligation, bearers := [.leadRailwayUndertaking],
      sources := [
        q "Annex, point 3.2.1.2(2)"
          "For telematics stakeholders involved in a freight rail transport service operated as single wagonload transport to have continuous knowledge of the current location and status of freight wagons:",
        q "Annex, point 3.2.1.2(2)(b)"
          "the lead railway undertaking shall send a ‘WagonStatusMessage’, upon request, to other relevant telematics stakeholders pursuant to Article 4, in particular to the other railway undertakings involved in that freight rail transport service operated as single wagonload transport."] },
    { target := .point [3, 2, 1, 2], part := "(3)", kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [
        q "Annex, point 3.2.1.2(3)"
          "Where a telematics stakeholder sends a ‘WagonStatusMessage’, it shall specify to which event type that message relates to in accordance with points 3.2.1.3 to 3.2.1.13."] },
    { target := .point [3, 2, 1, 2], part := "(4)", kind := .requirement,
      sources := [
        q "Annex, point 3.2.1.2(4)"
          "Unless a common wagon and intermodal loading unit operation database in accordance with point 3.3.3 is available, or common Union web UIs referred in point 1.7.2 have been used, ‘WagonStatusMessage’ shall be exchanged bilaterally pursuant to Article 4 via a telematics application referred to in Article 14 and point 1.7."] },
    { target := .point [3, 2, 1, 2], part := "(5)", kind := .permission, bearers := [.telematicsStakeholder],
      sources := [
        q "Annex, point 3.2.1.2(5)"
          "To have continuous knowledge of the current location and status of freight wagons in a freight rail transport service not operated as single wagonload transport, telematics stakeholders involved in that transport service may voluntarily apply the requirements set out in points 3.2.1.2 to 3.2.1.13 based on contractual provisions."] },
    { target := .point [3, 2, 1, 3], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 3.2.1.3(1)"
          "The event type ‘Wagon Ready To Pull’ of the ‘WagonStatusMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [3, 2, 1, 3], part := "(2)", kind := .obligation, bearers := [.leadRailwayUndertaking],
      sources := [
        q "Annex, point 3.2.1.3(2)"
          "Where the loader or where relevant the filler of a freight wagon, both of which are defined in Article 3 of Directive (EU) 2016/798, have informed the lead railway undertaking that their load, if any, is ready for movement without prejudice to the role of the railway undertaking as referred to in the Article 4 of Directive (EU) 2016/798, and therefore that the freight wagon can be pulled or pushed from a specified loading or unloading location",
        q "Annex, point 3.2.1.3(2)"
          "the lead railway undertaking shall, without jeopardising the safety of the load in accordance with OPE TSI, as referred to in Appendix A to this Annex, send a ‘WagonStatusMessage’, with the event type ‘Wagon Ready To Pull’ in accordance with point 3.2.1.2 (2) of this Annex, to the outbound railway undertaking expected to pull or push that freight wagon from this location."] },
    { target := .point [3, 2, 1, 3], part := "(3)", kind := .obligation, bearers := [.freightFacilityOperator],
      sources := [
        q "Annex, point 3.2.1.3(3)"
          "In the case of intermodal transport, where an operator of rail freight service facilities is responsible for loading or unloading a set of freight wagons, it shall send to the lead railway undertaking a ‘TrainRunningInformationMessage’ referred to in point 2.6.1, subpoint (6), and in point 2.6.3, containing the location and status of the train, and confirming the train closure, that is to say that the loaded or unloaded set of freight wagons"] },
    { target := .point [3, 2, 1, 3], part := "(4)", kind := .rule,
      sources := [
        q "Annex, point 3.2.1.3(4)"
          "In other cases, aspects relating to the interoperability of data sharing in relation to the readiness of the load for movement between the loader or the filler of a freight wagon that is part of a single wagonload transport, one the one hand, and the lead railway undertaking, one the other hand, are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B to this Annex."] },
    { target := .point [3, 2, 1, 4], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 3.2.1.4(1)"
          "The event type ‘Wagon Pulled’ of the ‘WagonStatusMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [3, 2, 1, 4], part := "(2)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.2.1.4(2)"
          "Where a freight wagon has been pulled or pushed from a specified loading or unloading location, the outbound railway undertaking responsible for that freight wagon shall send a ‘WagonStatusMessage’ with the event type ‘Wagon Pulled’, in accordance with point 3.2.1.2 (2)."] },
    { target := .point [3, 2, 1, 5], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 3.2.1.5(1)"
          "The event type ‘Wagon Left Origin’ of the ‘WagonStatusMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [3, 2, 1, 5], part := "(2)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.2.1.5(2)"
          "Where a freight wagon has left with a train a rail freight service facility of origin, the outbound railway undertaking responsible for that train shall send a ‘WagonStatusMessage’ with the event type ‘Wagon Left Origin’, in accordance with point 3.2.1.2 (2)."] },
    { target := .point [3, 2, 1, 6], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 3.2.1.6(1)"
          "The event type ‘Wagon Arrival’ of the ‘WagonStatusMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [3, 2, 1, 6], part := "(2)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.2.1.6(2)"
          "Where a freight wagon arrived at a specified intermediate location with a train, the railway undertaking of arrival responsible for that train shall send a ‘WagonStatusMessage’ with the event type ‘Wagon Arrival’, in accordance with point 3.2.1.2 (2)."] },
    { target := .point [3, 2, 1, 7], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 3.2.1.7(1)"
          "The event type ‘Wagon Departure’ of the ‘WagonStatusMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [3, 2, 1, 7], part := "(2)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.2.1.7(2)"
          "Where a freight wagon left a specified intermediate location with a train, the outbound railway undertaking responsible for that train shall send a ‘WagonStatusMessage’ with the event type ‘Wagon Departure’, in accordance with point 3.2.1.2 (2)."] },
    { target := .point [3, 2, 1, 8], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 3.2.1.8(1)"
          "The event type ‘Wagon Handed Over’ of the ‘WagonStatusMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [3, 2, 1, 8], part := "(2)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.2.1.8(2)"
          "Where the responsibility for a freight wagon’s movement has changed between successive railway undertakings and where the freight wagon has been physically handed over by the railway undertaking of arrival to the next undertaking at a specified point of interchange, the railway undertaking of arrival shall send a ‘WagonStatusMessage’ with the event type ‘Wagon Handed Over’, in accordance with point 3.2.1.2 (2)."] },
    { target := .point [3, 2, 1, 9], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 3.2.1.9(1)"
          "The event type ‘Wagon Taken Over’ of the ‘WagonStatusMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [3, 2, 1, 9], part := "(2)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.2.1.9(2)"
          "Where the responsibility for a freight wagon’s movement has changed between successive undertakings and where the freight wagon has been physically taken over by the railway undertaking of departure from the previous railway undertaking at a specified point of interchange, the railway undertaking of departure shall send a ‘WagonStatusMessage’ with the event type ‘Wagon Taken Over’, in accordance with point 3.2.1.2(2)."] },
    { target := .point [3, 2, 1, 10], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 3.2.1.10(1)"
          "The event type ‘WagonJourneyIrregularity’ of the ‘WagonStatusMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [3, 2, 1, 10], part := "(2)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.2.1.10(2)"
          "Where an irregular event relating to the freight wagon or its load requires an action to be taken that may interrupt its transportation, the railway undertaking responsible for that freight wagon shall send a ‘WagonStatusMessage’ with the event type ‘WagonJourneyIrregularity’, in accordance with point 3.2.1.2 (2), to provide information on the event including further details about the nature of the irregularity and its consequences."] },
    { target := .point [3, 2, 1, 11], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 3.2.1.11(1)"
          "The event type ‘Wagon Journey Rectified’ of the ‘WagonStatusMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [3, 2, 1, 11], part := "(2)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.2.1.11(2)"
          "Where a freight wagon journey irregularity has been rectified, the railway undertaking responsible for that freight wagon shall send a ‘WagonStatusMessage’ with the event type ‘Wagon Journey Rectified’, in accordance with point 3.2.1.2 (2)."] },
    { target := .point [3, 2, 1, 12], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 3.2.1.12(1)"
          "The event type ‘Wagon Reached Destination’ of the ‘WagonStatusMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [3, 2, 1, 12], part := "(2)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.2.1.12(2)"
          "Where a freight wagon arrived with a train at a rail freight service facility of destination, the railway undertaking of arrival responsible for that train shall send a ‘WagonStatusMessage’ with the event type ‘Wagon Reached Destination’, in accordance with point 3.2.1.2(2)."] },
    { target := .point [3, 2, 1, 13], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 3.2.1.13(1)"
          "The event type ‘Wagon Delivered’ of the ‘WagonStatusMessage’ shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [3, 2, 1, 13], part := "(2)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.2.1.13(2)"
          "Where a freight wagon has been delivered to the loading or unloading location, the railway undertaking of arrival responsible for this freight wagon or set of freight wagons shall send a ‘WagonStatusMessage’ with the event type ‘Wagon Delivered’, in accordance with point 3.2.1.2 (2)."] },
    { target := .point [3, 2, 2], kind := .rule,
      sources := [
        q "Annex, point 3.2.2"
          "Aspects relating to the interoperability of data sharing in relation to the movement of intermodal loading units are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B to this Annex."] },
    { target := .point [3, 2, 3], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 3.2.3(1)"
          "The wagon forecast message (‘WagonETI_ETAMessage’) shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [3, 2, 3], part := "(2)(a)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.2.3(2)"
          "To provide other telematics stakeholders involved in a rail transport service operated as single wagonload transport with wagon forecast information, either confirming agreed timings or notifying any changes, each railway undertaking shall send, as part of the ‘WagonETI_ETAMessage’, the wagon forecast information at destination (‘ETA’) or the wagon forecast information at point of interchange (‘ETI’) to:",
        q "Annex, point 3.2.3(2)(a)"
          "the lead railway undertaking;"] },
    { target := .point [3, 2, 3], part := "(2)(b)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.2.3(2)"
          "To provide other telematics stakeholders involved in a rail transport service operated as single wagonload transport with wagon forecast information, either confirming agreed timings or notifying any changes, each railway undertaking shall send, as part of the ‘WagonETI_ETAMessage’, the wagon forecast information at destination (‘ETA’) or the wagon forecast information at point of interchange (‘ETI’) to:",
        q "Annex, point 3.2.3(2)(b)"
          "the next railway undertaking, if any, to which the freight wagon will be handed over at point of interchange."] },
    { target := .point [3, 2, 3], part := "(3)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.2.3(3)"
          "Each railway undertaking, shall monitor the physical transport of a load and, no later than the time of departure from the origin, or from the last point of interchange, shall calculate wagon forecast information relating to the following event types and reporting points:"] },
    { target := .point [3, 2, 3], part := "(4)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.2.3(4)"
          "Each railways undertaking shall calculate and update wagon forecast information based at least on the following information:"] },
    { target := .point [3, 2, 3], part := "(5)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.2.3(5)"
          "Where a railway undertaking shares or grants access to wagon forecast information, it shall ensure that the quality of this information is sufficient for the lead railway undertaking to assess its accuracy in accordance with point 1.5 and the ex post measurement methodology set out in Appendix E."] },
    { target := .point [3, 2, 3], part := "(6)", kind := .obligation, bearers := [.leadRailwayUndertaking],
      sources := [
        q "Annex, point 3.2.3(6)"
          "The lead railway undertaking shall compare the wagon forecast information (‘ETA’) based on ‘WagonETI_ETAMessage’ received from a railway undertaking with the timings agreed with the freight customers (‘ArrivalTimeAtLocation’), and inform the railway undertakings involved."] },
    { target := .point [3, 3, 1], part := "(1)", kind := .obligation, bearers := [.vehicleKeeper],
      sources := [
        q "Annex, point 3.3.1(1)"
          "To support train preparation in accordance with point 2.5 and freight wagon operation in accordance with point 3.2.1, each vehicle keeper shall ensure rolling stock reference data sharing through standardised and federated rolling stock reference databases as referred to in point 3.3.2."] },
    { target := .point [3, 3, 1], part := "(2)(a)", kind := .obligation, bearers := [.iluKeeper],
      sources := [
        q "Annex, point 3.3.1(2)"
          "To support the operation of intermodal transport in accordance with point 3.2.2:",
        q "Annex, point 3.3.1(2)(a)"
          "each keeper of intermodal loading units (‘ILUs’) shall ensure ILU reference data sharing through standardised and federated ILU reference databases as referred to in point 3.3.3;"] },
    { target := .point [3, 3, 1], part := "(2)(b)", kind := .permission, bearers := [.wagonKeeper, .iluKeeper],
      sources := [
        q "Annex, point 3.3.1(2)"
          "To support the operation of intermodal transport in accordance with point 3.2.2:",
        q "Annex, point 3.3.1(2)(b)"
          "each keeper of freight wagons and each keeper of ILUs may ensure data sharing of the operational status of their freight wagons and ILUs through the standardised and federated freight wagon and ILU operation databases, respectively, as referred to in point 3.3.4."] },
    { target := .point [3, 3, 1], part := "(3)", kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [
        q "Annex, point 3.3.1(3)"
          "Telematics stakeholders responsible for freight-specific reference data pursuant to points (1) and (2) shall manage their reference data in accordance with Articles 8(4) and 10 and grant access to them for use under the conditions of the Creative Commons BY-ND 4.0 licence or any other equivalent or less restrictive open licence."] },
    { target := .point [3, 3, 2], part := "(1)", kind := .obligation, bearers := [.vehicleKeeper],
      sources := [
        q "Annex, point 3.3.2(1)"
          "Under the coordination of the Agency, vehicle keepers shall cooperate to set up, manage and maintain standardised and federated rolling stock reference databases (‘RSRDs’) at Union level in accordance with the specifications referenced in Appendix C, index [103]."] },
    { target := .point [3, 3, 2], part := "(2)", kind := .obligation, bearers := [.vehicleKeeper],
      sources := [
        q "Annex, point 3.3.2(2)"
          "Vehicle keepers are responsible for populating and maintaining rolling stock reference data in an RSRD in accordance with the specifications referenced in Appendix C, index [103], and shall ensure data quality."] },
    { target := .point [3, 3, 2], part := "(3)", kind := .obligation, bearers := [.vehicleKeeper],
      sources := [
        q "Annex, point 3.3.2(3)"
          "For the purpose of point (1), vehicle keepers shall reuse in the RSRD any rolling stock reference data from the following registers:"] },
    { target := .point [3, 3, 2], part := "(4)", kind := .obligation, bearers := [.vehicleKeeper],
      sources := [
        q "Annex, point 3.3.2(4)"
          "To minimise the volume of data shared for operational purposes and to increase the efficiency of freight wagon operations referred to in point 3.3.1, vehicle keepers shall ensure that RSRDs make the rolling stock reference data easily and fairly accessible to telematics stakeholders pursuant to Article 4 and under the conditions of the Creative Commons BY-ND 4.0 licence or any other equivalent or less restrictive open licence."] },
    { target := .point [3, 3, 2], part := "(5)", kind := .requirement,
      sources := [
        q "Annex, point 3.3.2(5)"
          "Reference data shared in a RSRD shall be grouped as follows:"] },
    { target := .point [3, 3, 3], part := "(1)", kind := .obligation, bearers := [.iluKeeper],
      sources := [
        q "Annex, point 3.3.3(1)"
          "Under the coordination of the Agency, keepers of intermodal loading units (‘ILU keepers’) shall cooperate to set up, manage and maintain standardised and federated reference databases for intermodal loading units (ILUs) in accordance with points (3), (4) and (5) and the specifications referenced in Appendix C, indexes [103] and [1]."] },
    { target := .point [3, 3, 3], part := "(2)", kind := .obligation, bearers := [.iluKeeper],
      sources := [
        q "Annex, point 3.3.3(2)"
          "ILU keepers shall be responsible for populating and maintaining quality data in the databases referred to in point (1)."] },
    { target := .point [3, 3, 3], part := "(3)", kind := .requirement,
      sources := [
        q "Annex, point 3.3.3(3)"
          "Reference data shall be made public through the databases referred to in point (1) and shall include the following data:"] },
    { target := .point [3, 3, 3], part := "(4)", kind := .obligation, bearers := [.iluKeeper],
      sources := [
        q "Annex, point 3.3.3(4)"
          "To minimise the volume of data shared for operational purposes and to increase the efficiency of ILU movements referred to in point 3.2.2, ILU keepers shall ensure that the databases referred to in point (1) make the ILU reference data easily and fairly accessible to telematics stakeholders pursuant to Article 4 and under the conditions of the Creative Commons BY-ND 4.0 licence or any other equivalent or less restrictive open licence."] },
    { target := .point [3, 3, 3], part := "(5)", kind := .requirement,
      sources := [
        q "Annex, point 3.3.3(5)"
          "Reference data shared in accordance with point (3) shall be grouped as follows:"] },
    { target := .point [3, 3, 4, 1], part := "(1)", kind := .permission, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.3.4.1(1)"
          "To ensure the tracking of train movement in accordance with point 2.6 and of freight wagon and intermodal loading unit (ILU) movement in accordance with point 3.2 and associated communications between the lead railway undertaking and other railway undertakings involved, the railway undertaking may break the train movement data shared with infrastructure managers and operators of rail freight service facilities involved and the lead railway"] },
    { target := .point [3, 3, 4, 1], part := "(2)", kind := .requirement,
      sources := [
        q "Annex, point 3.3.4.1(2)"
          "Operational communications between the lead railway undertaking and other railway undertaking involved shall be based on reference data shared through:"] },
    { target := .point [3, 3, 4, 1], part := "(3)", kind := .requirement,
      sources := [
        q "Annex, point 3.3.4.1(3)"
          "Train traffic data shared in accordance with point 2.6 by railway undertakings shall also be based on, when available, the operational status data of freight wagons referred to in point 3.3.4."] },
    { target := .point [3, 3, 4, 1], part := "(4)", kind := .permission, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.3.4.1(4)"
          "To minimise the volume of data shared for operational purposes and for freight customer information and to increase the efficiency of the management of freight wagons and ILUs as referred to in point 3.2, each railway undertaking may cooperate to set up, manage, and maintain standardised and federated wagon and intermodal loading unit operational (‘WIMO’) reference databases in accordance with the specifications referenced in Appendix C, index",
        q "Annex, point 3.3.4.1(4)"
          "each railway undertaking may cooperate to set up, manage, and maintain standardised and federated wagon and intermodal loading unit operational (‘WIMO’) reference databases in accordance with the specifications referenced in Appendix C, index [102]."] },
    { target := .point [3, 3, 4, 1], part := "(5)", kind := .requirement,
      sources := [
        q "Annex, point 3.3.4.1(5)"
          "The WIMO databases shall make the operational status data of freight wagons and ILUs referred to in point 3.3.4 easily and fairly accessible to all telematics stakeholders pursuant to the Article 4(1), including vehicle keepers and fleet managers, and to the freight customers that are referred to in the contract of carriage."] },
    { target := .point [3, 3, 4, 1], part := "(6)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.3.4.1(6)"
          "Each railway undertaking shall be responsible for populating and maintaining quality data about freight wagon status in WIMO databases."] },
    { target := .point [3, 3, 4, 1], part := "(7)", kind := .requirement,
      sources := [
        q "Annex, point 3.3.4.1(7)"
          "The WIMO databases shall contain real-time data relating to the movement of a freight wagon or an ILU from departure until its final delivery at freight customer sidings."] },
    { target := .point [3, 3, 4, 1], part := "(8)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.3.4.1(8)"
          "Train traffic data, wagon running and forecast information, and information relating to the movement of ILUs, shall be shared through the WIMO databases by railway undertakings at the latest at the release time of the freight wagon or the ILU by the freight customer that is referred to in the contract of carriage."] },
    { target := .point [3, 3, 4, 2], kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.3.4.2"
          "The outbound railway undertaking shall register the status ‘loading of the freight wagon’ and grant access to it in the WIMO databases."] },
    { target := .point [3, 3, 4, 3], kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.3.4.3"
          "The outbound railway undertaking shall register the status ‘loaded freight wagon on journey’ and grant access to it in the WIMO databases upon departure from origin, in accordance with point 3.2.1.5, of a freight wagon that is loaded."] },
    { target := .point [3, 3, 4, 4], kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.3.4.4"
          "The outbound railway undertaking shall register the status ‘empty freight wagon on journey’ and grant access to it in the WIMO databases upon departure from origin, in accordance with point 3.2.1.5, of a freight wagon that is empty."] },
    { target := .point [3, 3, 4, 5], kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.3.4.5"
          "The railway undertaking of arrival at a rail freight service facility of destination (the ‘inbound railway undertaking’) shall register the status ‘unloading of the freight wagon’ and grant access to it in the WIMO databases."] },
    { target := .point [3, 3, 4, 6], kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 3.3.4.6"
          "The inbound railway undertaking shall register the status ‘empty freight wagon under fleet management control’ in the WIMO databases to reflect the availability of an empty freight wagon with specified characteristics."] },
    { target := .point [3, 4], kind := .obligation, bearers := [.infrastructureManager, .freightFacilityOperator, .railwayUndertaking],
      sources := [
        q "Annex, point 3.4"
          "Infrastructure managers, operators of rail freight service facilities and railway undertakings shall share data with other telematics stakeholders responsible for managing connections with other modes of transport in accordance with Article 4 and the requirements laid down in Section 3."] } ]

/-! ## Messages -/

def specs3 : List Spec :=
  [ ⟨[3, 1, 1], "(1)", [.consignmentNote], "1"⟩,
    ⟨[3, 2, 1, 2], "(1)", [.wagonStatus], "1"⟩,
    ⟨[3, 2, 3], "(1)", [.wagonEtiEta], "1"⟩ ]

/-! ## Wagon events (points 3.2.1.3 to 3.2.1.13) -/

/-- The railway undertaking that reports a wagon event or registers a status, as the points
    name it. -/
inductive WagonRole where
  | lead
  | outbound
  | arrival
  | departure
  | responsible
  | inbound
  deriving DecidableEq, Repr

/-- The words that name the role. -/
def WagonRole.words : WagonRole → String
  | .lead => "lead railway undertaking"
  | .outbound => "outbound railway undertaking"
  | .arrival => "railway undertaking of arrival"
  | .departure => "railway undertaking of departure"
  | .responsible => "railway undertaking responsible"
  | .inbound => "inbound railway undertaking"

/-- The party of the role. -/
def WagonRole.actor : WagonRole → Actor
  | .lead => .leadRailwayUndertaking
  | _ => .railwayUndertaking

/-- An event type of the 'WagonStatusMessage': the point, the name as printed in its subpoint
    (1), and the railway undertaking that reports it under its subpoint (2). -/
structure WagonEvent where
  point : PointNo
  name : String
  role : WagonRole
  deriving Repr

def events : List WagonEvent :=
  [ ⟨[3, 2, 1, 3], "Wagon Ready To Pull", .lead⟩,
    ⟨[3, 2, 1, 4], "Wagon Pulled", .outbound⟩,
    ⟨[3, 2, 1, 5], "Wagon Left Origin", .outbound⟩,
    ⟨[3, 2, 1, 6], "Wagon Arrival", .arrival⟩,
    ⟨[3, 2, 1, 7], "Wagon Departure", .outbound⟩,
    ⟨[3, 2, 1, 8], "Wagon Handed Over", .arrival⟩,
    ⟨[3, 2, 1, 9], "Wagon Taken Over", .departure⟩,
    ⟨[3, 2, 1, 10], "WagonJourneyIrregularity", .responsible⟩,
    ⟨[3, 2, 1, 11], "Wagon Journey Rectified", .responsible⟩,
    ⟨[3, 2, 1, 12], "Wagon Reached Destination", .arrival⟩,
    ⟨[3, 2, 1, 13], "Wagon Delivered", .arrival⟩ ]

/-- The events are those of points 3.2.1.3 to 3.2.1.13, the range point 3.2.1.2(3) names, one
    per point and in order; each point is in the layout of the act. -/
theorem events_fill_range :
    events.map (·.point) = (List.range' 3 11).map (fun k => [3, 2, 1, k]) ∧
    events.all (fun e => Text.text.resolves (.point e.point)) = true := by
  decide +kernel

/-- The reporting railway undertaking of each event is the bearer of the event's subpoint (2),
    and its subpoint (1) is a requirement (the specification). -/
theorem event_reporters_bound :
    events.all (fun e =>
      (at? section3 e.point "(2)").map (fun p => p.kind == .obligation && p.bearers == [e.role.actor])
        == some true &&
      (at? section3 e.point "(1)").map (·.kind) == some .requirement) = true := by
  decide +kernel

/-- A hand-over at a point of interchange is reported from both sides: 'Wagon Handed Over' by
    the railway undertaking of arrival, 'Wagon Taken Over' by the railway undertaking of
    departure, in consecutive points. -/
theorem interchange_reported_by_both :
    (events.find? (·.name == "Wagon Handed Over")).map (fun e => (e.point, e.role)) =
      some ([3, 2, 1, 8], .arrival) ∧
    (events.find? (·.name == "Wagon Taken Over")).map (fun e => (e.point, e.role)) =
      some ([3, 2, 1, 9], .departure) := by
  decide +kernel

/-- The events point 3.2.3(3) names for wagon forecast information, as printed there (in lower
    case), with the point it cites. -/
def forecastEvents : List (String × PointNo × Source) :=
  [ ("wagon handed over", [3, 2, 1, 8], q "Annex, point 3.2.3(3)(a)"
      "at the next point of interchange: ‘wagon handed over’ specified in point 3.2.1.8;"),
    ("wagon delivered", [3, 2, 1, 13], q "Annex, point 3.2.3(3)(b)"
      "at destination: ‘wagon delivered’ specified in point 3.2.1.13.") ]

/-- Each event point 3.2.3(3) cites is the event of that name (case and spaces ignored). -/
theorem forecast_events_cited :
    forecastEvents.all (fun f => (events.find? (·.point == f.2.1)).map (fun e => foldCase e.name)
      == some (foldCase f.1)) = true := by
  decide +kernel

/-- Who sends which message to whom in section 3.  Point 3.1.1(3)(b) (the lead railway
    undertaking "may share the information contained in the 'ConsignmentNoteMessage'") is not an
    exchange: it shares information, not the message. -/
def exchanges3 : List Exchange :=
  [ { point := [3, 1, 1], part := "(3)(a)", senders := [.leadRailwayUndertaking],
      messages := [.consignmentNote], receivers := [.railwayUndertaking] },
    { point := [3, 2, 1, 2], part := "(2)(a)", senders := [.railwayUndertaking],
      messages := [.wagonStatus], receivers := [.leadRailwayUndertaking] },
    { point := [3, 2, 1, 2], part := "(2)(b)", senders := [.leadRailwayUndertaking],
      messages := [.wagonStatus], receivers := [.telematicsStakeholder, .railwayUndertaking] },
    { point := [3, 2, 1, 3], part := "(2)", senders := [.leadRailwayUndertaking],
      messages := [.wagonStatus], receivers := [.railwayUndertaking] },
    { point := [3, 2, 1, 3], part := "(3)", senders := [.freightFacilityOperator],
      messages := [.trainRunningInformation], receivers := [.leadRailwayUndertaking] },
    { point := [3, 2, 3], part := "(2)(a)", senders := [.railwayUndertaking],
      messages := [.wagonEtiEta], receivers := [.leadRailwayUndertaking] },
    { point := [3, 2, 3], part := "(2)(b)", senders := [.railwayUndertaking],
      messages := [.wagonEtiEta], receivers := [.railwayUndertaking] } ] ++
  (events.filter (·.role != .lead)).map fun e =>
    { point := e.point, part := "(2)", senders := [.railwayUndertaking],
      messages := [.wagonStatus] }

/-! ## Statuses in the WIMO databases (points 3.3.4.2 to 3.3.4.6) -/

/-- A status: the point, the status as printed, who registers it, and the event point the
    point says it is registered upon, if any. -/
structure WimoStatus where
  point : PointNo
  status : String
  role : WagonRole
  upon : Option PointNo := none
  deriving Repr

def statuses : List WimoStatus :=
  [ ⟨[3, 3, 4, 2], "loading of the freight wagon", .outbound, none⟩,
    ⟨[3, 3, 4, 3], "loaded freight wagon on journey", .outbound, some [3, 2, 1, 5]⟩,
    ⟨[3, 3, 4, 4], "empty freight wagon on journey", .outbound, some [3, 2, 1, 5]⟩,
    ⟨[3, 3, 4, 5], "unloading of the freight wagon", .inbound, none⟩,
    ⟨[3, 3, 4, 6], "empty freight wagon under fleet management control", .inbound, none⟩ ]

/-- A status registered upon an event is registered by the railway undertaking that reports the
    event: both statuses registered "upon departure from origin, in accordance with point
    3.2.1.5" are registered by the outbound railway undertaking, which reports 'Wagon Left
    Origin' under point 3.2.1.5. -/
theorem statuses_follow_events :
    statuses.all (fun s => s.upon.all fun pt =>
      (events.find? (·.point == pt)).map (·.role) == some s.role) = true ∧
    statuses.all (fun s =>
      (at? section3 s.point "").map (·.bearers) == some [s.role.actor]) = true := by
  decide +kernel

end LeanTsiRailways.Specs.Tel.Annex
