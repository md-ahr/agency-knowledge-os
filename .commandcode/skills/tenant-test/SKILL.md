---
name: tenant-test
description: Add a tenant-isolation or permission test for Agency Knowledge OS. Use whenever touching collections, collection_access, documents, retrieval, chat, auth or roles; a feature is not done without a test for its permission case.
---

# Tenant Isolation / Permission Test

Source of truth: [mvp-spec.md](../../../../docs/mvp-spec.md) §14 permissions matrix, [database-schema.md](../../../../docs/database-schema.md) §9 (the one query that must be right), ADR 0007 required tests.

## Canonical test pattern

The Week 1 seed gives four NorthPixel users: owner, admin, member, viewer. Finance Restricted holds document 11. Use these identities in tests.

Required assertions, pick the ones matching your change:

1. **Cross-org**: a user from Organization A cannot read Organization B documents (0 rows, 404/403, not 200 with empty list).
2. **Restricted collection**: member without Finance access cannot see the Finance Restricted collection in the collections list response.
3. **Retrieval**: a member asking a salary/finance question gets refusal, and the retrieval candidate set contains ZERO Finance Restricted chunks. Assert on the chunk IDs, not just the answer.
4. **Direct API**: direct document API access to a restricted document returns forbidden for a user without access.
5. **Citations**: chat citations never include restricted document excerpts for users without access.
6. **Viewer**: viewer is read-only everywhere; viewer cannot invite.
7. **Admin**: admin CAN read restricted collections (implicit read) but cannot remove the last owner.
8. **Grant then revoke**: admin grants collection access, member sees it; revoke, member loses it immediately.

## Steps

1. Place the test next to the module (`apps/api/src/modules/<name>/tests/`) or in the integration suite with the test database.
2. Seed via the NorthPixel seed script; never fabricate organizations inline unless testing cross-org.
3. Call the API as the seeded user (cookie auth), not by injecting a service-level fake.
4. Assert the security property itself (row counts, chunk IDs, response status), not UI text.
5. Name the test after the rule it proves, e.g. `member cannot retrieve finance chunks`.
6. Run the full tenant isolation suite: any failure here blocks merge, no exceptions.
