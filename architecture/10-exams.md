# Phase 10 — Examination Intelligence Engine

Date: 2026-12-19. Builds on Phases 05–09. Reuses learner profiles, roles,
courses/objectives, BKT mastery, learning events, study plans, the AI provider
layer (Phase 07) and the Phase 09 grading patterns. No new npm dependency.

## 1. Architecture

```
Authoring: syllabus → past papers → review → analytics + heatmap
           question bank (18 types, versions, reviews, duplicates)
           blueprint (presets, optional groups) → exam → sections → questions
Runtime:   ExamRoom (server clock, autosave, idempotent submit)
             └─ exam_start_attempt / exam_get_attempt / exam_save_response /
                exam_submit_attempt (SECURITY DEFINER RPCs)
Engines:   grading.ts (deterministic, partial, negative, tolerance, math
           equivalence, stepwise marks, rubric + AI suggestion)
           analysis.ts (summary, topics, readiness, recommendations, plan)
           past-papers.ts (extraction, 10 analytics, cautions)
           blueprint.ts, question.ts, syllabus.ts, interchange.ts, generation.ts
Evidence:  exam_evaluation_results → exam_analytics → readiness snapshot
           → exam_recommendations + exam_revision_plans → learning_events
```

Key files:

* `supabase/migrations/0007_exams.sql` — 20 tables, forced RLS (93 public tables
  total), 7 RPCs, triggers, seeds (1 syllabus, 1 published exam with 8
  questions, 10 bank items).
* `app/src/lib/exams/*` — pure engines and Supabase services.
* `app/src/app/api/v1/exams/**` — route handlers.
* `app/src/components/exams/**` — exam room, results, charts, heatmap, editors,
  studio, moderation, print.
* `app/src/app/(app)/exams/**` — 18 pages.
* `app/tests/exams.test.ts` — unit tests.
* `architecture/10-exams-technology-evaluation.md` — tool decisions.

## 2. Tables (20, all forced RLS)

| Area | Tables |
| --- | --- |
| Syllabus | `exam_syllabuses`, `exam_syllabus_topics` |
| Past papers | `exam_papers`, `exam_paper_questions`, `exam_import_jobs` |
| Question bank | `exam_question_bank_items`, `exam_question_versions`, `exam_question_reviews` |
| Exams | `exam_blueprints`, `exam_definitions`, `exam_sections`, `exam_questions` |
| Attempts | `exam_attempts`, `exam_responses`, `exam_evaluation_results` |
| Insight | `exam_analytics`, `exam_recommendations`, `exam_revision_plans` |
| Access and audit | `exam_accommodations`, `exam_audit_logs` |

Learners have no SELECT on `exam_questions` or `exam_question_bank_items`.
Attempt content is served stripped by `exam_get_attempt`. `exam_analytics` is
readable by the attempt owner only after the result is released.

## 3. RPCs

| RPC | Purpose |
| --- | --- |
| `exam_start_attempt` | Server timing (`expires_at`), attempt limit, accommodation extra time, idempotent key, reuse of an open attempt. |
| `exam_get_attempt` | Owner or staff. Returns sections, questions without answer fields (adds `blankIds` for fill-in-the-blanks), saved responses, server time. Hides score before release. |
| `exam_save_response` | Owner only, in progress, within 15 s grace after expiry. Upserts one response and increments `revision`. |
| `exam_submit_attempt` | Owner only. Sets `submitted`, computes `duration_seconds` up to `expires_at`. Repeat call returns `duplicate: true`. |
| `exam_evaluation_keys` | Full question snapshots for grading. Only after submission, only before results are released, only for the owner. |
| `exam_record_evaluation` | Stores per-question evaluation rows, score, percentage; pending or released. |
| `exam_get_results` | Owner or staff. Before release returns `released: false` and null score. |

## 4. Question types (18)

