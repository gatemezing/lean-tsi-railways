#!/usr/bin/env bash
# Build and check everything, then build the web site into public/.
#   scripts/check.sh            all steps
#   REPO_URL=... scripts/check.sh   also link the site to the code repository
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build

echo "== Lean: library, tests, export tool"
lake build

echo "== Axiom audit"
lake env lean AuditAxioms.lean | tee build/audit.out
expected=$(grep -c '^#audit_axioms ' AuditAxioms.lean)
clean=$(grep -c ', 0 forbidden axiom uses$' build/audit.out || true)
if [ "$expected" != "$clean" ]; then
  echo "audit: $clean of $expected namespaces are free of forbidden axioms" >&2
  exit 1
fi

echo "== Python tests (extractor, site builder)"
python3 -m unittest discover -s tests

echo "== Export"
lake exe tsi-export > build/site-data.json

echo "== Sources: every quote against its file in sources/ (files not present are skipped)"
python3 tools/verify_sources.py --data build/site-data.json

tel_pdf=sources/OJ_L_202600253_EN_TXT.pdf
if [ -f "$tel_pdf" ]; then
  echo "== TEL TSI: the committed layout is what the extractor makes of the text now"
  python3 tools/oj_extract.py "$tel_pdf" --namespace LeanTsiRailways.Specs.Tel.Text \
    --title "TEL TSI (Implementing Regulation (EU) 2026/253)" --lean build/Tel-Text.lean 2>/dev/null
  diff -q build/Tel-Text.lean LeanTsiRailways/Specs/Tel/Text.lean
fi

ope_pdf=sources/CELEX_32023R1693_EN_TXT.pdf
if [ -f "$ope_pdf" ]; then
  echo "== OPE TSI amendment: the committed instructions are what the extractor makes of the text now"
  python3 tools/amendment_extract.py "$ope_pdf" --namespace LeanTsiRailways.Specs.Ope.Text \
    --title "OPE TSI amendment (Implementing Regulation (EU) 2023/1693)" --lean build/Ope-Text.lean 2>/dev/null
  diff -q build/Ope-Text.lean LeanTsiRailways/Specs/Ope/Text.lean
fi

rinf_pdf=sources/CELEX_02019R0777-20230928_EN_TXT.pdf
if [ -f "$rinf_pdf" ]; then
  echo "== RINF: the committed layout and tables are what the tools make of the text now"
  python3 tools/rinf_parameters.py "$rinf_pdf" --namespace LeanTsiRailways.Related.RinfParameters \
    --lean build/RinfParameters.lean 2>/dev/null
  diff -q build/RinfParameters.lean LeanTsiRailways/Related/RinfParameters.lean
  python3 tools/oj_extract.py "$rinf_pdf" --consolidated --omit-table "Table 1" \
    --namespace LeanTsiRailways.Related.Rinf.Text \
    --title "RINF Regulation (Implementing Regulation (EU) 2019/777, consolidated version of 28 September 2023)" \
    --lean build/Rinf-Text.lean 2>/dev/null
  diff -q build/Rinf-Text.lean LeanTsiRailways/Related/Rinf/Text.lean
fi

ccs_pdf=sources/OJ_L_202600693_EN_TXT.pdf
if [ -f "$ccs_pdf" ]; then
  echo "== CCS TSI amendment: the committed Annexes and tables are what the tools make of the text now"
  for annex in I II; do
    python3 tools/oj_extract.py "$ccs_pdf" --replaced-annex "$annex" \
      --namespace "LeanTsiRailways.Specs.Ccs.Annex$annex" \
      --title "CCS TSI, Annex $annex as Implementing Regulation (EU) 2026/693 puts it in place" \
      --lean "build/Ccs-Annex$annex.lean" 2>/dev/null
    diff -q "build/Ccs-Annex$annex.lean" "LeanTsiRailways/Specs/Ccs/Annex$annex.lean"
  done
  python3 tools/ccs_tables.py "$ccs_pdf" --namespace LeanTsiRailways.Specs.Ccs.Tables \
    --lean build/Ccs-Tables.lean 2>/dev/null
  diff -q build/Ccs-Tables.lean LeanTsiRailways/Specs/Ccs/Tables.lean
fi

echo "== Site"
python3 tools/build_site.py --data build/site-data.json --defects defects/defects.json --out public
