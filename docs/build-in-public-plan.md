# Agency Knowledge OS: Build in Public Plan

Decided by Halim on 29 December 2026. Daily posts on X and LinkedIn through the 90-day build, 1 January to 31 March 2027. One complete case study at the end, built from the daily log, not from memory.

## Goal of the series

Three outcomes, in this order:

1. Proof of work. A public, dated record that Halim can design, build, and measure a production AI system.
2. Clients and remote roles. Agency owners and hiring managers should see senior thinking, not tool hype.
3. Learning that sticks. Writing the lesson daily forces the lesson to be understood.

Not the goal: viral reach, daily motivation quotes, or claiming a finished product before it exists.

## The rule that keeps it honest

Every post must contain at least one of these:

- A decision and the reason behind it
- A real problem and how it was solved
- A number: test count, latency, cost, accuracy, hours spent
- A screenshot, diagram, or short screen recording of real work
- A mistake and what changed because of it

No post may claim a feature works before it is tested. No client data, no secrets, no revenue claims. Demo data is NorthPixel Studio, a fictional agency, and posts say so when it matters.

## Daily workflow

Halim builds. Muse drafts. Halim approves. Nothing posts without his approval of the exact text.

1. End of build session, Halim sends 3 raw lines in this chat: what I did, what broke, what I learned. Voice note or rough text is fine.
2. Muse turns it into two drafts: one LinkedIn post with banner or screenshot, one short X post. Same story, different shape. Not copy paste.
3. Drafts arrive with the existing routines: X draft around 6:45 PM, LinkedIn draft 7:30 PM Asia/Dhaka, post at 8:00 PM after approval.
4. Every approved post is logged in the build log with date, platform links, and the raw note. The case study is written from this log.
5. Rest day or no build day: post a planning, reading, or reflection note, or skip. Never invent progress. A honest "no code today, here is what I am deciding" post beats a fake update.

## Content pillars

Rotate these so the feed does not repeat itself:

1. **Decision log.** Why NestJS plus FastAPI. Why pgvector first. Why permission filtering happens before ranking.
2. **Challenge and fix.** The bug, the wrong assumption, the test that caught it.
3. **What I learned.** One concept per post, explained simply: chunking, hybrid search, evals, SSE streaming.
4. **Numbers.** Eval accuracy, citation correctness, refusal rate, latency, cost per answer. Updated as they change.
5. **Build proof.** Screenshot, diagram, 30 second screen recording, CI green, test count.
6. **Validation.** What agency owners said in interviews. Pain confirmed or denied, no names without permission.
7. **Weekly recap.** Every Friday or Sunday: shipped, learned, next week. This is the post new followers start from.

## Post templates

### LinkedIn, decision post

Hook line: the decision in one sentence.
Then 3 short paragraphs: the problem, the options, what I chose and why.
End with one honest limit or open question.
Banner or diagram attached. Name on banner. No company name.

### LinkedIn, challenge post

Hook line: what broke.
Then: what I expected, what actually happened, root cause, fix, test that now guards it.
End with the lesson in one line.

### X, daily post

One idea, under 280 characters when possible.
Format: Day N of building Agency Knowledge OS. Today: [one thing]. Learned: [one line]. Tomorrow: [one thing].
Attach screenshot or diagram when there is real proof. Text only is fine on decision days.

### X, weekly thread

5 to 7 posts: shipped, hardest problem, one number, one lesson, next week goal, link to LinkedIn recap.

## 90-day content calendar

Mapped to the build checklist. Each week has a theme, daily posts come from the real work inside it.

- **Week 1, Bootstrap:** Why I am building this. Architecture decision. Monorepo setup. Permission test before chat. CI green. CopilotKit approval spike result.
- **Week 2, Auth and organizations:** Multi-tenancy decisions. Refresh token rotation. Cross-org access denied test.
- **Week 3, Collections and permissions:** The security core. Why Finance Restricted must never leak. Permission matrix as tests.
- **Week 4, Documents and upload:** Upload pipeline. Duplicate detection. Day 30 gate recap with numbers.
- **Week 5, NestJS hardening:** Rate limits, audit logs, error design. What production ready actually means.
- **Week 6, Python ingestion:** Chunking strategy. Why chunk size changes answer quality. Parser failures.
- **Week 7, PostgreSQL depth:** pgvector indexing. Query plans. What I got wrong about indexes.
- **Week 8, Hybrid search:** Vector plus keyword search. Reciprocal rank fusion. Permission filter before ranking, proven by test.
- **Week 9, Streaming chat:** SSE through NestJS. Citations in the stream. Refusal when sources are weak. Day 60 gate recap.
- **Week 10, Evals:** 100-question golden dataset. Accuracy, citation, refusal scores. Model bakeoff result with cost.
- **Week 11, Feedback loop:** Unanswered question queue. Knowledge-gap analytics. What the data says docs are missing.
- **Week 12, Security hardening:** Row-level security as defense in depth. Threat model. What I would attack first.
- **Week 13, Launch:** VPS deployment. Demo video. Case study post. What I would do differently.

## Pre-launch posts, before Day 1

- **29 or 30 December, announcement:** I am spending the first 90 days of 2027 building one AI product in public. What it is, why agencies, what proof I will show.
- **31 December, plan post:** The stack and the rules. Permission before chat. Evals before claims. No feature without a test.
- **1 January, Day 1:** Repo created. First commit. The plan for Week 1.

## Day 0 announcement drafts

### LinkedIn draft, short version 29 December 2026

8+ years building web products. In 2027, I want proof I can build production AI too.

So I am building one AI product in public. 90 days. Starting 1 January.

Agency Knowledge OS. An assistant over an agency's SOPs and checklists.

Cited answers. Restricted docs that never leak. A clear "I do not know" when there is no answer. Quality measured with real numbers.

Next.js, NestJS, FastAPI, PostgreSQL with pgvector.

Permission before chat. Evals before claims.

I will share what I build, what breaks, and what I learn. Every day.

Agency owners, where does your team look for process answers today?

### X draft, short version 29 December 2026

Day 0. Building Agency Knowledge OS in public for 90 days.

Agency SOPs in. Cited answers out. Restricted docs never leak.

Permission before chat. Evals before claims.

Day 1: 1 January.

## Build log format

One entry per day in `build-log.md`, written the same day:

- Date and day number
- Built: what changed, with commit or screenshot reference
- Broke: problem, root cause, fix
- Learned: one to three lines
- Numbers: tests, latency, cost, eval scores when they move
- Posts: LinkedIn link, X link
- Open question carried to tomorrow

## Final case study outline

Written in Week 13 from the build log:

1. The problem: repeated questions, scattered SOPs, senior staff as search engine
2. Validation: who I talked to, what they confirmed, what they rejected
3. Product decisions: scope, what I cut, pricing hypothesis
4. Architecture: diagram, why NestJS owns truth, why FastAPI does AI work, why the browser never calls FastAPI
5. Security: permission model, isolation tests, leakage score of zero
6. RAG quality: chunking, hybrid search, golden dataset, eval numbers before and after tuning
7. Hardest challenges: the three worst problems and how they were solved
8. Cost and latency: real numbers per answer
9. What I would do differently
10. What is next: pilot, connectors, or stop, based on evidence

Published as: one long LinkedIn post, one X thread, one page on iamhalim.xyz, and the README of the repo.

## Approval and routing

- Drafts are prepared in this chat, Agency Knowledge OS, since the content is this project.
- Posting follows the existing approval rule: exact text and banner approved by Halim first.
- Engagement comments and reply checks stay in Job & Client Hunt as already set.
