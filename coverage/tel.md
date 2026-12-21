# TEL TSI: Lean translation coverage

## Document

- Commission Implementing Regulation (EU) 2026/253 of 6 February 2026 on a technical
  specification relating to the telematics subsystem of the rail system in the European Union
  for interoperability of data sharing in rail transport (‘TEL TSI’) and repealing Regulations
  (EU) No 454/2011 (‘TAP TSI’) and (EU) No 1305/2014 (‘TAF TSI’).
- CELEX: `32026R0253`. ELI: http://data.europa.eu/eli/reg_impl/2026/253/oj
- Text used: the act as published, OJ L, 2026/253, 10.2.2026, kept as
  `sources/OJ_L_202600253_EN_TXT.pdf` (SHA-256 in `sources/SHA256SUMS`). Every fact below quotes
  the words read, and `tools/verify_sources.py` checks the quotes against the file.

Lean files: [`LeanTsiRailways/Specs/Tel.lean`](../LeanTsiRailways/Specs/Tel.lean) (identity,
dates, defects), [`LeanTsiRailways/Specs/Tel/Text.lean`](../LeanTsiRailways/Specs/Tel/Text.lean)
(layout, generated from the text),
[`LeanTsiRailways/Specs/Tel/Articles.lean`](../LeanTsiRailways/Specs/Tel/Articles.lean) (the
articles, provision by provision),
[`LeanTsiRailways/Specs/Tel/DataPresentation.lean`](../LeanTsiRailways/Specs/Tel/DataPresentation.lean)
(Annex, point 1.4: the ERA Ontology and the XSD model),
[`LeanTsiRailways/Specs/Tel/Annex.lean`](../LeanTsiRailways/Specs/Tel/Annex.lean) and
[`Annex/Section2.lean`](../LeanTsiRailways/Specs/Tel/Annex/Section2.lean),
[`Annex/Section3.lean`](../LeanTsiRailways/Specs/Tel/Annex/Section3.lean),
[`Annex/Section4.lean`](../LeanTsiRailways/Specs/Tel/Annex/Section4.lean) (Annex, sections 2 to 4,
provision by provision, with the messages, open points and other cross-checks), register entry in
[`LeanTsiRailways/Register.lean`](../LeanTsiRailways/Register.lean).

## Summary

54 rows: 46 full, 7 simplified, 0 parameter, 1 not yet. The identity, repeals, dates and layout of
the act are translated, and so are the articles, provision by provision: 126 provisions (84
obligations, 10 permissions, 9 requirements without a named bearer, 4 exceptions, 19 rules), each
with who it binds, the processes it names, the date from which it applies, its deadline, the
provisions it refers to and those it needs, and the words read. Sections 2 to 4 of the Annex are
translated the same way, in 339 provisions, with the messages they specify and who sends them to
whom, the wagon events, the minimum connection times, the time limits, the licences and the open
points, checked against Appendix B and against the articles; six defects were found (TEL-4 to
TEL-9). What each obligation requires in substance is given by the words read, not translated;
of section 1 of the Annex, points 1.2.1(2) and 1.4 are translated.

## Coverage table

