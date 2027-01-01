# Agency Knowledge OS: All Weeks Build Checklist (Day by Day)

13 weeks, 1 January to 31 March 2027. One capstone, built in dependency order. Foundation first, permission before chat, evals before claims.

Every weekly goal is broken into daily checkbox tasks. Each task carries the concrete info needed to do it: commands, file paths, table names, endpoints, ports and test names. Full context lives in [mvp-spec.md](./mvp-spec.md), [database-schema.md](./database-schema.md) and [architecture-and-adrs.md](./architecture-and-adrs.md).

## Rules for every week

- CI stays green.
- No feature without a test for its permission case.
- Browser never calls FastAPI. Only NestJS calls FastAPI, with the service token.
- Drizzle owns migrations. FastAPI writes AI tables only.
- Nothing public is posted without Halim approval.

## Weekly time budget

12 to 15 hours per week standard, 8 hours minimum, no zero weeks. If a week slips, cut scope from the end of that week, never cut tests. Each week ends with a review day: demo the goal in 2 minutes, record proof, note numbers.

## Ports

| Service               | Port |
| --------------------- | ---- |
| Web (Next.js)         | 3000 |
| NestJS API            | 4000 |
| FastAPI AI service    | 8000 |
| PostgreSQL (pgvector) | 5432 |
| Redis                 | 6379 |
| MinIO API             | 9000 |
| MinIO console         | 9001 |

## Week 1: Bootstrap Foundation

- Learning focus: TypeScript type system depth.
- Week goal: Monorepo, infra, contracts, API/AI/web skeletons, CI green, first isolation test.
- Done when: week goal demoable in 2 minutes and CI green.

### Daily tasks

- [ ] **Day 1: Repo foundation.** Init pnpm workspaces + Turborepo. Create folders: `apps/web`, `apps/api`, `apps/ai`, `apps/worker`, `packages/contracts`, `packages/ui`, `packages/eslint-config`, `packages/typescript-config`, `packages/prettier-config`, `docs/`, `demo-data/`, `evals/`. Copy the spec, ADRs, schema and diagrams from `docs/`. Copy the 12 NorthPixel demo documents into `demo-data/northpixel-studio/`. Add `AGENTS.md` with the rules: read spec and ADRs first, never bypass NestJS permission checks, browser never calls FastAPI, Drizzle owns migrations, FastAPI writes AI tables only. Shared config: TypeScript in `packages/typescript-config`, ESLint in `packages/eslint-config` (with `eslint-config-prettier`), Prettier in `packages/prettier-config` referenced from root `package.json`, plus `.prettierignore` and `format:check`. Add `.gitignore`, `.env.example` (names only, never real secrets), `README.md` with architecture diagram, ports and run instructions. Commit: `chore: monorepo foundation`.
- [ ] **Day 2: Local infrastructure.** Write `docker-compose.yml` with PostgreSQL (pgvector image), Redis, MinIO. Named volumes so data survives restarts. Health checks on every service. Create `.env` from `.env.example`, never commit `.env`. Verify pgvector: connect and run `CREATE EXTENSION IF NOT EXISTS vector;`. Verify Redis with `redis-cli ping`, MinIO console at port 9001. Root scripts: `pnpm infra:up`, `pnpm infra:down`, `pnpm infra:logs`. Done when `pnpm infra:up` starts all three healthy and a restart keeps the data.
- [ ] **Day 3: Shared contracts.** In `packages/contracts`, Zod schemas: `Organization`, `Member`, `Collection`, `Document`, `ChatRequest`, `ChatAnswer`, `Citation`, `ApiError`. SSE event shapes: `token`, `citation`, `done`, `error`. Error codes enum: `FORBIDDEN_COLLECTION`, `NO_SOURCE_FOUND`, `RATE_LIMITED`. Export TypeScript types from schemas, no hand-written duplicates. One unit test: valid chat request parses, invalid one fails. Done when web and API both import `@agency/contracts` and typecheck passes.
- [ ] **Day 4: NestJS API skeleton.** Scaffold in `apps/api`. Config module with env validation, fail fast on missing env vars. Structured logging, global error format matching `ApiError`, request ID on every log line. `GET /health` returns API, database and Redis status. Add Drizzle, connect to PostgreSQL. Migration 1 (tenancy): `users`, `organizations`, `organization_members` per the schema doc. Seed script: NorthPixel Studio org with one owner, one admin, one member, one viewer, idempotent by slug and email. Vitest first test: health endpoint returns 200. Done when API starts on port 4000, migration runs from empty database, seed creates NorthPixel users.
- [ ] **Day 5: FastAPI AI skeleton.** Scaffold in `apps/ai` with uv. Config from env, structured logging, `GET /health`. Internal auth: every route except health requires the service token header (`AI_SERVICE_TOKEN`), wrong token returns 401. Stub `POST /internal/retrieve` accepting allowed collection IDs, returns empty list. pytest tests: health passes, missing token fails, stub retrieve returns empty. Confirm the browser has no route to FastAPI. Done when FastAPI runs on port 8000, token check works, tests pass.
- [ ] **Day 6: Next.js web shell.** Scaffold in `apps/web` with TypeScript and Tailwind. Dashboard layout: sidebar, top bar, organization switcher placeholder. Mock screens with NorthPixel data: Documents, Collections, Chat, Review Queue, Evals. Chat screen shows a fake answer with citations and one refusal state, mock only. Loading, empty and error states for Documents. Component tests for the citation card and refusal state. Done when web runs on port 3000 and all five screens render.
- [ ] **Day 7: CI, first security test, review.** GitHub Actions: install, lint, typecheck, unit tests for web, API, contracts. Python job: uv sync, ruff, pytest for `apps/ai`. No continue-on-error. First tenant-isolation test: member without Finance access must not see the Finance Restricted collection in the collections list response. Root `pnpm dev` starts web, API and AI together through Turborepo. Update README: run commands, ports table, architecture diagram. Record a 2-minute screen capture. Write the Week 2 plan.

