#!/usr/bin/env bash
# Shared API wrapper for Honeybadger API
# Source this file from other scripts: source "$(dirname "$0")/api.sh"

set -euo pipefail

HONEYBADGER_API_BASE="https://app.honeybadger.io/v2"

# Load environment variables from .env files
load_env() {
  local env_files=(
    "$HOME/.claude/.env"
    "$HOME/.env"
    ".env"
  )
  for f in "${env_files[@]}"; do
    if [[ -f "$f" ]]; then
      set -a
      source "$f"
      set +a
      break
    fi
  done

  if [[ -z "${HONEYBADGER_AUTH_TOKEN:-}" ]]; then
    echo "Error: HONEYBADGER_AUTH_TOKEN not set." >&2
    echo "Add it to ~/.claude/.env" >&2
    exit 1
  fi
}

# Check API response for errors
# Honeybadger uses both "error" (singular) and "errors" (plural)
check_error() {
  local response="$1"
  local error_msg=""
  if echo "$response" | jq -e '.error // empty' &>/dev/null 2>&1; then
    error_msg=$(echo "$response" | jq -r '.error')
  elif echo "$response" | jq -e '.errors // empty' &>/dev/null 2>&1; then
    error_msg=$(echo "$response" | jq -r '.errors')
  fi
  if [[ -n "$error_msg" ]]; then
    echo "API Error: $error_msg" >&2
    return 1
  fi
  return 0
}

# Pretty-print JSON via jq
format_json() {
  jq '.' 2>/dev/null || cat
}

# GET request
api_get() {
  local path="$1"
  local query="${2:-}"
  local url="${HONEYBADGER_API_BASE}${path}"
  if [[ -n "$query" ]]; then
    url="${url}?${query}"
  fi
  local response
  response=$(curl -s -u "$HONEYBADGER_AUTH_TOKEN:" "$url") || {
    echo "Error: API request failed for $path" >&2
    return 1
  }
  check_error "$response" || return 1
  echo "$response"
}

# POST request with JSON body
api_post() {
  local path="$1"
  local body="$2"
  local url="${HONEYBADGER_API_BASE}${path}"
  local response
  response=$(curl -s -X POST -u "$HONEYBADGER_AUTH_TOKEN:" \
    -H "Content-Type: application/json" \
    -d "$body" "$url") || {
    echo "Error: API POST failed for $path" >&2
    return 1
  }
  check_error "$response" || return 1
  echo "$response"
}

# PUT request with JSON body
api_put() {
  local path="$1"
  local body="$2"
  local url="${HONEYBADGER_API_BASE}${path}"
  local response
  response=$(curl -s -X PUT -u "$HONEYBADGER_AUTH_TOKEN:" \
    -H "Content-Type: application/json" \
    -d "$body" "$url") || {
    echo "Error: API PUT failed for $path" >&2
    return 1
  }
  check_error "$response" || return 1
  echo "$response"
}

# DELETE request
api_delete() {
  local path="$1"
  local url="${HONEYBADGER_API_BASE}${path}"
  local response
  response=$(curl -s -X DELETE -u "$HONEYBADGER_AUTH_TOKEN:" "$url") || {
    echo "Error: API DELETE failed for $path" >&2
    return 1
  }
  echo "$response"
}

# Paginate through results, merging `results` arrays
# Usage: paginate PATH [QUERY] [MAX_PAGES]
paginate() {
  local path="$1"
  local query="${2:-}"
  local max_pages="${3:-5}"
  local page=1
  local all_results="[]"
  local url="${HONEYBADGER_API_BASE}${path}"
  if [[ -n "$query" ]]; then
    url="${url}?${query}"
  fi

  while [[ -n "$url" && $page -le $max_pages ]]; do
    local response
    response=$(curl -s -u "$HONEYBADGER_AUTH_TOKEN:" "$url") || {
      echo "Error: Pagination request failed at page $page" >&2
      break
    }
    check_error "$response" || break

    # Merge results
    local page_results
    page_results=$(echo "$response" | jq '.results // []')
    all_results=$(echo "$all_results $page_results" | jq -s '.[0] + .[1]')

    # Get next page URL
    url=$(echo "$response" | jq -r '.links.next // empty' 2>/dev/null) || url=""
    ((page++))
  done

  echo "$all_results"
}

# Auto-load env when sourced
load_env
