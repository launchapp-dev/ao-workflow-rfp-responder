#!/usr/bin/env bash
# validate-output.sh — Validates the assembled RFP response before submission
# Run from the example root: bash scripts/validate-output.sh

set -euo pipefail

OUTPUT_FILE="output/rfp-response.md"
META_FILE="output/rfp-response-meta.json"
CHECKLIST_FILE="output/submission-checklist.json"

PASS=0
FAIL=0
WARNINGS=()
WARNINGS_JSON="[]"

check() {
  local description="$1"
  local result="$2"  # "pass" or "fail"
  local detail="${3:-}"

  if [ "$result" = "pass" ]; then
    echo "  [PASS] $description"
    PASS=$((PASS + 1))
  else
    echo "  [FAIL] $description${detail:+ — $detail}"
    FAIL=$((FAIL + 1))
  fi
}

warn() {
  local message="$1"
  echo "  [WARN] $message"
  WARNINGS+=("$message")
  WARNINGS_JSON=$(printf '%s\n' "${WARNINGS[@]}" | jq -R . | jq -s . 2>/dev/null || echo "[]")
}

mkdir -p output data

echo "=== RFP Response Validation ==="
echo ""

# 1. Output file existence
echo "--- File Checks ---"
if [ -f "$OUTPUT_FILE" ]; then
  check "Output file exists ($OUTPUT_FILE)" "pass"
else
  check "Output file exists ($OUTPUT_FILE)" "fail" "Run assemble-document phase first"
fi

if [ -f "$META_FILE" ]; then
  check "Metadata file exists ($META_FILE)" "pass"
else
  check "Metadata file exists ($META_FILE)" "fail" "Missing rfp-response-meta.json"
fi

# 2. Non-empty output
echo ""
echo "--- Content Checks ---"
if [ -f "$OUTPUT_FILE" ]; then
  WORD_COUNT=$(wc -w < "$OUTPUT_FILE")
  if [ "$WORD_COUNT" -gt 500 ]; then
    check "Output file is non-trivial (${WORD_COUNT} words)" "pass"
  else
    check "Output file has enough content" "fail" "Only ${WORD_COUNT} words — expected 500+"
  fi

  # 3. No placeholder text
  if grep -qiE '\[TODO\]|\[INSERT\]|\[TBD\]|\[PLACEHOLDER\]|\[PRICE\]|\[SIGNATORY NAME\]' "$OUTPUT_FILE" 2>/dev/null; then
    PLACEHOLDER_COUNT=$(grep -ciE '\[TODO\]|\[INSERT\]|\[TBD\]|\[PLACEHOLDER\]|\[PRICE\]|\[SIGNATORY NAME\]' "$OUTPUT_FILE" || true)
    check "No placeholder text remaining" "fail" "${PLACEHOLDER_COUNT} placeholder(s) found — search for [TODO], [INSERT], [TBD]"
  else
    check "No placeholder text remaining" "pass"
  fi

  # 4. Required sections present
  for section in "Executive Summary" "Table of Contents" "Compliance Matrix" "Pricing"; do
    if grep -qi "$section" "$OUTPUT_FILE" 2>/dev/null; then
      check "Required section present: $section" "pass"
    else
      check "Required section present: $section" "fail" "Section not found in output"
    fi
  done

  # 5. Compliance matrix check
  if grep -q "REQ-" "$OUTPUT_FILE" 2>/dev/null; then
    REQ_COUNT=$(grep -oE 'REQ-[0-9]+' "$OUTPUT_FILE" | sort -u | wc -l)
    check "Compliance matrix references requirements (${REQ_COUNT} unique IDs found)" "pass"
  else
    check "Compliance matrix references requirements" "fail" "No REQ-xxx IDs found in document"
  fi
fi

# 6. Metadata validation
echo ""
echo "--- Metadata Checks ---"
if [ -f "$META_FILE" ]; then
  if command -v jq &>/dev/null; then
    COVERAGE=$(jq -r '.coverage_percentage // 0' "$META_FILE" 2>/dev/null || echo "0")
    if [ "${COVERAGE%.*}" -ge 80 ] 2>/dev/null; then
      check "Requirements coverage >= 80% (${COVERAGE}%)" "pass"
    else
      check "Requirements coverage >= 80%" "fail" "Coverage: ${COVERAGE}% — review gaps"
    fi

    DEADLINE=$(jq -r '.submission_deadline // ""' "$META_FILE" 2>/dev/null || echo "")
    if [ -n "$DEADLINE" ]; then
      check "Submission deadline recorded ($DEADLINE)" "pass"
    else
      warn "Submission deadline not set in metadata"
    fi
  else
    warn "jq not installed — skipping JSON metadata validation"
  fi
fi

# 7. Intermediate data check
echo ""
echo "--- Intermediate Data Checks ---"
for f in "data/parsed-requirements.json" "data/capability-mapping.json" "data/compliance-report.json"; do
  if [ -f "$f" ]; then
    check "Intermediate file exists: $f" "pass"
  else
    warn "Intermediate file missing: $f (pipeline may not have run fully)"
  fi
done

# 8. Write checklist JSON
echo ""
echo "--- Writing Submission Checklist ---"
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
STATUS="pass"
if [ "$FAIL" -gt 0 ]; then STATUS="fail"; fi

cat > "$CHECKLIST_FILE" <<EOF
{
  "validated_at": "$TIMESTAMP",
  "status": "$STATUS",
  "checks_passed": $PASS,
  "checks_failed": $FAIL,
  "warnings": $WARNINGS_JSON,
  "manual_steps": [
    "Review and sign cover letter (update signatory name and title)",
    "Confirm all pricing figures with finance team before submission",
    "Convert output/rfp-response.md to PDF per RFP format requirement",
    "Submit via RFP portal before deadline (see rfp_response_meta.json for deadline)",
    "Save submission confirmation receipt"
  ]
}
EOF
echo "  Checklist written to $CHECKLIST_FILE"

# Summary
echo ""
echo "=== Summary ==="
echo "  Passed: $PASS"
echo "  Failed: $FAIL"
echo "  Warnings: ${#WARNINGS[@]}"
echo ""
if [ "$FAIL" -eq 0 ]; then
  echo "VALIDATION PASSED — response is ready for final review and submission."
  exit 0
else
  echo "VALIDATION FAILED — fix the issues above before submitting."
  exit 1
fi