## Week 2: Auth and Organizations

- Learning focus: TypeScript architecture and async patterns.
- Week goal: Real login, organizations, roles, member management.
- Done when: week goal demoable in 2 minutes and CI green.

### Daily tasks

- [ ] **Day 1: Auth module core.** `POST /auth/register`, `POST /auth/login`. Password hashing with Argon2id. JWT access token (short-lived) plus refresh token, stored in httpOnly secure cookies. Refresh token hashes stored server-side so revocation works.
- [ ] **Day 2: Token rotation and rate limits.** `POST /auth/refresh` with refresh token rotation (old token invalidated on use). `POST /auth/logout` invalidates the stored hash. Rate limit on auth endpoints with Redis counters.
- [ ] **Day 3: Organization CRUD.** `GET /organizations` (my workspaces), `POST /organizations`. Slug unique and immutable after creation. Creator gets `owner` role on create. Org settings jsonb (answer language, refusal threshold overrides).
- [ ] **Day 4: Member management.** `POST /organizations/:id/members/invite` with expiring invite token, accept-invite flow, `PATCH /organizations/:id/members/:memberId/role`. Service-layer rule: an organization always keeps at least one active owner.
- [ ] **Day 5: RBAC and request context.** Guard enforcing `owner`, `admin`, `member`, `viewer` in NestJS. Current-user and current-organization context resolved on every request. Roles per schema doc: `owner`, `admin`, `member`, `viewer`; member status: `invited`, `active`, `suspended`.
- [ ] **Day 6: Web auth screens.** Login, register, organization switcher and members screen wired to the API through `@agency/contracts`. Clear error states for wrong password, expired session, no permission.
- [ ] **Day 7: Tests, audit, review.** Tests: wrong password, expired refresh, member cannot invite, cross-org access denied. Audit log entries for login, invite and role change (append-only `audit_logs`). Demo the goal in 2 minutes, record proof.

## Week 3: Collections and Permissions

- Learning focus: React advanced patterns.
- Week goal: Collection-level access, the security core of the product.
- Done when: week goal demoable in 2 minutes and CI green.

### Daily tasks

