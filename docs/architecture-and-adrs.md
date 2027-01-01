# Agency Knowledge OS: Repo Structure and Architecture ADRs

**Date:** 17 December 2026
**Owner:** Md. Abdul Halim
**Related spec:** Agency Knowledge OS MVP Spec
**Status:** Accepted for MVP build, Halim approved recommended approach on 17 December 2026

## 1. Architecture in one page

Agency Knowledge OS will be built as a **pnpm and Turborepo monorepo** with three applications and shared packages.

- **Next.js web app:** Product UI, dashboard, chat, documents, analytics and eval screens.
- **NestJS core API:** Business truth. Auth, organizations, roles, collections, document metadata, permissions, audit logs, usage limits and analytics.
- **FastAPI AI service:** Document parsing, chunking, embeddings, retrieval, reranking, LLM answers and evals.
- **PostgreSQL with pgvector:** Single source of truth for business data, chunks, embeddings, full-text search, conversations, feedback and eval results.
- **Redis:** Queues, rate limits, cache, job status and idempotency keys.
- **Object storage:** Uploaded source files. S3-compatible storage (Cloudflare R2) in production, local storage in development.

Core rule:

> NestJS owns business truth. FastAPI owns AI processing. Next.js owns user experience. PostgreSQL is the source of truth. Redis is for speed and jobs.

The browser never calls FastAPI directly.
NestJS validates the user, organization, role and collection access first.
Then NestJS calls FastAPI with a service token and allowed collection IDs.

## 2. System diagram

![System architecture: Next.js web, NestJS API, FastAPI AI service, PostgreSQL, Redis, object storage and the Python worker](./images/Agency_Knowledge_OS_Architecture.png)

```mermaid
flowchart LR
  User["Agency team member"] --> Web["Next.js Web App"]
  Web --> API["NestJS Core API"]
  API --> DB[("PostgreSQL + pgvector")]
  API --> Redis[("Redis")]
  API --> Storage["Object Storage"]
  API --> AI["FastAPI AI Service"]
  Redis --> Worker["Python Ingestion Worker"]
  Worker --> Storage
  Worker --> DB
  AI --> DB
  AI --> LLM["LLM and Embedding Provider"]
  Worker --> LLM
```

## 3. Main data flows

![RAG pipeline: upload, ingestion, chunking, embeddings, hybrid retrieval, reranking and cited answer](./images/Agency_Knowledge_OS_RAG_Pipeline.png)

### 3.1 Document upload and ingestion

1. Admin uploads a document in Next.js.
2. NestJS validates auth, role, organization, collection, file type and file size.
3. NestJS stores the file in object storage.
4. NestJS creates document metadata in PostgreSQL with status `uploaded`.
5. NestJS creates an ingestion job in Redis through BullMQ or a queue bridge.
6. Python worker reads the job, downloads the file and extracts text.
7. Worker chunks the text with metadata such as page, heading, collection and document version.
8. Worker generates embeddings and stores chunks in PostgreSQL.
9. Document status becomes `ready` or `failed` with a clear reason.
10. Web app shows status updates through polling in MVP. Server-sent events can come later.

Queue note:
BullMQ is natural for NestJS.
Python worker consumption needs a clean bridge.
MVP option A: NestJS writes job records in PostgreSQL and Redis list or stream, Python worker consumes with a small typed client.
MVP option B: Use Redis Streams for ingestion jobs and BullMQ only for NestJS-side jobs.
Decision for MVP: **Redis Streams for cross-language ingestion and eval jobs**. BullMQ can still be used inside NestJS for email or cleanup jobs if needed.

### 3.2 Chat answer flow

![Chat sequence: permission check in NestJS, internal FastAPI call, hybrid retrieval, streamed answer with citations](./images/Agency_Knowledge_OS_Chat_Sequence.png)

1. User asks a question in Next.js.
2. NestJS checks auth, organization, membership, rate limit and usage limit.
3. NestJS resolves allowed collection IDs for the user.
4. NestJS calls FastAPI internal chat endpoint with question, organization ID, allowed collection IDs and conversation context.
5. FastAPI runs hybrid retrieval. Vector search plus PostgreSQL full-text search.
6. FastAPI reranks results and checks source strength.
7. If sources are weak, FastAPI returns a refusal state.
8. If sources are strong, LLM generates an answer from selected chunks only.
9. Answer streams back through NestJS to Next.js with citations.
10. NestJS or FastAPI stores message, citations, latency, token use and estimated cost according to table ownership rules.

