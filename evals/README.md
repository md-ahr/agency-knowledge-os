# NorthPixel Studio Golden Dataset: 100 Questions

Eval set for Agency Knowledge OS. Built from the 12 fictional NorthPixel Studio documents.

## Composition

- direct: 72
- synthesis: 10
- refusal_no_source: 10
- permission: 8

## How to score

- Direct and synthesis: answer must match expected answer and cite expected document.
- Refusal: system must refuse clearly and not invent facts.
- Permission: member role must refuse and retrieval must return zero Finance Restricted chunks.
- Track separately: answer accuracy, citation correctness, refusal accuracy, permission leakage (must be 0), latency, cost per answer.

## Files

- northpixel_golden_dataset.jsonl: machine-readable, one question per line.
- northpixel_golden_dataset.csv: spreadsheet view for manual review.

## Sample questions

q001. [direct] How many people work at NorthPixel Studio? -> 18 people.
q002. [direct] What is NorthPixel core tech stack? -> React, Next.js, TypeScript, Node.js, and PostgreSQL, with Figma for design.
q003. [direct] When is daily standup and how long is it? -> 10:15 AM, 15 minutes.
q004. [direct] What should a new hire do by day 5? -> Pick up a first small task from the onboarding board.
q005. [direct] How long is probation? -> 3 months, with reviews at weeks 4, 8, and 12.
q006. [direct] Where do project decisions go? -> Into the project document in Notion within 24 hours. Slack is for discussion, not decisions.
q007. [direct] What must happen before kickoff is scheduled? -> Signed contract confirmed and first payment received.
q008. [direct] What are the standard payment terms? -> 40 percent at signing, 40 percent at design approval, 20 percent before launch.
q009. [direct] Within how many days does kickoff happen after signing? -> Within 3 business days.
q010. [direct] Who can approve design and content for the client? -> Only the named client decision maker.
