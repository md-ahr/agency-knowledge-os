#!/usr/bin/env bash
# PreToolUse hook (read|write|edit): deny access to secret files.
# Input: tool JSON on stdin. Output: JSON decision on stdout.
set -euo pipefail

payload=$(cat)

tool_name=$(printf '%s' "$payload" | jq -r '.tool_name // ""')

case "$tool_name" in
  read_file|glob|grep|read_directory) path=$(printf '%s' "$payload" | jq -r '.tool_input.absolute_path // .tool_input.path // ""') ;;
  write_file|edit_file) path=$(printf '%s' "$payload" | jq -r '.tool_input.file_path // ""') ;;
  *) exit 0 ;;
esac

if [ -z "$path" ]; then
  exit 0
fi

# Normalize to the path relative to the project root when possible.
project_dir="${COMMANDCODE_PROJECT_DIR:-$PWD}"
rel="${path#"$project_dir"/}"

base=$(basename "$rel")

# Secret-file names. .env.example / .env.sample stay readable.
case "$base" in
  .env|.env.local|.env.development|.env.production|.env.staging|.env.test|\
  .env.development.local|.env.production.local|.env.test.local|\
  *.pem|*.key|id_rsa|id_ed25519|id_ecdsa|credentials*|*.keystore)
    jq -n --arg path "$rel" '{
      systemMessage: "Secret file access blocked by policy",
      hookSpecificOutput: {
        hookEventName: "PreToolUse",
        permissionDecision: "deny",
        permissionDecisionReason: ("Blocked: " + $path + " looks like secret material. Use .env.example for variable names and never read or write real secrets.")
      }
    }'
    exit 0
    ;;
esac

# Any .env.* except example/sample templates.
if [[ "$base" == .env.* && "$base" != *.example && "$base" != *.sample ]]; then
  jq -n --arg path "$rel" '{
    systemMessage: "Secret file access blocked by policy",
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "deny",
      permissionDecisionReason: ("Blocked: " + $path + " is an env file holding real values. Use .env.example for variable names.")
    }
  }'
  exit 0
fi

# Directory rules: .ssh, .aws, .gnupg, secrets, node_modules/.bin as path
# segments anywhere in the path (start, middle or end).
if printf '%s' "$rel" | grep -qE '(^|/)\.(ssh|aws|gnupg)(/|$)|(^|/)secrets(/|$)|node_modules/\.bin(/|$)'; then
  jq -n --arg path "$rel" '{
    systemMessage: "Secret file access blocked by policy",
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "deny",
      permissionDecisionReason: ("Blocked: " + $path + " is inside a sensitive directory.")
    }
  }'
  exit 0
fi

exit 0
