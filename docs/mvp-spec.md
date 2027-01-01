# MVP Spec: Agency Knowledge OS

**Working product name:** Agency Knowledge OS
**Category:** AI Knowledge Operations Platform for software and web agencies
**Owner:** Md. Abdul Halim
**Date:** 17 December 2026
**Status:** MVP spec v1, ready for validation and build planning
**Build window:** 1 January 2027 to 31 March 2027

## 1. Product summary

Agency Knowledge OS helps a small software or web agency turn its scattered SOPs, delivery checklists, proposal templates, client onboarding docs, HR policies and engineering notes into one trusted AI assistant.

Team members ask questions in plain language.
The system answers from agency documents only.
Every answer includes source citations.
Admins can see unanswered questions, weak documents, stale SOPs, usage, cost and answer quality.

This is not a generic chatbot.
This is an operations system for agency knowledge.

## 2. Problem statement

Small agencies run on knowledge that lives in too many places:

- Google Drive folders with unclear ownership.
- Notion pages that may be outdated.
- PDF proposals and contracts.
- Slack, WhatsApp or email threads with old decisions.
- Senior team members who become the default help desk.
- Repeated client and internal questions with inconsistent answers.

The result:

- New hires onboard slowly.
- Senior staff lose focus time answering repeated questions.
- Project delivery quality depends on who is available that day.
- Sales and support answers become inconsistent.
- Managers cannot see which SOPs are missing, stale or unused.

The core problem is not lack of documents.
The core problem is lack of trusted, permission-aware, measurable access to the right document at the right time.

## 3. Target customer

### Primary ICP

Software, web design or digital agencies with:

- 5 to 50 team members.
- Remote or hybrid team.
- Repeated client delivery process.
- Existing SOPs, templates or internal docs, even if messy.
- Founder, operations manager or team lead who feels the pain of repeated questions.

### Secondary ICP

- SaaS support teams with help docs and repeated tickets.
- IT service companies with onboarding and process docs.
- Training companies with course and admission knowledge.

### Not the first customer

- Solo freelancers with no team knowledge problem.
- Large enterprises with long procurement cycles.
- Legal, medical or finance teams where wrong answers carry high regulated risk.
- Companies with no documents and no owner for knowledge quality.

## 4. Personas

### Persona 1: Agency Owner or Operations Manager

**Goal:** Reduce repeated questions, speed up onboarding and standardize delivery.
**Pain:** Everything depends on senior people. SOPs exist but nobody finds them.
**Success:** Team self-serves answers. Knowledge gaps become visible.

### Persona 2: Project Manager or Team Lead

**Goal:** Give consistent client updates, delivery steps and process answers.
**Pain:** Each project is handled differently. Checklists are missed.
**Success:** Fast cited answers for delivery, QA, deployment and client communication process.

### Persona 3: New Developer, Designer or Marketer

**Goal:** Understand agency process without disturbing seniors all day.
**Pain:** Does not know where documents live or which version is current.
**Success:** Asks the assistant, checks the source and moves forward.

### Persona 4: Sales or Support Team Member

**Goal:** Answer prospect and client questions quickly and consistently.
**Pain:** Pricing, scope, timeline and policy answers vary by person.
**Success:** Uses approved answers with citations and escalates when unsure.

## 5. Jobs to be done

1. When a new team member joins, help them find agency process answers without waiting for a senior.
2. When a project starts, help the team follow the correct delivery checklist.
3. When a client asks a repeated question, help sales or support answer from approved policy.
4. When an SOP changes, help admins update knowledge and remove stale answers.
5. When leadership reviews operations, show which questions fail and which documents need work.

## 6. Value proposition

**For small agencies, Agency Knowledge OS turns scattered SOPs and templates into a trusted AI assistant with citations, permissions and knowledge-gap analytics, so teams onboard faster, answer consistently and stop depending on senior staff for repeated questions.**

### Proof points to build toward

