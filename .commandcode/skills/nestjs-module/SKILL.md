---
name: nestjs-module
description: Scaffold a NestJS module for Agency Knowledge OS following the ADR module shape with controller, service, repository, DTOs, policies and tests. Use when adding or refactoring modules in apps/api.
---

# NestJS Module

Source of truth: [architecture-and-adrs.md](../../../../docs/architecture-and-adrs.md) §7 (Package and module rules) and the API outline in [mvp-spec.md](../../../../docs/mvp-spec.md) §12.

## Module shape (fixed)

```text
modules/<name>/
  <name>.module.ts
  <name>.controller.ts
  <name>.service.ts
  <name>.repository.ts
  dto/
  policies/
  tests/
```

## Rules

- Controller handles HTTP only. Service owns business rules AND permission checks. Repository owns database queries. Guards handle coarse access; the service still checks resource permission.
- Every request resolves current-user and current-organization context. Every query filters by `organization_id`.
- Sensitive actions (invite, role change, permission change, delete, eval run) write to the append-only `audit_logs` table. Audit log has no update or delete path.
- Response shapes and error codes come from `packages/contracts` (Zod). Error response shape is defined once there. Error codes include `FORBIDDEN_COLLECTION`, `NO_SOURCE_FOUND`, `RATE_LIMITED`.
- Config validation is fail-fast; secrets come only from env; request IDs ride every log line.
- Business modules today: auth, users, organizations, memberships, collections, documents, conversations, feedback, review-items, analytics, evals, audit-logs, usage, health.
- The browser never calls FastAPI. If the module needs AI work, it calls FastAPI internally with the service token and allowed collection IDs.

## Steps

1. Read the relevant section of docs/mvp-spec.md §12 (endpoint list) and docs/database-schema.md (tables the module owns).
2. Create the module folder with the fixed shape above.
3. Wire the module into `app.module.ts`; register repository providers.
4. Add DTOs from contracts (import Zod schemas and infer types; no hand-written duplicates).
5. Add permission checks in the service for every read/write path (roles: owner, admin, member, viewer; collection visibility `org` vs `restricted`; admins have implicit read on restricted collections).
6. Add tests: unit (service logic) and integration (permission case + tenant isolation). A feature is not done without a test for its permission case.
7. Run `pnpm run lint`, `pnpm run check-types` and the module tests before claiming done.
