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

echo "== Site"
lake exe tsi-export > build/site-data.json
python3 tools/build_site.py --data build/site-data.json --defects defects/defects.json --out public