`single_choice`, `multiple_select`, `true_false`, `fill_blanks`, `numerical`,
`math_expression`, `short_answer`, `long_answer`, `essay`, `matching`,
`ordering`, `diagram`, `image_based`, `case_study`, `scenario`, `programming`,
`code_output`, `multi_part`.

Statuses: `ai_generated`, `imported`, `draft`, `awaiting_review`, `verified`,
`published`, `archived`. `isQuestionApproved` is `verified` or `published`.
AI-generated and imported items cannot jump to `verified` or `published`.
Editing an approved item moves it back to `awaiting_review`. Duplicate check
uses a normalised fingerprint (statement + type + option text).

## 5. Grading

* Deterministic: single/image based, multiple select (partial when the snapshot
  allows it and no wrong option is picked), true/false, fill blanks (per blank,
  partial), numerical (tolerance, accepted values, optional unit), matching,
  ordering (longest common subsequence), code output, short answer (accepted
  list, keywords, otherwise `needs_review`), multi-part (per part).
* Negative marks apply to `incorrect` only, never to `unattempted`.
* Math equivalence: own safe parser (no `eval`, no `Function`), sample-point
  comparison, one variable, whitelisted functions. Unknown input returns null.
* Stepwise marks: method, substitution and final steps matched by keywords;
  working can earn part of the marks.
* Rubric questions (`long_answer`, `essay`, `diagram`, `case_study`,
  `scenario`, `programming`) are `needs_review` with 0 marks when there is no
  AI evaluation. An AI evaluation is labelled `ai_suggested` and keeps
  `review_status = needs_review` until a person confirms it. A
  `human_required` review policy ignores AI suggestions. AI calls are capped
  at 4 per attempt and stop after the first failure. No provider gives a
  manual `needs_review` 0; the API returns an honest unavailable error for
  explicit generation calls.

## 6. Analysis, readiness and planning

* Optional groups: all questions appear in the paper. Only the best
  `groupAttemptCount` questions count for the score (attempted first, then
  awarded marks).
* Analytics: summary, topic, unit, difficulty and type performance, strengths,
  weaknesses, time use. Readiness bands: `not_started`, `building`,
  `developing`, `nearly_ready`, `strong`. Every readiness result carries
  factors, explanation, confidence and the limitation that it does not
  guarantee a grade.
* Recommendations cite evidence and link to real pages. Revision plan spaces
  topics, keeps each day within the daily minutes and uses the final two days
  for a mock and a light review.
* Past-paper analytics (10 groups): topic frequency, topic marks share, year
  trend, topic × year matrix, question type mix, difficulty mix, long vs
  short, repeated concepts, unit coverage, syllabus coverage and uncovered
  topics. Every view carries the caution "Historical frequency is not a
  guarantee" and small-sample warnings.

## 7. Interchange

Exports: exam as QTI 3.0 test + items (partial support, notes list what is
not represented), exam definition JSON, results CSV with candidate references
only (no email or name), bank CSV/JSON, printable paper HTML (answers
excluded), separate answer-key preview. Imports: JSON, CSV, QTI subset,
Moodle XML subset; DOCTYPE/ENTITY input is rejected. All imports go to the
review screen first and are stored with status `imported`.

## 8. Security

* RLS on all 20 tables. Owners manage their own rows; staff read for support.
* Attempts and responses are written only through RPCs. Learners cannot
  update attempts, insert responses, or delete responses directly.
* Answer keys and rubrics never leave the server before submission.
* Results hidden until release or the release time; evaluation keys closed
  again after release.
* Import size and depth limits, XML entity rejection, strict Zod schemas.
* Moderation and release actions write `exam_audit_logs`.
* No invasive proctoring claim; the UI states that timing is server-side but
  the system is not cheat-proof.

## 9. Known limits

* QTI 3.0 and Moodle XML support is partial (objective types, not all 18).
* No OCR for scanned PDFs; past papers are imported as JSON, CSV or text.
* AI rubric evaluation needs a configured Phase 07 provider.
* Live Supabase, RLS in a hosted database, browser E2E and screen-reader runs
  were not executed in this environment.
