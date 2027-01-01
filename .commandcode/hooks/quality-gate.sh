#!/usr/bin/env bash
# Stop hook: quality gate at end of turn.
# If TypeScript/Python source changed since the last passing run, run lint,
# typecheck, tests and build (each only if its script exists). All green =>
# allow the turn to end and stamp the marker. Anything red => exit 2 with the
# diagnostics on stderr so the agent fixes it before claiming done.
set -uo pipefail

INPUT=$(cat)

# Already a retry caused by this hook: bail out of loops when the gate passed
# (the engine caps retries at 3 anyway).
if [ "$(printf '%s' "$INPUT" | jq -r '.stop_hook_active // false')" = "true" ]; then
  exit 0
fi

cd "${COMMANDCODE_PROJECT_DIR:-$PWD}" || exit 0

MARKER=".commandcode/.quality-gate-marker"

# Files changed since the last passing gate. Code only; ignore caches/builds.
find_changed() {
  find apps packages \
    -type f \( -name "*.ts" -o -name "*.tsx" -o -name "*.js" -o -name "*.py" \) \
    -not -path "*/node_modules/*" -not -path "*/.next/*" -not -path "*/dist/*" \
    -not -name "*.d.ts" \
    ${1:+-newer "$1"} \
    -print 2>/dev/null
}

if [ -f "$MARKER" ]; then
  CHANGED=$(find_changed "$MARKER")
else
  CHANGED=$(find_changed "")
fi

# Nothing to check: allow the turn to end.
if [ -z "$CHANGED" ]; then
  exit 0
fi

FAILED=0
REPORT=""

# Run a gate only when the root script exists (test/build appear later in the build).
root_script() {
  node -e "process.exit((require('./package.json').scripts['$1'] !== undefined) ? 0 : 1)" 2>/dev/null
}

run_gate() {
  local name="$1" script="$2"
  if ! root_script "$script"; then
    REPORT+="- SKIP $name (no '$script' script yet)\n"
    return 0
  fi
  if ! pnpm run "$script" > /tmp/quality-gate-"$script".log 2>&1; then
    REPORT+="- FAIL $name (pnpm run $script)\n"
    FAILED=1
    return 0
  fi
  REPORT+="- PASS $name (pnpm run $script)\n"
}

run_gate "lint" "lint"
run_gate "typecheck" "check-types"
run_gate "test" "test"
run_gate "build" "build"

# Python services, once they exist (uv + pytest per the build checklist).
for svc in apps/ai apps/worker; do
  if [ -f "$svc/pyproject.toml" ] && command -v uv >/dev/null 2>&1; then
    if ! (cd "$svc" && uv run pytest -q > /tmp/quality-gate-"$(basename "$svc")".log 2>&1); then
      REPORT+="- FAIL pytest in $svc\n"
      FAILED=1
    else
      REPORT+="- PASS pytest in $svc\n"
    fi
  fi
done

if [ "$FAILED" -eq 1 ]; then
  echo "Quality gate failed - fix before marking this task done:" >&2
  printf '%b' "$REPORT" >&2
  echo "Logs: /tmp/quality-gate-*.log (tail shown below)" >&2
  for log in /tmp/quality-gate-*.log; do
    echo "--- $log ---" >&2
    tail -n 20 "$log" >&2
  done
  exit 2
fi

# All green: stamp the marker so the next turn only checks new changes.
touch "$MARKER"
exit 0
