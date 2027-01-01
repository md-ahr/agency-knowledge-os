#!/usr/bin/env bash
# PreToolUse hook (shell): deny destructive commands before they run.
# Input: tool JSON on stdin. Output: JSON decision on stdout.
set -euo pipefail

cmd=$(jq -r '.tool_input.command // ""')

# Empty command (e.g. argument-array shell call): no opinion.
if [ -z "$cmd" ]; then
  exit 0
fi

dangerous_pattern='rm[[:space:]]+-[rRfF]+[[:space:]]+(/|~|\$HOME|\.)[[:space:]]*($|;|&&)'
dangerous_pattern+='|rm[[:space:]]+-[rRfF]+[[:space:]]+/[*]'
dangerous_pattern+='|git[[:space:]]+push[[:space:]]+(-f|--force)'
dangerous_pattern+='|git[[:space:]]+reset[[:space:]]+--hard'
dangerous_pattern+='|git[[:space:]]+clean[[:space:]]+-[fFdDxX]'
dangerous_pattern+='|git[[:space:]]+checkout[[:space:]]+--[[:space:]]+\.'
dangerous_pattern+='|docker[[:space:]]+volume[[:space:]]+rm'
dangerous_pattern+='|drizzle-kit[[:space:]]+drop'
dangerous_pattern+='|DROP[[:space:]]+(TABLE|DATABASE|SCHEMA)'
dangerous_pattern+='|TRUNCATE[[:space:]]+TABLE'
dangerous_pattern+='|redis-cli[[:space:]].*FLUSHALL'
dangerous_pattern+='|mc[[:space:]].*(rm|rb).*(--recursive|--force)'
dangerous_pattern+='|curl[^|]*\|[[:space:]]*(sudo[[:space:]]+)?(sh|bash)'
dangerous_pattern+='|sudo[[:space:]]+rm'

if printf '%s' "$cmd" | grep -qiE "$dangerous_pattern"; then
  jq -n --arg cmd "$cmd" '{
    systemMessage: "Destructive command blocked by policy",
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "deny",
      permissionDecisionReason: ("Blocked: destructive command matches the project guard. Command was: " + ($cmd | .[0:160]))
    }
  }'
  exit 0
fi

exit 0
