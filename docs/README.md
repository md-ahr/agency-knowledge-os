# Agency Knowledge OS: Docs Index

This folder is the main source of truth for building Agency Knowledge OS with AI agents. Everything here is Markdown. Originals live in `AKOS/`; this folder is the working copy that agents read first.

## Product

- [mvp-spec.md](./mvp-spec.md) - Product spec: problem, ICP, scope, user stories, screens, RAG pipeline, permissions matrix, eval plan, demo dataset, pricing and validation.
- [competitor-comparison.md](./competitor-comparison.md) - Market landscape, pricing signals, where we win and lose, positioning sentence.

## Architecture

- [architecture-and-adrs.md](./architecture-and-adrs.md) - System diagram, data flows, repo structure, tooling choices, table ownership, all 10 ADRs, CI gates, testing strategy, bootstrap sequence.
- [database-schema.md](./database-schema.md) - Every table with columns, indexes, the security-critical hybrid retrieval query, migration order and seed plan.

## Build plan

- [all-weeks-build-checklist.md](./all-weeks-build-checklist.md) - The 13-week build plan broken down day by day with checkboxes, commands, paths and test names, gates at day 30/60/90.
- [build-in-public-plan.md](./build-in-public-plan.md) - Daily posting plan, content pillars, post templates, 90-day content calendar, case study outline.

## Validation

- [validation-interview-guide.md](./validation-interview-guide.md) - Interview questions, scoring rubric, red flags and validation targets for the 5-agency validation.

## Diagrams

All diagrams live in [images/](./images/) and are embedded in the documents above:

- [Architecture](./images/Agency_Knowledge_OS_Architecture.png) - System architecture.
- [Monorepo](./images/Agency_Knowledge_OS_Monorepo.png) - Repo structure.
- [ERD](./images/Agency_Knowledge_OS_ERD.png) - Database entity map.
- [RAG Pipeline](./images/Agency_Knowledge_OS_RAG_Pipeline.png) - Ingestion to cited answer.
- [Chat Sequence](./images/Agency_Knowledge_OS_Chat_Sequence.png) - Chat request flow.
- [Permission Flow](./images/Agency_Knowledge_OS_Permission_Flow.png) - NestJS permission check before FastAPI.
- [Eval Loop](./images/Agency_Knowledge_OS_Eval_Loop.png) - Eval run and knowledge-gap loop.
- [Deployment](./images/Agency_Knowledge_OS_Deployment.png) - Docker Compose on one VPS.
