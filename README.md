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

| Layer | Choice | Why |
| --- | --- | --- |
| Dashboard and chat | Next.js | My strongest frontend stack. |
| Auth, roles, audit | NestJS | Permission logic needs structure, not loose routes. |
| Ingestion and retrieval | FastAPI | The Python AI ecosystem lives there. |
| Data, search, vectors | PostgreSQL with pgvector | Full text search and vectors in one place. The permission filter and the ranking happen in one query. A separate vector database would make restricted docs harder to protect. |
| Queues and job status | Redis | Background jobs need a simple, proven home. |

## What done looks like

- Upload agency docs. Ask questions. Get cited answers.
- A restricted doc never appears for a user without access. Tested, not promised.
- A clear "I do not know" when the docs have no answer.
- An eval report with real numbers, run against a fixed question set.

## Follow along

I share what I build, what breaks, and what I learn. Every day.

- LinkedIn: https://www.linkedin.com/in/abdul-halim123
- X: https://x.com/abdulhalim_dev
- Portfolio: https://iamhalim.xyz

Star this repo if you want to follow the code, not only the posts.
