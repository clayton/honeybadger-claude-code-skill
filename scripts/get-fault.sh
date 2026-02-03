#!/usr/bin/env bash
# Get detailed information about a single fault
# Usage: bash get-fault.sh --project-id ID --fault-id ID

source "$(dirname "$0")/api.sh"

PROJECT_ID=""
FAULT_ID=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project-id) PROJECT_ID="$2"; shift 2 ;;
    --fault-id) FAULT_ID="$2"; shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

if [[ -z "$PROJECT_ID" || -z "$FAULT_ID" ]]; then
  echo "Error: --project-id and --fault-id are required" >&2
  exit 1
fi

response=""
if ! response=$(api_get "/projects/${PROJECT_ID}/faults/${FAULT_ID}"); then
  exit 1
fi

echo "$response" | jq -r '
  "Fault #\(.id)",
  "══════════════════════════════════════",
  "Class:       \(.klass // "unknown")",
  "Message:     \(.message // "no message")",
  "Component:   \(.component // "—")",
  "Action:      \(.action // "—")",
  "Environment: \(.environment // "—")",
  "Status:      \(if .ignored then "ignored" elif .resolved then "resolved" else "open" end)",
  "",
  "Occurrences: \(.notices_count // 0)",
  "First seen:  \(.created_at // "unknown")",
  "Last seen:   \(.last_notice_at // "unknown")",
  "",
  "Tags:        \((.tags // []) | join(", ") | if . == "" then "none" else . end)",
  "Assignee:    \(.assignee.name // "unassigned")",
  "",
  "URL:         \(.url // "—")"
'
