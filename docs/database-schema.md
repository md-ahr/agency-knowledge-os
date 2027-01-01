# Agency Knowledge OS: Database Schema Design

Date: 17 December 2026
Status: Ready for Week 1 to Week 5 build. NestJS owns migrations. FastAPI writes only AI tables.
Source: Agency\_Knowledge\_OS\_MVP\_Spec.md section 11, Agency\_Knowledge\_OS\_Repo\_Structure\_and\_ADRs.md section 8.

## 1. Rules that shape every table

1. PostgreSQL is the only database. pgvector for embeddings, built-in full-text search for keywords.
2. Every tenant-owned table has `organization_id`. Every query filters by it. No exceptions.
3. Primary keys are UUIDv7 (time-ordered, good index locality). Generate in app code so NestJS and FastAPI agree.
4. Money and cost use `numeric`, never float. Token counts use `integer`.
5. Soft delete only where recovery matters: documents, collections. Everything else hard deletes or stays as history.
6. Timestamps are `timestamptz`, default `now()`. `updated_at` maintained by trigger or ORM hook, pick one and stay consistent.
7. Status fields are Postgres enums or checked text. Use checked text in MVP, it migrates easier than enums.

## 2. Entity map

![Entity relationship diagram of Agency Knowledge OS tables](./images/Agency_Knowledge_OS_ERD.png)

```mermaid
erDiagram
  organizations ||--o{ organization_members : has
  users ||--o{ organization_members : joins
  organizations ||--o{ collections : has
  collections ||--o{ collection_access : grants
  collections ||--o{ documents : contains
  documents ||--o{ document_chunks : split_into
  documents ||--o{ ingestion_jobs : processed_by
  organizations ||--o{ conversations : has
  conversations ||--o{ messages : contains
  messages ||--o{ message_citations : cites
  document_chunks ||--o{ message_citations : source_of
  messages ||--o{ feedback : rated_by
  messages ||--o{ review_items : flagged_as
  eval_datasets ||--o{ eval_questions : contains
  eval_datasets ||--o{ eval_runs : executed_as
  eval_runs ||--o{ eval_results : produces
  eval_questions ||--o{ eval_results : scored_in
  organizations ||--o{ usage_events : records
  organizations ||--o{ audit_logs : records
```

## 3. Identity and tenancy (owner: NestJS)

### users

| Column                   | Type             | Notes                              |
| ------------------------ | ---------------- | ---------------------------------- |
| id                       | uuid PK          |                                    |
| email                    | citext unique    | Case-insensitive login             |
| password\_hash           | text             | Argon2id. Null if OAuth-only later |
| display\_name            | text             |                                    |
| avatar\_url              | text null        |                                    |
| last\_login\_at          | timestamptz null |                                    |
| created\_at, updated\_at | timestamptz      |                                    |

### organizations

| Column                   | Type        | Notes                                        |
| ------------------------ | ----------- | -------------------------------------------- |
| id                       | uuid PK     |                                              |
| name                     | text        | Agency name                                  |
| slug                     | text unique | URL-safe, immutable after creation           |
| plan                     | text check  | `trial`, `starter`, `growth`                 |
| settings                 | jsonb       | Answer language, refusal threshold overrides |
| created\_at, updated\_at | timestamptz |                                              |

### organization\_members

| Column                   | Type                  | Notes                                |
| ------------------------ | --------------------- | ------------------------------------ |
| id                       | uuid PK               |                                      |
| organization\_id         | uuid FK organizations | Cascade delete                       |
| user\_id                 | uuid FK users         | Cascade delete                       |
| role                     | text check            | `owner`, `admin`, `member`, `viewer` |
| status                   | text check            | `invited`, `active`, `suspended`     |
| invited\_by              | uuid FK users null    |                                      |
| joined\_at               | timestamptz null      |                                      |
| created\_at, updated\_at | timestamptz           |                                      |

Constraints: unique (`organization_id`, `user_id`). Index (`user_id`) for "my workspaces".
Rule enforced in service layer, not DB: an organization always keeps at least one active owner.

## 4. Knowledge structure (owner: NestJS)

### collections

