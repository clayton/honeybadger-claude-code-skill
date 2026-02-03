#!/usr/bin/env bash
# Show occurrence trend for a fault as an ASCII bar chart
# Usage: bash fault-trend.sh --project-id ID --fault-id ID [--period hour|day|week|month]

source "$(dirname "$0")/api.sh"

PROJECT_ID=""
FAULT_ID=""
PERIOD="day"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project-id) PROJECT_ID="$2"; shift 2 ;;
    --fault-id) FAULT_ID="$2"; shift 2 ;;
    --period) PERIOD="$2"; shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

if [[ -z "$PROJECT_ID" || -z "$FAULT_ID" ]]; then
  echo "Error: --project-id and --fault-id are required" >&2
  exit 1
fi

response=""
if ! response=$(api_get "/projects/${PROJECT_ID}/faults/${FAULT_ID}/occurrences" "period=${PERIOD}"); then
  exit 1
fi

echo "Occurrence Trend (per ${PERIOD})"
echo "════════════════════════════════════════"
echo ""

echo "$response" | jq -r '
  # Data is [[unix_timestamp, count], ...]
  (map(.[1]) | max // 1) as $max |
  40 as $width |
  .[] |
  (.[0] | todate | .[:16]) as $label |
  (.[1]) as $count |
  (if $max > 0 then (($count / $max * $width) | floor) else 0 end) as $bar_len |
  ($bar_len | if . > 0 then [range(.)] | map("█") | join("") else "" end) as $bar |
  "\($label)  \($bar) \($count)"
'