- [ ] **Day 1: Migration 2 (knowledge).** Drizzle migration: `collections`, `collection_access`, `documents`, `ingestion_jobs` exactly per [database-schema.md](./database-schema.md), including the checked-text status fields and indexes.
- [ ] **Day 2: Collection CRUD.** Create, rename, archive (soft delete via `deleted_at`). Visibility: `org` (all members) or `restricted` (access list only). Unique partial index on (`organization_id`, lower(name)) where deleted_at is null. Default agency collections: Operations, Client Delivery, Engineering, Design, Sales, HR, Finance.
- [ ] **Day 3: Access grants.** `collection_access` rows by role or by user, with `read`, `write`, `manage` permission. Check constraint: exactly one of subject_role, subject_user_id set, matching subject_type. `PATCH /collections/:id/access` endpoint with audit log on change.
- [ ] **Day 4: Allowed-collections resolver.** One service in NestJS, the single source used everywhere (chat, retrieval, document list). Upload permission rule: owner/admin by default, member only where collection_access explicitly grants `write`.
- [ ] **Day 5: Web collections screen.** Collection list, visibility editor, member access editor, permission badges.
- [ ] **Day 6: Permission tests.** Viewer read-only. Member blocked from Finance Restricted. Admin grant then revoke works and takes effect immediately. Permission matrix from the spec implemented as test cases.
- [ ] **Day 7: Review.** Demo restricted-collection behavior in 2 minutes: owner sees HR and Finance, member does not. Record proof.

## Week 4: Documents and Upload (Day 30 gate)

- Learning focus: Next.js production patterns.
- Week goal: Upload pipeline metadata, storage, ingestion job creation.
- Done when: week goal demoable in 2 minutes and CI green.

### Daily tasks

- [ ] **Day 1: Storage client.** S3-compatible storage client in NestJS infrastructure layer: MinIO locally, `STORAGE_ENDPOINT`, `STORAGE_BUCKET`, `STORAGE_ACCESS_KEY`, `STORAGE_SECRET_KEY` from env. Storage keys in the database, never public URLs.
- [ ] **Day 2: Upload endpoint.** `POST /documents/upload`: PDF/MD/TXT only, max 20 MB, checksum SHA-256, duplicate detection via (`organization_id`, `checksum_sha256`). Invalid type or oversized file returns a clear error.
- [ ] **Day 3: Document lifecycle and job creation.** Document metadata with version and status: `pending`, `processing`, `ready`, `failed` (+ `stale`). Ingestion job row created and pushed to the Redis Stream on upload. Durable record in `ingestion_jobs` with attempt count, max 3.
- [ ] **Day 4: Document list and delete.** `GET /documents` paginated with collection filter, `DELETE /documents/:id` with soft delete and audit log. Member without collection access cannot see the document.
- [ ] **Day 5: Web upload UI.** Upload with progress, status polling, document table with filters and status badges.
- [ ] **Day 6: Upload tests.** Wrong file type rejected, oversized rejected, duplicate checksum handled, delete removes chunks from search later (test defines it now).
- [ ] **Day 7: DAY 30 GATE.** Demo: login, org, collections, upload the NorthPixel docs, permission tests green. Record the gate proof with numbers.

## Week 5: NestJS Core Hardening

- Learning focus: NestJS core architecture.
- Week goal: Production API patterns: modules, guards, interceptors, error discipline.
- Done when: week goal demoable in 2 minutes and CI green.

### Daily tasks

- [ ] **Day 1: Module boundaries.** Modules: auth, organizations, memberships, collections, documents, chat, feedback, review-items, analytics, evals, audit-logs, usage, health. Shape per module: `*.module.ts`, `*.controller.ts`, `*.service.ts`, `*.repository.ts`, `dto/`, `policies/`, `tests/`.
- [ ] **Day 2: Error and validation discipline.** Global validation pipe, consistent `ApiError` responses from contracts, request IDs on every response and log line.
- [ ] **Day 3: Config and docs.** Config validation fail-fast, secrets only from env. OpenAPI docs generated from contracts.
- [ ] **Day 4: Rate limiting.** Redis-based rate limits on upload and chat endpoints. Auth rate limits from Week 2 verified under load.
- [ ] **Day 5: Usage limits.** Per-organization usage limits checked before any AI call. Monthly question/token cap per workspace from the pilot pricing rules.
- [ ] **Day 6: Integration tests.** Test database, factories for org/user/collection/document. Tenant isolation integration tests for API changes.
- [ ] **Day 7: Refactor and review.** No business logic in controllers. Demo in 2 minutes, record proof.

