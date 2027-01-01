---
name: task-done
description: Definition of done for every Agency Knowledge OS task. Write the tests, run the full gate (lint, typecheck, tests, build), report the numbers, and only then mark the task done. Use at the end of every implementation task.
---

# Task Done Workflow

A Stop hook (`quality-gate.sh`) mechanically enforces the gate at the end of every turn. This skill is the procedure to satisfy it deliberately instead of being bounced by it.

## Rule

A task is **done** only when: the change has tests, and lint, typecheck, tests and build all pass. If anything is red, the task is not done - fix it, do not describe the failure as future work.

## Steps

1. **Write the tests with the change, not after.** Every behavior change gets at least one test. Permission or tenant changes additionally follow the `tenant-test` skill; changes touching queries, retrieval or the AI boundary are reviewed by the `security-reviewer` agent before finishing.
2. **Run the gate** (each only when its script exists - `test` and `build` arrive with the Week 1/Week 13 milestones):
   ```bash
   pnpm run lint && pnpm run check-types && pnpm run test && pnpm run build
   ```
   Python services once scaffolded: `cd apps/ai && uv run pytest` (same for `apps/worker`).
3. **If red:** read the failing output, fix the cause (not the symptom), re-run. Do not weaken a test to make it pass; do not add `continue-on-error`, skip, or `--no-verify` anywhere.
4. **Report, then mark done.** The completion message states, in one or two lines: what was built, what was tested, and the gate result, e.g. "Added collection access resolver + 3 permission tests. lint PASS, typecheck PASS, test 12 passed, build PASS."
5. **Never** claim done with failing checks, and never claim a quality number that did not come out of a stored run (`eval-report` skill governs eval claims).

## Notes

- Turborepo caches these commands, so a no-change re-run is fast; a failing gate re-runs only the affected workspaces.
- The hook's logs land in `/tmp/quality-gate-*.log` when a gate fails.
- If a gate is genuinely blocked (e.g. infra not up yet), say so explicitly and mark the task as blocked - never as done.
