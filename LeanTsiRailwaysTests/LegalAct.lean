import LeanTsiRailways.Core.LegalAct

/-! Tests of `LeanTsiRailways.Core.LegalAct`: citations, CELEX and ELI identifiers, dates. -/

namespace LeanTsiRailwaysTests.LegalAct

open LeanTsiRailways.Core

-- Citation style changes with the 2015 numbering.
example : (ActId.mk .regulation 2014 1305).shortCitation = "(EU) No 1305/2014" := by decide +kernel
example : (ActId.mk .regulation 2016 919).shortCitation = "(EU) 2016/919" := by decide +kernel
example : (ActId.mk .implementingRegulation 2026 253).citation =
    "Commission Implementing Regulation (EU) 2026/253" := by decide +kernel

-- CELEX numbers pad the act number to four digits.
example : (ActId.mk .implementingRegulation 2026 253).celex = "32026R0253" := by decide +kernel
example : (ActId.mk .regulation 2011 454).celex = "32011R0454" := by decide +kernel
example : (ActId.mk .implementingRegulation 2023 1695).celex = "32023R1695" := by decide +kernel
example : (ActId.mk .regulation 2014 1305).celex ≠ "32014R0130" := by decide +kernel

-- ELI type segment follows the form of the act.
example : (ActId.mk .regulation 2014 1305).eli = "http://data.europa.eu/eli/reg/2014/1305/oj" := by
  decide +kernel
example : (ActId.mk .implementingRegulation 2019 773).eli =
    "http://data.europa.eu/eli/reg_impl/2019/773/oj" := by decide +kernel

-- Dates.
example : (Date.mk 2026 2 6).title = "6 February 2026" := by decide +kernel
example : (Date.mk 2026 2 6).iso = "2026-02-06" := by decide +kernel
example : (Date.mk 2024 2 29).valid = true := by decide +kernel
example : (Date.mk 2026 2 29).valid = false := by decide +kernel
example : (Date.mk 1900 2 29).valid = false := by decide +kernel
example : (Date.mk 2000 2 29).valid = true := by decide +kernel
example : (Date.mk 2026 13 1).valid = false := by decide +kernel
example : (Date.mk 2026 4 31).valid = false := by decide +kernel

-- Days.
example : (Date.mk 2026 2 10).addDays 20 = ⟨2026, 3, 2⟩ := by decide +kernel
example : (Date.mk 2024 2 10).addDays 20 = ⟨2024, 3, 1⟩ := by decide +kernel
example : (Date.mk 2025 12 31).next = ⟨2026, 1, 1⟩ := by decide +kernel
example : (Date.mk 2025 12 31).before ⟨2026, 3, 2⟩ = true ∧
    (Date.mk 2026 3 2).before ⟨2026, 3, 2⟩ = false ∧
    (Date.mk 2026 3 2).onOrBefore ⟨2026, 3, 2⟩ = true := by decide +kernel
example : (Date.mk 2026 12 1).before ⟨2027, 1, 31⟩ = true := by decide +kernel

-- The third form of act.
example : (ActId.mk .parliamentCouncilRegulation 2026 1184).citation = "Regulation (EU) 2026/1184" ∧
    (ActId.mk .parliamentCouncilRegulation 2026 1184).celex = "32026R1184" ∧
    (ActId.mk .parliamentCouncilRegulation 2026 1184).eli = "http://data.europa.eu/eli/reg/2026/1184/oj" := by
  decide +kernel

-- Substring search.
example : occursIn "(TEL TSI)" "data sharing (TEL TSI) and" = true := by decide +kernel
example : occursIn "(TEL TSI)" "data sharing (TEL  TSI)" = false := by decide +kernel
example : occursIn "" "" = true := by decide +kernel
-- Characters outside ASCII: bytes match exactly where characters do.
example : occursIn "(‘TEL TSI’)" "transport (‘TEL TSI’) and" = true := by decide +kernel
example : occursIn "(‘TEL TSI’)" "transport (’TEL TSI’) and" = false := by decide +kernel
example : opensWith "Commission" "Commission Regulation" = true ∧
    opensWith "Regulation" "Commission Regulation" = false := by decide +kernel
example : occursIn "a" "" = false := by decide +kernel

end LeanTsiRailwaysTests.LegalAct