### 3.3 Eval flow

1. Admin starts an eval run.
2. NestJS checks permission and creates an eval job.
3. Python worker loads golden questions.
4. Worker runs retrieval and answer generation for each question.
5. Worker scores accuracy, citation correctness, refusal correctness, latency and cost.
6. Results are stored in PostgreSQL.
7. Next.js shows latest metrics and comparison with previous run.

## 4. Repo structure

Recommended repo name: `agency-knowledge-os`

![Monorepo structure: apps, packages, docs, infra and CI folders](./images/Agency_Knowledge_OS_Monorepo.png)

```text
agency-knowledge-os/
  README.md
  AGENTS.md
  SETUP.md
  package.json
  pnpm-workspace.yaml
  turbo.json
  .gitignore
  .editorconfig
  .nvmrc
  .env.example
  .prettierignore
  .mcp.json

  apps/
    web/
      package.json
      next.config.ts
      tsconfig.json
      public/
      src/
        app/
          (auth)/
            login/
            register/
          (dashboard)/
            dashboard/
            chat/
            documents/
            collections/
            review-queue/
            analytics/
            evals/
            team/
            settings/
            audit-log/
          api/
            health/
          layout.tsx
          globals.css
        components/
          layout/
          chat/
          documents/
          analytics/
          evals/
          forms/
        features/
          auth/
          organizations/
          collections/
          documents/
          chat/
          feedback/
          analytics/
          evals/
        lib/
          api-client.ts
          auth.ts
          env.ts
          errors.ts
          format.ts
        hooks/
        styles/
        tests/
          unit/
          integration/
          e2e/

    api/
      package.json
      nest-cli.json
      tsconfig.json
      src/
        main.ts
        app.module.ts
        config/
          env.schema.ts
          app.config.ts
        common/
          decorators/
          filters/
          guards/
          interceptors/
          pipes/
          errors/
          logging/
          pagination/
        modules/
          auth/
          users/
          organizations/
          memberships/
          collections/
          documents/
          conversations/
          feedback/
          review-items/
          analytics/
          evals/
          audit-logs/
          usage/
          health/
        infrastructure/
          database/
          redis/
          queue/
          storage/
          ai-client/
          mail/
        jobs/
          cleanup.job.ts
          stale-document.job.ts
      test/
        unit/
        integration/
        e2e/

    ai/
      pyproject.toml
      uv.lock
      README.md
      src/
        agency_ai/
          __init__.py
          main.py
          config.py
          logging.py
          errors.py
          api/
            health.py
            ingest.py
            search.py
            chat.py
            evals.py
          domain/
            models.py
            citations.py
            refusal.py
            scoring.py
          services/
            extraction.py
            chunking.py
            embeddings.py
            retrieval.py
            reranking.py
            answer_generation.py
            eval_runner.py
          infrastructure/
            database.py
            redis_client.py
            storage.py
            llm_client.py
            embedding_client.py
      tests/
        unit/
        integration/
        evals/

    worker/
      pyproject.toml
      uv.lock
      README.md
      src/
        agency_worker/
          __init__.py
          main.py
          config.py
          logging.py
          consumer.py
          jobs/
            ingestion.py
            eval.py
          infrastructure/
            database.py
            redis_client.py
            storage.py
            llm_client.py
            embedding_client.py
      tests/
        unit/
        integration/

  packages/
    contracts/
      package.json
      src/
        index.ts
        auth.ts
        organizations.ts
        collections.ts
        documents.ts
        chat.ts
        feedback.ts
        analytics.ts
        evals.ts
        errors.ts
        ids.ts
      tests/
        type-tests.ts
        contracts.test.ts

    ui/
      package.json
      src/
        index.ts
        components/
          button.tsx
          input.tsx
          card.tsx
          table.tsx
          badge.tsx
          dialog.tsx
          empty-state.tsx
          loading-state.tsx
        tokens.css

    eslint-config/
      package.json
      base.js
      next.js
      react-internal.js

    typescript-config/
      package.json
      base.json
      nextjs.json
      react-library.json

    prettier-config/
      package.json
      index.json

    database/
      package.json
      drizzle.config.ts
      src/
        schema/
          users.ts
          organizations.ts
          collections.ts
          documents.ts
          chunks.ts
          conversations.ts
          feedback.ts
          evals.ts
          audit-logs.ts
        client.ts
        seed.ts
      migrations/
      sql/
        extensions.sql
        indexes.sql
        search.sql

  docs/
    README.md
    mvp-spec.md
    architecture-and-adrs.md
    database-schema.md
    all-weeks-build-checklist.md
    build-in-public-plan.md
    competitor-comparison.md
    validation-interview-guide.md
    images/
      (8 architecture diagrams referenced from the markdown files)

  demo-data/
    northpixel-studio/
      12 demo documents + manifest.json

  evals/
    northpixel_golden_dataset.jsonl
    northpixel_golden_dataset.csv
    README.md

  .commandcode/
    settings.json
    settings.local.json (gitignored)
    hooks/
    skills/
    agents/
    dbhub.toml

  infra/
    docker/
      web.Dockerfile
      api.Dockerfile
      ai.Dockerfile
      worker.Dockerfile
    compose/
      docker-compose.yml
      docker-compose.dev.yml
    scripts/
      setup.sh
      seed-demo.sh
      backup-db.sh
      restore-db.sh

  .github/
    workflows/
      ci.yml
      eval-smoke.yml
      docker-build.yml
    pull_request_template.md
    ISSUE_TEMPLATE/
      feature.md
      bug.md
      adr.md
```

