# AI Agent Setup: Installation, Verification, Removal

This project is configured for Command Code (the AI coding agent). Docs are the source of truth ([docs/README.md](./docs/README.md)); this file explains the agent config and how to verify or remove it.

## Prerequisites

- Command Code CLI (`cmd`) installed.
- Node.js >= 24, pnpm 11, git.
- `jq` on PATH (`brew install jq`) - all hooks parse JSON with jq.
- Docker (only needed from Week 1 Day 2, when the compose stack exists).

## What was installed

| Path                                                                                           | What                                                                                                                                                                                                                                                                                                                                                                                                                                                                |
| ---------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `.commandcode/settings.json`                                                                   | Shared permissions (allow/ask/deny) + hook wiring. Commit this.                                                                                                                                                                                                                                                                                                                                                                                                     |
| `.commandcode/settings.local.json`                                                             | Personal overrides skeleton. Gitignored - do not commit.                                                                                                                                                                                                                                                                                                                                                                                                            |
| `.commandcode/hooks/block-destructive.sh`                                                      | PreToolUse on shell: denies `rm -rf /` `~` `.`, force push, `git reset --hard`, `git clean -f`, `docker volume rm`, `drizzle-kit drop`, `DROP TABLE/DATABASE`, `TRUNCATE`, `redis-cli FLUSHALL`, MinIO `mc rm --recursive`, `curl \| sh`, `sudo rm`.                                                                                                                                                                                                                |
| `.commandcode/hooks/block-secrets.sh`                                                          | PreToolUse on read/write/edit: denies `.env*` (except `.env.example`/`.env.sample`), `*.pem`, `*.key`, `id_rsa*`, `credentials*`, `.ssh/`, `secrets/`, `.aws/`, `.gnupg/`.                                                                                                                                                                                                                                                                                          |
| `.commandcode/hooks/protect-migrations.sh`                                                     | PreToolUse on write/edit: denies edits to existing files under `packages/database/migrations/` and everything under `migrations/meta/`; allows creating new migration files.                                                                                                                                                                                                                                                                                        |
| `.commandcode/hooks/posttooluse-format.sh`                                                     | PostToolUse on write/edit: prettier check on `.ts/.tsx/.md`; warns via context if unformatted.                                                                                                                                                                                                                                                                                                                                                                      |
| `.commandcode/hooks/quality-gate.sh`                                                           | Stop hook (end of turn): if TS/Python source changed since the last passing run, runs lint, typecheck, tests, build (each only when its root script exists; test/build activate with the Week 1/13 milestones) plus pytest for `apps/ai`/`apps/worker` once scaffolded. All green stamps `.commandcode/.quality-gate-marker`; anything red exits 2 and feeds the diagnostics back so the agent fixes before finishing. Turbo caching keeps no-change turns instant. |
| `.commandcode/agents/security-reviewer.md`                                                     | Read-only subagent for tenant/permission leak review.                                                                                                                                                                                                                                                                                                                                                                                                               |
| `.commandcode/skills/{new-migration,nestjs-module,tenant-test,eval-report,task-done}/SKILL.md` | Playbooks for repeated build-checklist tasks. Run as `/skill:new-migration` etc. `task-done` is the definition-of-done workflow: tests written with the change, then lint/typecheck/test/build green, reported with numbers.                                                                                                                                                                                                                                        |
| `.commandcode/dbhub.toml`                                                                      | Read-only DBHub config for the local demo database.                                                                                                                                                                                                                                                                                                                                                                                                                 |
| `.mcp.json`                                                                                    | Project MCP server `postgres-demo` (stdio, `@bytebase/dbhub` pinned at 2.7.2).                                                                                                                                                                                                                                                                                                                                                                                      |
| `AGENTS.md`                                                                                    | Project rules + locked decisions (2027-01-01).                                                                                                                                                                                                                                                                                                                                                                                                                      |
| `.env.example`                                                                                 | All variable names incl. limits and DEMO-ONLY seed credentials. No secrets.                                                                                                                                                                                                                                                                                                                                                                                         |

