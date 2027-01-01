---
name: eval-report
description: Run an eval over the NorthPixel golden dataset and write or update the eval report with measured numbers. Use after changing chunking, retrieval, prompts or models, and for the weekly eval report.
---

# Eval Run and Report

Source of truth: [mvp-spec.md](../../../../docs/mvp-spec.md) §16 (eval plan and targets), [architecture-and-adrs.md](../../../../docs/architecture-and-adrs.md) ADR 0009, [evals/README.md](../../../../evals/README.md).

## The rule

Evals before claims. No quality statement without a measured number from a stored eval run.

## Dataset

- 100 questions in `evals/northpixel_golden_dataset.jsonl`: direct 72, synthesis 10, refusal_no_source 10, permission 8.
- Fields: `id`, `question`, `expected_answer`, `expected_document` (filename or null; null means correct behavior is refusal), `category`, `role`, `expected_behavior`.
- Permission cases (q093-q100) must refuse for the member role with ZERO Finance Restricted chunks retrieved.

## Run

1. Trigger the eval run through the API (NestJS creates the run row) or the eval runner directly on a local environment.
2. Every run must record: model, embedding model, prompt version, git SHA (columns on `eval_runs`). A run without these is not publishable.
3. Metrics per [evals/README.md](../../../../evals/README.md): answer accuracy, citation correctness, refusal accuracy, permission leakage (must be 0), latency (time to first token and total; p50/p95), cost per answer.
4. Targets (measure, never claim): accuracy >= 85%, citation correctness >= 90%, refusal correctness >= 90%, tenant isolation 100%, P95 total answer < 8s.

## Report

1. Write results to `docs/` (or the eval dashboard) as a table: metric, this run, previous run, delta.
2. Always state before/after numbers when a change was made.
3. Decision gates: a reranker or an embedding switch is only allowed if retrieval misses target after chunking and hybrid tuning, and every switch is proven by a re-run comparison. No change without a re-run.
4. Update `build-log.md` numbers block on the same day, per [build-in-public-plan.md](../../../../docs/build-in-public-plan.md).
5. Never report a target as achieved until a stored run shows it.
