---
name: new-migration
description: Create a new Drizzle migration in packages/database for Agency Knowledge OS. Use when adding or changing tables, columns or indexes; never edit an applied migration.
---

# New Drizzle Migration

Source of truth: [database-schema.md](../../../../docs/database-schema.md) and [architecture-and-adrs.md](../../../../docs/architecture-and-adrs.md) ADR 0001/0010.

## Rules

- Drizzle owns ALL migrations. FastAPI and the Python worker never create migrations.
- Never edit an applied migration file or `packages/database/migrations/meta/` (a hook blocks this).
- Primary keys are UUIDv7 generated in app code. Money/cost: `numeric`. Status fields: checked text, not enums. Timestamps: `timestamptz` with a shared `updated_at` trigger.
- Every tenant-owned table carries `organization_id uuid FK` with an index that covers it.

## Steps

1. Confirm the target table group and its migration number from the schema doc's migration order:
   - Migration 1 tenancy: `users`, `organizations`, `organization_members`
   - Migration 2 knowledge: `collections`, `collection_access`, `documents`, `ingestion_jobs`, `document_chunks`
   - Migration 3 product loop: `conversations`, `messages`, `message_citations`, `feedback`, `review_items`
   - Migration 4 proof: `eval_datasets`, `eval_questions`, `eval_runs`, `eval_results`, `usage_events`, `audit_logs`
2. Edit the schema source file in `packages/database/src/schema/` (one file per table group: users.ts, organizations.ts, collections.ts, documents.ts, chunks.ts, conversations.ts, feedback.ts, evals.ts, audit-logs.ts).
3. Generate: `pnpm drizzle-kit generate` (config: `packages/database/drizzle.config.ts`). This creates a NEW file under `packages/database/migrations/`.
4. Open the generated file and check it matches the schema doc (column types, checks, indexes, the denormalized `organization_id`/`collection_id` on document_chunks).
5. Apply locally: `pnpm infra:up` (Postgres on 5432) then `pnpm drizzle-kit migrate`.
6. Verify with EXPLAIN ANALYZE on any new index and run the migration tests: from empty DB, idempotent seed, constraint violation handled.
7. Extensions SQL (pgcrypto, citext, vector) lives in `packages/database/sql/extensions.sql` and is applied by the compose init script, not by Drizzle.

## Never

- Do not write the migration SQL by hand when `drizzle-kit generate` can produce it.
- Do not change `packages/database/migrations/meta/_journal.json`.
- Do not add a migration for data seeding; the seed script is `packages/database/src/seed.ts`.