## Week 6: Python and Ingestion Worker

- Learning focus: Python advanced core (pulled forward for worker).
- Week goal: Worker consumes jobs, extracts and chunks documents.
- Done when: week goal demoable in 2 minutes and CI green.

### Daily tasks

- [ ] **Day 1: Worker scaffold.** `apps/worker` with uv. Redis Stream consumer group, ack after success, retry max 3 then dead. Worker claims jobs by updating `ingestion_jobs.status` where status is `queued`.
- [ ] **Day 2: Text extraction.** PDF, Markdown, TXT extraction with heading and page metadata. Corrupt files produce a clear failure reason in `ingestion_jobs.error`.
- [ ] **Day 3: Chunking.** Heading-aware chunking, 300 to 800 tokens per chunk with overlap. `heading_path` and `page_number` metadata preserved for citations.
- [ ] **Day 4: Chunk writes.** Chunk rows written with `organization_id` and `collection_id` copied into `document_chunks` (the security-critical denormalization). `embedding_model` recorded per row.
- [ ] **Day 5: Status and idempotency.** Updates `processing`, `ready`, `failed` with error message. Idempotency: the same job delivered twice does not duplicate chunks (unique (`document_id`, `chunk_index`)).
- [ ] **Day 6: Worker tests.** Chunk boundaries, empty document, corrupt PDF, retry then dead letter.
- [ ] **Day 7: End-to-end ingest.** All 12 NorthPixel documents ingest end to end on staging data. Demo in 2 minutes, record proof.

## Week 7: PostgreSQL Depth

- Learning focus: PostgreSQL schema and query performance.
- Week goal: Indexes, query plans, migration discipline.
- Done when: week goal demoable in 2 minutes and CI green.

### Daily tasks

- [ ] **Day 1: Migration 3 (product loop).** Drizzle migration: `conversations`, `messages`, `message_citations`, `feedback`, `review_items` per the schema doc, including `quoted_text` snapshot and `chunk_id` ON DELETE SET NULL.
- [ ] **Day 2: Indexes verified.** Every index from the schema doc verified with `EXPLAIN ANALYZE`. Full-text search column `content_tsv` with GIN index.
- [ ] **Day 3: Database rules.** `updated_at` database trigger (one mechanism for NestJS and FastAPI writes). Checked-text status fields. Soft-delete rules: documents and collections only.
- [ ] **Day 4: Pooling and transactions.** Connection pooling, transaction boundaries in NestJS services. Document replace bumps version and deletes old chunks in the same transaction.
- [ ] **Day 5: Query review.** Slow query log review, N+1 check on document and collection lists.
- [ ] **Day 6: Backup script.** `pg_dump` daily backup, restore into a scratch database tested. `backup-db.sh` and `restore-db.sh` in `infra/scripts/`.
- [ ] **Day 7: Migration tests and review.** Migration from empty DB, seed idempotency, constraint violations handled. Demo in 2 minutes, record proof.

## Week 8: Embeddings and Hybrid Search

- Learning focus: PostgreSQL search, JSONB and pgvector.
- Week goal: Vector search plus full-text, permission filtered before ranking.
- Done when: week goal demoable in 2 minutes and CI green.

### Daily tasks

