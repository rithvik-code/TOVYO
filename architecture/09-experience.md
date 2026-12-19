# Phase 09 — Interactive Learning Experience Engine

Date: 2026-12-18. Builds on Phases 05–08. Reuses courses, objectives, BKT
mastery, FSRS review items, learning events, AI providers and the personalization
profile. No duplicate learner, course or AI infrastructure.

## 1. Architecture

```
Content:   experience_lessons → lesson_blocks → activities (answer key server-side)
Runtime:   LessonWorkspace / PracticePlayer
             └─ ActivityRenderer (registry dispatch)
                  └─ 12 activity editors → onSubmit → API route → gradeActivity
Engines:   activity.ts (grading, numeric parser, validation)
           registry.ts (activity + block registry, URL safety, worker source)
           hints.ts (4-level hint engine)
           practice.ts (adaptive plan, gamification pure functions)
           generation.ts (AI schema, validation, provider call)
           data.ts (Supabase services, events, FSRS, gamification)
Evidence:  recordLearningEvent → BKT (Phase 08) only for deterministic
           independent practice; FSRS for flashcards; study events otherwise
```

Key files:

* `supabase/migrations/0006_experience.sql` — 12 tables, forced RLS, triggers, seeds.
* `app/src/lib/experience/*` — pure engines and services.
* `app/src/app/api/v1/experience/**` — 16 route files.
* `app/src/components/experience/**` — activity editors, workspace, practice, studio.
* `app/src/app/(app)/{lessons,practice,studio}/**` — pages.
* `app/tests/experience.test.ts` — 40 unit tests.
* `architecture/09-experience-technology-evaluation.md` — tool decisions.

## 2. Activity contract

Every activity (table `experience_activities` + version snapshot) has:

* `id`, `lesson_id`, `course_id`, `objective_id`, `owner_id` — ownership.
* `title`, `instructions`, `activity_type`, `difficulty` 1–5, `estimated_minutes`.
* `question` JSONB — prompt, options, pairs, image URL, scenario graph.
* `answer` JSONB — answer key, tolerance, accepted phrases, rubric, explanation.
  **Never sent to learners.** `toLearnerActivity` strips `answer` and `hints`.
* `interaction` JSONB — attempts, reveal policy, shuffle, flags.
* `validation_rules`, `feedback`, `scoring`, `completion`, `accessibility` JSONB.
* `hints` JSONB — up to four graduated hints.
* `version`, `status` (`draft → generated → validated → reviewed → published → archived`), `ai_generated`, timestamps.

New types plug in at four points: `ACTIVITY_TYPES`, a renderer in
`components/experience/activities/`, a `gradeActivity` branch, and a
`validateAnswerKey` branch. The lesson renderer and API routes do not change.

## 3. Activity types (all 12)

| Type | Default grading | Partial credit | Notes |
| --- | --- | --- | --- |
| `multiple_choice` | deterministic | yes (multi-select, 0.8 × share) | single or multi select, misconception feedback |
| `true_false` | deterministic | no | misconception by selected value |
| `fill_blanks` | deterministic | yes (share of blanks) | `{{id}}` placeholders, accepted variations, per-blank case setting |
| `matching` | deterministic | yes | labelled select menus, not drag-only |
| `ordering` | deterministic | yes (LCS normalized) | move up/down buttons; duplicate/invalid ids fail |
| `drag_drop` | deterministic | yes | pointer drag **and** a labelled select alternative |
| `flashcard` | self-report | n/a | known/difficult; Phase 08 FSRS `review_items` and `review_logs` update |
| `short_answer` | deterministic keywords/phrase, else `needs_review`; optional AI suggestion labelled `ai_suggested` | keyword weights | different wording is never marked wrong automatically; manual review or AI suggestion |
| `numerical` | deterministic | unit mismatch = 0.7 | decimals, fractions, mixed numbers, arithmetic expressions (`+ - * / ^`), tolerance, unit, step feedback |
| `code` | JavaScript only, tests run in browser Worker; otherwise `needs_review` | yes (share of passing tests) | client-reported results; not tamper-proof; never run on server |
| `hotspot` | deterministic | yes | image regions in percent + textual region buttons and alt text |
| `branching_scenario` | deterministic | `best_path` scoring optional | path validation, endings, per-choice feedback, resumable path in state |

Limits: every answer key is size/type checked. Lists are bounded in the API and
editor. Unknown activity types fail safely with a message.

## 4. Lesson engine

Lesson blocks are validated by `validateBlockContent` against
`LESSON_BLOCK_TYPES` (introduction, objectives, explanation, analogy, example,
math, graph, code, image, diagram, video placeholder, activity/quiz/flashcard/
matching/drag_drop/hotspot/scenario, knowledge_check, takeaways, reflection,
resources, exploration). Unknown block types and script-like content are
rejected. No AI-generated HTML, JavaScript or React is executed; React escapes
all plain text. Math uses KaTeX with `trust: false` and `throwOnError: false`.

