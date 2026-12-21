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

echo "== Site"
python3 tools/build_site.py --data build/site-data.json --defects defects/defects.json --out public
