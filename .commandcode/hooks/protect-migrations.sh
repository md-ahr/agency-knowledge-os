#!/usr/bin/env bash
# PreToolUse hook (write|edit): protect applied Drizzle migrations.
# Applied migration = a file that already exists under packages/database/migrations/
# or anything inside migrations/meta/ (the Drizzle journal and snapshots).
# Creating a NEW migration file is always allowed.
set -euo pipefail

path=$(jq -r '.tool_input.file_path // ""')

if [ -z "$path" ]; then
  exit 0
fi

project_dir="${COMMANDCODE_PROJECT_DIR:-$PWD}"
rel="${path#"$project_dir"/}"

case "$rel" in
  packages/database/migrations/*) ;;
  *) exit 0 ;;
esac

base=$(basename "$rel")

# The journal and snapshot files are never editable.
case "$rel" in
  packages/database/migrations/meta/*)
    jq -n --arg path "$rel" '{
      systemMessage: "Applied migration protected",
      hookSpecificOutput: {
        hookEventName: "PreToolUse",
        permissionDecision: "deny",
        permissionDecisionReason: ("Blocked: " + $path + " is the Drizzle migration journal/snapshot. Create a new migration with pnpm drizzle-kit generate instead of editing it.")
      }
    }'
    exit 0
    ;;
esac

# An existing migration file is treated as applied: edits are denied.
if [ -f "$project_dir/$rel" ]; then
  jq -n --arg path "$rel" '{
    systemMessage: "Applied migration protected",
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "deny",
      permissionDecisionReason: ("Blocked: " + $path + " is an applied migration file (it already exists). Never edit an applied migration. Create a new one with pnpm drizzle-kit generate.")
    }
  }'
  exit 0
fi

# New migration file: allowed.
exit 0