`LESSON_SEQUENCES` provides subject hints (mathematics, programming, history,
science, languages, music) but the creator can order blocks freely. Seeded
lessons show three different sequences.

The lesson workspace has: block navigation with progress and seen marks,
intersection-based seen tracking (persisted server-side), inline activities,
expandable knowledge checks, a private local reflection note, completion
summary, and an **AI assistant panel** that sends bounded lesson context
(title, summary, objective, current block, max 1600 chars) to the existing
`/api/v1/ai/chat` with tools disabled. The AI runtime is not bypassed and its
own permissions, provider setup and safety rules still apply.

## 5. Feedback and hints

`gradeActivity` returns a `GradeFeedback` with title, summary, explanation,
what went well, what to review, misconception, next step and per-step items.
UI shows text badges plus icons (`✓ ◐ ✗ ◌`), so colour is not the only signal.

Hint levels 1 (clue) → 2 (concept) → 3 (approach) → 4 (worked example). Hints
are served one level at a time by server routes; `hintLeaksAnswer` is used in
tests. Hints are recorded as evidence but never treated as proof of poor
understanding. In practice, hint use marks the item assisted; BKT ignores
assisted and self-reported attempts.

## 6. AI-generated content

Flow: request → Phase 07 provider (`createProviders`, `modelsForTier`, user AI
settings) → strict JSON → `parseGeneratedJson` → `validateGeneratedExperience`
(zod schema, ≤ 20 KB per activity, duplicates, block references, answer keys,
unsafe script/URL checks, numeric key must be finite) → save as **editable
draft** (`ai_generated = true`, status `generated` or `validated` in validation
report) → human review (`markLessonReviewed`) → publish.

The AI never publishes. If no provider is configured, `POST
/api/v1/experience/generate` returns an honest `503`/`422`; nothing is faked.
Short-answer AI review, when a provider is configured, is returned as
`ai_suggested`, labelled "not an official grade" in the UI, and never stored as
a deterministic correct/incorrect result.

No automated proof of mathematical correctness exists for arbitrary word
problems. Numeric answer keys are checked for finite numeric form and schema
consistency; a human must review generated content before publishing.

## 7. Adaptive practice

`buildPracticePlan` selects from published activities using Phase 08 data:
mastery estimate, recent outcomes, due review date, last served time,
difficulty, estimated minutes and available time. Eight modes: quick, topic,
weak_area, revision, mixed, challenge, guided, independent. It avoids items
served in the last 7 days when possible, limits a repeated type, and explains
each pick (`reason`) and the session (`rationale`).

Persistent sessions (`experience_practice_sessions`, `experience_practice_items`)
save a snapshot of the learner activity, status, attempts, hints, responses and
results. Answers are idempotent via `(user_id, idempotency_key)`. Pause, resume,
refresh, interrupted sessions and completion are handled. Completing a session
marks skipped items skipped and writes `practice_completed` plus optional XP.

Flashcards call `ensureReviewItemForObjective` + `submitReview` (Phase 08 FSRS)
and return the next due time. Lesson completion writes a study-only event and a
review item; it never changes mastery.

## 8. Evidence model

| Interaction | Event | Mastery effect |
| --- | --- | --- |
| Lesson opened / block seen | `lesson_started` / study progress | none |
| Lesson completed | `lesson_completed` | none (review item only) |
| Practice answer, deterministic, no hint, first attempt | `question_answered` (`source: app`) | yes, BKT update |
| Practice answer, hinted or retried after error | recorded as assisted | no BKT mastery update |
| Flashcard self-report | FSRS review log | no BKT update |
| Short answer AI suggestion | `ai_suggested` | no |
| Short answer manual review | `needs_review` | no |
| Code outcome | practice attempt only | no BKT update (client-reported) |
| Branching scenario / audit-style completion | practice attempt | no BKT update |

## 9. Gamification

Optional (`experience_gamification.enabled`), local to the learner, no public
rankings. XP reward table excludes `page_view` and `button_click` (0 XP).
Lesson/practice/challenge/review events award XP. Daily cap 120. Achievements
are idempotent (`unique(user_id, key)`). Streaks count consecutive active days;
a missed day resets the count to 1 without losing XP or achievements. Learners
can turn rewards off in `/practice`; progress and mastery are unchanged.

Known limitation: the table stores total XP only, not XP earned today, so the
service passes `xpToday = 0`; the daily cap is enforced by the pure function and
covered by unit tests, but is not yet persisted per day.

## 10. Studio and permissions

`/studio` lists lessons the user can manage, offers manual draft creation and
AI generation. `/studio/[id]` edits details, reorders/edits blocks, validates,
marks reviewed, publishes, duplicates and archives. `/studio/[id]/preview`
renders the real lesson workspace with local grading and no progress writes.
`/studio/activities/[id]` (and `/new`) edits activity JSON, hints and shows a
live answer-key check.

* Any signed-in user can create a **personal draft** owned by them (optional
  course link only if they can edit that course).