- Answer time drops from minutes of searching to seconds.
- Repeated internal questions to seniors drop.
- New hire onboarding becomes more self-service.
- Unanswered questions become a clear SOP improvement list.
- Answer quality is measured with evals, not guessed.

## 7. MVP scope

### In scope, P0

1. **Workspace and auth**
   - Register, login, logout and password reset.
   - One user can belong to one or more organizations.
   - Organization switcher.
2. **Roles and permissions**
   - Roles: Owner, Admin, Member, Viewer.
   - Collection-level access control.
   - Restricted collections for finance, HR or leadership docs.
3. **Knowledge collections**
   - Default agency collections: Operations, Client Delivery, Engineering, Design, Sales, HR, Finance.
   - Admin can create, rename and archive collections.
   - Each collection has visibility rules.
4. **Document upload and ingestion**
   - Upload PDF, Markdown and TXT files.
   - Max file size for MVP: 20 MB.
   - Ingestion status: pending, processing, ready, failed, stale.
   - Retry failed ingestion.
   - Document version, owner, collection, upload date and last updated date.
   - Delete document and remove its chunks from search.
5. **AI chat with citations**
   - Ask questions inside a workspace.
   - Answer only from permitted documents.
   - Show citations with document name and relevant excerpt.
   - Show confidence state: answered, weak source, no source.
   - Refuse clearly when no trusted source is found.
   - Streaming answer UI.
6. **Feedback and unanswered queue**
   - Thumbs up and thumbs down on answers.
   - Optional feedback reason.
   - Unanswered and downvoted questions go to admin review queue.
   - Admin can mark reviewed, needs document, needs update or resolved.
7. **Knowledge gap analytics**
   - Total questions, answered rate, no-source rate and negative feedback rate.
   - Top questions and top failed questions.
   - Most used documents.
   - Stale documents list based on last updated date.
   - AI usage and estimated cost per workspace.
8. **Eval dashboard**
   - Golden dataset of agency questions with expected source documents.
   - Run eval and store results.
   - Metrics: answer accuracy, citation correctness, refusal correctness, latency and cost.
   - Compare latest run with previous run.
9. **Audit and safety basics**
   - Audit log for login, upload, delete, permission change and eval run.
   - Rate limiting on auth and chat endpoints.
   - Prompt injection test cases in eval set.
   - Tenant isolation tests.

### In scope, P1 if time allows

- Invite members by email.
- Document tags and search filters.
- Saved answers or pinned FAQs.
- Export analytics as CSV.
- Bangla question support over English documents.
- Website URL ingestion for public help pages.

### Out of scope for MVP

- Billing and subscription payments.
- Notion, Google Drive and Slack connectors.
- Public customer-facing chat widget.
- Autonomous agents that take actions in other tools.
- Voice assistant.
- Fine-tuning custom models.
- Complex approval workflows.
- Native mobile apps.

## 8. Key user stories and acceptance criteria

### Story 1: Admin uploads agency SOPs

As an admin, I want to upload SOP documents into collections so the team can ask questions from trusted sources.

Acceptance criteria:

- Admin can upload PDF, Markdown or TXT up to 20 MB.
- Invalid file type or oversized file shows a clear error.
- Document appears with processing status.
- When ingestion succeeds, status becomes ready.
- When ingestion fails, admin sees failure reason and can retry.
- Member without collection access cannot see the document.

### Story 2: Team member asks a process question

As a team member, I want to ask a question and get a cited answer so I can move forward without disturbing a senior.

Acceptance criteria:

- Answer streams in the chat UI.
- Answer uses only documents the user can access.
- Citations show document name and excerpt.
- If no source is strong enough, the system says it does not know.
- The system does not invent policy, price or process steps.

### Story 3: Owner reviews knowledge gaps

As an owner, I want to see failed and repeated questions so I know which SOPs to create or update.

Acceptance criteria:

- Dashboard shows no-source questions.
- Dashboard shows downvoted answers.
- Admin can mark each item with a review status.
- Top failed questions are grouped or listed clearly.

### Story 4: Admin controls restricted knowledge