| Part | Item | Lean declaration | Status | Note |
|---|---|---|---|---|
| Title | Number, form, date of adoption | `Register.tel`, `Specs.Tel.title_opens_with_citation`, `Register.all_quoted` | full | Title as cited in Annex IX of Regulation (EU) 2026/1184. |
| Title | The act is the ‘TEL TSI’; 454/2011 is the TAP TSI, 1305/2014 the TAF TSI | `Specs.Tel.title_names_tsis` | full | |
| Article 25(1) | Repeal of 454/2011 and 1305/2014 | `Register.tel`, `Specs.Tel.repeals_as_titled`, `Register.taf_tap_replaced_by_tel` | full | Quoted from Article 25(1). |
| Header | Publication on 10 February 2026 | `Specs.Tel.published` | full | Page header "OJ L, 10.2.2026". |
| Article 27(1) | Entry into force on the twentieth day after publication: 2 March 2026 | `Specs.Tel.entryIntoForce`, `Specs.Tel.entry_into_force` | full | Computed with `Date.addDays`. |
| Article 27(2) | Articles 8(1)(a), (c), (d), 8(2), 9(2), 11(1), 12(1) apply from 2 September 2026 | `Specs.Tel.application`, `Specs.Tel.Articles.applicationByPart`, `Specs.Tel.Articles.application_by_part_agrees` | full | `Specs.Tel.application` reads the points of Article 8(1) as 8(1); `applicationByPart` keeps them, and agrees with it paragraph by paragraph. |
| Article 27(3) | Article 9(3) to (6) apply from 15 March 2026 | `Specs.Tel.application` | full | |
| Article 27(4) | Articles 8(1)(b), 9(1), 17(1), 18 apply from 2 March 2027 | `Specs.Tel.application`, `Specs.Tel.Articles.applicationByPart` | full | As for 27(2). |
| Article 27 | No provision applies before entry into force; the table covers every reference of Article 27 | `Specs.Tel.application_after_entry_into_force`, `Specs.Tel.application_covers_article27` | full | |
| Articles 9(7), 11(2), 16(2), 17(2), 20(4), 21(4), 23 | Dated obligations | `Specs.Tel.deadlines`, `Specs.Tel.dates_quoted`, `Specs.Tel.Articles.deadlines_agree` | full | Date, provision and words read for each; Article 17(2) sets two (2 September 2027 for infrastructure managers, 2 March 2028 for the others). |
| Article 11(1)-(2) | The template of 11(1) applies before the 11(2) deadline that uses it | `Specs.Tel.article11_template_before_deadline` | full | |
| Article 23(b) | Reference to Article 11(5) | `Specs.Tel.tel1_article23_refers_to_missing_paragraph` | full | Defect TEL-1: Article 11 has four paragraphs. |
| Annex 1.2.1(2) | Reservation of organisation codes until 31 December 2025 | `Specs.Tel.tel2_reservation_ended_before_adoption`, `Specs.Tel.deadlines_before_entry_into_force` | full | Defect TEL-2: the period ends before adoption. |
| Whole act | Layout: 27 articles and their paragraphs, 138 Annex points, 26 appendices and parts, 23 referenced documents, 164 table-of-contents entries, 718 cross-references | `Specs.Tel.Text.text` and its 10 theorems | full | Generated by `tools/oj_extract.py`; one dangling reference (TEL-1), no orphan, gap or duplicate, table of contents in agreement with the body. |
| Recital (41) | Reference to Article 4(1) of the RINF regulation 2019/777 | `Related.tsis_named` | full | |
| Article 1 | Subject matter | `Specs.Tel.Articles.chapter1` | full | A rule. |
| Article 2(1) | Scope: six processes, and the traffic each concerns | `Specs.Tel.Articles.Process`, `Specs.Tel.Articles.scope_quoted` | full | |
| Article 2(2)-(3) | Union rail system; third countries; alternative measures at the border | `Specs.Tel.Articles.chapter1` | full | 2(3) is an exception and a permission. |
| Article 3 | The 47 defined terms, by number | `Specs.Tel.Articles.definitions`, `Specs.Tel.Articles.definitions_numbered`, `Specs.Tel.Articles.defined_terms` | simplified | Terms only, not what they mean. Points 22, 25 and 46 give two terms or an abbreviation: the first is recorded. |
| Articles 1-27 | Every paragraph has a provision, and every provision is a paragraph of the act | `Specs.Tel.Articles.every_paragraph_translated` | full | 126 provisions; paragraphs with parties or dates of their own are split (Article 8(1) into its points, 17(2) into its points, second subparagraphs and sentences that bind someone else). |
| Articles 4-26 | Who each provision binds, its kind, the processes it names | `Specs.Tel.Articles.provisions`, `kindsQuoted`, `bearersAndProcessesNamed` | simplified | The bearers, the modal verb and the processes must occur in the words read (a `#guard` test, evaluated, not proved: see the note below). The action itself is the words read. |
| Articles 4-27 | The provisions each refers to, against the references found in the text | `Specs.Tel.Articles.refs_agree_with_layout`, `Specs.Tel.Articles.refs_resolve_but_tel1` | full | Article by article, the reading by hand and the extractor find the same references; the only one that resolves nowhere is Article 23's to Article 11(5) (TEL-1). |
| Articles 4-27 | Date from which each provision applies | `Specs.Tel.Articles.appliesFrom`, `Specs.Tel.Articles.application_unambiguous` | full | From Article 27; the entry into force otherwise. |
| Articles 9-23 | Every deadline falls on or after the date the provision applies; what a dated provision needs applies and meets its own deadline in time | `Specs.Tel.Articles.deadlines_after_application`, `Specs.Tel.Articles.uses_ready_in_time` | full | 11(2) needs 11(1) and 12(1); 17(2) needs 17(1); 20(4) needs 20(1); 21(4) needs 21(1)-(3); Article 23 needs 21(4). |
| Article 17(2) | Each party reports only on processes of its traffic | `Specs.Tel.Articles.traffic_consistent` | full | Holds for every provision: a party the term limits to freight or passengers gets no process of the other traffic. |
| Article 18(1)-(2) | The self-assessment web application applies before the deadlines of Article 16 | `Specs.Tel.Articles.self_assessment_tool_before_deadline` | full | |
| Articles 9(1), 9(3)-(6), 26 | Codes are requested and assigned from 15 March 2026, the web applications follow on 2 March 2027, Article 26 covers the time between | `Specs.Tel.Articles.article26_bridges_code_requests` | full | |
| Articles 14, 21 | Each group cooperates on the specification of the common application Article 14 gives it; 21(4) binds the three groups | `Specs.Tel.Articles.cooperation_matches_applications` | full | |
| Articles 4-26 | Parties bound whose term Article 3 does not define | `Specs.Tel.Articles.bearers_without_definition` | full | 14 parties, among them the infrastructure manager, the railway undertaking and the Agency. Where their meaning comes from is not checked. |
| Article 18(6) | "a telematic stakeholder" | `Specs.Tel.Articles.tel3_telematic_stakeholder` | full | Defect TEL-3 (minor): not the defined term. |
| Annex 1.4, Appendix C [1] and [105], Appendix D.1(1)(d) | The ERA Ontology must be compatible with, and include as a subset, the XSD data and message model ERA-TD-105; generating the XSD from the ontology is sufficient, not required | `Specs.Tel.DataPresentation` (`what_the_act_says`, `generated_complies`, `handwritten_complies`, `generation_not_required`, `change_can_break_fixed_xsd`, `additions_keep_fixed_xsd`, `xsd_mentions`) | simplified | The ontology and the XSD model are read as lists of named, defined elements; how OWL classes or XSD types map to them is not modelled. The act mentions XSD twice, counted in the file by `tools/verify_sources.py`. |
| Annex, sections 2-4 | Every point with words of its own has a provision, and every provision is a point of the act | `Specs.Tel.Annex.every_point_translated` | full | 339 provisions (137 in section 2, 81 in section 3, 121 in section 4); the 17 points that are headings only have sub-points. A subpoint is split where a lettered item or a later sentence adds a bearer or a kind. |
| Annex, sections 2-4 | Who each provision binds and its kind | `Specs.Tel.Annex.provisions`, `kindsQuoted`, `bearersNamed` | simplified | 178 obligations, 15 permissions, 95 requirements without a named bearer, 3 exceptions, 48 rules (descriptions, open points, effects). The bearers and the modal verb must occur in the words read (`#guard` tests). The words of each provision were cut from the point by a script, at the end of its first sentence or at 450 characters, and checked against the PDF; kind and bearers are read by hand. What each obligation requires is the words read. |
| Annex, sections 2-4 | A party limited to freight or passenger traffic is bound only in the section of that traffic | `Specs.Tel.Annex.traffic_consistent` | full | Section 3 concerns freight (point 3), section 4 passengers (point 4.1(1)). |
| Annex, sections 2-4 | Parties only the Annex binds: applicant, allocation body, vehicle keeper, keepers of ILUs and of freight wagons, distributor, retailer, issuer, ticket control organisation, the entity in charge of accessibility data | `Specs.Tel.Articles.Actor.onlyInAnnex`, `Specs.Tel.Annex.every_actor_acts`, `Specs.Tel.Articles.defined_terms` | full | Five of them are defined in Article 3 (points 32, 38, 40, 42, 46). |
| Annex 2.3, 2.5, 2.6, 3.1.1, 3.2.1, 3.2.3, 4.6.4.1 | The 20 messages: the subpoint that specifies each, by Appendix C index [1] or [B.14]; who sends which to whom (46 exchanges) | `Specs.Tel.Annex.specs`, `exchanges`, `specs_in_layout`, `exchanges_bound`, `messagesNamed` | simplified | Each exchange is an obligation or permission of its senders; its words name the messages and receivers; the index is the one the extractor finds at that point. A receiver the provision does not name is left empty (the wagon events of 3.2.1.4 to 3.2.1.13 send "in accordance with point 3.2.1.2 (2)"). What a message contains is not translated. |
| Annex 2.3.2-2.3.8 | Replies go back to the sender; the receipt of every message of capacity allocation is acknowledged | `Specs.Tel.Annex.replies_swap`, `path_messages_acknowledged`, `receipt_confirmation_points` | full | The 'PathConfirmedMessage' is acknowledged by a 'PathDetailsMessage' (2.3.4(3)), the others by a 'ReceiptConfirmationMessage' (2.3.8). |
| Annex 2.6.6(3) | The railway undertaking sends the messages of point (2)(a) and (b) | `Specs.Tel.Annex.disruption_messages_by_reference` | full | |
| Annex 2.1.2-2.1.7 | Object identifiers: who specifies and who sends each | `Specs.Tel.Annex.objects`, `objects_bound`, `objects_flow` | full | What the infrastructure manager specifies it sends to the applicant; what the lead railway undertaking specifies the applicant sends. |
| Annex, sections 2-3 | Places that name a message with the point that specifies it | `Specs.Tel.Annex.citations`, `citations_agree`, `citationsQuoted` | full | 17 citations. |
| Annex 3.2.1.3-3.2.1.13, 3.2.3(3), 3.3.4.2-3.3.4.6 | The 11 event types of the 'WagonStatusMessage' and who reports each; the WIMO statuses and who registers them | `Specs.Tel.Annex.events`, `events_fill_range`, `event_reporters_bound`, `interchange_reported_by_both`, `forecast_events_cited`, `statuses_follow_events` | full | |
| Annex 4.2.2.1-4.2.2.3 | Minimum connection times: the table, and the rules that choose the time applied | `Specs.Tel.Annex.table`, `withinRule`, `betweenRule`, `applied`, `within_station_always_applies`, `between_stations`, `rules_are_provisions` | simplified | The levels only, not the times. Which group (within one station, between two stations) each row of the table belongs to was read on a rendering of pages 58 and 59: the text runs the groups together at the page break. |
| Annex 4.2.2.2(a) | A minimum connection time for a pair of services | `Specs.Tel.Annex.tel9_service_pair_not_in_table` | full | Defect TEL-9 (minor): the table of 4.2.2.1 has no such row. |
| Annex 2.5.1(16), 2.6.4(3), 2.7, 4.2.1-4.4.1 | Time limits (hours, minutes, days, weeks, months, years) | `Specs.Tel.Annex.timings`, `ticketing_time_limits`, `tariff_data_kept_for_no_set_time` | full | Timetable data, connection times and tariffs are due one week after the final working timetable; tariff data are the only ticketing data with no time for which access must be kept (an observation). |
| Annex, sections 3-4 | Indexes of Appendix C cited | `Specs.Tel.Annex.indexCites`, `index_cites_in_layout`, `point_4_9_agrees` | full | Point 4.9 sends to the same indexes as points 4.2, 4.3 and 4.7.1.1(2). |
| Annex, sections 2-4 | Licences under which access is granted | `Specs.Tel.Annex.grants`, `station_information_licences` | simplified | 14 grants. The alternatives ("any other equivalent or less restrictive open licence", agreed access conditions) are not represented, nor what the licences permit. |
| Annex, sections 2-4, Appendix B | Open points: the 19 the text states and the 19 rows of Appendix B for those sections | `Specs.Tel.Annex.openPoints`, `open_points_are_rules`, `appendix_b_lists_the_open_points`, `tel4_appendix_b_subpoints` | full | Defect TEL-4 (minor): four rows print a subpoint that does not state the open point. |
| Articles 5, 6, 15 and the Annex | The Annex binds the parties of the article that refers to it | `Specs.Tel.Annex.annex_bearers_within_articles` | full | Eleven pairs; the only addition is "other data holders" in 2.6.1(3). |
| Annex 2.3.4(5) | "confirmed by the applicant in accordance with point (1)" | `Specs.Tel.Annex.tel5_confirmation_is_point_2` | full | Defect TEL-5 (minor): the applicant confirms under point (2). |
| Annex 4.4.1(5) | "pursuant to points (4) and (5)" | `Specs.Tel.Annex.tel6_point_4_4_1_5_cites_itself` | full | Defect TEL-6 (minor): the point refers to itself. |
| Annex 4.9(d) | "the messages referred to in point 2.6.1(1)" | `Specs.Tel.Annex.tel7_messages_are_in_point_2_6_1_2` | full | Defect TEL-7 (minor): the messages are listed in 2.6.1(2). |
| Annex 2.6.5(2), 2.6.6(2)(a) | Message names as printed | `Specs.Tel.Annex.tel8_message_names_misprinted`, `misprinted` | full | Defect TEL-8 (minor). |
| Annex 2.5.1(5), 4.7.1.1(2)-(3) | Train composition data and station managers | `Specs.Tel.Annex.composition_and_station_managers` | full | An observation, not a defect: no exchange sends a train composition message to a station manager. |
| Annex, other points | Section 1 (but 1.2.1(2) and 1.4), the appendices, the testing procedures | | not yet | |