## 5. Tooling choices

| Area                  | Choice                                          | Reason                                                    |
| --------------------- | ----------------------------------------------- | --------------------------------------------------------- |
| Monorepo              | pnpm workspaces + Turborepo                     | Fast, common in TypeScript teams, good caching            |
| TypeScript            | Strict mode everywhere                          | Senior-level safety and shared contracts                  |
| Validation            | Zod in TypeScript, Pydantic in Python           | Runtime safety at API boundaries                          |
| Web                   | Next.js App Router + React                      | Server-first UI, streaming, SEO-ready public pages later  |
| Styling               | Tailwind CSS + shared UI package                | Fast product UI with design tokens                        |
| Core API              | NestJS modular monolith                         | Clear modules, guards, interceptors and testability       |
| AI service            | FastAPI + Python + uv                           | Strong AI ecosystem, typed async service                  |
| Database              | PostgreSQL + pgvector                           | One database for business data, search and vectors        |
| TS database layer     | Drizzle ORM + raw SQL where needed              | Good SQL control for search, indexes and pgvector         |
| Python database layer | SQLAlchemy async or asyncpg                     | Async access for AI service and workers                   |
| Queue                 | Redis Streams for cross-language jobs           | NestJS and Python can both produce or consume             |
| Cache and limits      | Redis                                           | Rate limits, cache, idempotency and job status            |
| File storage          | S3-compatible storage, MinIO locally            | Production-ready without locking to one cloud early       |
| Tests TS              | Vitest, Testing Library, Playwright             | Unit, component and end-to-end coverage                   |
| Tests Python          | pytest, httpx                                   | Service and pipeline testing                              |
| CI                    | GitHub Actions                                  | Type check, lint, tests, Docker build and eval smoke test |
| Deployment MVP        | Docker Compose on one VPS or managed containers | Low cost, simple operations, enough for pilot             |

## 6. Local ports and environment

| Service            | Port |
| ------------------ | ---- |
| Web                | 3000 |
| NestJS API         | 4000 |
| FastAPI AI service | 8000 |
| PostgreSQL         | 5432 |
| Redis              | 6379 |
| MinIO API          | 9000 |
| MinIO console      | 9001 |

### Environment variables

```text
DATABASE_URL=
REDIS_URL=
JWT_ACCESS_SECRET=
JWT_REFRESH_SECRET=
AI_SERVICE_URL=
AI_SERVICE_TOKEN=
LLM_PROVIDER=
LLM_MODEL=
EMBEDDING_PROVIDER=
EMBEDDING_MODEL=
STORAGE_ENDPOINT=
STORAGE_BUCKET=
STORAGE_ACCESS_KEY=
STORAGE_SECRET_KEY=
NEXT_PUBLIC_API_URL=
APP_URL=
```