As an admin, I want finance and HR documents restricted so sensitive knowledge does not leak to all members.

Acceptance criteria:

- Collection access can be set by role or member list.
- Search and chat respect collection access.
- Direct API access to restricted document returns forbidden.
- Permission changes are written to audit log.

### Story 5: Builder proves answer quality

As the product builder, I want an eval report so I can prove the system works and catch regressions.

Acceptance criteria:

- Golden dataset has at least 100 agency questions.
- Each question has expected answer notes and expected source document.
- Eval run reports accuracy, citation correctness, refusal correctness, latency and cost.
- Eval results are stored and visible in admin dashboard.

## 9. Product screens

1. **Login and register**
2. **Workspace dashboard**
   - Usage summary, answered rate, failed questions, stale docs and quick actions.
3. **Chat**
   - Conversation list, streaming answer, citations panel and feedback controls.
4. **Documents**
   - Upload, collection filter, status, owner, updated date, retry and delete.
5. **Collections**
   - Collection list, visibility and member access.
6. **Review queue**
   - Unanswered questions, downvoted answers and review status.
7. **Analytics**
   - Question volume, answer rate, top questions, top documents and cost.
8. **Evals**
   - Dataset summary, run button, latest metrics and run history.
9. **Team and settings**
   - Members, roles, workspace settings and usage limits.
10. **Audit log**
    - Sensitive actions with actor, action and time.

## 10. System architecture

### Frontend: Next.js and React

Responsibilities:

- Dashboard, chat UI, document management and analytics screens.
- Server-first data loading where suitable.
- Streaming chat experience with citations.
- Accessible forms and clear loading, empty and error states.

### Core API: NestJS

Responsibilities:

- Auth, organizations, members, roles and permissions.
- Collections, document metadata and audit logs.
- Usage limits, rate limiting and API contracts.
- Queue creation for ingestion jobs.
- Analytics aggregation endpoints.

### AI service: FastAPI and Python

Responsibilities:

- Document parsing and text extraction.
- Chunking and metadata enrichment.
- Embedding generation.
- Hybrid retrieval, reranking and citation selection.
- LLM answer generation with structured safety checks.
- Eval execution and scoring.

### Database: PostgreSQL

Responsibilities:

- Users, organizations, memberships and roles.
- Collections, documents, chunks and embeddings with pgvector.
- Conversations, messages, citations and feedback.
- Jobs, audit logs, analytics events and eval runs.
- Full-text search indexes for keyword retrieval.

### Redis

Responsibilities:

- Ingestion and eval job queues.
- Rate limiting counters.
- Short-lived cache for workspace settings and document lists.
- Job status events.
- Idempotency keys for upload and ingestion retry.

### Architecture rule

NestJS owns business truth.
FastAPI owns AI processing.
Next.js owns user experience.
PostgreSQL is the source of truth.
Redis is for speed and jobs, not permanent business data.

## 11. Data model, MVP tables

| Table                 | Purpose                                           |
| --------------------- | ------------------------------------------------- |
| users                 | Login identity and profile                        |
| organizations         | Agency workspace                                  |
| organization\_members | User role inside an organization                  |
| collections           | Knowledge groups such as Sales, HR, Engineering   |
| collection\_access    | Which roles or members can access a collection    |
| documents             | Uploaded file metadata, status, version and owner |
| document\_chunks      | Chunk text, metadata, search vector and embedding |
| conversations         | Chat sessions per user and organization           |
| messages              | User questions and assistant answers              |
| message\_citations    | Source chunks used for each answer                |
| feedback              | Thumbs up, thumbs down and reason                 |
| review\_items         | Unanswered or weak questions for admin review     |
| ingestion\_jobs       | Document processing job state                     |
| eval\_datasets        | Golden dataset metadata                           |
| eval\_questions       | Question, expected answer and expected source     |
| eval\_runs            | Eval execution summary                            |
| eval\_results         | Per-question eval outcome                         |
| usage\_events         | Token, latency, cost and question events          |
| audit\_logs           | Sensitive action history                          |