## Verification (already run on 2027-01-01)

### Hooks - every hook tested with one blocked and one allowed case

| Hook                   | Blocked case                                                                                                                                      | Result          | Allowed case                                                           | Result |
| ---------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- | ---------------------------------------------------------------------- | ------ |
| block-destructive.sh   | `git reset --hard HEAD~1`, `git push --force origin main`, `rm -rf .`, `psql -c 'DROP TABLE users;'`                                              | deny            | `rm -rf dist`, `pnpm run lint`                                         | passes |
| block-secrets.sh       | read `.env`, read `certs/server.pem`, write `apps/web/.env.local`, edit `config/credentials.json`, `read_directory` on `~/.ssh`                   | deny            | read `.env.example`, read `docs/README.md`, list `docs/`               | passes |
| protect-migrations.sh  | edit `migrations/meta/_journal.json`, edit existing `migrations/0001_initial.sql`                                                                 | deny            | write new `migrations/0005_new_migration.ts`                           | passes |
| posttooluse-format.sh  | unformatted `.ts` file                                                                                                                            | warns (context) | formatted `.ts` file                                                   | silent |
| quality-gate.sh (Stop) | broken `packages/ui/src/gate-broken.ts` added, then removed; typecheck red, lint/build green, test SKIP'd with reason -> exit 2 + per-gate report | deny (exit 2)   | clean skeleton -> exit 0, marker stamped; re-run with no changes 12 ms | passes |

To re-run the hook tests without starting a session, pipe a fake payload, e.g.:

```bash
echo '{"tool_name":"shell_command","tool_input":{"command":"git reset --hard HEAD~1"}}' \
  | ./.commandcode/hooks/block-destructive.sh
# expect: {"hookSpecificOutput":{"permissionDecision":"deny",...}}
```

### Permissions

`.commandcode/settings.json` parses as valid JSON (jq check passed). Rules to spot-check in a session: running `pnpm run lint` is pre-approved; `git push` asks; reading `.env` is denied.

### MCP

- `cmd mcp list` shows `postgres-demo` (stdio, project scope, enabled).
- dbhub 2.7.2 verified: starts, parses `--config` TOML, serves MCP tools (checked in HTTP demo mode).
- **Not verified yet:** the Postgres connection itself. The demo database does not exist until Week 1 Day 2 (docker-compose). After `pnpm infra:up`, verify:
  1. `pnpm drizzle-kit push` or the compose init SQL creates the `demo_readonly` SELECT-only role (see `.env.example`).
  2. In a session, `/mcp` shows `postgres-demo` connected.
  3. Read-only query succeeds: `SELECT count(*) FROM collections;`
  4. Write attempt fails: `INSERT INTO collections ...` must be refused by `readonly = true` and the SELECT-only role.

### Skills and agents

- `cmd skills list` shows the 4 project skills (verified).
- The security-reviewer agent loads from `.commandcode/agents/` on the next turn; test by asking: "Use the security-reviewer agent to review this diff" on any change touching queries or permissions.

## Removal

1. Delete the agent config: `rm -rf .commandcode .mcp.json` (this removes settings, hooks, skills, agent, dbhub config).
2. Remove the MCP registration: the server entry lives in `.mcp.json`, so deleting the file is enough; or `cmd mcp remove postgres-demo`.
3. Revert `.env.example` and `AGENTS.md` edits if you want the pre-setup state (they are plain markdown/ini files).
4. Delete `.gitignore` additions (`.commandcode/settings.local.json`, `.commandcode/write-audit.log`).

## Notes and limits

- Hooks do not fire in plan mode (by design). The security-reviewer agent runs in plan mode, so it is read-only and unguarded by hooks - its tool list is read-only by definition.
- `Read` deny rules use gitignore-style paths anchored at the project root; `Read(**/.env)` covers any depth.
- The migration hook treats "file exists = applied". Once Drizzle is live, if you want journal-based tracking instead, extend `protect-migrations.sh` to read `migrations/meta/_journal.json`.
- Deny rules and hooks block the agent, not a human. They are guardrails, not a security boundary.
