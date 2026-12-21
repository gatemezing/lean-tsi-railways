import LeanTsiRailways.Specs.Tel.Annex.Base

/-!
  # TEL TSI, Annex section 4: rail ticketing and passenger travel information

  `LeanTsiRailways.Specs.Tel.Annex.Section4`: points 4 to 4.9 of the Annex to Implementing
  Regulation (EU) 2026/253, read in `sources/OJ_L_202600253_EN_TXT.pdf`, translated as
  section 2 is (`Specs.Tel.Annex.Section2`).

  On top of the provisions: the messages of ticket control (`specs4`, `exchanges4`), the table
  of minimum connection times of point 4.2.2.1 and the rules of points 4.2.2.2 and 4.2.2.3 that
  choose which one applies (`table`, `withinRule`, `betweenRule`), the time limits for sharing
  and updating ticketing data (`timings4`), and the indexes of Appendix C the section cites
  (`indexCites4`).
-/

namespace LeanTsiRailways.Specs.Tel.Annex

open LeanTsiRailways.Core LeanTsiRailways.Register
open LeanTsiRailways.Specs.Tel.Articles (Actor Kind Provision)

/-- Points 4 to 4.9. -/
def section4 : List Provision := [
    { target := .point [4, 1], part := "(1)", kind := .rule,
      sources := [
        q "Annex, point 4.1(1)"
          "The provisions of Section 4 lay down the requirements for interoperable data sharing required to carry out the processes referred to in Article 2(1), point (c), for any passenger rail transport service operated in the Union."] },
    { target := .point [4, 1], part := "(2)", kind := .rule,
      sources := [
        q "Annex, point 4.1(2)"
          "Rights to access rail ticketing data are laid down in Articles 4 and 6."] },
    { target := .point [4, 1], part := "(3)", kind := .requirement,
      sources := [
        q "Annex, point 4.1(3)"
          "Rail ticketing data shall consist of the following:"] },
    { target := .point [4, 2, 1], kind := .rule,
      sources := [
        q "Annex, point 4.2.1"
          "The provisions of this point apply to all passenger rail transport services."] },
    { target := .point [4, 2, 1], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 4.2.1(1)"
          "Passenger timetable data shared pursuant to Article 6(1) shall comply with the specifications referenced in Appendix C, indexes [P.2] and [P.4]."] },
    { target := .point [4, 2, 1], part := "(2)", kind := .requirement,
      sources := [
        q "Annex, point 4.2.1(2)"
          "The passenger timetable data shall contain at least the following information:"] },
    { target := .point [4, 2, 1], part := "(3)", kind := .obligation, bearers := [.railwayUndertaking, .dataHolder],
      sources := [
        q "Annex, point 4.2.1(3)"
          "Each railway undertaking, or where relevant the data holder, shall grant access to all its passenger timetable data in accordance with Article 6(1) for use under the conditions of the Creative Commons BY-NC-ND 4.0 licence or any other equivalent or less restrictive open licence or any other equivalent or less restrictive access conditions mutually agreed upon by the involved stakeholders."] },
    { target := .point [4, 2, 1], part := "(4)", kind := .obligation, bearers := [.railwayUndertaking, .dataHolder],
      sources := [
        q "Annex, point 4.2.1(4)"
          "No later than one week after the final working timetable of a passenger rail transport service has been published by the infrastructure managers concerned, each railway undertaking concerned, or where relevant the data holder, shall grant access to the annual passenger timetable data of that service in accordance with Article 6(1)."] },
    { target := .point [4, 2, 1], part := "(5)", kind := .obligation, bearers := [.railwayUndertaking, .dataHolder],
      sources := [
        q "Annex, point 4.2.1(5)"
          "No later than three weeks before an update to the annual passenger timetable of a passenger rail transport service takes effect, each railway undertaking concerned, or where relevant the data holder, shall update the annual passenger timetable data in relation to that service in accordance with Article 6(1)."] },
    { target := .point [4, 2, 1], part := "(5), second sentence", kind := .requirement,
      sources := [
        q "Annex, point 4.2.1(5), second sentence"
          "The annual passenger timetable data of that service shall also be updated where it is impacted by the discontinuation of passenger rail transport services pursuant to Article 8 of Regulation (EU) 2021/782."] },
    { target := .point [4, 2, 1], part := "(5), third sentence", kind := .permission, bearers := [.railwayUndertaking, .dataHolder],
      sources := [
        q "Annex, point 4.2.1(5), third sentence"
          "A railway undertaking, or where relevant the data holder, may under exceptional circumstances apply emergency updates within shorter deadlines to its annual passenger timetable of a passenger rail transport service."] },
    { target := .point [4, 2, 1], part := "(6)", kind := .obligation, bearers := [.railwayUndertaking, .dataHolder],
      sources := [
        q "Annex, point 4.2.1(6)"
          "Each railway undertaking, or where relevant the data holder, shall grant access to passenger timetable data in accordance with Article 6(1) for at least 12 months after arrival of corresponding passenger rail transport service."] },
    { target := .point [4, 2, 1], part := "(7)", kind := .obligation, bearers := [.leadRailwayUndertaking],
      sources := [
        q "Annex, point 4.2.1(7)"
          "Where a direct passenger rail transport service, with or without intermediate station stops, is operated or intended to be operated by several railway undertakings, the lead railway undertaking designated pursuant to Article 13 shall coordinate with all other railway undertakings operating that service to aggregate passenger timetable data for all stops served by that service."] },
    { target := .point [4, 2, 1], part := "(7), second sentence", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 4.2.1(7), second sentence"
          "For each individual part of a passenger rail transport service operated by a single railway undertaking, this undertaking shall remain responsible for granting access pursuant to Article 6 to the data aggregated by the lead railway undertaking."] },
    { target := .point [4, 2, 1], part := "(8)", kind := .requirement,
      sources := [
        q "Annex, point 4.2.1(8)"
          "Passenger timetable data shared pursuant to Article 6(1) shall constitute:"] },
    { target := .point [4, 2, 2], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 4.2.2(1)"
          "Passenger timetable data of connection times shared pursuant to Article 6(2) shall comply with the specifications referenced in Appendix C, indexes [P.2] and [P.4]."] },
    { target := .point [4, 2, 2], part := "(2)", kind := .requirement,
      sources := [
        q "Annex, point 4.2.2(2)"
          "The passenger timetable data of connection times shall contain at least the following information:"] },
    { target := .point [4, 2, 2], part := "(3)", kind := .obligation, bearers := [.stationManager, .dataHolder],
      sources := [
        q "Annex, point 4.2.2(3)"
          "Each station manager, or where relevant the data holder, shall grant access to passenger timetable data of connection times in accordance with Article 6(2) for use under the conditions of the Creative Commons BY-NC-ND 4.0 licence or any other equivalent or less restrictive open licence or any other equivalent or less restrictive access conditions mutually agreed upon by the involved stakeholders."] },
    { target := .point [4, 2, 2], part := "(4)", kind := .obligation, bearers := [.stationManager, .infrastructureManager, .dataHolder],
      sources := [
        q "Annex, point 4.2.2(4)"
          "No later than one week after the final working timetable of a passenger rail transport service has been published by the infrastructure managers concerned, each station manager concerned, or where relevant the infrastructure manager or the data holder, shall grant access in accordance with Article 6(2) to the connection times that are applicable to that service for the upcoming annual passenger timetable."] },
    { target := .point [4, 2, 2], part := "(5)", kind := .obligation, bearers := [.stationManager, .infrastructureManager, .dataHolder],
      sources := [
        q "Annex, point 4.2.2(5)"
          "No later than three weeks before an update to the annual passenger timetable connection times takes effect, station managers, or where relevant infrastructure managers or data holders, responsible for those changes shall update the corresponding passenger timetable data in accordance with Article 6(2)."] },
    { target := .point [4, 2, 2], part := "(5), second sentence", kind := .permission, bearers := [.stationManager, .infrastructureManager, .dataHolder],
      sources := [
        q "Annex, point 4.2.2(5), second sentence"
          "A station manager, or where relevant an infrastructure manager or the data holder, may exceptionally apply emergency updates within shorter deadlines."] },
    { target := .point [4, 2, 2], part := "(6)", kind := .obligation, bearers := [.stationManager, .infrastructureManager, .dataHolder],
      sources := [
        q "Annex, point 4.2.2(6)"
          "Each station manager concerned, or where relevant the infrastructure manager or the data holder, shall grant access in accordance with Article 6(2) to data relating to its passenger timetable of connection times for at least 12 months after the end of validity of that data."] },
    { target := .point [4, 2, 2], part := "(7)", kind := .obligation, bearers := [.stationManager, .railwayUndertaking, .distributor, .retailer],
      sources := [
        q "Annex, point 4.2.2(7)"
          "Where a station manager, a railway undertaking, a distributor or a retailer combine or connect two or more passenger rail transport services, they shall use the connection times published in accordance with Article 6(2) and in accordance with points 4.2.2.2 and 4.2.2.3."] },
    { target := .point [4, 2, 2], part := "(8)", kind := .requirement,
      sources := [
        q "Annex, point 4.2.2(8)"
          "Passenger timetable data of connection times shared pursuant to Article 6(2) shall constitute a digital machine-readable format within the meaning of Article 4(1), point (b), of Commission Delegated Regulation (EU) 2017/1926 to grant access digitally to default transfer times at interchanges referred to in the point 1.1 (d), subpoints (i) and (ii) of the Annex to that Regulation as part of static travel data."] },
    { target := .point [4, 2, 2, 1], part := "(1)", kind := .obligation, bearers := [.stationManager],
      sources := [
        q "Annex, point 4.2.2.1(1)"
          "Stations managers shall establish in accordance with the following table the minimum connection times pursuant to Article 15 considering the public arrival time of the inbound passenger transport service and the public departure time of the outbound passenger transport service, including the additional time that may be required for the check-in of passengers, bicycles, or luggage:"] },
    { target := .point [4, 2, 2, 1], part := "(2)", kind := .requirement,
      sources := [
        q "Annex, point 4.2.2.1(2)"
          "For stations with a single platform that are not served by any scheduled passenger transport services other than rail, the minimum connection time in that station shall correspond to the duration of train stops in that station or be null."] },
    { target := .point [4, 2, 2, 2], part := "(a)", kind := .obligation, bearers := [.stationManager, .railwayUndertaking, .distributor, .retailer],
      sources := [
        q "Annex, point 4.2.2.2"
          "Connection times applicable within a single station shall be used as follows:",
        q "Annex, point 4.2.2.2(a)"
          "where a minimum connection time is established for a specific pair of outbound and inbound passenger transport services, it shall be applied by station managers, railway undertakings, distributors and retailers as the minimum connection time between those services;"] },
    { target := .point [4, 2, 2, 2], part := "(b)", kind := .obligation, bearers := [.stationManager, .railwayUndertaking, .distributor, .retailer],
      sources := [
        q "Annex, point 4.2.2.2"
          "Connection times applicable within a single station shall be used as follows:",
        q "Annex, point 4.2.2.2(b)"
          "where a minimum connection time is established between the outbound passenger transport services of a specific undertaking in relation to a specific type of service or brand name and the inbound passenger transport services of a specific undertaking in relation to a specific type of service or brand name, it shall be applied by station managers, railway undertakings, distributors and retailers as the minimum connection time between those"] },
    { target := .point [4, 2, 2, 2], part := "(c)", kind := .obligation, bearers := [.stationManager, .railwayUndertaking, .distributor, .retailer],
      sources := [
        q "Annex, point 4.2.2.2"
          "Connection times applicable within a single station shall be used as follows:",
        q "Annex, point 4.2.2.2(c)"
          "where a minimum connection time is established between the outbound passenger transport services of a specific type of service or brand name and the inbound passenger transport services of a specific type of service or brand name, regardless of the operating undertakings involved, it shall be applied by station managers, railway undertakings, distributors and retailers as the minimum connection time between those specific types of services;"] },
    { target := .point [4, 2, 2, 2], part := "(d)", kind := .obligation, bearers := [.stationManager, .railwayUndertaking, .distributor, .retailer],
      sources := [
        q "Annex, point 4.2.2.2"
          "Connection times applicable within a single station shall be used as follows:",
        q "Annex, point 4.2.2.2(d)"
          "where a minimum connection time is established between a specific outbound undertaking and a specific inbound undertaking, regardless of the type of service or brand name of the passenger transport services involved, it shall be applied by station managers, railway undertakings, distributors and retailers as the minimum connection time between the passenger transport services of those specific undertakings;"] },
    { target := .point [4, 2, 2, 2], part := "(e)", kind := .obligation, bearers := [.stationManager, .railwayUndertaking, .distributor, .retailer],
      sources := [
        q "Annex, point 4.2.2.2"
          "Connection times applicable within a single station shall be used as follows:",
        q "Annex, point 4.2.2.2(e)"
          "where none of the conditions set out in points (a) to (d) are met, the default minimum connection time specified for that station shall be applied by station managers, railway undertakings, distributors and retailers."] },
    { target := .point [4, 2, 2, 3], part := "(a)", kind := .obligation, bearers := [.stationManager, .railwayUndertaking, .distributor, .retailer],
      sources := [
        q "Annex, point 4.2.2.3"
          "Connection times applicable between two stations shall be used as follows:",
        q "Annex, point 4.2.2.3(a)"
          "where a minimum connection time is established between a specific outbound undertaking in relation to a specific type of passenger transport service or brand name and a specific inbound undertaking in relation to a specific type of passenger transport service or brand name, it shall be applied by station managers, railway undertakings, distributors and retailers as the minimum connection time between those specific services;"] },
    { target := .point [4, 2, 2, 3], part := "(b)", kind := .obligation, bearers := [.stationManager, .railwayUndertaking, .distributor, .retailer],
      sources := [
        q "Annex, point 4.2.2.3"
          "Connection times applicable between two stations shall be used as follows:",
        q "Annex, point 4.2.2.3(b)"
          "where a minimum connection time is established between the outbound passenger transport services of a specific type of service or brand name and the inbound passenger transport services of a specific type of service or brand name, regardless of the operating undertakings involved, it shall be applied by station managers, railway undertakings, distributors and retailers as the minimum connection time between those specific types of services;"] },
    { target := .point [4, 2, 2, 3], part := "(c)", kind := .obligation, bearers := [.stationManager, .railwayUndertaking, .distributor, .retailer],
      sources := [
        q "Annex, point 4.2.2.3"
          "Connection times applicable between two stations shall be used as follows:",
        q "Annex, point 4.2.2.3(c)"
          "where a minimum connection time is established between a specific outbound undertaking and a specific inbound undertaking, regardless of the type or brand name of the passenger transport services involved, it shall be applied by station managers, railway undertakings, distributors and retailers as minimum connection time between the passenger transport services of those specific undertakings;"] },
    { target := .point [4, 2, 2, 3], part := "(d)", kind := .obligation, bearers := [.stationManager, .railwayUndertaking, .distributor, .retailer],
      sources := [
        q "Annex, point 4.2.2.3"
          "Connection times applicable between two stations shall be used as follows:",
        q "Annex, point 4.2.2.3(d)"
          "where a default minimum connection time is established between two stations, it shall be applied by station managers, railway undertakings, distributors and retailers as the minimum connection time between those stations;"] },
    { target := .point [4, 2, 2, 3], part := "(e)", kind := .rule,
      sources := [
        q "Annex, point 4.2.2.3"
          "Connection times applicable between two stations shall be used as follows:",
        q "Annex, point 4.2.2.3(e)"
          "where none of the conditions set out in points (a) to (d) are met, no minimum connection time may be applied."] },
    { target := .point [4, 2, 2, 4], kind := .rule,
      sources := [
        q "Annex, point 4.2.2.4"
          "Aspects relating to the interoperability of the calculation of the following aspects are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B to this Annex:"] },
    { target := .point [4, 3, 1], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 4.3.1(1)"
          "Tariff data shared pursuant to Article 6(3) shall comply with the specifications referenced in Appendix C, indexes [P.3] and [B.16]."] },
    { target := .point [4, 3, 1], part := "(2)", kind := .rule,
      sources := [
        q "Annex, point 4.3.1(2)"
          "For direct access to and commercial use of tariff data pursuant to the second sentence of Article 6(3), and pending the future developments listed to in Article 23, points (c) and (e), the use of other data formats fully compatible and interoperable with the specifications referenced in Appendix C, indexes [P.7] may be agreed on contractual basis."] },
    { target := .point [4, 3, 1], part := "(3)", kind := .requirement,
      sources := [
        q "Annex, point 4.3.1(3)"
          "The tariff data shall contain passenger rail transport services, or part of such services, and at least the following information:"] },
    { target := .point [4, 3, 1], part := "(4)", kind := .obligation, bearers := [.railwayUndertaking, .dataHolder],
      sources := [
        q "Annex, point 4.3.1(4)"
          "Each railway undertaking, or where relevant the data holder, shall grant access to all its existing tariff data in accordance with Article 6(3) for use under the conditions of the Creative Commons BY-ND 4.0 licence or any other equivalent or less restrictive open licence or any other equivalent or less restrictive access conditions mutually agreed upon by the involved stakeholders."] },
    { target := .point [4, 3, 1], part := "(5)", kind := .obligation, bearers := [.railwayUndertaking, .dataHolder],
      sources := [
        q "Annex, point 4.3.1(5)"
          "No later than one week after the final working timetable of a passenger rail transport service has been published by the relevant infrastructure managers, each railway undertaking, or where relevant the data holder, shall grant access to all the existing tariff data for that service in accordance with Article 6(3) to ensure that the service can be purchased in advance, without prejudice to other tariffs for the same rail passenger transport"] },
    { target := .point [4, 3, 1], part := "(6)", kind := .obligation, bearers := [.railwayUndertaking, .dataHolder],
      sources := [
        q "Annex, point 4.3.1(6)"
          "At least six days before a tariff update for a passenger rail transport service takes effect, and without prejudice to other tariffs for the same service which would be made accessible in accordance with their respective sales conditions, the railway undertaking, or where relevant the data holder, that is responsible for those changes, shall grant access to corresponding data in accordance with Article 6(3).",
        q "Annex, point 4.3.1(6)"
          "the railway undertaking, or where relevant the data holder, that is responsible for those changes, shall grant access to corresponding data in accordance with Article 6(3)."] },
    { target := .point [4, 3, 1], part := "(7)", kind := .requirement,
      sources := [
        q "Annex, point 4.3.1(7)"
          "Tariff data shared pursuant to Article 6(3) shall constitute:"] },
    { target := .point [4, 3, 2], part := "(1)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 4.3.2(1)"
          "To implement the rules for ticket issuing and ticket inspection consistently between railway undertakings, distributors, issuers and ticket control organisations, each railway undertaking shall grant access to:"] },
    { target := .point [4, 3, 2], part := "(2)", kind := .obligation, bearers := [.railwayUndertaking, .dataHolder],
      sources := [
        q "Annex, point 4.3.2(2)"
          "Each railway undertaking, or where relevant the data holder, shall share the description of rules for ticket issuing and ticket inspection as structured data in a machine-readable format with any distributor or any issuer that is authorised to re-link to the availability of its products, as well as with ticket control organisations."] },
    { target := .point [4, 3, 2], part := "closing paragraph", kind := .rule,
      sources := [
        q "Annex, point 4.3.2, closing paragraph"
          "Aspects relating to the technical interoperability of corresponding data sharing are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B to this Annex."] },
    { target := .point [4, 3, 3], kind := .obligation, bearers := [.telematicsStakeholder],
      sources := [
        q "Annex, point 4.3.3"
          "Where a telematics stakeholder involved in journey planning as part of rail ticketing processes presents information resulting from journey planning based on data accessed under Articles 4 to 6 for rail products it is neither authorised to sell nor to distribute, it shall at least relink that information to the online sales channels referred to in point 4.2.1 (2) (u)."] },
    { target := .point [4, 4, 1], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 4.4.1(1)"
          "Data relating to the conditions of carriage shall contain the information listed in points 4.4.2 to 4.4.6."] },
    { target := .point [4, 4, 1], part := "(2)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 4.4.1(2)"
          "Each railway undertaking shall, for the passenger rail transport services it operates, grant access to data relating to the conditions of carriage pursuant to Article 6(1) for use under the conditions of the Creative Commons BY-NC-ND 4.0 licence or any other equivalent or less restrictive open licence or any other equivalent or less restrictive access conditions mutually agreed upon by the involved stakeholders."] },
    { target := .point [4, 4, 1], part := "(3)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 4.4.1(3)"
          "Each railway undertaking shall publish and display on its official website the conditions of carriage applicable to the passenger rail transport services it operates."] },
    { target := .point [4, 4, 1], part := "(4)", kind := .obligation, bearers := [.retailer],
      sources := [
        q "Annex, point 4.4.1(4)"
          "Where a retailer presents a passenger rail transport service, it shall display on its website and mobile applications the conditions of carriage based on data it has access to in accordance with point (2) or via a link to the publication of a relevant railway undertaking in accordance with point (3)."] },
    { target := .point [4, 4, 1], part := "(5)", kind := .requirement,
      sources := [
        q "Annex, point 4.4.1(5)"
          "Website and mobile applications used to display the conditions of carriage pursuant to points (4) and (5) shall be perceivable, operable, understandable and robust in accordance with the requirements for accessibility set out in the specifications referenced in Appendix C, index [P.6]."] },
    { target := .point [4, 4, 1], part := "(6)", kind := .requirement,
      sources := [
        q "Annex, point 4.4.1(6)"
          "The presentation of the conditions of carriage shall be displayed in a clearly identified manner and shall be accessible in accordance with Article 22 of Regulation (EU) 2021/782 and the specifications laid down in the Annex to Commission Regulation (EU) No 1300/2014 (7) (PRM TSI), as referred to in Appendix A to this Annex."] },
    { target := .point [4, 4, 1], part := "(7)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 4.4.1(7)"
          "At least six days before an update to the conditions of carriage of a passenger rail transport service takes effect, the railway undertakings responsible for those changes shall grant access to corresponding data pursuant to Article 6."] },
    { target := .point [4, 4, 1], part := "(7), second and third sentences", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 4.4.1(7), second and third sentences"
          "The railway undertakings shall list the points which have been changed compared to the previous version.",
        q "Annex, point 4.4.1(7), second and third sentences"
          "For each change, they shall maintain the access to the earlier version of the data for at least one year after it has ceased to apply."] },
    { target := .point [4, 4, 1], part := "(8)", kind := .requirement,
      sources := [
        q "Annex, point 4.4.1(8)"
          "Conditions of carriages shared pursuant to Article 6(1) shall constitute:"] },
    { target := .point [4, 4, 2], kind := .obligation, bearers := [.railwayUndertaking, .retailer],
      sources := [
        q "Annex, point 4.4.2"
          "Each railway undertaking, or where relevant the retailer, shall draw the attention of passengers to the following information relating to conditions for carriage of passengers:"] },
    { target := .point [4, 4, 3, 1], kind := .obligation, bearers := [.railwayUndertaking, .retailer],
      sources := [
        q "Annex, point 4.4.3.1"
          "Each railway undertaking, or where relevant the retailer, shall draw the attention of passengers to the following information relating to the accessibility of rolling stock:"] },
    { target := .point [4, 4, 3, 2], part := "(1)", kind := .obligation, bearers := [.railwayUndertaking, .retailer],
      sources := [
        q "Annex, point 4.4.3.2(1)"
          "Each railway undertaking, or where relevant the retailer, shall draw the attention of passengers to information relating to the accessibility of stations of departure and arrival based on the accessibility data referred to in point (2), where available."] },
    { target := .point [4, 4, 3, 2], part := "(2)", kind := .obligation, bearers := [.accessibilityEntity],
      sources := [
        q "Annex, point 4.4.3.2(2)"
          "The entity in charge of collecting, maintaining and exchanging accessibility data in accordance with Article 7a of the PRM TSI, shall collect, convert and transfer that data to the European railway stations accessibility database (‘ERSAD’) hosted by the Agency in accordance with the PRM TSI, as referred to in Appendix A to this Annex."] },
    { target := .point [4, 4, 3, 2], part := "(2), second sentence", kind := .requirement,
      sources := [
        q "Annex, point 4.4.3.2(2), second sentence"
          "That data shall be transferred in accordance with the format set out in the specifications referenced in Appendix C, index [B.15], of this Annex, and under the access conditions of the Creative Commons BY-NC-ND 4.0 licence or any other equivalent or less restrictive open licence or any other equivalent or less restrictive access conditions mutually agreed upon by the involved stakeholders."] },
    { target := .point [4, 4, 4], kind := .obligation, bearers := [.railwayUndertaking, .retailer],
      sources := [
        q "Annex, point 4.4.4"
          "Each railway undertaking, or where relevant the retailer, shall draw the attention of passengers to information relating to the conditions for the carriage of luggage, including for the transport of luggage where a service for luggage registration is offered."] },
    { target := .point [4, 4, 5], part := "(1)", kind := .obligation, bearers := [.railwayUndertaking, .retailer],
      sources := [
        q "Annex, point 4.4.5(1)"
          "Each railway undertaking, or where relevant the retailer, shall draw the attention of passengers to the following information relating to conditions for the carriage of bicycles where the carriage of bicycles is offered in accordance with Article 6 of Regulation (EU) 2021/782:"] },
    { target := .point [4, 4, 5], part := "(2)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 4.4.5(2)"
          "Each railway undertaking shall indicate if the carriage of bicycles is not offered."] },
    { target := .point [4, 4, 6], kind := .obligation, bearers := [.railwayUndertaking, .retailer],
      sources := [
        q "Annex, point 4.4.6"
          "Each railway undertaking, or where relevant the retailer, shall draw the attention of passengers to the following information relating to conditions for the carriage of cars where a service for the carriage of cars is offered:"] },
    { target := .point [4, 5, 1], part := "(1)", kind := .rule,
      sources := [
        q "Annex, point 4.5.1(1)"
          "Authorisation to provide a service for confirmed personalised arrangements, namely a reservation, such as transportation, accommodation or assistance, may upon request of the distributor be part of a single transaction combining both a transport contract and one or more specified types of assistance or specific types of accommodation."] },
    { target := .point [4, 5, 1], part := "(2)", kind := .rule,
      sources := [
        q "Annex, point 4.5.1(2)"
          "Alternatively, a reservation may concern, in addition to the transport contract, only the selling of a reservation for a specified type of assistance or of any type of passenger accommodation such as a seat, couchette, sleeping compartment, priority seat or wheelchair space."] },
    { target := .point [4, 5, 1], part := "(3)", kind := .requirement,
      sources := [
        q "Annex, point 4.5.1(3)"
          "The availability of a rail product shall refer to a rail product which can be purchased by a passenger at a given point in time for:"] },
    { target := .point [4, 5, 1], part := "(4)", kind := .requirement,
      sources := [
        q "Annex, point 4.5.1(4)"
          "Where a tariff or a product is subject to an availability check, but is either sold out or not applicable for purchase by a passenger at a given point in time for a specific train, information about corresponding services shall remain available and offered by the distributor or the retailer upon request."] },
    { target := .point [4, 5, 1], part := "(5)", kind := .obligation, bearers := [.distributor],
      sources := [
        q "Annex, point 4.5.1(5)"
          "A distributor shall be able to combine in a fair, transparent and non-discriminatory manner the rail products obtained from one or more railway undertakings or other distributors, independently of the railway undertakings involved."] },
    { target := .point [4, 5, 1], part := "(6)", kind := .obligation, bearers := [.retailer],
      sources := [
        q "Annex, point 4.5.1(6)"
          "A retailer shall be able to combine in a fair, transparent and non-discriminatory manner the rail products obtained from one or more distributors."] },
    { target := .point [4, 5, 1], part := "(7)", kind := .obligation, bearers := [.distributor, .retailer],
      sources := [
        q "Annex, point 4.5.1(7)"
          "Where a distributor or a retailer combines rail products, it shall instruct the issuers of the corresponding tickets to report, in accordance with point 4.6, to the railway undertakings that operate the transport services related to these tickets about the tickets’ combinations."] },
    { target := .point [4, 5, 1], part := "(8)", kind := .rule,
      sources := [
        q "Annex, point 4.5.1(8)"
          "Specifications relating to the combination of products by the distributor or the retailer, as well as corresponding communications between them, are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B to this Annex."] },
    { target := .point [4, 5, 1], part := "(9)", kind := .rule,
      sources := [
        q "Annex, point 4.5.1(9)"
          "Except for the specifications relating to the APIs to be used by distributors to check the availability of or reserve a rail product that are set out in point 4.5, the specifications relating to the APIs used to distribute and sell a rail product are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B to this Annex."] },
    { target := .point [4, 5, 2], part := "(1)", kind := .obligation, bearers := [.distributor],
      sources := [
        q "Annex, point 4.5.2(1)"
          "Any distributor shall ensure that its distribution system shares the requests from customers (retailers or clients) for availability or reservation of a specified rail product with the railway undertakings concerned through their attributing systems, in accordance with the specifications referenced in Appendix C, index [B.5] (8) and based on contractual provisions."] },
    { target := .point [4, 5, 2], part := "(2)", kind := .requirement,
      sources := [
        q "Annex, point 4.5.2(2)"
          "In accordance with Part III of Annex II to Regulation (EU) 2021/782, the different types of reservation requests shall be as follows:"] },
    { target := .point [4, 5, 2], part := "(3)", kind := .requirement,
      sources := [
        q "Annex, point 4.5.2(3)"
          "An availability request shared pursuant to paragraph (1) and Article 6(4) shall constitute an appropriate technical means within the meaning of Article 10(4) of Regulation (EU) 2021/782 to grant digital access to operations on reservation systems referred to in the Part III of Annex II to that Regulation and meeting corresponding obligations under Article 10(5) of that Regulation."] },
    { target := .point [4, 5, 3], part := "(1)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 4.5.3(1)"
          "Where a request for availability or reservation has been made by a distributor in accordance with point 4.5.2, the railway undertakings concerned shall ensure that their attributing systems share a response with the requesting distribution system of this distributor for the rail product it specified and in accordance with the specifications referenced in Appendix C, index [B.5] and based on contractual provisions."] },
    { target := .point [4, 5, 3], part := "(2)", kind := .rule,
      sources := [
        q "Annex, point 4.5.3(2)"
          "The different types of reservation responses are as follows:"] },
    { target := .point [4, 5, 4], part := "(1)", kind := .obligation, bearers := [.railwayUndertaking, .distributor],
      sources := [
        q "Annex, point 4.5.4(1)"
          "Each railway undertaking and each distributor shall ensure that their attributing system and their distribution system respectively allows to share data relating to the carriage and assistance of PRM in accordance with the specifications referenced in Appendix C, index [B.10]."] },
    { target := .point [4, 5, 4], part := "(2)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 4.5.4(2)"
          "Each railway undertaking shall ensure that its attributing system allows to issue a confirmation number for the reservation of PRM assistance for each departure and arrival of each passenger rail transport service reserved."] },
    { target := .point [4, 5, 5], kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 4.5.5"
          "At least for passenger rail transport services where a reservation for bicycle places is required in accordance with Article 6(1) of Regulation (EU) 2021/782, each railway undertaking shall ensure that its attributing system is able to handle a check for the availability of or a reservation of bicycle places in accordance with the specifications laid down in points 4.5.2 and 4.5.3 of this Annex."] },
    { target := .point [4, 5, 6], kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 4.5.6"
          "At least for passenger rail transport services offering the carriage of cars, each railway undertaking shall ensure that its attributing system is able to handle a check for the availability of or a reservation for the carriage of cars in accordance with the specifications laid down in points 4.5.2 and 4.5.3."] },
    { target := .point [4, 6], kind := .rule,
      sources := [
        q "Annex, point 4.6"
          "The issuer is responsible to issue tickets in accordance with points 4.6.1, 4.6.2 and 4.6.3, including for the reporting of tickets it issued for a passenger transport service to the railway undertakings operating this transport service."] },
    { target := .point [4, 6, 1], part := "(1)", kind := .obligation, bearers := [.issuer],
      sources := [
        q "Annex, point 4.6.1(1)"
          "Each issuer of a ticket or a reservation for a passenger rail transport service shall generate the security data in accordance with the specification referenced in Appendix C, index [B.12], as soon as the distribution status and sales transaction data have been successfully sent to the distribution system of the distributor."] },
    { target := .point [4, 6, 1], part := "(2)", kind := .obligation, bearers := [.issuer],
      sources := [
        q "Annex, point 4.6.1(2)"
          "To ensure that the authenticity of the security elements can be checked by relevant ticket control organisations, the issuer shall create those security elements for electronic delivery using a public key infrastructure (PKI) in accordance with point 1.3(b)."] },
    { target := .point [4, 6, 2], part := "(1)", kind := .obligation, bearers := [.issuer],
      sources := [
        q "Annex, point 4.6.2(1)"
          "Each issuer shall produce a dossier reference in accordance with the specifications referenced in Appendix C, index [B.5], to report the tickets or reservations it issued to the railway undertakings concerned."] },
    { target := .point [4, 6, 2], part := "(2)", kind := .obligation, bearers := [.issuer],
      sources := [
        q "Annex, point 4.6.2(2)"
          "Each issuer shall perform the process set out in point (1) as soon as the distribution status and sales transaction data have been successfully sent to the distribution system of the distributor."] },
    { target := .point [4, 6, 3], part := "(1)", kind := .obligation, bearers := [.railwayUndertaking, .ticketControlOrganisation],
      sources := [
        q "Annex, point 4.6.3(1)"
          "Each railway undertaking and ticket control organisation shall at least accept tickets issued electronically in accordance with the specifications referenced in Appendix C, index [B.11], except in the following cases:"] },
    { target := .point [4, 6, 3], part := "(2)", kind := .obligation, bearers := [.issuer],
      sources := [
        q "Annex, point 4.6.3(2)"
          "Each issuer shall at least be able to use one of the types and formats of ticket, in accordance with the specifications referenced in Appendix C, index [B.11], to issue a ticket for the rail product purchased to the passenger."] },
    { target := .point [4, 6, 3], part := "(3)", kind := .requirement,
      sources := [
        q "Annex, point 4.6.3(3)"
          "The same types and formats of ticket shall be accepted by railway undertakings, both for sales performed by one of the railway undertakings involved (‘direct sales’) and for those performed by an independent issuer (‘indirect sales’)."] },
    { target := .point [4, 6, 4], kind := .obligation, bearers := [.ticketControlOrganisation],
      sources := [
        q "Annex, point 4.6.4"
          "Ticket control organisations that have received security certificates for issued tickets from the issuer shall share ticket control data and ticket state changes with ticket issuers in accordance with points 4.6.4.1 and 4.6.4.2."] },
    { target := .point [4, 6, 4, 1], part := "(1)", kind := .requirement,
      sources := [
        q "Annex, point 4.6.4.1(1)"
          "The messages to retrieve tickets online (‘RetrieveTicketRequest’; ‘RetrieveTrainTicketRequest’) and the ticket annotation message (‘AddAnnotationRequest’) shall be in accordance with the specifications referenced in Appendix C, index [B.14]."] },
    { target := .point [4, 6, 4, 1], part := "(2)", kind := .obligation, bearers := [.ticketControlOrganisation],
      sources := [
        q "Annex, point 4.6.4.1(2)"
          "A ticket control organisation shall send to the issuer of the ticket it controls a message to retrieve this ticket online (‘RetrieveTicketRequest’; ‘RetrieveTrainTicketRequest’)."] },
    { target := .point [4, 6, 4, 1], part := "(3)", kind := .obligation, bearers := [.ticketControlOrganisation],
      sources := [
        q "Annex, point 4.6.4.1(3)"
          "A ticket control organisation shall send a ticket annotation (‘AddAnnotationRequest’) to the issuer of the ticket it controls and to other ticket control organisations involved in the control of this ticket."] },
    { target := .point [4, 6, 4, 2], part := "(1)", kind := .obligation, bearers := [.distributor],
      sources := [
        q "Annex, point 4.6.4.2(1)"
          "The requesting distribution system of the distributor shall send reimbursement and compensation requests on behalf of passengers to the attributing system of the railway undertakings concerned in respect of the relevant ticket or through-ticket."] },
    { target := .point [4, 6, 4, 2], part := "(2)", kind := .requirement,
      sources := [
        q "Annex, point 4.6.4.2(2)"
          "The structure of passengers’ reimbursement or compensation requests shall comply with Commission Implementing Regulation (EU) 2024/949 (9)."] },
    { target := .point [4, 6, 4, 2], part := "(2), second sentence", kind := .rule,
      sources := [
        q "Annex, point 4.6.4.2(2), second sentence"
          "The corresponding specifications for interoperable data sharing between a distributor and railway undertaking concerned are identified as an ‘open point’ in accordance with Article 4(6) of Directive (EU) 2016/797 and are listed in Appendix B to this Annex."] },
    { target := .point [4, 7, 1, 1], part := "(1)", kind := .obligation, bearers := [.stationManager],
      sources := [
        q "Annex, point 4.7.1.1(1)"
          "Each station manager shall provide passengers in the station pursuant to Article 9(2) of Regulation (EU) 2021/782 with visual and spoken passenger travel information that is accessible in accordance with Article 22 of Regulation (EU) 2021/782 and the specifications laid down in the PRM TSI, as referred to in Appendix A of this Annex."] },
    { target := .point [4, 7, 1, 1], part := "(2)", kind := .obligation, bearers := [.stationManager, .infrastructureManager, .dataHolder],
      sources := [
        q "Annex, point 4.7.1.1(2)"
          "Each station manager, or where relevant the infrastructure manager or the data holder, shall integrate information they hold in relation to the station, including platforms and where relevant platform sections, where trains are intended to stop, in accordance with the specifications referenced in Appendix C, indexes [P.2] and [P.4], of this Annex with the following information in relation to the arrival and departure of trains:"] },
    { target := .point [4, 7, 1, 1], part := "(2)(b)", kind := .obligation, bearers := [.stationManager, .infrastructureManager, .dataHolder],
      sources := [
        q "Annex, point 4.7.1.1(2)"
          "Each station manager, or where relevant the infrastructure manager or the data holder, shall integrate information they hold in relation to the station, including platforms and where relevant platform sections, where trains are intended to stop, in accordance with the specifications referenced in Appendix C, indexes [P.2] and [P.4], of this Annex with the following information in relation to the arrival and departure of trains:",
        q "Annex, point 4.7.1.1(2)(b)"
          "train composition based on data contained in the messages received pursuant to point 2.5.1."] },
    { target := .point [4, 7, 1, 1], part := "(3)", kind := .obligation, bearers := [.stationManager, .infrastructureManager, .dataHolder],
      sources := [
        q "Annex, point 4.7.1.1(3)"
          "Each station manager, or where relevant the infrastructure manager or the data holder, shall grant access to the information integrated pursuant to point (2), to other telematics stakeholders in accordance with Article 4, and via national access points, for use under the conditions of the Creative Commons BY-ND 4.0 licence or any other equivalent or less restrictive open licence or any other equivalent or less restrictive access conditions"] },
    { target := .point [4, 7, 1, 1], part := "(4)", kind := .exception,
      sources := [
        q "Annex, point 4.7.1.1(4)"
          "The provisions of point (1) apply without prejudice to the provisions of the PRM TSI, as referred to in Appendix A of this Annex, to stations where information systems, namely voice announcement systems or dynamic visual devices as displays, are renewed, upgraded or newly installed."] },
    { target := .point [4, 7, 1, 1], part := "(5)", kind := .obligation, bearers := [.stationManager, .infrastructureManager, .dataHolder],
      sources := [
        q "Annex, point 4.7.1.1(5)"
          "Each station manager, or where relevant the infrastructure manager or the data holder, shall decide in accordance with Article 15, paragraphs (3) and (4), on the following points:"] },
    { target := .point [4, 7, 1, 2], kind := .obligation, bearers := [.stationManager],
      sources := [
        q "Annex, point 4.7.1.2"
          "Each station manager shall provide passengers in the station with at least the following train departure information:"] },
    { target := .point [4, 7, 1, 3], kind := .obligation, bearers := [.stationManager],
      sources := [
        q "Annex, point 4.7.1.3"
          "Each station manager shall provide passengers in the station with at least the following train arrival information:"] },
    { target := .point [4, 7, 1, 4], part := "(1)", kind := .obligation, bearers := [.infrastructureManager],
      sources := [
        q "Annex, point 4.7.1.4(1)"
          "Where a passenger rail transport service deviates from the working timetable, the infrastructure managers concerned shall provide station managers in due time with relevant traffic and travel information and deviations from the scheduled information as set out in point (3) and in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [4, 7, 1, 4], part := "(2)", kind := .obligation, bearers := [.stationManager],
      sources := [
        q "Annex, point 4.7.1.4(2)"
          "In the event of deviation from the scheduled information, each station manager shall provide passengers in the station with real-time running and forecast information."] },
    { target := .point [4, 7, 1, 4], part := "(3)", kind := .requirement,
      sources := [
        q "Annex, point 4.7.1.4(3)"
          "Deviations from the scheduled information shall include at least the following information based on train traffic data as set out in point 2.6:"] },
    { target := .point [4, 7, 2], part := "(1)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 4.7.2(1)"
          "Each railway undertaking shall provide passengers within the vehicle pursuant to Article 9(2) of Regulation (EU) 2021/782 with up-to-date customer information that is accessible in accordance with Article 22 of Regulation (EU) 2021/782 and the specifications laid down in the PRM TSI, as referred to in Appendix A of this Annex."] },
    { target := .point [4, 7, 2], part := "(2)", kind := .exception,
      sources := [
        q "Annex, point 4.7.2(2)"
          "The provisions of point (1) shall apply, without prejudice to the provisions of the PRM TSI, as referred to in Appendix A of this Annex, to new rolling stock and to renewed or upgraded rolling stock where information systems, namely voice announcement systems or displays, are renewed, upgraded or newly installed."] },
    { target := .point [4, 7, 2], part := "(3)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 4.7.2(3)"
          "Each railway undertaking shall provide passengers in the vehicle with at least the following information:"] },
    { target := .point [4, 7, 2], part := "(4)", kind := .obligation, bearers := [.railwayUndertaking],
      sources := [
        q "Annex, point 4.7.2(4)"
          "Each railway undertaking shall decide on:"] },
    { target := .point [4, 8], part := "(1)", kind := .obligation, bearers := [.agency],
      sources := [
        q "Annex, point 4.8(1)"
          "The Agency shall manage the following common code lists for rail ticketing as common reference data in accordance with Articles 8 and 9 and the specifications referenced in Appendix C, index [105] and grant access to them for use under the conditions of the EUPL 1.2 licence:"] },
    { target := .point [4, 8], part := "(2)", kind := .requirement,
      sources := [
        q "Annex, point 4.8(2)"
          "Common code lists for rail ticketing shall be in accordance with the specifications referenced in Appendix C, index [1]."] },
    { target := .point [4, 9], kind := .requirement,
      sources := [
        q "Annex, point 4.9"
          "For the purpose of data sharing by infrastructure managers, station managers and railway undertakings with other telematics stakeholders that are responsible for the management of connections between passenger rail transport services and other modes of passenger transport and of other modes of transport managed as part of or in replacement of passenger rail transport services, the requirements laid down in Section 4 of this Annex apply to data",
        q "Annex, point 4.9"
          "Such data shall be compliant only with the following specifications referenced in Appendix C:"] },
    { target := .point [4, 9], part := "(a)", kind := .rule,
      sources := [
        q "Annex, point 4.9"
          "For the purpose of data sharing by infrastructure managers, station managers and railway undertakings with other telematics stakeholders that are responsible for the management of connections between passenger rail transport services and other modes of passenger transport and of other modes of transport managed as part of or in replacement of passenger rail transport services, the requirements laid down in Section 4 of this Annex apply to data",
        q "Annex, point 4.9(a)"
          "for reference locations specified in point 1.2.2: index [P.1];"] },
    { target := .point [4, 9], part := "(b)", kind := .rule,
      sources := [
        q "Annex, point 4.9"
          "For the purpose of data sharing by infrastructure managers, station managers and railway undertakings with other telematics stakeholders that are responsible for the management of connections between passenger rail transport services and other modes of passenger transport and of other modes of transport managed as part of or in replacement of passenger rail transport services, the requirements laid down in Section 4 of this Annex apply to data",
        q "Annex, point 4.9(b)"
          "for passenger timetable data specified in point 4.2: indexes [P.2] and [P.4];"] },
    { target := .point [4, 9], part := "(c)", kind := .rule,
      sources := [
        q "Annex, point 4.9"
          "For the purpose of data sharing by infrastructure managers, station managers and railway undertakings with other telematics stakeholders that are responsible for the management of connections between passenger rail transport services and other modes of passenger transport and of other modes of transport managed as part of or in replacement of passenger rail transport services, the requirements laid down in Section 4 of this Annex apply to data",
        q "Annex, point 4.9(c)"
          "for tariff data specified in point 4.3: indexes [P.3] and [B.16];"] },
    { target := .point [4, 9], part := "(d)", kind := .rule,
      sources := [
        q "Annex, point 4.9"
          "For the purpose of data sharing by infrastructure managers, station managers and railway undertakings with other telematics stakeholders that are responsible for the management of connections between passenger rail transport services and other modes of passenger transport and of other modes of transport managed as part of or in replacement of passenger rail transport services, the requirements laid down in Section 4 of this Annex apply to data",
        q "Annex, point 4.9(d)"
          "for data relating to passenger travel information during the train journey, including dynamic travel and traffic data in accordance with Article 5 of Delegated Regulation (EU) 2017/1926: index [P.5] based on information contained in the messages referred to in point 2.6.1(1)."] } ]

