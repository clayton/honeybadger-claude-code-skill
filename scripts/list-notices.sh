#!/usr/bin/env bash
# List individual error occurrences (notices) for a fault
# Usage: bash list-notices.sh --project-id ID --fault-id ID [--limit N] [--created-after DATE] [--created-before DATE]

source "$(dirname "$0")/api.sh"

PROJECT_ID=""
FAULT_ID=""
LIMIT="5"
CREATED_AFTER=""
CREATED_BEFORE=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project-id) PROJECT_ID="$2"; shift 2 ;;
    --fault-id) FAULT_ID="$2"; shift 2 ;;
    --limit) LIMIT="$2"; shift 2 ;;
    --created-after) CREATED_AFTER="$2"; shift 2 ;;
    --created-before) CREATED_BEFORE="$2"; shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

if [[ -z "$PROJECT_ID" || -z "$FAULT_ID" ]]; then
  echo "Error: --project-id and --fault-id are required" >&2
  exit 1
fi

params="limit=${LIMIT}"
[[ -n "$CREATED_AFTER" ]] && params="${params}&created_after=${CREATED_AFTER}"
[[ -n "$CREATED_BEFORE" ]] && params="${params}&created_before=${CREATED_BEFORE}"

response=""
if ! response=$(api_get "/projects/${PROJECT_ID}/faults/${FAULT_ID}/notices" "$params"); then
  exit 1
fi

echo "$response" | jq -r '
  .results[] |
  "Notice #\(.id)  [\(.created_at // "unknown")]",
  "────────────────────────────────────────",
  "",
  "  Message: \(.message // "no message")",
  "",
  (if .request then
    "  Request:",
    "    URL:    \(.request.url // "—")",
    "    Method: \(.request.cgi_data.REQUEST_METHOD // "—")",
    (if .request.params and (.request.params | length) > 0 then
      "    Params: \(.request.params | tostring | if length > 120 then .[:117] + "..." else . end)"
    else empty end),
    (if .request.context and (.request.context | length) > 0 then
      "    Context:",
      (.request.context | to_entries[] | "      \(.key): \(.value | tostring | if length > 80 then .[:77] + "..." else . end)")
    else empty end),
    ""
  else empty end),
  (if .backtrace and (.backtrace | length) > 0 then
    "  Backtrace (first 10 frames):",
    (.backtrace[:10][] |
      "    \(.file // "?"):\(.number // "?") in \(.method // "?")"
    ),
    ""
  else empty end),
  (if .environment and (.environment | length) > 0 then
    "  Environment:",
    (.environment | to_entries[:10][] |
      "    \(.key): \(.value | tostring | if length > 80 then .[:77] + "..." else . end)"
    ),
    ""
  else empty end),
  ""
'
