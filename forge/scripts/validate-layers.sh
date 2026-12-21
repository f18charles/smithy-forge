#!/usr/bin/env bash
# validate-layers.sh - Pre-commit hook to enforce layer boundaries
# Blocks cross-layer imports that violate hard gate rules

set -euo pipefail

# Load hard gate config
HARD_GATE_CONFIG="${HARD_GATE_CONFIG:-forge/hard-gate.yaml}"
if [[ ! -f "$HARD_GATE_CONFIG" ]]; then
  echo "SKIP: Hard gate config not found at $HARD_GATE_CONFIG"
  exit 0
fi

# Parse forbidden cross-layer rules
# Format: from_layer|to_layer|reason
FORBIDDEN_RULES=$(node -e '
  const fs = require("fs");
  const config = require("yaml").parse(fs.readFileSync(process.argv[1], "utf8"));
  config.forbidden?.forEach(rule => {
    const froms = Array.isArray(rule.from) ? rule.from : [rule.from];
    const tos = Array.isArray(rule.to) ? rule.to : [rule.to];
    froms.forEach(f => tos.forEach(t => console.log(`${f}|${t}|${rule.reason || "No reason"}")));
  });
' "$HARD_GATE_CONFIG" 2>/dev/null || echo "")

if [[ -z "$FORBIDDEN_RULES" ]]; then
  echo "SKIP: No forbidden rules found"
  exit 0
fi

# Check each changed file
VIOLATIONS=0
while IFS= read -r -d '' file; do
  # Determine layer
  case "$file" in
    src/shared/*)
      layer="shared"
      ;;
    src/modules/catalog/*)
      layer="catalog"
      ;;
    src/modules/orders/*)
      layer="orders"
      ;;
    src/modules/billing/*)
      layer="billing"
      ;;
    tests/*)
      layer="tests"
      ;;
    *)
      continue
      ;;
  esac

  # Check imports in the file
  if grep -qE '^\s*(import|require)\s+from\s+["\x27]' "$file" 2>/dev/null; then
    IMPORTS=$(grep -E '^\s*(import|require)\s+from\s+["\x27]' "$file" | sed 's/.*from\s*["\x27]\([^"\x27]*\).*/\1/')
    
    for IMPORT in $IMPORTS; do
      # Determine target layer
      case "$IMPORT" in
        src/shared/*|@shared/*)
          target="shared"
          ;;
        src/modules/catalog/*|@catalog/*)
          target="catalog"
          ;;
        src/modules/orders/*|@orders/*)
          target="orders"
          ;;
        src/modules/billing/*|@billing/*)
          target="billing"
          ;;
        *)
          continue
          ;;
      esac

      # Check if this import is forbidden
      while IFS='|' read -r FROM TO REASON; do
        [[ "$layer" == "$FROM" && "$target" == "$TO" ]] && {
          echo "HARD GATE VIOLATION: $file imports '$IMPORT'"
          echo "  From layer: $layer"
          echo "  To layer: $target"
          echo "  Reason: $REASON"
          VIOLATIONS=$((VIOLATIONS + 1))
        }
      done <<< "$FORBIDDEN_RULES"
    done
  fi
done < <(git diff --cached --name-only --diff-filter=ACM 2>/dev/null | grep -E '^(src/|tests/)' | while read -r f; do printf '%s\0' "$f"; done)

if [[ $VIOLATIONS -gt 0 ]]; then
  echo ""
  echo "HARD GATE FAILED: $VIOLATIONS forbidden cross-layer imports detected"
  exit 1
fi

echo "HARD GATE PASSED: No forbidden imports detected"
exit 0