- [ ] **Day 1: Embedding provider interface.** Provider code behind a client interface in FastAPI. OpenAI `text-embedding-3-small`, vector(1536). Config via `EMBEDDING_PROVIDER`, `EMBEDDING_MODEL`.
- [ ] **Day 2: Batch embedding.** Batch embedding in the worker, `embedding_model` stored per chunk. Re-embedding on document version bump.
- [ ] **Day 3: HNSW index.** HNSW on `document_chunks.embedding` with cosine ops, built after the first bulk load, not before.
- [ ] **Day 4: Hybrid query.** Vector + full-text in one query, organization and allowed collections filtered first, no join in the ranking path. This is the one query that must be right, per the schema doc.
- [ ] **Day 5: Rank fusion and threshold.** Reciprocal rank fusion of vector and keyword results. Source-strength threshold triggers refusal instead of a weak answer. Retrieval endpoint returns chunks with scores and document metadata.
- [ ] **Day 6: Security tests.** Finance chunk never returned for a member. Salary question returns no source for normal members. Zero restricted chunks in the candidate set.
- [ ] **Day 7: Hit-rate check.** Retrieval hit-rate on 20 hand-written NorthPixel questions. Demo in 2 minutes, record proof.

## Week 9: Redis Patterns and Chat API (Day 60 gate)

- Learning focus: Redis cache, rate limiting and queues.
- Week goal: Streaming chat through NestJS with citations and refusal.
- Done when: week goal demoable in 2 minutes and CI green.

### Daily tasks

- [ ] **Day 1: Chat endpoint.** Chat endpoint in NestJS: permission check, usage check, then FastAPI call with question, organization ID, allowed collection IDs and conversation context.
- [ ] **Day 2: Grounded prompt.** Answer only from chunks, cite every important claim, refuse when sources are weak. Conflict and stale-source handling per the spec answer rules.
- [ ] **Day 3: SSE streaming.** Streaming through NestJS with `token`, `citation`, `done`, `error` events from contracts.
- [ ] **Day 4: Persistence.** Save message, citations with `quoted_text` snapshot, tokens, estimated cost, latency. Answer state: `answered`, `refused`, `weak_source`, `conflict`.
- [ ] **Day 5: Redis patterns.** Rate limit, idempotency keys, job status cache. Cost guard: organization monthly token cap enforced.
- [ ] **Day 6: Web chat wired.** Streaming answer, citation cards, refusal state, feedback buttons wired to the real API.
- [ ] **Day 7: Tests and DAY 60 GATE.** Refusal on missing source, citation snapshot survives document delete, restricted content never appears in citations. Demo the full chat loop in 2 minutes, record proof.

## Week 10: Evals and Model Bakeoff

- Learning focus: FastAPI production service.
- Week goal: Golden dataset, eval runner, answer model chosen by evidence.
- Done when: week goal demoable in 2 minutes and CI green.

### Daily tasks

- [ ] **Day 1: Migration 4 (proof).** Drizzle migration: `eval_datasets`, `eval_questions`, `eval_runs`, `eval_results`, `usage_events`, `audit_logs` per the schema doc.
- [ ] **Day 2: Golden dataset.** 100 questions from the NorthPixel docs in `evals/northpixel_golden_dataset.jsonl`. Categories per spec: onboarding 15, delivery/QA 20, engineering 15, design handoff 10, sales/pricing 15, HR 10, finance 5, no-answer and restricted 10. Each question has expected answer and expected source document (null source means correct behavior is refusal).
- [ ] **Day 3: Eval runner.** Eval job via Redis Stream. Metrics: answer accuracy, citation correctness, refusal correctness, latency, cost. Each run records model, embedding model, prompt version and git SHA.
- [ ] **Day 4: Eval smoke in CI.** Small eval smoke set runs when retrieval, prompt or model code changes. Full runs manual or scheduled because of cost.
- [ ] **Day 5: Model bakeoff.** Answer model candidates from the small fast tier, chosen by eval score and cost. Decision gate: reranker or embedding switch only if retrieval misses target after chunking and hybrid tuning.
- [ ] **Day 6: Web eval dashboard.** Run list, score cards, failure inspector, comparison with the previous run.
- [ ] **Day 7: First eval report.** Publish the first eval report in `docs/` with before numbers. Demo in 2 minutes, record proof.

## Week 11: Feedback Loop and Analytics

- Learning focus: RAG quality and knowledge gaps.
- Week goal: Unanswered questions become admin work, gaps become visible.
- Done when: week goal demoable in 2 minutes and CI green.