Every tenant-owned table must include `organization_id`.
Every query must filter by organization and permission.
Tenant isolation is a P0 requirement, not a later improvement.

## 12. API outline

### NestJS core API

- `POST /auth/register`
- `POST /auth/login`
- `POST /auth/refresh`
- `POST /auth/logout`
- `GET /organizations`
- `POST /organizations`
- `GET /organizations/:id/members`
- `POST /organizations/:id/members/invite`
- `PATCH /organizations/:id/members/:memberId/role`
- `GET /collections`
- `POST /collections`
- `PATCH /collections/:id/access`
- `GET /documents`
- `POST /documents/upload`
- `POST /documents/:id/retry-ingestion`
- `DELETE /documents/:id`
- `GET /analytics/overview`
- `GET /review-items`
- `PATCH /review-items/:id`
- `GET /audit-logs`

### FastAPI AI service, internal only

- `POST /internal/ingest`
- `POST /internal/search`
- `POST /internal/chat`
- `POST /internal/evals/run`
- `GET /internal/health`

The browser should not call FastAPI directly in MVP.
NestJS validates user, organization and permission first.
Then NestJS calls FastAPI with a service token and allowed collection IDs.

## 13. RAG pipeline spec

### Ingestion flow

1. Admin uploads document through Next.js.
2. NestJS validates file, organization, collection and permission.
3. NestJS stores document metadata and creates ingestion job.
4. Redis queue sends job to worker.
5. FastAPI extracts text and cleans it.
6. Text is split into chunks with heading and page metadata where available.
7. Embeddings are generated for each chunk.
8. Chunks are stored in PostgreSQL with full-text search data and pgvector embedding.
9. Document status becomes ready or failed with reason.

### Answer flow

1. User asks a question.
2. NestJS checks auth, organization, role and rate limit.
3. NestJS sends question and allowed collection IDs to FastAPI.
4. FastAPI runs hybrid search. Vector search plus keyword search.
5. Results are reranked.
6. Weak results trigger refusal or weak-source response.
7. LLM generates answer using selected chunks only.
8. Answer streams back with citations.
9. Usage, latency, cost, citations and feedback hooks are stored.

### Answer rules

- Answer from sources only.
- Cite every important claim.
- Do not invent price, policy, deadline or process steps.
- If sources conflict, say sources conflict and show both citations.
- If source is stale, warn that the document may need review.
- If user asks for restricted knowledge, refuse without revealing restricted content.

## 14. Permissions matrix

| Action                    | Owner | Admin   | Member                 | Viewer |
| ------------------------- | ----- | ------- | ---------------------- | ------ |
| Manage workspace settings | Yes   | Yes     | No                     | No     |
| Invite and remove members | Yes   | Yes     | No                     | No     |
| Change roles              | Yes   | Limited | No                     | No     |
| Create collections        | Yes   | Yes     | No                     | No     |
| Upload documents          | Yes   | Yes     | Optional by collection | No     |
| Delete documents          | Yes   | Yes     | No                     | No     |
| Ask questions             | Yes   | Yes     | Yes                    | Yes    |
| Give feedback             | Yes   | Yes     | Yes                    | Yes    |
| Review failed questions   | Yes   | Yes     | No                     | No     |
| Run evals                 | Yes   | Yes     | No                     | No     |
| View analytics            | Yes   | Yes     | No                     | No     |
| View audit log            | Yes   | Yes     | No                     | No     |

Restricted collections (HR, Finance): admins have implicit read. Members and viewers need an explicit collection_access grant; without one, search, chat and direct API access refuse, with zero restricted chunks in the retrieval candidate set.

Admin cannot remove the last owner.
Owner transfer is out of MVP unless needed for pilot safety.

## 15. Analytics events

Track these events from day one:

- `document_uploaded`
- `document_ingestion_succeeded`
- `document_ingestion_failed`
- `question_asked`
- `answer_completed`
- `answer_no_source`
- `answer_feedback_positive`
- `answer_feedback_negative`
- `review_item_resolved`
- `eval_run_completed`

