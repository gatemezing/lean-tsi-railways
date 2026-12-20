import LeanTsiRailways.Export

/-! Tests of the JSON output of `LeanTsiRailways.Export`. -/

namespace LeanTsiRailwaysTests.Export

open LeanTsiRailways.Export

-- Control characters are escaped as four hexadecimal digits (RFC 8259, section 7).
example : escape (String.singleton (Char.ofNat 0x1f)) = "\\u001f" := by decide +kernel
example : escape (String.singleton (Char.ofNat 0x01)) = "\\u0001" := by decide +kernel
example : escape "a\"b\\c\n" = "a\\\"b\\\\c\\n" := by decide +kernel
example : hex4 255 = "00ff" := by decide +kernel

end LeanTsiRailwaysTests.Export