Rules:

- `.env.example` contains names only, never real secrets.
- Each app validates environment at startup.
- Missing or invalid config fails fast.
- Secrets never appear in logs, analytics or error responses.

## 7. Package and module rules

### Shared contracts package

`packages/contracts` owns TypeScript API contracts shared by web and NestJS.

Rules:

- No business logic in contracts.
- Zod schemas live beside inferred TypeScript types.
- Branded IDs for organization, user, document, collection and conversation.
- Error response shape is defined once.
- Contract changes require tests.

### UI package

`packages/ui` owns reusable visual primitives.

Rules:

- No API calls in UI package.
- No organization or permission logic in UI package.
- Components must support keyboard use and visible focus.
- Product-specific components stay in `apps/web`.

### Database package

`packages/database` owns TypeScript schema and migrations.

Rules:

- NestJS is the migration owner for shared schema.
- FastAPI may read and write AI tables through SQLAlchemy or asyncpg.
- FastAPI must not create competing migrations for the same tables.
- Raw SQL files document extensions, special indexes and search functions.

### NestJS modules

Each module should follow this shape where useful:

```text
modules/documents/
  documents.module.ts
  documents.controller.ts
  documents.service.ts
  documents.repository.ts
  dto/
  policies/
  tests/
```

Rules:

- Controller handles HTTP only.
- Service owns business rules and permission checks.
- Repository owns database queries.
- Guards handle coarse access. Service layer still checks resource permission.
- Audit log writes happen for sensitive actions.

### FastAPI layers

Rules:

- API routes validate input and call services.
- Services own chunking, retrieval, answer and eval logic.
- Infrastructure owns database, Redis, storage and provider clients.
- Domain models define citations, refusal states and scoring.
- Provider-specific LLM code stays behind a client interface.

## 8. Table ownership

| Table group                       | Owner      | Writer                                                         |
| --------------------------------- | ---------- | -------------------------------------------------------------- |
| users, organizations, memberships | NestJS     | NestJS                                                         |
| collections, collection\_access   | NestJS     | NestJS                                                         |
| documents metadata                | NestJS     | NestJS, worker updates status through controlled path          |
| document\_chunks, embeddings      | AI service | Python worker                                                  |
| conversations, messages           | NestJS     | NestJS, with AI answer payload                                 |
| message\_citations                | NestJS     | NestJS from AI response                                        |
| feedback, review\_items           | NestJS     | NestJS                                                         |
| eval datasets and runs            | Shared     | NestJS creates run, Python worker writes results               |
| usage\_events                     | Shared     | NestJS records request, AI service returns token and cost data |
| audit\_logs                       | NestJS     | NestJS                                                         |

If table ownership becomes confusing, the fix is a clearer contract, not direct writes from everywhere.

## 9. ADR summary

| ADR  | Decision                                                                 | Status   |
| ---- | ------------------------------------------------------------------------ | -------- |
| 0001 | Use pnpm and Turborepo monorepo                                          | Accepted |
| 0002 | Modular monolith plus separate AI service                                | Accepted |
| 0003 | Strict service boundaries between Next.js, NestJS and FastAPI            | Accepted |
| 0004 | PostgreSQL with pgvector instead of separate vector database             | Accepted |
| 0005 | Redis for queues, cache, rate limits and idempotency                     | Accepted |
| 0006 | JWT access token plus rotating refresh token in httpOnly cookie          | Accepted |
| 0007 | Shared database multi-tenancy with organization ID and permission checks | Accepted |
| 0008 | Hybrid RAG with reranking, citations and refusal                         | Accepted |
| 0009 | Evals as a product feature and CI smoke gate                             | Accepted |
| 0010 | Docker-first deployment and S3-compatible storage                        | Accepted |

## 10. ADR 0001: Use pnpm and Turborepo monorepo

**Status:** Accepted
**Date:** 17 December 2026

### Context

