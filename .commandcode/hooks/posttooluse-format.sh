#!/usr/bin/env bash
# PostToolUse hook (write|edit): prettier check on edited files.
# Non-blocking: reports an unformatted file as context for the next turn.
set -euo pipefail

path=$(jq -r '.tool_input.file_path // ""')

if [ -z "$path" ]; then
  exit 0
fi

project_dir="${COMMANDCODE_PROJECT_DIR:-$PWD}"
rel="${path#"$project_dir"/}"

case "$rel" in
  *.ts|*.tsx|*.md) ;;
  *) exit 0 ;;
esac

# Prettier must exist; otherwise stay silent (no opinion).
if ! pnpm --dir "$project_dir" exec prettier --version >/dev/null 2>&1; then
  exit 0
fi

if ! pnpm --dir "$project_dir" exec prettier --check "$rel" >/dev/null 2>&1; then
  jq -n --arg path "$rel" '{
    systemMessage: ("Prettier check failed for " + $path),
    hookSpecificOutput: {
      hookEventName: "PostToolUse",
      additionalContext: ("The file " + $path + " is not prettier-formatted. Run pnpm run format or prettier --write it before finishing.")
    }
  }'
fi

exit 0
