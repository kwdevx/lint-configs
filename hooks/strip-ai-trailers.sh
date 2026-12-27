#!/usr/bin/env bash
# strip-ai-trailers: commit-msg hook that removes AI attribution from the commit message.
# Removes trailer lines (Co-authored-by, Made-with, Generated-by, Assisted-by) that name an AI
# tool, and "Generated with <tool>" lines. Human co-authors are kept.
set -euo pipefail

msg_file="${1:?usage: strip-ai-trailers <commit-msg-file>}"

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

awk '
  BEGIN {
    tools = "claude|anthropic|codex|openai|chatgpt|cursor|copilot|gemini|aider|windsurf"
  }
  {
    line = tolower($0)
    if (line ~ /^[[:space:]]*(co-authored-by|made-with|generated-by|assisted-by):/ && line ~ tools) next
    if (line ~ /generated (with|by) .*(claude|codex|cursor|copilot|gemini|chatgpt)/) next
    lines[++n] = $0
  }
  END {
    while (n > 0 && lines[n] ~ /^[[:space:]]*$/) n--
    for (i = 1; i <= n; i++) print lines[i]
  }
' "$msg_file" >"$tmp"

cat "$tmp" >"$msg_file"
