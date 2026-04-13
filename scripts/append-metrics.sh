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

# Append as single line (jq -c for compact)
if command -v jq >/dev/null 2>&1; then
  jq -c '.' "$META_FILE" >> "$METRICS_FILE"
else
  # Fallback: tr squash whitespace; works for well-formed JSON
  tr -d '\n' < "$META_FILE" | sed 's/  */ /g' >> "$METRICS_FILE"
  echo "" >> "$METRICS_FILE"
fi