| Column                   | Type             | Notes                                                |
| ------------------------ | ---------------- | ---------------------------------------------------- |
| id                       | uuid PK          |                                                      |
| organization\_id         | uuid FK          |                                                      |
| name                     | text             | Sales, HR, Engineering                               |
| description              | text null        |                                                      |
| visibility               | text check       | `org` (all members), `restricted` (access list only) |
| created\_by              | uuid FK users    |                                                      |
| deleted\_at              | timestamptz null | Soft delete                                          |
| created\_at, updated\_at | timestamptz      |                                                      |

Unique partial index: (`organization_id`, lower(name)) where deleted\_at is null.

### collection\_access

| Column            | Type                | Notes                             |
| ----------------- | ------------------- | --------------------------------- |
| id                | uuid PK             |                                   |
| organization\_id  | uuid FK             | Denormalized for tenant filtering |
| collection\_id    | uuid FK collections | Cascade delete                    |
| subject\_type     | text check          | `role` or `user`                  |
| subject\_role     | text null           | Set when subject\_type is role    |
| subject\_user\_id | uuid FK users null  | Set when subject\_type is user    |
| permission        | text check          | `read`, `write`, `manage`         |
| created\_at       | timestamptz         |                                   |

Check constraint: exactly one of subject\_role, subject\_user\_id is set, matching subject\_type.
Unique: (`collection_id`, `subject_type`, coalesce(subject\_role, ''), coalesce(subject\_user\_id::text, '')).
This table is the permission truth. NestJS resolves it to allowed collection IDs before any FastAPI call.

### documents

| Column                   | Type                | Notes                                                   |
| ------------------------ | ------------------- | ------------------------------------------------------- |
| id                       | uuid PK             |                                                         |
| organization\_id         | uuid FK             |                                                         |
| collection\_id           | uuid FK collections |                                                         |
| title                    | text                |                                                         |
| source\_type             | text check          | `upload`, `markdown`, `text`, `url` (url later)         |
| storage\_key             | text null           | Object storage path, never a public URL                 |
| mime\_type               | text                |                                                         |
| size\_bytes              | bigint              |                                                         |
| checksum\_sha256         | text                | Dedupes re-uploads of same file                         |
| version                  | integer default 1   | Bump on replace, old chunks deleted in same transaction |
| status                   | text check          | `pending`, `processing`, `ready`, `failed`, `stale`     |
| status\_reason           | text null           | Failure reason shown to admin                           |
| review\_due\_at          | timestamptz null    | Freshness warning driver                                |
| uploaded\_by             | uuid FK users       |                                                         |
| deleted\_at              | timestamptz null    | Soft delete, chunks hard-deleted                        |
| created\_at, updated\_at | timestamptz         |                                                         |

Indexes: (`organization_id`, `collection_id`, `status`), (`organization_id`, `checksum_sha256`).

### ingestion\_jobs

| Column                                | Type              | Notes                                              |
| ------------------------------------- | ----------------- | -------------------------------------------------- |
| id                                    | uuid PK           |                                                    |
| organization\_id                      | uuid FK           |                                                    |
| document\_id                          | uuid FK documents | Cascade delete                                     |
| status                                | text check        | `queued`, `running`, `succeeded`, `failed`, `dead` |
| attempt                               | integer default 0 | Max 3, then dead                                   |
| error                                 | text null         | Last error, truncated                              |
| queued\_at, started\_at, finished\_at | timestamptz       |                                                    |

Redis Streams carries the live queue. This table is the durable record, so a lost stream message never loses a job. Worker claims by updating status where status is queued.

## 5. AI tables (writer: Python worker)

### document\_chunks

| Column           | Type              | Notes                                                                          |
| ---------------- | ----------------- | ------------------------------------------------------------------------------ |
| id               | uuid PK           |                                                                                |
| organization\_id | uuid FK           | Denormalized, retrieval filters on it directly                                 |
| collection\_id   | uuid FK           | Denormalized, permission filter without a join                                 |
| document\_id     | uuid FK documents | Cascade delete                                                                 |
| chunk\_index     | integer           | Order inside document                                                          |
| heading\_path    | text null         | Example: HR Policy, Leave, Sick Leave                                          |
| page\_number     | integer null      | For PDF citations                                                              |
| content          | text              | Chunk text, 300 to 800 tokens target                                           |
| token\_count     | integer           |                                                                                |
| content\_tsv     | tsvector          | Generated column from content, GIN index                                       |
| embedding        | vector(1536)      | Dimension fixed to chosen model. Changing model means new column plus backfill |
| embedding\_model | text              | Recorded per row, proves which model made it                                   |
| created\_at      | timestamptz       |                                                                                |