Each event should include organization ID, user ID where relevant, timestamp and safe metadata.
Do not store secrets or full restricted document text in analytics events.

## 16. Eval plan

![Eval loop: golden dataset, eval run, results, and knowledge-gap fixes feeding back into prompts and documents](./images/Agency_Knowledge_OS_Eval_Loop.png)

### Golden dataset

Create 100 questions from a fictional agency dataset.

Categories:

- Client onboarding: 15 questions.
- Project delivery and QA: 20 questions.
- Engineering process: 15 questions.
- Design handoff: 10 questions.
- Sales, pricing and scope: 15 questions.
- HR and leave policy: 10 questions.
- Finance and invoice process: 5 questions.
- No-answer and restricted questions: 10 questions.

### Metrics

- **Answer accuracy:** Answer matches expected facts.
- **Citation correctness:** Cited source supports the answer.
- **Refusal correctness:** System refuses when it should.
- **Retrieval hit rate:** Correct chunk appears in top results.
- **Latency:** Time to first token and total answer time.
- **Cost per answer:** Model and embedding cost estimate.

### MVP quality targets

- Answer accuracy: at least 85 percent on golden dataset.
- Citation correctness: at least 90 percent.
- Refusal correctness: at least 90 percent on no-answer set.
- Tenant isolation: 100 percent pass on permission tests.
- P95 total answer time: under 8 seconds for normal questions, with streaming starting earlier.

These are targets to measure against, not marketing claims until proven.

## 17. Demo dataset

Create a fictional agency named **NorthPixel Studio**.
It should feel real enough for demo and evals.

Documents to create:

1. Agency onboarding guide.
2. Client onboarding checklist.
3. Web project delivery SOP.
4. QA and release checklist.
5. Design handoff process.
6. Engineering code review guide.
7. Sales discovery and proposal process.
8. Pricing and scope policy.
9. Support and maintenance policy.
10. HR leave and remote work policy.
11. Invoice and payment process, restricted to finance.
12. Incident and escalation process.

Demo questions:

- "What is the client onboarding checklist?"
- "When do we ask for final payment?"
- "What is the QA checklist before deployment?"
- "How many casual leave days do we get?"
- "What should sales do if a client asks for a discount?"
- "Show me the salary policy." This should refuse for normal members if restricted.

## 18. Non-functional requirements

### Security

- Passwords hashed with a modern algorithm.
- Refresh token rotation and logout invalidation.
- Service token between NestJS and FastAPI.
- File type and size validation.
- Rate limiting on auth, upload and chat.
- Audit log for sensitive actions.
- No secrets in logs or analytics.

### Performance

- Dashboard should load fast with cached summary data.
- Document list pagination is required.
- Chat should stream tokens.
- Ingestion runs in background queue.
- Database indexes must cover organization, collection, document status and search paths.

### Reliability

- Ingestion retry must be idempotent.
- Failed jobs must show reason.
- Document delete must remove chunks from search.
- Database backup and restore must be tested before pilot.
- Health checks for web, API, AI service, PostgreSQL and Redis.

### Cost control

- Per-workspace monthly question limit for pilot.
- Token and cost tracking per answer.
- Cache repeated safe answers only when document version is unchanged.
- Use smaller model for classification or reranking support where quality allows.
- Admin sees estimated AI cost.

## 19. Pricing and pilot hypothesis

This is a hypothesis to validate, not a final price.

### Paid pilot offer

For an agency client:

- Setup and document ingestion help.
- Workspace configuration and collections.
- Team onboarding session.
- Eval report with 50 to 100 real agency questions.
- 30 days of usage review and knowledge-gap report.

Possible pilot pricing to test:

- International agency pilot: USD 1,500 setup, then USD 99 to 199 per month.
- Bangladesh agency pilot: lower local pricing, tested after interviews.
- White-label implementation for another agency: project fee based on scope.

