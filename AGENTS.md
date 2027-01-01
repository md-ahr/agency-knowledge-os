<!-- BEGIN:turborepo-agent-rules -->

# This is NOT the Turborepo you know

Turborepo configuration, task behavior, and CLI commands can vary between installed versions and may differ from your training data. Resolve the `turbo` package from this file's directory or relevant workspace; in monorepos, it may not be visible from the repository root. For example, run `node -p "require.resolve('turbo/package.json')"` from a workspace that depends on `turbo`.

Read `docs/README.md` inside that installed package first, then read the relevant pages from its `docs/` directory before changing Turborepo configuration or commands. Heed deprecation notices. These bundled docs match the installed package version and are available without network access.

This block is written and re-added by `turbo` before repository-scoped commands when an AI agent is detected. In the Turborepo source repository, its template is defined in `crates/turborepo-cli/src/cli/agent_guidance.rs`. Removing the managed block while updates are enabled means a later qualifying invocation will add it again. Set `"agentGuidance": true` in the root `turbo.json` or `turbo.jsonc` to opt in; this does not remove an existing block. Keep the block committed with your work to avoid an uncommitted change on the next agent invocation.
<!-- END:turborepo-agent-rules -->

# Agency Knowledge OS

## Rules

- Permission before chat. No chat feature before its permission test passes.
- Evals before claims. No quality claim without a measured number.
- Browser never calls FastAPI. NestJS checks permission first, every time.
- Every tenant table carries organization_id.
- Retrieval filters by organization and allowed collections before ranking.
- Drizzle owns migrations. FastAPI never creates competing migrations.
- Never commit .env. Only .env.example with placeholders.
- NorthPixel Studio is fictional demo data. No real client data in this repo.
- Run lint, typecheck and the relevant tests before claiming work is done.
- Definition of done per task: write the tests with the change, then lint, typecheck, tests and build all green, and the result reported with numbers (`/skill:task-done`). A Stop hook blocks finishing a turn with red checks.
- Never edit an applied migration; create a new one (`/skill:new-migration`).

## Locked decisions (2027-01-01)

- Roles: owner, admin, member, viewer.
- Restricted collections: admins have implicit read; members need explicit collection_access grants.
- Repo naming: apps/ai (FastAPI service) + apps/worker (Python worker) as separate apps.
- Document initial status: pending. Lifecycle: pending, processing, ready, failed, stale.
- Eval categories: direct, synthesis, refusal_no_source, permission (as in evals/).
- Demo collections: General SOPs, Engineering, Sales, People, Finance Restricted.

## Stack

Next.js web, NestJS api, FastAPI ai, worker for queues.
PostgreSQL with pgvector. Redis for queues and job status.

## AI setup

Config lives in `.commandcode/` (settings, hooks, skills, agents) and `.mcp.json`.
Agent docs index: `docs/README.md`. Change project rules in this file, not in CLAUDE.md.