Indexes:

- HNSW on embedding with cosine ops. Build after first bulk load, not before.
- GIN on content\_tsv.
- Btree (`organization_id`, `collection_id`) for the permission pre-filter.
- Unique (`document_id`, `chunk_index`).

Why organization and collection are copied here: retrieval must filter by permission before ranking, in one query, with no join. That is the security-critical query in the whole product.

## 6. Chat and feedback (owner: NestJS)

### conversations

id, organization\_id, user\_id, title (auto from first question), created\_at, updated\_at.
Index (`organization_id`, `user_id`, updated\_at desc).

### messages

| Column                        | Type               | Notes                                                            |
| ----------------------------- | ------------------ | ---------------------------------------------------------------- |
| id                            | uuid PK            |                                                                  |
| organization\_id              | uuid FK            |                                                                  |
| conversation\_id              | uuid FK            | Cascade delete                                                   |
| role                          | text check         | `user`, `assistant`                                              |
| content                       | text               |                                                                  |
| answer\_state                 | text check null    | Assistant only: `answered`, `refused`, `weak_source`, `conflict` |
| model                         | text null          | Assistant only                                                   |
| latency\_ms                   | integer null       |                                                                  |
| input\_tokens, output\_tokens | integer null       |                                                                  |
| estimated\_cost\_usd          | numeric(10,6) null |                                                                  |
| created\_at                   | timestamptz        |                                                                  |

### message\_citations

id, organization\_id, message\_id FK cascade, chunk\_id FK document\_chunks, document\_id FK, rank integer, score numeric(6,5), quoted\_text text.
Store quoted\_text as a snapshot. If the document is later edited or deleted, the citation still shows what the answer was based on. chunk\_id uses ON DELETE SET NULL for the same reason.

### feedback

id, organization\_id, message\_id FK cascade, user\_id FK, rating check (`up`, `down`), reason text null, created\_at.
Unique (`message_id`, `user_id`). One vote per person, changeable.

### review\_items

| Column                   | Type               | Notes                                                     |
| ------------------------ | ------------------ | --------------------------------------------------------- |
| id                       | uuid PK            |                                                           |
| organization\_id         | uuid FK            |                                                           |
| message\_id              | uuid FK null       | Null for manually added gaps                              |
| question                 | text               | Denormalized, survives conversation delete                |
| reason                   | text check         | `refused`, `weak_source`, `negative_feedback`, `conflict` |
| status                   | text check         | `open`, `resolved`, `ignored`                             |
| resolved\_by             | uuid FK users null |                                                           |
| resolution\_note         | text null          | Example: added SOP v3 to HR collection                    |
| created\_at, updated\_at | timestamptz        |                                                           |

Index (`organization_id`, `status`, created\_at desc). This table powers the knowledge-gap analytics.

## 7. Evals (shared: NestJS creates, Python writes results)

### eval\_datasets

id, organization\_id, name, description, created\_by, created\_at, updated\_at.

### eval\_questions

| Column                   | Type                   | Notes                                                                                                  |
| ------------------------ | ---------------------- | ------------------------------------------------------------------------------------------------------ |
| id                       | uuid PK                |                                                                                                        |
| organization\_id         | uuid FK                |                                                                                                        |
| dataset\_id              | uuid FK cascade        |                                                                                                        |
| question                 | text                   |                                                                                                        |
| expected\_answer         | text                   | Human-written ground truth                                                                             |
| expected\_document\_id   | uuid FK documents null | Null means correct behaviour is refusal                                                                |
| category                 | text                   | `direct`, `synthesis`, `refusal_no_source`, `permission` (as in evals/northpixel_golden_dataset.jsonl) |
| created\_at, updated\_at | timestamptz            |                                                                                                        |

The refusal and permission categories matter most. They prove the system says no when it should.

### eval\_runs

id, organization\_id, dataset\_id FK, status (`queued`, `running`, `completed`, `failed`), model, embedding\_model, prompt\_version, git\_sha, started\_at, finished\_at,
summary jsonb (pass rate, citation accuracy, refusal accuracy, avg latency, total cost).
Storing model, prompt version and git SHA per run is what makes the eval report believable in an interview or a sales call.

### eval\_results