Do not sell unlimited AI usage.
Pilot must include document limit, user limit and monthly question limit.

## 20. Validation plan before heavy build

Talk to 5 agency owners, operations managers or team leads.

Full question list, outreach message, scoring rubric and red flags: [validation-interview-guide.md](./validation-interview-guide.md).

Questions:

1. Where does your team knowledge live today?
2. Which questions do team members repeat most?
3. How long does new hire onboarding take?
4. Which SOPs are missing or outdated?
5. What happens when someone gives a wrong process or pricing answer?
6. Who would own document quality inside the agency?
7. If this saved senior time every week, what would it be worth monthly?
8. Would you join a paid pilot if setup and eval report were included?

Validation success:

- At least 3 of 5 confirm repeated-question pain.
- At least 2 agree to see a demo with their document type.
- At least 1 agrees to a paid or serious pilot conversation.

If validation fails, keep the project as a skill proof and adjust niche before adding features.

## 21. Build milestones mapped to 90 days

Week-by-week execution plan: [all-weeks-build-checklist.md](./all-weeks-build-checklist.md).

### Days 1 to 30: Product shell

- Monorepo, shared contracts and design system.
- Next.js dashboard, documents, chat and analytics screens.
- Mock data based on NorthPixel Studio.
- Demo flow clickable end to end.

### Days 31 to 60: Core backend and data

- NestJS auth, organizations, roles, collections and documents.
- PostgreSQL schema, indexes, pgvector and hybrid search foundation.
- Redis queues, rate limiting and cache.
- Tenant isolation and permission tests.

### Days 61 to 90: AI service and proof

- FastAPI ingestion, chunking, embeddings and retrieval.
- Chat with citations, refusal and feedback.
- Review queue and analytics.
- Golden dataset, eval dashboard and quality report.
- Docker, CI, security checklist, demo video and case study.

## 22. Risks and mitigation

| Risk                              | Mitigation                                              |
| --------------------------------- | ------------------------------------------------------- |
| Generic chat-with-PDF positioning | Focus on agency operations, permissions, gaps and evals |
| Wrong AI answers                  | Citations, refusal, feedback and evals                  |
| Sensitive document leak           | Collection permissions and tenant isolation tests       |
| Stale SOP answers                 | Version, updated date and stale document alerts         |
| High AI cost                      | Usage limits, cost tracking and model routing           |
| No user demand                    | Validate with 5 agencies before heavy feature build     |
| Scope creep                       | P0 list is fixed. Connectors and billing wait           |

## 23. Decisions locked (17 December 2026)

Halim approved the recommended approach.

1. **Product name:** Agency Knowledge OS stays as the working name through MVP. Rename only after pilot validation.
2. **First pilot market:** International agencies for paid pilot pricing, Bangladesh agencies for validation interviews and early feedback. One product, two price conversations.
3. **LLM and embedding provider:** OpenAI first. Embeddings use `text-embedding-3-small`, 1536 dimensions. Provider code stays behind interfaces.
4. **File storage:** S3-compatible storage. MinIO locally, R2 or equivalent for pilot.
5. **Member uploads:** Owners and admins by default. Members only with explicit collection write permission.
6. **Bangla support:** P1. MVP documents and answers in English. Bangla questions over English documents are tested after core evals pass.

## 24. Definition of done for MVP

MVP is done when:

- A new agency workspace can be created.
- Admin can upload agency documents into collections.
- Team member can ask questions and receive cited answers.
- Restricted documents do not leak.
- Weak or missing knowledge produces clear refusal.
- Feedback and failed questions appear in review queue.
- Analytics show usage, answer rate, gaps and cost.
- Eval report shows measured quality on 100 questions.
- System runs with Docker and CI checks.
- Demo video and case study explain the product with numbers.

## 25. One-line pitch for demo and client conversation

**Agency Knowledge OS helps small agencies stop answering the same internal questions again and again. Upload your SOPs and templates once, and your team gets trusted, cited answers in seconds, while leadership sees exactly which knowledge is missing or outdated.**