/-! ## Messages of ticket control (point 4.6.4.1) -/

def specs4 : List Spec :=
  [ ⟨[4, 6, 4, 1], "(1)",
      [.retrieveTicketRequest, .retrieveTrainTicketRequest, .addAnnotationRequest], "B.14"⟩ ]

def exchanges4 : List Exchange :=
  [ { point := [4, 6, 4, 1], part := "(2)", senders := [.ticketControlOrganisation],
      messages := [.retrieveTicketRequest, .retrieveTrainTicketRequest],
      receivers := [.issuer] },
    { point := [4, 6, 4, 1], part := "(3)", senders := [.ticketControlOrganisation],
      messages := [.addAnnotationRequest],
      receivers := [.issuer, .ticketControlOrganisation] } ]

/-! ## Minimum connection times (points 4.2.2.1 to 4.2.2.3) -/

/-- What a minimum connection time is established for. -/
inductive Level where
  /-- A specific pair of outbound and inbound passenger transport services. -/
  | servicePair
  /-- A specific type of service operated by a specific undertaking. -/
  | undertakingAndType
  /-- A specific type of service, regardless of the undertaking. -/
  | type
  /-- A specific undertaking, regardless of the type of service. -/
  | undertaking
  /-- The default minimum connection time. -/
  | default
  deriving DecidableEq, Repr

