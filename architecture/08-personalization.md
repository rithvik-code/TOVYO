# Phase 08 — Personalization Engine

This document explains what Phase 08 adds, how it works, and what it does not
claim. Status of the code is in the Phase 08 report and CHANGELOG.

## Goals

Two learners on the same course can get different next-step recommendations
because of their assessed knowledge, prerequisite gaps, goals, available time
and chosen approaches. Every estimate is transparent, can be inspected, and is
never presented as a fixed fact about a person.

## Data model (migration 0005_personalization.sql)

The migration adds 13 tables and extends `learning_goals` with `subject_id`,
`course_id`, `priority`, `session_minutes` and `qualification`. It does not
duplicate Phase 05–07 tables.

| Table | Purpose |
| --- | --- |
| `personalization_profiles` | One row per learner: self-reported background, preferences, constraints, difficulty preference, consent time and retention days. |
| `mastery_model_versions` | BKT parameter sets (global, mathematics, languages, computing). Staff-writable only. |
| `learning_events` | Explicit learning evidence. Unique `(user_id, idempotency_key)` makes retries safe. |
| `learner_knowledge_states` | Latest mastery state per learner and objective. |
| `mastery_history` | Append-only record of each mastery update with parameters. |
| `review_items` | Revision cards with stored FSRS-6 card fields. |
| `review_logs` | Append-only revision history. |
| `study_plans` / `study_plan_activities` | Deterministic plan and scheduled activities. |
| `learner_recommendations` | Generated next steps with score breakdown. |
| `learner_insights` | Rule-based observations. |
| `difficulty_policies` / `learner_difficulty_states` | Subject policies and latest difficulty decision. |

All tables have RLS enabled and forced. Learners read and write their own rows
(config tables are read-only for learners). Admins can read any learner's rows
for support; the admin UI is read-only. `purge_expired_learning_data()` is
callable only by an admin and deletes processed events older than each learner's
retention window.

## Engines (pure logic in `app/src/lib/personalization/`)

* **BKT** (`bkt.ts`): standard four-parameter update. Assisted answers are stored
  but never change the probability. No independent evidence means `NULL`
  probability and `unassessed` state. States: unassessed, studied,
  with_assistance, developing, proficient, mastered, needs_review. Retention is
  a half-life estimate from the last assessment; if retention falls below 0.55
  while the estimate is at least 0.55, the state becomes `needs_review`.
  Confidence is an entropy × evidence-count heuristic, not a statistical
  credible interval.
* **Prerequisites** (`prerequisites.ts`): soft gates. `locked` is always false.
  Missing prerequisites give `needs_diagnostic` or `needs_recovery` with a
  prerequisite recovery path. Advanced learners skip demonstrated objectives.
  Prerequisite cycles are rejected by the database and handled defensively in
  the graph builder.
* **Adaptive difficulty** (`difficulty.ts`): five levels and subject-specific
  dimensions/thresholds. Requires at least three recent attempts for automatic
  changes. One wrong answer never lowers difficulty. Learner overrides easier or
  harder apply even with little evidence. Low prerequisite readiness gives
  `prerequisite_revision`.
* **Spaced repetition** (`fsrs.ts`): TS-FSRS 6.0.1 (MIT), FSRS-6 scheduler.
  Ratings 1 Again, 2 Hard, 3 Good, 4 Easy. Revision is separate from BKT and
  flashcard recall does not change mastery probability directly.
* **Planner** (`planner.ts`): deterministic. Respects daily minutes, preferred
  study days, session length, review obligations and task caps. A day never gets
  more planned minutes than available. Feasibility is one of feasible, tight,
  at risk, impossible with a plain-language note. The default plan window is 14
  days; longer goals are noted, not silently ignored.
* **Recommendations** (`recommendations.ts`): nine weighted factors (relevance
  0.20, readiness 0.15, mastery gap 0.15, review urgency 0.15, goal alignment
  0.15, time fit 0.10, difficulty suitability 0.04, progression 0.03,
  preference match 0.03). Every recommendation has a reason, simple/detailed
  explanation, suggested action and suggested approach. No LLM, no engagement
  metrics.
* **Insights** (`insights.ts`): rules for prerequisite struggle, improvement,
  overdue revision, persistent difficulty, goal behind schedule, advanced
  readiness and insufficient evidence. No diagnosis or emotion inference.

## Events and processing

`POST /api/v1/personalization/events` validates an event, returns the stored
event when the idempotency key already exists, then processes it. Only sources
`practice`, `assessment` and `diagnostic` update BKT. Study events (lesson
started/completed, topic viewed) only mark `studied`. Marking a lesson complete
records a `lesson_completed` event and creates a review item; it never changes
mastery. No clicks, keystrokes or pauses are tracked.

## AI integration

`buildTutorPersonalizationContext()` is appended to the learner context in the
AI orchestrator when personalization is enabled and sharing is on. It includes
a bounded set of preferences, mastery estimates with uncertainty, prerequisite
gaps, the latest difficulty decision, recent signals, one insight and one
recommendation. `formatPersonalizationContext()` is a pure function and is
tested. The LLM is never used for mastery, planning, revision intervals or
scores.

## UI screens

* `/dashboard` — personalized home: next step, due revision, goal, mastery summary.
* `/knowledge-map` — mastery per objective with uncertainty and explanations.
* `/learning-path` — prerequisite-aware path, recovery recommendations.
* `/revision` — due review queue, FSRS preview, flashcard/rating flow.
* `/planner` — plan view, regeneration, activity completion, feasibility.
* `/insights` — rule-based insights.
* `/settings/personalization` — preferences, consent, sharing, export, reset.
* `/admin/personalization` — admin debugging: synthetic scenarios A–F (labelled
  simulated data, writes nothing) and read-only inspect of a real learner.

Navigation links are in the app shell. All new pages and API routes are behind
authentication.

## Technology evaluation

See `08-personalization-technology-evaluation.md`. RecBole, TensorFlow
Recommenders, Gorse and Microsoft Recommenders were reviewed and not adopted for
the current scale. TS-FSRS 6.0.1 (MIT) is the only new dependency.

## Limits

* No live Supabase/Docker in this environment: RLS and migration are verified
  in PGlite; live browser data flows were not exercised.
* BKT parameters are reasonable defaults, not calibrated on real data. No claim
  of learning gains.
* Retention purge has no schedule. An admin must call it or a future job must.
* Data export covers the learner's own personalization rows as JSON; account
  deletion relies on the profile/auth cascade.
* AI personalization context is unit-tested but not tested against a live model
  provider here.
