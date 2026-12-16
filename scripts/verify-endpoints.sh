#!/usr/bin/env bash
# Quick smoke test for TeamoRouter native protocols:
#   1) Anthropic Messages API (/v1/messages) — used by Claude Code
#   2) OpenAI Responses API (/v1/responses) — used by Codex CLI
#   3) OpenAI Chat Completions (/v1/chat/completions) — used by Gemini 4 / OpenCode / SDKs
#
# Usage:
#   export TEAMOROUTER_API_KEY="sk-teamo-..."
#   ./scripts/verify-endpoints.sh

set -euo pipefail

API_KEY="${TEAMOROUTER_API_KEY:-${ANTHROPIC_AUTH_TOKEN:-${OPENAI_API_KEY:-}}}"
if [[ -z "$API_KEY" ]]; then
  echo "Error: set TEAMOROUTER_API_KEY (or ANTHROPIC_AUTH_TOKEN / OPENAI_API_KEY) first." >&2
  exit 1
fi

run_check() {
  local label="$1"
  local url="$2"
  shift 2
  printf "\n=== %s ===\n" "$label"
  local resp
  resp="$(curl -sS -w "\nHTTP_STATUS:%{http_code} TIME:%{time_total}s" "$url" "$@")"
  local meta body
  meta="$(printf '%s\n' "$resp" | tail -n 1)"
  body="$(printf '%s\n' "$resp" | sed '$d')"
  echo "$meta"
  echo "${body:0:400}"
}

run_check "1. Anthropic Messages (/v1/messages - claude-haiku-4-5)" \
  "https://api.teamorouter.com/v1/messages" \
  -H "x-api-key: ${API_KEY}" \
  -H "anthropic-version: 2023-06-01" \
  -H "content-type: application/json" \
  -d '{"model":"claude-haiku-4-5","max_tokens":16,"messages":[{"role":"user","content":"Reply with OK."}]}'

run_check "2. OpenAI Responses (/v1/responses - gpt-6-luna)" \
  "https://api.teamorouter.com/v1/responses" \
  -H "Authorization: Bearer ${API_KEY}" \
  -H "Content-Type: application/json" \
  -d '{"model":"gpt-6-luna","input":"Reply with OK."}'

run_check "3. OpenAI Chat Completions (/v1/chat/completions - gemini-4-hydrogen)" \
  "https://api.teamorouter.com/v1/chat/completions" \
  -H "Authorization: Bearer ${API_KEY}" \
  -H "Content-Type: application/json" \
  -d '{"model":"gemini-4-hydrogen","max_tokens":16,"messages":[{"role":"user","content":"Reply with OK."}]}'
