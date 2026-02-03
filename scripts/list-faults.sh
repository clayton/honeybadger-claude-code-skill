#!/usr/bin/env bash
# List/search faults for a Honeybadger project
# Usage: bash list-faults.sh --project-id ID [--query Q] [--order recent|frequent] [--limit N] [--occurred-after DATE] [--occurred-before DATE]

source "$(dirname "$0")/api.sh"

PROJECT_ID=""
QUERY=""
ORDER="recent"
LIMIT="25"
OCCURRED_AFTER=""
OCCURRED_BEFORE=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project-id) PROJECT_ID="$2"; shift 2 ;;
    --query) QUERY="$2"; shift 2 ;;
    --order) ORDER="$2"; shift 2 ;;
    --limit) LIMIT="$2"; shift 2 ;;
    --occurred-after) OCCURRED_AFTER="$2"; shift 2 ;;
    --occurred-before) OCCURRED_BEFORE="$2"; shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

if [[ -z "$PROJECT_ID" ]]; then
  echo "Error: --project-id is required" >&2
  exit 1
fi

params="order=${ORDER}&limit=${LIMIT}"
[[ -n "$QUERY" ]] && params="${params}&q=$(printf '%s' "$QUERY" | python3 -c 'import sys,urllib.parse;print(urllib.parse.quote(sys.stdin.read()))')"
[[ -n "$OCCURRED_AFTER" ]] && params="${params}&occurred_after=${OCCURRED_AFTER}"
[[ -n "$OCCURRED_BEFORE" ]] && params="${params}&occurred_before=${OCCURRED_BEFORE}"

response=""
if ! response=$(api_get "/projects/${PROJECT_ID}/faults" "$params"); then
  exit 1
fi

echo "$response" | jq -r '
  ["ID", "Class", "Message", "Count", "Last Seen", "Env", "Status"],
  ["--", "-----", "-------", "-----", "---------", "---", "------"],
  (.results[] |
    [
      (.id | tostring),
      (.klass // "unknown"),
      ((.message // "no message") | if length > 60 then .[:57] + "..." else . end),
      (.notices_count // 0 | tostring),
      ((.last_notice_at // "never") | if length > 19 then .[:19] else . end),
      (.environment // "—"),
      (if .ignored then "ignored" elif .resolved then "resolved" else "open" end)
    ]
  )
  | @tsv
' | column -t -s $'\t'