### Daily tasks

- [ ] **Day 1: Feedback endpoint.** Rating (`up`, `down`), optional reason, linked message. Unique (`message_id`, `user_id`), one vote per person, changeable.
- [ ] **Day 2: Review queue.** Refusals and negative feedback auto-create `review_items` with reason: `refused`, `weak_source`, `negative_feedback`, `conflict`.
- [ ] **Day 3: Admin review UI.** Resolve with note, link to updated document, re-ingest trigger. Status flow: `open`, `resolved`, `ignored`.
- [ ] **Day 4: Knowledge-gap analytics.** Top unanswered topics, stale documents, usage by collection. Analytics events tracked from day one per the spec.
- [ ] **Day 5: Document freshness.** Updated date and `review_due_at`, stale alert after the review cycle.
- [ ] **Day 6: Prompt injection tests.** A document containing instructions must not change system behavior. Test cases added to the eval set.
- [ ] **Day 7: Demo flow and review.** Ask unknown question, refusal, review, fix SOP, answer works. Tests: feedback creates review item, resolved item leaves queue. Demo in 2 minutes, record proof.

## Week 12: Hardening and Security

- Learning focus: Hardening, RLS, deployment prep.
- Week goal: Defense in depth before pilot.
- Done when: week goal demoable in 2 minutes and CI green.

### Daily tasks

- [ ] **Day 1: Row-level security.** RLS policies as the second layer, NestJS service checks stay primary. No permission test may regress.
- [ ] **Day 2: Security checklist.** Headers, CORS, cookie flags, token storage review. Audit log for login, upload, delete, permission change and eval run verified end to end.
- [ ] **Day 3: Supply chain.** Dependency audit, secret scanning in CI, no secrets in logs or analytics.
- [ ] **Day 4: Load smoke test.** Concurrent chat, upload and eval run. Fix what breaks.
- [ ] **Day 5: Dockerfiles.** `web.Dockerfile`, `api.Dockerfile`, `ai.Dockerfile`, `worker.Dockerfile` plus production Compose file in `infra/`.
- [ ] **Day 6: Backup drill.** Daily backup copied off-server, restore drill timed and documented.
- [ ] **Day 7: Observability and isolation.** Error tracking and uptime check wired. Tenant isolation test suite expanded: every endpoint cross-org denied. Demo in 2 minutes, record proof.

## Week 13: Deployment and Public Proof (Day 90 gate)

- Learning focus: Launch proof and career packaging.
- Week goal: Pilot deployment, demo, case study.
- Done when: week goal demoable in 2 minutes and CI green.

### Daily tasks

- [ ] **Day 1: VPS deployment.** Docker Compose on one VPS behind a reverse proxy with TLS. Health checks for web, API, AI service, PostgreSQL and Redis.
- [ ] **Day 2: Hardening the deployment.** FastAPI port private, only web and API public. Seed NorthPixel demo on production, demo accounts for owner and member.
- [ ] **Day 3: Final eval run.** Eval on production data, report with accuracy, citation, refusal, latency and cost.
- [ ] **Day 4: Demo video.** 3 to 5 minutes: upload, ask, citation, refusal, permission, eval report.
- [ ] **Day 5: Case study page.** Problem, architecture diagrams, decisions, eval numbers, lessons, written from `build-log.md`.
- [ ] **Day 6: README polish.** Diagrams, setup, screenshots, eval badge numbers.
- [ ] **Day 7: DAY 90 GATE.** Live demo, eval report, case study, interview story ready. LinkedIn and portfolio update draft prepared, nothing posted without approval.

## Gates

- Day 30 (end Week 4): auth, organizations, collections, upload, permission tests.
- Day 60 (end Week 9): ingestion, hybrid search, streaming chat with citations and refusal.
- Day 90 (end Week 13): deployed pilot, eval report, demo video, case study.

## Never in MVP scope

Billing, Notion or Drive or Slack connectors, public chat widget, autonomous agents, voice, fine-tuning, native mobile. These wait until pilot validation.