## Notes on the layout

- Twelve body headings of the Annex are printed letter-spaced, and come out of the PDF with
  spaces inside words ("Wagon depar ture"). Where a heading equals its table-of-contents entry
  once spaces and case are ignored, the extractor uses the spacing of the table (listed under
  `respaced` in the JSON report).
- The tables of Appendix A cite points of other TSIs in a column "Reference in the OPE TSI"
  (or NOI, CCS...). The extractor drops that column, so "Appendix J" of the OPE TSI is not read
  as an appendix of this act.
- Ranges ("points 2.3.2 to 2.3.9", "Article 9(3) to (6)") are checked at their two ends only.

## Notes on the articles

- Parts of paragraphs that add no party, kind or date of their own are inside their paragraph's
  provision, whose words read are its opening words: the purposes of 4(2), the data of 5(1),
  the steps of 8(4), the codes of 9(3), the cases of 9(5), the tasks of 13(1), the connection
  times of 15(1), the functions of 18(3), the matters of 18(5), the tasks of 20(3) and 22, the
  objectives of 23, and 21(1)(b).
- Two checks scan all the words read (some 30 000 bytes): that each bearer, process and modal
  verb occurs in them, and that only Article 18(6) writes "telematic stakeholder". The kernel
  turns a string literal into bytes at about 5 ms a byte, so as theorems they would take many
  minutes; they are `#guard` tests, evaluated with compiled code, and the build fails if one is
  false. They are tests, not proofs.