The product has a Next.js app, NestJS API, Python AI service, shared TypeScript contracts and shared UI. Separate repos would slow contract changes and make the 90-day build harder to manage.

### Decision

Use one monorepo with pnpm workspaces and Turborepo for TypeScript apps and packages. Python service lives in the same repo with its own `pyproject.toml` and `uv` workflow.

### Consequences

Good:

- Shared contracts change in one pull request.
- One place for spec, ADRs, demo data and eval dataset.
- CI can run affected checks.

Tradeoff:

- Repo setup needs discipline.
- Python tooling is separate from pnpm and must be documented clearly.

## 11. ADR 0002: Modular monolith plus separate AI service

**Status:** Accepted
**Date:** 17 December 2026

### Context

The MVP needs auth, organizations, permissions, documents, analytics and AI processing. Full microservices would add deployment and debugging cost before product validation.

### Decision

Build NestJS as a modular monolith for business logic. Build FastAPI as a separate AI service because Python is stronger for document processing, embeddings, retrieval and evals.

### Consequences

Good:

- Business logic stays coherent.
- AI code uses the right ecosystem.
- Deployment stays simple enough for pilot.

Tradeoff:

- Two backend runtimes must be operated.
- Internal API contract must be versioned and tested.

## 12. ADR 0003: Strict service boundaries

**Status:** Accepted
**Date:** 17 December 2026

![Permission flow: user request, NestJS auth and collection access check, then FastAPI with allowed collection IDs](./images/Agency_Knowledge_OS_Permission_Flow.png)

### Context

If the browser calls the AI service directly, permission checks can be bypassed. If Next.js owns too much business logic, rules become duplicated.

### Decision

- Browser calls Next.js and NestJS only.
- NestJS validates user, organization, role, collection access, rate limit and usage limit.
- NestJS calls FastAPI with service token and allowed collection IDs.
- FastAPI never trusts client-supplied permission data.

### Consequences

Good:

- Permission logic has one business owner.
- AI service stays internal.
- Audit and usage tracking are consistent.

Tradeoff:

- Chat streaming must pass through NestJS carefully.
- Extra internal hop adds small latency.

## 13. ADR 0004: PostgreSQL with pgvector

**Status:** Accepted
**Date:** 17 December 2026

### Context

The MVP needs relational data, tenant filtering, full-text search, JSON metadata and vector search. A separate vector database would add sync and permission complexity.

### Decision

Use PostgreSQL as the single database. Use pgvector for embeddings and PostgreSQL full-text search for keyword retrieval. Use hybrid search with reranking.

### Consequences

Good:

- Tenant and permission filters stay in SQL.
- One backup and restore story.
- Lower cost and simpler operations.

Tradeoff:

- Very large vector workloads may later need a dedicated search system.
- Index tuning must be learned and measured.

## 14. ADR 0005: Redis for queues, cache, rate limits and idempotency

**Status:** Accepted
**Date:** 17 December 2026

### Context

Document ingestion and evals are slow background jobs. Chat and auth endpoints need rate limits. Repeated dashboard reads can be cached. Retries must not duplicate chunks or jobs.

### Decision

Use Redis for:

- Redis Streams for cross-language ingestion and eval jobs.
- Rate limiting counters.
- Short-lived cache with clear TTL and invalidation.
- Idempotency keys for upload, ingestion retry and eval run creation.
- Job status and lightweight events.

PostgreSQL remains the source of truth for job state that matters.

### Consequences

Good:

- Slow work leaves the request path.
- Abuse and cost spikes are easier to control.
- Retry behavior can be made safe.

Tradeoff:

- Cache invalidation must be designed per feature.
- Redis data loss must not lose business truth.

## 15. ADR 0006: Auth and sessions

**Status:** Accepted
**Date:** 17 December 2026

### Context

The product is a multi-tenant SaaS dashboard. Auth must be secure, simple for MVP and ready for organization switching.

### Decision

Use short-lived JWT access tokens and rotating refresh tokens stored in httpOnly secure cookies. Store refresh token hashes server-side so logout and revocation work. NestJS owns auth.

### Consequences

Good:

- Browser does not expose refresh token to JavaScript.
- Logout and token theft response are possible.
- Organization context is checked on the server.

Tradeoff:

- Cookie, CORS and CSRF settings must be handled carefully.
- Mobile app auth would need a later decision.

## 16. ADR 0007: Multi-tenancy model

**Status:** Accepted
**Date:** 17 December 2026

### Context

Each agency workspace must be isolated. Finance and HR collections may be restricted inside the same workspace.

### Decision

Use shared database and shared schema multi-tenancy. Every tenant-owned table has `organization_id`. Every query filters by organization. Collection access is checked in NestJS service layer and passed to FastAPI as allowed collection IDs. Row-level security can be added as defense in depth after core permission tests pass.

### Consequences

Good:

- Simple operations and lower cost.
- Cross-workspace analytics for product owner is easier later.
- Permission tests can target one model.

Tradeoff:

- A missing organization filter is a serious bug.
- Large enterprise isolation requirements would need a later architecture.

Required tests:

- User from Organization A cannot read Organization B documents.
- Member cannot search restricted collection chunks.
- Direct document API access returns forbidden for restricted users.
- Chat citations never include restricted document excerpts.

## 17. ADR 0008: Hybrid RAG with reranking, citations and refusal

**Status:** Accepted
**Date:** 17 December 2026

### Context

Agency answers must be trusted. Vector search alone can miss exact policy terms, prices, names and checklist items. LLM answers without citations are hard to verify.

### Decision

Use hybrid retrieval:

1. Vector search with pgvector.
2. Keyword search with PostgreSQL full-text search.
3. Merge and rerank results.
4. Check source strength.
5. Generate answer from selected chunks only.
6. Return citations for important claims.
7. Refuse when sources are weak, missing or restricted.

### Consequences

Good:

- Better recall for exact terms and semantic questions.
- Users can verify answers.
- Refusal reduces hallucination risk.

Tradeoff:

- Retrieval tuning takes time.
- Eval dataset is required to know if changes help.

## 18. ADR 0009: Evals as product feature and CI smoke gate

**Status:** Accepted
**Date:** 17 December 2026

### Context

Prompt, chunking, embedding or model changes can silently reduce answer quality. Clients and hiring managers will ask how quality is proven.

### Decision

Build evals into the product. Maintain a 100-question golden dataset for the fictional NorthPixel Studio agency. Store eval runs and results. Run a small eval smoke set in CI when retrieval, prompt or model code changes. Full eval runs happen manually or on schedule because of cost.

### Consequences

Good:

- Quality becomes measurable.
- Demo and case study get real numbers.
- Regressions are caught earlier.

Tradeoff:

- Golden dataset needs maintenance.
- Eval runs cost money and time.

## 19. ADR 0010: Deployment and storage

**Status:** Accepted
**Date:** 17 December 2026

![Deployment: Docker Compose on one VPS with reverse proxy, public web and API, private AI service and worker](./images/Agency_Knowledge_OS_Deployment.png)

### Context

MVP needs low cost, simple operations and a credible production story. Kubernetes is too much for the first pilot.

### Decision

Use Docker images for web, API, AI service and worker. Use Docker Compose for local development and first pilot deployment on a VPS or managed container platform. Use S3-compatible object storage for uploaded files, with MinIO locally.

### Consequences

Good:

- Local and production environments stay close.
- Cost stays controlled.
- Backup and restore can be practiced early.

Tradeoff:

- Scaling beyond pilot needs a later platform decision.
- VPS operations require patching, monitoring and backup discipline.

## 20. CI gates

Every pull request should run:

- TypeScript type check.
- Lint and format check.
- Unit tests for changed packages.
- Contract tests.
- Python type check and pytest for AI service changes.
- Docker build for changed apps.
- Tenant isolation integration tests for API changes.
- Eval smoke test for retrieval, prompt or model changes.

Merge rule:
No merge if tenant isolation, auth or contract tests fail.

## 21. Testing strategy

| Layer              | Tools                             | Focus                                                |
| ------------------ | --------------------------------- | ---------------------------------------------------- |
| TypeScript unit    | Vitest                            | Contracts, API client, utility logic                 |
| React component    | Testing Library                   | Forms, chat states, document states                  |
| NestJS integration | Vitest or Jest with test database | Auth, permissions, tenant isolation                  |
| Python unit        | pytest                            | Chunking, refusal, scoring, retrieval helpers        |
| Python integration | pytest + httpx                    | Ingestion, search, chat internal API                 |
| End-to-end         | Playwright                        | Login, upload, ask, citation, feedback, review queue |
| Evals              | Golden dataset runner             | Accuracy, citation, refusal, latency, cost           |