* Only the owner, staff or an authorized course owner can edit a lesson's
  content or preview it (`canManageLesson`).
* Published lessons and activities are locked; duplicate to change them.
* RLS enforces ownership and published/draft visibility independently of the UI.

## 11. Database

12 tables in `0006_experience.sql` (73 public tables with forced RLS):
`experience_lessons`, `experience_lesson_versions`, `experience_activities`,
`experience_activity_versions`, `experience_lesson_blocks`,
`experience_generated_content`, `experience_practice_sessions`,
`experience_practice_items`, `experience_attempts`,
`experience_lesson_progress`, `experience_gamification`,
`experience_achievement_awards`.

Highlights:

* Unique `(user_id, idempotency_key)` on attempts; unique `(user_id, key)`
  achievement awards; unique `(lesson_id, version)` and
  `(activity_id, version)` snapshots.
* Attempts store activity snapshot, outcome, score, hints, evaluation source and
  timestamps. FK `on delete set null` keeps historical attempts if content is
  removed; published content is immutable.
* RLS: published lessons/blocks/activities readable by signed-in users; drafts
  only owner/staff; writes only owner/staff; practice/attempts/progress/rewards
  own rows (admin read for attempts); generated content owner or staff.
* Cascade deletes clean up learner rows when the auth user is deleted.
* Seeds: 3 published lessons (linear equations, SQL joins, music intervals),
  24 blocks, activities covering all 12 types.

## 12. Security and content safety

* Server-side zod/JSON validation on every route; bounded payload sizes.
* Ranking/grade logic runs server-side from the database answer key; the learner
  never receives `answer` or `hints` in lesson payloads.
* AI and user text are rendered as text, not HTML. Only KaTeX output is injected,
  with `trust: false`.
* External image/resource URLs must be same-site paths or `https` (`isSafeUrl`).
* Code runs only in a dedicated Web Worker (no DOM, no network APIs, time limit)
  built from a fixed template; user code is never sent to the server for
  execution. Results are client-reported and not tamper-proof.
* Rate limits: existing middleware/API rate limiting for `/api/v1/*` applies;
  hint/submit endpoints additionally validate bounds and ownership.
* Ownership and content access are checked in routes and enforced by RLS.

## 13. Accessibility

* Native form controls, fieldsets/legends and labels; `aria-live` feedback.
* Ordering, drag-and-drop and matching all have non-drag keyboard alternatives.
* Hotspots show alt text and a labelled region button list; the SVG graph
  exposes a text description and native range input.
* Text + icon indicators for correctness (not colour only).
* `prefers-reduced-motion` disables transitions in the workspace.
* Local reflection note with label; captions for media blocks; placeholders
  clearly marked.
* Mobile layout: single column with stacked navigation; sidebar appears at
  ≥ 980 px. No real screen-reader or device lab test was run in this environment.

## 14. Performance

* KaTeX is dynamically imported only when a math block renders.
* No Phaser, Blockly, Pyodide, Three.js, Monaco or React Flow in the bundle.
* Code Worker source is built on demand as a Blob only when the learner runs code.
* SQL indexes cover lessons, blocks, activities, sessions, items, attempts,
  generated content and progress. Practice session reads are by primary key +
  owner filter. No unbounded scans in routes.

## 15. Setup and tests

Requirements unchanged: Node 20+, npm, Supabase (or PGlite for migration
verification). Apply migration `0006_experience.sql`. No new environment
variables. AI generation needs the Phase 07 provider settings that already
exist (e.g. `DEEPSEEK_API_KEY` or Ollama). Run:

```bash
cd app
npm run typecheck
npm run lint
npx vitest run
npm run db:verify
npm run build
npm run smoke
```

Test coverage in `tests/experience.test.ts`: all 12 grading types, partial
credit, numeric expressions/units/tolerance, short-answer wording policy and AI
labelling, code isolation and unsupported languages, hints and no-leak checks,
URL/block safety, worker source, 8 practice modes, gamification anti-manipulation,
generated-content validation (valid, malformed, duplicate, unsafe URL, script,
non-JS code).

## 16. Known limitations (honest list)

* No live Supabase/Docker, signed-in browser flows or end-to-end browser tests
  were run here. UI layout, focus order and screen-reader behaviour are not
  verified in a real browser.
* No AI provider credentials in this environment: live generation and live
  short-answer AI review were not exercised against a real model, only unit
  validated with mock payloads/validation logic.
* JavaScript code results are client-reported in a Worker, not tamper-proof.
  Other languages are not executed.
* Daily XP cap is not persisted per day (see §9).
* Standalone lesson activity hint count is client-supplied; practice hint count
  is server-incremented.
* Generated math word problems can still have a wrong numeric key if a human
  reviewer does not check; AI output is never labelled expert-verified.
* No captions/transcript pipeline for real uploaded video; video blocks are
  restricted to safe URLs with required text alternative.
* Preview mode grades locally and does not save progress.
* Gamification has no cross-device daily counter and no public leaderboard
  (by design).
