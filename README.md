# Agency Knowledge OS

> Work in progress. Building in public, Day 0 to Day 90. 31 December 2026 to 31 March 2027.

Agency SOPs in. Cited answers out. Restricted docs never leak.

An AI assistant over an agency's SOPs and checklists. It answers with citations. It refuses when there is no answer. It never shows a restricted doc to the wrong person. And its quality is measured with real numbers, not claims.

## Why I am building this

I have 8+ years building web products. In 2027, I want proof I can build production AI too.

So I am building one AI product in public. 90 days. Starting 1 January 2027.

## My rules

- Permission before chat.
- Evals before claims.
- No feature without a test.
- Share what breaks, not only what works.

## The stack, and why

| Layer                   | Choice                   | Why                                                                                                                                                                            |
| ----------------------- | ------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Dashboard and chat      | Next.js                  | My strongest frontend stack.                                                                                                                                                   |
| Auth, roles, audit      | NestJS                   | Permission logic needs structure, not loose routes.                                                                                                                            |
| Ingestion and retrieval | FastAPI                  | The Python AI ecosystem lives there.                                                                                                                                           |
| Data, search, vectors   | PostgreSQL with pgvector | Full text search and vectors in one place. The permission filter and the ranking happen in one query. A separate vector database would make restricted docs harder to protect. |
| Queues and job status   | Redis                    | Background jobs need a simple, proven home.                                                                                                                                    |

## What done looks like

- Upload agency docs. Ask questions. Get cited answers.
- A restricted doc never appears for a user without access. Tested, not promised.
- A clear "I do not know" when the docs have no answer.
- An eval report with real numbers, run against a fixed question set.

## Run it

Prerequisites: Node 24 or newer, pnpm 11, Docker (for the infra services from Week 1 Day 2).

```bash
pnpm install
pnpm dev        # starts the web shell on http://localhost:3000
```

Current state (Day 1): `apps/web` is the Next.js starter shell (the NorthPixel Studio mock screens arrive in Week 1 Day 6). The NestJS API (port 4000), FastAPI AI service (port 8000) and Python worker arrive in Week 1 Days 4 to 6. `pnpm infra:up` (PostgreSQL + pgvector, Redis, MinIO) arrives on Day 2. The full 13-week plan is in [docs/all-weeks-build-checklist.md](docs/all-weeks-build-checklist.md).

| Command             | What it does                                       |
| ------------------- | -------------------------------------------------- |
| `pnpm dev`          | Start all apps in dev mode (Turbo)                 |
| `pnpm build`        | Build all apps and packages                        |
| `pnpm lint`         | Lint all apps and packages (ESLint, zero warnings) |
| `pnpm check-types`  | Typecheck all apps and packages                    |
| `pnpm format`       | Format with Prettier                               |
| `pnpm format:check` | Verify formatting without writing                  |

Ports used by the finished stack:

| Service               | Port                 |
| --------------------- | -------------------- |
| Web (Next.js)         | 3000                 |
| NestJS API            | 4000                 |
| FastAPI AI service    | 8000 (internal only) |
| PostgreSQL + pgvector | 5432                 |
| Redis                 | 6379                 |
| MinIO API / console   | 9000 / 9001          |

## Repo layout

```text
apps/web        Next.js dashboard, chat, documents, analytics screens
apps/api        NestJS core API: auth, permissions, collections, documents
apps/ai         FastAPI AI service: retrieval, answers, evals (internal only)
apps/worker     Python ingestion worker on Redis Streams
packages/       Shared contracts, UI, database schema, eslint/typescript/prettier config
docs/           Source of truth: spec, ADRs, schema, checklists, diagrams
demo-data/      NorthPixel Studio fictional agency documents (12 files)
evals/          100-question golden dataset
```

![System architecture](docs/images/Agency_Knowledge_OS_Architecture.png)

Docs are the source of truth: start at [docs/README.md](docs/README.md). Agent setup and guardrails: [SETUP.md](SETUP.md).

## Follow along

I share what I build, what breaks, and what I learn. Every day.

- LinkedIn: https://www.linkedin.com/in/abdul-halim123
- X: https://x.com/abdulhalim_dev
- Portfolio: https://iamhalim.xyz

Star this repo if you want to follow the code, not only the posts.
