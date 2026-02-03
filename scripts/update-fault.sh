#!/usr/bin/env bash
# Update a fault (resolve, ignore, assign)
# Usage: bash update-fault.sh --project-id ID --fault-id ID [--resolve] [--ignore] [--unignore] [--assignee-id ID]

source "$(dirname "$0")/api.sh"

PROJECT_ID=""
FAULT_ID=""
RESOLVE=""
IGNORE=""
UNIGNORE=""
ASSIGNEE_ID=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project-id) PROJECT_ID="$2"; shift 2 ;;
    --fault-id) FAULT_ID="$2"; shift 2 ;;
    --resolve) RESOLVE="true"; shift ;;
    --ignore) IGNORE="true"; shift ;;
    --unignore) UNIGNORE="true"; shift ;;
    --assignee-id) ASSIGNEE_ID="$2"; shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

if [[ -z "$PROJECT_ID" || -z "$FAULT_ID" ]]; then
  echo "Error: --project-id and --fault-id are required" >&2
  exit 1
fi

# Build JSON body
body="{"
needs_comma=false

if [[ "$RESOLVE" == "true" ]]; then
  body+='"resolved": true'
  needs_comma=true
fi

if [[ "$IGNORE" == "true" ]]; then
  [[ "$needs_comma" == "true" ]] && body+=","
  body+='"ignored": true'
  needs_comma=true
fi

if [[ "$UNIGNORE" == "true" ]]; then
  [[ "$needs_comma" == "true" ]] && body+=","
  body+='"ignored": false'
  needs_comma=true
fi

if [[ -n "$ASSIGNEE_ID" ]]; then
  [[ "$needs_comma" == "true" ]] && body+=","
  body+="\"assignee_id\": ${ASSIGNEE_ID}"
  needs_comma=true
fi

body+="}"

if [[ "$body" == "{}" ]]; then
  echo "Error: No update flags provided. Use --resolve, --ignore, --unignore, or --assignee-id" >&2
  exit 1
fi

response=""
if ! response=$(api_put "/projects/${PROJECT_ID}/faults/${FAULT_ID}" "$body"); then
  exit 1
fi

echo "Fault #${FAULT_ID} updated successfully."
echo ""
echo "$response" | jq -r '
  "Status: \(if .ignored then "ignored" elif .resolved then "resolved" else "open" end)",
  "Assignee: \(.assignee.name // "unassigned")"
'