/-- A row of the table of point 4.2.2.1(1): within one station or between two stations, what
    the time is established for, and whether it is mandatory ("Mandatory", or "Mandatory for
    stations belonging to the same meta station" between two stations).  The cells are quoted
    in `tableSources`; which group each row belongs to was read on a rendering of pages 58 and
    59 of the Official Journal, because the text runs the two groups together at the page
    break. -/
structure Row where
  between : Bool
  level : Level
  mandatory : Bool
  deriving Repr

def table : List Row :=
  [ ⟨false, .default, true⟩, ⟨false, .undertakingAndType, false⟩, ⟨false, .type, false⟩,
    ⟨false, .undertaking, false⟩,
    ⟨true, .default, true⟩, ⟨true, .undertakingAndType, false⟩, ⟨true, .type, false⟩,
    ⟨true, .undertaking, false⟩ ]

def tableSources : List Source :=
  [ q "Annex, point 4.2.2.1(1), table" "Default minimum connection time in a station.",
    q "Annex, point 4.2.2.1(1), table"
      "Minimum connection time for a specific type of passenger transport service operated by a specific undertaking.",
    q "Annex, point 4.2.2.1(1), table"
      "Minimum connection time for a specific type of passenger transport service, regardless of the undertaking operating that type of service.",
    q "Annex, point 4.2.2.1(1), table"
      "Minimum connection time for a specific undertaking, regardless of the type of passenger transport service.",
    q "Annex, point 4.2.2.1(1), table" "Default minimum connection time between two stations.",
    q "Annex, point 4.2.2.1(1), table" "Mandatory for stations belonging to the same meta station" ]

/-- Point 4.2.2.2, points (a) to (e): within one station, the first level at which a minimum
    connection time is established applies, the default last. -/
def withinRule : List Level := [.servicePair, .undertakingAndType, .type, .undertaking, .default]

/-- Point 4.2.2.3, points (a) to (d): between two stations, the same without the service pair;
    point (e): "where none of the conditions set out in points (a) to (d) are met, no minimum
    connection time may be applied". -/
def betweenRule : List Level := [.undertakingAndType, .type, .undertaking, .default]

/-- The level whose minimum connection time applies, given the levels at which one is
    established. -/
def applied (rule : List Level) (established : List Level) : Option Level :=
  rule.find? established.contains

/-- The items of points 4.2.2.2 and 4.2.2.3 that state the rules are provisions of those
    points: five obligations within one station, four obligations and a rule between two. -/
theorem rules_are_provisions :
    ["(a)", "(b)", "(c)", "(d)", "(e)"].map (fun x => (at? section4 [4, 2, 2, 2] x).map (·.kind))
      = List.replicate 5 (some .obligation) ∧
    ["(a)", "(b)", "(c)", "(d)", "(e)"].map (fun x => (at? section4 [4, 2, 2, 3] x).map (·.kind))
      = (List.replicate 4 (some .obligation)) ++ [some .rule] := by
  decide +kernel

/-- A rule whose last resort is the default time applies a time whenever the default one is
    established. -/
theorem applied_of_default (rule established : List Level) (hr : Level.default ∈ rule)
    (h : established.contains .default = true) : (applied rule established).isSome := by
  unfold applied
  rw [List.find?_isSome]
  exact ⟨.default, hr, h⟩

/-- Within one station a minimum connection time always applies, because the table makes the
    default one mandatory. -/
theorem within_station_always_applies (established : List Level)
    (h : established.contains .default = true) : (applied withinRule established).isSome :=
  applied_of_default _ _ (by decide) h

/-- Between two stations of the same meta station likewise; between other stations, where no
    time is established, none applies (point 4.2.2.3(e)). -/
theorem between_stations (established : List Level)
    (h : established.contains .default = true) :
    (applied betweenRule established).isSome ∧ applied betweenRule [] = none :=
  ⟨applied_of_default _ _ (by decide) h, by decide⟩

/-- Finding (TEL-9): the rule within one station starts with a level the table does not list.
    Point 4.2.2.2(a) applies a minimum connection time "established for a specific pair of
    outbound and inbound passenger transport services", but the table by which station
    managers "shall establish ... the minimum connection times" (point 4.2.2.1(1)) has no such
    row.  Every other level of either rule is a row of the table, and every row is a level of
    its rule. -/
theorem tel9_service_pair_not_in_table :
    withinRule.filter (fun l => !(table.any fun r => !r.between && r.level == l)) =
      [.servicePair] ∧
    betweenRule.filter (fun l => !(table.any fun r => r.between && r.level == l)) = [] ∧
    table.all (fun r => (if r.between then betweenRule else withinRule).contains r.level) =
      true := by
  decide +kernel

/-! ## Time limits -/

def timings4 : List Timing :=
  [ ⟨[4, 2, 1], "(4)", "one week", 1, .weeks, false, "final working timetable"⟩,
    ⟨[4, 2, 1], "(5)", "three weeks", 3, .weeks, true, "update to the annual passenger timetable"⟩,
    ⟨[4, 2, 1], "(6)", "12 months", 12, .months, false, "after arrival"⟩,
    ⟨[4, 2, 2], "(4)", "one week", 1, .weeks, false, "final working timetable"⟩,
    ⟨[4, 2, 2], "(5)", "three weeks", 3, .weeks, true, "update to the annual passenger timetable connection times"⟩,
    ⟨[4, 2, 2], "(6)", "12 months", 12, .months, false, "after the end of validity"⟩,
    ⟨[4, 3, 1], "(5)", "one week", 1, .weeks, false, "final working timetable"⟩,
    ⟨[4, 3, 1], "(6)", "six days", 6, .days, true, "tariff update"⟩,
    ⟨[4, 4, 1], "(7)", "six days", 6, .days, true, "update to the conditions of carriage"⟩,
    ⟨[4, 4, 1], "(7), second and third sentences", "one year", 1, .years, false, "ceased to apply"⟩ ]

/-- The length in days, for limits counted in days or weeks. -/
def Timing.days? (t : Timing) : Option Nat :=
  match t.unit with
  | .days => some t.amount
  | .weeks => some (7 * t.amount)
  | _ => none

/-- Timetable data, connection times and tariff data are all due one week after the final
    working timetable is published (points 4.2.1(4), 4.2.2(4), 4.3.1(5)).  Updates are
    announced three weeks ahead for timetables and connection times, six days ahead for
    tariffs and conditions of carriage. -/
theorem ticketing_time_limits :
    (timings4.filter (·.event == "final working timetable")).map (fun t => (t.point, t.days?)) =
      [([4, 2, 1], some 7), ([4, 2, 2], some 7), ([4, 3, 1], some 7)] ∧
    (timings4.filter (·.before)).map (fun t => (t.point, t.days?)) =
      [([4, 2, 1], some 21), ([4, 2, 2], some 21), ([4, 3, 1], some 6), ([4, 4, 1], some 6)] := by
  decide +kernel

/-- Of the ticketing data of point 4.1(3), only tariff data have no time for which access must
    be kept: timetable data for 12 months after arrival (point 4.2.1(6)), connection times for 12
    months after the end of validity (point 4.2.2(6)), the earlier version of conditions of
    carriage for one year (point 4.4.1(7)); point 4.3.1 sets only when tariff data are shared
    and updated.  An observation: the text does not say whether that is intended. -/
theorem tariff_data_kept_for_no_set_time :
    (timings4.filter fun t => !t.before && t.event != "final working timetable").map (·.point) =
      [[4, 2, 1], [4, 2, 2], [4, 4, 1]] := by
  decide +kernel

/-! ## Indexes of Appendix C -/

/-- The indexes of Appendix C the provision at the point and part cites. -/
def indexCites4 : List (PointNo × String × List String) :=
  [ ([4, 2, 1], "(1)", ["P.2", "P.4"]),
    ([4, 2, 2], "(1)", ["P.2", "P.4"]),
    ([4, 3, 1], "(1)", ["P.3", "B.16"]),
    ([4, 3, 1], "(2)", ["P.7"]),
    ([4, 4, 1], "(5)", ["P.6"]),
    ([4, 4, 3, 2], "(2), second sentence", ["B.15"]),
    ([4, 5, 2], "(1)", ["B.5"]),
    ([4, 5, 3], "(1)", ["B.5"]),
    ([4, 5, 4], "(1)", ["B.10"]),
    ([4, 6, 1], "(1)", ["B.12"]),
    ([4, 6, 2], "(1)", ["B.5"]),
    ([4, 6, 3], "(1)", ["B.11"]),
    ([4, 6, 3], "(2)", ["B.11"]),
    ([4, 6, 4, 1], "(1)", ["B.14"]),
    ([4, 7, 1, 1], "(2)", ["P.2", "P.4"]),
    ([4, 7, 1, 4], "(1)", ["1"]),
    ([4, 8], "(1)", ["105"]),
    ([4, 8], "(2)", ["1"]),
    ([4, 9], "(a)", ["P.1"]),
    ([4, 9], "(b)", ["P.2", "P.4"]),
    ([4, 9], "(c)", ["P.3", "B.16"]),
    ([4, 9], "(d)", ["P.5"]) ]

def indexesAt (pt : PointNo) (part : String) : Option (List String) :=
  (indexCites4.find? fun c => c.1 == pt && c.2.1 == part).map (·.2.2)

/-- Point 4.9 sends data shared with other modes of transport to the same indexes as the points
    it names: [P.2] and [P.4] for timetable data (point 4.2, and point 4.7.1.1(2) for station
    information), [P.3] and [B.16] for tariff data (point 4.3). -/
theorem point_4_9_agrees :
    indexesAt [4, 9] "(b)" = indexesAt [4, 2, 1] "(1)" ∧
    indexesAt [4, 9] "(b)" = indexesAt [4, 2, 2] "(1)" ∧
    indexesAt [4, 9] "(b)" = indexesAt [4, 7, 1, 1] "(2)" ∧
    indexesAt [4, 9] "(c)" = indexesAt [4, 3, 1] "(1)" := by
  decide +kernel

end LeanTsiRailways.Specs.Tel.Annex