- Read while translating, and not recorded as defects: "pursuant this Article" (9(8)), "referred
  in Article 5" (21(4)), "referred in accordance with Article 11(3)" (22(e)), "conduct on an
  impact assessment" (23), "the coordinated development corresponding applications" (24(3)),
  "In the case a justified alleged non-compliance" (18(6)), "as defined Article 3" (3(9)(i)),
  and a closing quotation mark without an opening one after "passenger and freight services"
  in the opening words of 3(9).

## Notes on the Annex, sections 2 to 4

- The words of each provision were cut from the text of its point by a script, not typed: the
  subpoint's first sentence, or the words after a start phrase given by hand for a later sentence
  or a long one, cut at 450 characters at a word. Each quote was matched against the text
  `tools/verify_sources.py` reads before it was written to the Lean file. The kind and the
  bearers of each provision are a reading by hand.
- The checks that scan the words read (about 90 000 bytes: modal verbs, bearers, message names,
  receivers, licences, time limits, citations, open points) are `#guard` tests, as for the
  articles. The checks on the structure (coverage, exchanges, replies, citations, Appendix B,
  bearers against the articles) are theorems.
- Read while translating, and not recorded as defects: "Stations managers" (4.2.2.1(1)), "Each
  railways undertaking" (3.2.3(4)), "one the one hand ... one the other hand" (3.2.1.3(4)), "for
  to the coordination" (2.4.1), "as referred in point 2.6.2 (b)" (2.1.6(4)(b)), "pursuant to
  Articles 4 and in accordance with point 3.2.1" (2.6.1(5)), "shall send a new ‘train composition
  message’ or communicates" (2.5.1(10)), "the recipient ... use" (2.5.1(17)), "the European
  vehicle number of the traction units that is part of that train" (2.5.1(16)), "tariff data
  shared specified" (4.1(3)(b)), "listed to in Article 23" and "indexes [P.7]" (4.3.1(2)),
  "Conditions of carriages" (4.4.1(8)).
- Point 2.5.2(8) acknowledges a 'TrainReadyMessage' received "pursuant to paragraph (4)", the case
  of a delay, while the message is sent under point (7); the reading that (8) covers only delays
  is possible, so it is not recorded as a defect.

## Next steps

1. Section 1 of the Annex and the appendices.
2. The parts of paragraphs listed above, where a reader needs them as provisions of their own.