id, organization\_id, run\_id FK cascade, question\_id FK, actual\_answer text, answer\_state, cited\_document\_ids uuid[], passed boolean, judge\_score numeric(4,3) null, judge\_reason text null, latency\_ms, created\_at.
Unique (`run_id`, `question_id`).

## 8. Operations (shared)

### usage\_events

id, organization\_id, user\_id null, event\_type (`question`, `ingestion`, `eval_run`), model null, input\_tokens, output\_tokens, estimated\_cost\_usd numeric(10,6), latency\_ms null, metadata jsonb, created\_at.
Index (`organization_id`, created\_at desc). Monthly cost per agency is one grouped query. This is the pricing evidence table.

### audit\_logs

id, organization\_id, actor\_user\_id null, action text (`member.invited`, `collection.access_changed`, `document.deleted`, `document.downloaded`), target\_type, target\_id uuid, metadata jsonb, ip\_address inet null, created\_at.
Append only. No update or delete path in code.

## 9. The one query that must be right

Hybrid retrieval, permission-filtered before ranking:

```sql
WITH allowed AS (
  SELECT id FROM document_chunks
  WHERE organization_id = $1
    AND collection_id = ANY($2)          -- allowed collections from NestJS
),
vector_hits AS (
  SELECT c.id, 1 - (c.embedding <=> $3) AS score
  FROM document_chunks c JOIN allowed a ON a.id = c.id
  ORDER BY c.embedding <=> $3
  LIMIT 30
),
keyword_hits AS (
  SELECT c.id, ts_rank(c.content_tsv, plainto_tsquery('english', $4)) AS score
  FROM document_chunks c JOIN allowed a ON a.id = c.id
  WHERE c.content_tsv @@ plainto_tsquery('english', $4)
  ORDER BY score DESC
  LIMIT 30
)
SELECT * FROM vector_hits
UNION ALL
SELECT * FROM keyword_hits;
-- Reciprocal rank fusion and reranking happen in FastAPI.
```

Test that proves it: a member without HR access asks a salary question. Expected result is refusal, and zero HR chunks in the candidate set. Write this test before the chat UI.

## 10. Migration order

Migration 1, tenancy: extensions (pgcrypto, citext, vector), users, organizations, organization\_members.
Migration 2, knowledge: collections, collection\_access, documents, ingestion\_jobs, document\_chunks with FTS and HNSW indexes.
Migration 3, product loop: conversations, messages, message\_citations, feedback, review\_items.
Migration 4, proof: eval\_datasets, eval\_questions, eval\_runs, eval\_results, usage\_events, audit\_logs.

Drizzle owns all four. FastAPI maps document\_chunks and eval\_results with SQLAlchemy but never migrates.

## 11. Seed: NorthPixel Studio

One organization, four users (owner, admin, member, viewer), five collections (General SOPs, Engineering, Sales, People, Finance Restricted) matching `demo-data/northpixel-studio/manifest.json`, access rows proving restricted works, then the 12 demo documents. Seed runs from a script, idempotent by slug and email, so demo reset is one command.

## 12. Decisions locked (Recommended approach)

1. **Embedding model: OpenAI&#32;`text-embedding-3-small`, 1536 dimensions.** Schema stays as written. Reasons: lowest cost tier, one provider for LLM and embeddings in MVP, wide tooling support. Provider stays behind an interface in FastAPI. Switch trigger: if golden dataset retrieval hit rate misses target after chunking and hybrid tuning, run a bakeoff against Voyage `voyage-4-lite` or `voyage-4` (1024 dimensions) and migrate with a new embedding column plus backfill. No model switch without eval evidence.
2. **Row-level security: after permission tests.** MVP uses NestJS service-layer checks, allowed-collection filtering in the retrieval query, and tenant isolation tests. RLS is added in Week 12 hardening as defense in depth, not as the primary control.
3. **Upload permission: owners and admins by default.** Members can upload only to a collection where they explicitly hold `write` permission in collection\_access. This protects knowledge quality while keeping the door open for trusted contributors.
4. **`updated_at`: database trigger.** One mechanism for NestJS and FastAPI writes, no ORM divergence.
5. **Status fields: checked text, not Postgres enums.** Easier migrations when states evolve.

## 13. Pass check

You can explain, without notes: why organization\_id is copied into document\_chunks, why citations store a text snapshot, why eval\_runs store git SHA, and what happens to chunks when a document is replaced. If yes, this schema is yours, not just written down.
