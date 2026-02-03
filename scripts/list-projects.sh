#!/usr/bin/env bash
# List all Honeybadger projects with key stats
# Usage: bash list-projects.sh

source "$(dirname "$0")/api.sh"

response=""
if ! response=$(api_get "/projects"); then
  exit 1
fi

echo "$response" | jq -r '
  ["ID", "Name", "Faults", "Unresolved", "Environments"],
  ["--", "----", "------", "----------", "------------"],
  (.results[] |
    [
      (.id | tostring),
      .name,
      (.fault_count // 0 | tostring),
      (.unresolved_fault_count // 0 | tostring),
      ((.environments // []) | if (.[0] | type?) == "string" then join(", ") else map(.name // .identifier // tostring) | join(", ") end)
    ]
  )
  | @tsv
' | column -t -s $'\t'
