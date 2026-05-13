#!/usr/bin/env bash
# append-metrics.sh
# Appends run-meta.json content as a single line to ~/.claude/ideate/metrics.jsonl
# Called by the Stop hook after each /ideate run.

set -euo pipefail

IDEATE_DIR="$HOME/.claude/ideate"
METRICS_FILE="$IDEATE_DIR/metrics.jsonl"
TMP_RUNS="/tmp/expert-panel"

mkdir -p "$IDEATE_DIR"

# Find the most recent run directory
LATEST_RUN=$(ls -td "$TMP_RUNS"/*/ 2>/dev/null | head -n1 | xargs -I{} basename {} || echo "")
if [ -z "$LATEST_RUN" ]; then
  exit 0
fi

META_FILE="$TMP_RUNS/$LATEST_RUN/run-meta.json"
if [ ! -f "$META_FILE" ]; then
  exit 0
fi

# Skip if this run_id is already the last entry in metrics.jsonl.
# Without this, every Stop event re-appends the latest run-meta.json,
# even for sessions that never invoked /ideate.
if command -v jq >/dev/null 2>&1; then
  CURRENT_ID=$(jq -r '.run_id // empty' "$META_FILE")
  if [ -n "$CURRENT_ID" ] && [ -f "$METRICS_FILE" ]; then
    LAST_ID=$(tail -n1 "$METRICS_FILE" | jq -r '.run_id // empty' 2>/dev/null || echo "")
    if [ "$CURRENT_ID" = "$LAST_ID" ]; then
      exit 0
    fi
  fi
  jq -c '.' "$META_FILE" >> "$METRICS_FILE"
else
  # Fallback without jq: best-effort grep-based dedup on the last line.
  CURRENT_ID=$(grep -o '"run_id"[[:space:]]*:[[:space:]]*"[^"]*"' "$META_FILE" | head -n1 || echo "")
  if [ -n "$CURRENT_ID" ] && [ -f "$METRICS_FILE" ]; then
    LAST_LINE=$(tail -n1 "$METRICS_FILE")
    if echo "$LAST_LINE" | grep -qF "$CURRENT_ID"; then
      exit 0
    fi
  fi
  tr -d '\n' < "$META_FILE" | sed 's/  */ /g' >> "$METRICS_FILE"
  echo "" >> "$METRICS_FILE"
fi
