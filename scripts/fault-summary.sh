#!/usr/bin/env bash
# Get fault count summary by status and environment
# Usage: bash fault-summary.sh --project-id ID

source "$(dirname "$0")/api.sh"

PROJECT_ID=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project-id) PROJECT_ID="$2"; shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

if [[ -z "$PROJECT_ID" ]]; then
  echo "Error: --project-id is required" >&2
  exit 1
fi

response=""
if ! response=$(api_get "/projects/${PROJECT_ID}/faults/summary"); then
  exit 1
fi

echo "Fault Summary for Project ${PROJECT_ID}"
echo "════════════════════════════════════════"
echo ""
echo "$response" | jq -r '
  # Aggregate counts by status
  (.environments // []) as $envs |
  ($envs | map(select(.resolved == false and .ignored == false)) | map(.count) | add // 0) as $open |
  ($envs | map(select(.resolved == true)) | map(.count) | add // 0) as $resolved |
  ($envs | map(select(.ignored == true)) | map(.count) | add // 0) as $ignored |

  "By Status:",
  "  Open:     \($open)",
  "  Resolved: \($resolved)",
  "  Ignored:  \($ignored)",
  "  Total:    \(.total // ($open + $resolved + $ignored))",
  "",
  (if ($envs | length) > 0 then
    "By Environment:",
    ($envs | group_by(.environment) | map({
      env: .[0].environment,
      total: (map(.count) | add),
      open: (map(select(.resolved == false and .ignored == false)) | map(.count) | add // 0),
      resolved: (map(select(.resolved == true)) | map(.count) | add // 0),
      ignored: (map(select(.ignored == true)) | map(.count) | add // 0)
    }) | .[] |
      "  \(.env): \(.total) total (\(.open) open, \(.resolved) resolved, \(.ignored) ignored)"
    )
  else
    "No environment breakdown available."
  end)
'
