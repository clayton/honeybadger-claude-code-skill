#!/usr/bin/env bash
# List deployments for a project
# Usage: bash list-deploys.sh --project-id ID [--environment ENV] [--limit N] [--created-after DATE] [--created-before DATE]

source "$(dirname "$0")/api.sh"

PROJECT_ID=""
ENVIRONMENT=""
LIMIT="10"
CREATED_AFTER=""
CREATED_BEFORE=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project-id) PROJECT_ID="$2"; shift 2 ;;
    --environment) ENVIRONMENT="$2"; shift 2 ;;
    --limit) LIMIT="$2"; shift 2 ;;
    --created-after) CREATED_AFTER="$2"; shift 2 ;;
    --created-before) CREATED_BEFORE="$2"; shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

if [[ -z "$PROJECT_ID" ]]; then
  echo "Error: --project-id is required" >&2
  exit 1
fi

params="limit=${LIMIT}"
[[ -n "$ENVIRONMENT" ]] && params="${params}&environment=${ENVIRONMENT}"
[[ -n "$CREATED_AFTER" ]] && params="${params}&created_after=${CREATED_AFTER}"
[[ -n "$CREATED_BEFORE" ]] && params="${params}&created_before=${CREATED_BEFORE}"

response=""
if ! response=$(api_get "/projects/${PROJECT_ID}/deploys" "$params"); then
  exit 1
fi

echo "$response" | jq -r '
  ["Revision", "Environment", "User", "Date"],
  ["--------", "-----------", "----", "----"],
  (.results[] |
    [
      ((.revision // "unknown") | if length > 12 then .[:12] else . end),
      (.environment // "—"),
      (.local_username // .repository // "—"),
      ((.created_at // "unknown") | if length > 19 then .[:19] else . end)
    ]
  )
  | @tsv
' | column -t -s $'\t'
