# Phase 08 — Personalization technology evaluation

Date: 2026-12-18. Question: should Phase 08 use a recommender or ML framework
instead of a rule-based ranking engine?

## Candidates reviewed

| Project | License | What it offers | Why not used now |
| --- | --- | --- | --- |
| RecBole | MIT | Research recommender library: collaborative filtering, sequential and knowledge-aware models; PyTorch. | Needs implicit feedback from many users (interactions), GPUs and a Python service. TOVYO starts with few learners and has explicit assessment evidence, not click logs. Using it would imply tracking and behaviour optimisation we reject. |
| TensorFlow Recommenders | Apache-2.0 | TensorFlow library for retrieval/ranking models, embeddings. | Same cold-start problem: no training data exists. Adds TensorFlow runtime and training pipeline. Deterministic explanations are harder than the rule-based factors. |
| Gorse | Apache-2.0 | Self-contained Go recommender system with REST API, multiple recommenders, caching. | A separate service and database for collaborative filtering. Overkill at current scale; feedback would be implicit engagement, which is not our objective. |
| Microsoft Recommenders | MIT | Examples and utilities for recommendation models (Python). | Library of examples/notebooks rather than a small embeddable engine; needs interaction datasets and a Python runtime. |

## Decision

* Keep the transparent rule-based engine in TypeScript (`recommendations.ts`)
  for Phase 08. It is deterministic, explainable, unit-tested and runs in the
  same pure layer as the planner.
* Use **TS-FSRS 6.0.1 (MIT)** for spaced repetition because it is a focused,
  actively maintained implementation of FSRS-6 with a permissive license and no
  native service.
* For BKT, use the standard four-parameter algorithm implemented directly; it is
  small, auditable and needs no library.

## Revisit when

* Real, consented interaction/assessment volume is large enough for
  collaborative filtering and evaluation shows a benefit over the rule engine.
* A/B tests with learner consent show better outcomes, not just more
  engagement.
* Then a Python model service could run beside the app, still consuming only
  explicit, consented learning evidence.