Test the risky parts first:
auth, permissions, tenant isolation, ingestion retry, document delete, refusal and eval scoring.

## 22. Bootstrap sequence

### Step 1: Repo foundation

- Create monorepo with pnpm and Turborepo.
- Add shared TypeScript, ESLint and Prettier config.
- Add `packages/contracts` and `packages/ui`.
- Add docs folder with spec and ADRs.
- Add Docker Compose for PostgreSQL, Redis and MinIO.

### Step 2: Web shell

- Create Next.js app.
- Build dashboard layout and mock screens.
- Use NorthPixel Studio demo data.
- Add component tests for key states.

### Step 3: Core API foundation

- Create NestJS app.
- Add config validation, logging, error format and health check.
- Add database package and first migrations.
- Add auth and organization modules.

### Step 4: Documents and permissions

- Collections and collection access.
- Document upload metadata and storage.
- Ingestion job creation.
- Permission and tenant isolation tests.

### Step 5: AI service foundation

- Create FastAPI app with uv.
- Add health, config, logging and internal auth.
- Add extraction, chunking and embedding pipeline.
- Add worker for ingestion jobs.

### Step 6: Chat and evals

- Hybrid retrieval and reranking.
- Streaming answer with citations and refusal.
- Feedback and review queue.
- Golden dataset and eval dashboard.

### Step 7: Hardening

- CI gates, Dockerfiles and deployment runbook.
- Backup and restore test.
- Security checklist and prompt injection tests.
- Demo video and case study.

## 23. AGENTS.md guidance for coding agents

The repo should include an `AGENTS.md` file for Claude Code and other coding agents.

It should state:

- Read the MVP spec and relevant ADR before changing architecture.
- Do not bypass NestJS permission checks.
- Do not call FastAPI from the browser.
- Every tenant query must filter by `organization_id`.
- Add or update tests for auth, permission, ingestion and refusal changes.
- Do not add a new framework without an ADR.
- Keep sentences and comments clear. Avoid long dashes in user-facing copy.
- Run type check, lint and relevant tests before claiming work is done.

## 24. Architecture decisions locked (17 December 2026)

Halim approved the recommended approach for all open decisions.

1. **LLM and embedding provider: OpenAI first.** Embeddings use `text-embedding-3-small` at 1536 dimensions. Answer model is config-driven, small fast tier by default, chosen by eval bakeoff in Week 10. All provider calls sit behind FastAPI client interfaces, so Anthropic or another provider can be added without touching retrieval or permission code.
2. **Reranker: none paid in MVP.** Start with reciprocal rank fusion of vector and keyword results plus a source-strength threshold for refusal. Add a hosted reranker only if golden dataset retrieval metrics miss target after chunking and hybrid tuning.
3. **File storage: S3-compatible.** MinIO locally, Cloudflare R2 or equivalent S3-compatible storage for pilot. Storage keys in database, never public URLs.
4. **Deployment: Docker Compose on one VPS for pilot.** Web, API, AI service, worker, PostgreSQL and Redis as containers, daily database backup copied off the server. Move to managed PostgreSQL before the first paying pilot if backup restore testing shows any weakness.
5. **Row-level security: Week 12 hardening.** Service-layer checks, allowed-collection retrieval filtering and tenant isolation tests come first. RLS is defense in depth after those pass.
6. **Chat streaming: server-sent events through NestJS.** One-way streaming fits token delivery, keeps auth and permission checks in NestJS, and avoids WebSocket connection management in MVP.
7. **Upload permission: owners and admins by default.** Members upload only where collection_access explicitly grants write.

## 25. Final architecture position

This architecture is intentionally boring in the right places.
One repo. One database. Clear service boundaries. Measured AI quality.

The advanced part is not adding more tools.
The advanced part is making permissions, retrieval, citations, evals, cost and reliability work together in a real agency product.
