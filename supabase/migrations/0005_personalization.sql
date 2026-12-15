-- TOVYO — Phase 08: Personalization Engine
-- Learner profile, learning events, Bayesian Knowledge Tracing mastery,
-- spaced repetition (TS-FSRS), study plans, recommendations, insights and
-- adaptive difficulty. Every table has RLS enabled and forced.
--
-- Design notes:
-- * Existing Phase 05/06 tables stay the source of truth for profiles, goals,
--   courses, objectives, prerequisites and progress. This migration extends
--   learning_goals and adds evidence/derived-personalization tables only.
-- * Historical evidence (learning_events, mastery_history, review_logs) is
--   separate from the latest calculated state (learner_knowledge_states,
--   review_items, learner_recommendations, learner_insights).
-- * No synthetic learner rows are seeded. Only model configuration and
--   difficulty policy rows are seeded.

-- ------------------------------------------------- extend learning_goals

alter table public.learning_goals add column if not exists subject_id uuid references public.subjects (id) on delete set null;
alter table public.learning_goals add column if not exists course_id uuid references public.courses (id) on delete set null;
alter table public.learning_goals add column if not exists priority integer not null default 2 check (priority between 1 and 3);
alter table public.learning_goals add column if not exists session_minutes integer not null default 25 check (session_minutes between 10 and 120);
alter table public.learning_goals add column if not exists qualification text;
comment on column public.learning_goals.priority is '1 = high, 2 = normal, 3 = low.';
comment on column public.learning_goals.session_minutes is 'Preferred study session length in minutes.';

-- ------------------------------------------------ learner profile engine

create table if not exists public.personalization_profiles (
  user_id                     uuid primary key references public.profiles (id) on delete cascade,
  learner_type                text not null default 'independent'
                              check (learner_type in ('school', 'university', 'exam', 'professional',
                                                      'researcher', 'hobby', 'independent', 'lifelong', 'other')),
  -- Self-reported only. Never treated as confirmed mastery.
  experience_level            text not null default 'new'
                              check (experience_level in ('new', 'some', 'confident', 'advanced')),
  self_reported_topics        text[] not null default '{}',
  known_prerequisites         text[] not null default '{}',
  preferred_approaches        text[] not null default '{}',
  available_minutes           integer not null default 20 check (available_minutes between 10 and 240),
  preferred_days              smallint[] not null default '{1,2,3,4,5}',
  preferred_time              text not null default 'any' check (preferred_time in ('any', 'morning', 'afternoon', 'evening')),
  pace                        text not null default 'steady' check (pace in ('gentle', 'steady', 'intensive')),
  language                    text not null default 'en' check (char_length(language) between 2 and 12),
  accessibility               jsonb not null default '{}'::jsonb,
  device_limits               text,
  session_minutes             integer not null default 25 check (session_minutes between 10 and 120),
  reminders_enabled           boolean not null default true,
  reminder_time               time,
  streak_opt_in               boolean not null default false,
  gamification_opt_in         boolean not null default false,
  -- Personalization controls.
  personalization_enabled     boolean not null default true,
  share_in_tutor              boolean not null default true,
  recommendations_enabled     boolean not null default true,
  difficulty_preference       text not null default 'auto' check (difficulty_preference in ('auto', 'easier', 'as_planned', 'harder')),
  desired_retention           numeric(4, 3) not null default 0.900 check (desired_retention between 0.700 and 0.970),
  max_daily_reviews           integer not null default 20 check (max_daily_reviews between 0 and 100),
  revision_days               smallint[] not null default '{0,1,2,3,4,5,6}',
  data_retention_days         integer not null default 730 check (data_retention_days between 30 and 3650),
  consent_at                  timestamptz,
  created_at                  timestamptz not null default now(),
  updated_at                  timestamptz not null default now()
);
comment on table public.personalization_profiles is 'Learning preferences, constraints and personalization controls. One row per learner. Self-reported experience is not mastery evidence.';

-- ------------------------------------------- mastery model configuration

create table if not exists public.mastery_model_versions (
  id                         uuid primary key default gen_random_uuid(),
  key                        text not null check (key ~ '^[a-z0-9_-]{2,60}$'),
  version                    integer not null check (version >= 1),
  algorithm                  text not null default 'bkt' check (algorithm in ('bkt')),
  subject_scope              text not null default 'global' check (subject_scope ~ '^[a-z0-9_-]{2,60}$'),
  p_init                     numeric(5, 4) not null check (p_init > 0 and p_init < 1),
  p_learn                    numeric(5, 4) not null check (p_learn > 0 and p_learn < 1),
  p_guess                    numeric(5, 4) not null check (p_guess > 0 and p_guess < 1),
  p_slip                     numeric(5, 4) not null check (p_slip > 0 and p_slip < 1),
  retention_half_life_days   integer not null default 30 check (retention_half_life_days between 1 and 365),
  assumptions                text,
  is_active                  boolean not null default true,
  created_at                 timestamptz not null default now(),
  unique (key, version, subject_scope)
);
comment on table public.mastery_model_versions is 'BKT parameter sets. subject_scope matches a subject slug (for example mathematics); global is the fallback.';

-- ---------------------------------------------------------- learning events

create table if not exists public.learning_events (
  id                 uuid primary key default gen_random_uuid(),
  user_id            uuid not null references public.profiles (id) on delete cascade,
  event_type         text not null check (event_type in (
                       'lesson_started', 'lesson_completed', 'topic_viewed',
                       'question_attempted', 'question_answered', 'hint_requested',
                       'explanation_requested', 'answer_revised', 'practice_completed',
                       'flashcard_reviewed', 'assessment_completed',
                       'simpler_explanation_requested', 'different_method_requested',
                       'confusion_reported', 'objective_demonstrated')),
  course_id          uuid references public.courses (id) on delete set null,
  topic_id           uuid references public.topics (id) on delete set null,
  objective_id       uuid references public.learning_objectives (id) on delete set null,
  session_id         text check (session_id is null or char_length(session_id) <= 100),
  activity_id        text check (activity_id is null or char_length(activity_id) <= 120),
  source             text not null default 'app' check (source in (
                       'app', 'tutor', 'practice', 'assessment', 'diagnostic', 'review', 'import', 'admin_sim')),
  correct            boolean,
  hint_used          boolean not null default false,
  assisted           boolean not null default false,
  response_ms        integer check (response_ms is null or response_ms between 0 and 3600000),
  difficulty         smallint check (difficulty is null or difficulty between 1 and 5),
  question_id        text check (question_id is null or char_length(question_id) <= 120),
  evidence           jsonb not null default '{}'::jsonb,
  occurred_at        timestamptz not null default now(),
  idempotency_key    text not null check (char_length(idempotency_key) between 1 and 160),
  processing_status  text not null default 'received' check (processing_status in ('received', 'processed', 'ignored', 'error')),
  processed_at       timestamptz,
  created_at         timestamptz not null default now(),
  -- Event idempotency: one event per learner key.
  unique (user_id, idempotency_key)
);
comment on table public.learning_events is 'Explicit learning interaction evidence. No click, keystroke or pause tracking. Duplicate retries hit the unique key and are not processed twice.';
create index if not exists learning_events_user_time_idx on public.learning_events (user_id, occurred_at desc);
create index if not exists learning_events_user_objective_idx on public.learning_events (user_id, objective_id, occurred_at desc);
create index if not exists learning_events_user_type_idx on public.learning_events (user_id, event_type);

-- ---------------------------------------------------- knowledge mastery state

create table if not exists public.learner_knowledge_states (
  user_id              uuid not null references public.profiles (id) on delete cascade,
  objective_id         uuid not null references public.learning_objectives (id) on delete cascade,
  mastery_probability  numeric(5, 4) check (mastery_probability is null or (mastery_probability > 0 and mastery_probability < 1)),
  confidence           numeric(5, 4) check (confidence is null or (confidence >= 0 and confidence <= 1)),
  state                text not null default 'unassessed' check (state in (
                         'unassessed', 'studied', 'with_assistance', 'developing',
                         'proficient', 'mastered', 'needs_review')),
  evidence_level       text not null default 'none' check (evidence_level in ('none', 'studied', 'assisted', 'independent', 'mastered')),
  attempts             integer not null default 0 check (attempts >= 0),
  correct              integer not null default 0 check (correct >= 0),
  incorrect            integer not null default 0 check (incorrect >= 0),
  assisted_attempts    integer not null default 0 check (assisted_attempts >= 0),
  assisted_correct     integer not null default 0 check (assisted_correct >= 0),
  independent_correct  integer not null default 0 check (independent_correct >= 0),
  hint_count           integer not null default 0 check (hint_count >= 0),
  avg_response_ms      numeric(10, 1),
  recent_results       boolean[] not null default '{}',
  last_success_at      timestamptz,
  last_assessed_at     timestamptz,
  last_review_at       timestamptz,
  retention_estimate   numeric(5, 4) check (retention_estimate is null or (retention_estimate >= 0 and retention_estimate <= 1)),
  last_event_id        uuid references public.learning_events (id) on delete set null,
  evidence_source      text,
  model_version_id     uuid references public.mastery_model_versions (id) on delete set null,
  created_at           timestamptz not null default now(),
  updated_at           timestamptz not null default now(),
  primary key (user_id, objective_id)
);
comment on table public.learner_knowledge_states is 'Latest mastery estimate per learner and objective. mastery_probability is NULL when no independent assessment evidence exists (never a fake zero or 100%). History stays in mastery_history.';
create index if not exists learner_knowledge_states_user_idx on public.learner_knowledge_states (user_id, state);
create index if not exists learner_knowledge_states_user_updated_idx on public.learner_knowledge_states (user_id, updated_at desc);

create table if not exists public.mastery_history (
  id                    uuid primary key default gen_random_uuid(),
  user_id               uuid not null references public.profiles (id) on delete cascade,
  objective_id          uuid not null references public.learning_objectives (id) on delete cascade,
  event_id              uuid references public.learning_events (id) on delete set null,
  previous_probability  numeric(5, 4),
  new_probability       numeric(5, 4),
  previous_confidence   numeric(5, 4),
  new_confidence        numeric(5, 4),
  previous_state        text,
  new_state             text,
  model_version_id      uuid references public.mastery_model_versions (id) on delete set null,
  parameters            jsonb not null default '{}'::jsonb,
  correct               boolean,
  assisted              boolean not null default false,
  evidence_source       text,
  created_at            timestamptz not null default now()
);
comment on table public.mastery_history is 'Append-only record of every mastery update. One row per event and objective.';
create index if not exists mastery_history_user_objective_idx on public.mastery_history (user_id, objective_id, created_at desc);
create unique index if not exists mastery_history_event_objective_idx on public.mastery_history (event_id, objective_id) where event_id is not null;

-- ---------------------------------------------- spaced repetition (FSRS)

create table if not exists public.review_items (
  id               uuid primary key default gen_random_uuid(),
  user_id          uuid not null references public.profiles (id) on delete cascade,
  course_id        uuid references public.courses (id) on delete set null,
  topic_id         uuid references public.topics (id) on delete set null,
  objective_id     uuid references public.learning_objectives (id) on delete cascade,
  kind             text not null default 'objective' check (kind in ('objective', 'flashcard', 'activity')),
  title            text not null check (char_length(title) between 2 and 240),
  prompt           text not null,
  answer           text,
  -- FSRS-6 card state stored as columns, not one JSON blob.
  fsrs_card_id     uuid not null default gen_random_uuid(),
  fsrs_version     text not null default 'FSRS-6',
  state            smallint not null default 0 check (state between 0 and 3),
  schedule_status  text not null default 'new',
  due_at           timestamptz not null default now(),
  last_review_at   timestamptz,
  stability        numeric(10, 4) not null default 0,
  difficulty       numeric(10, 4) not null default 0,
  scheduled_days   numeric(10, 2) not null default 0,
  learning_step    smallint not null default 0,
  reps             integer not null default 0,
  lapses           integer not null default 0,
  is_suspended     boolean not null default false,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);
comment on table public.review_items is 'Revision cards scheduled by TS-FSRS. Flashcard retention is not proof of conceptual mastery.';
create unique index if not exists review_items_user_objective_idx on public.review_items (user_id, objective_id, kind) where objective_id is not null;
create index if not exists review_items_user_due_idx on public.review_items (user_id, is_suspended, due_at);
create index if not exists review_items_user_course_idx on public.review_items (user_id, course_id);

create table if not exists public.review_logs (
  id                 uuid primary key default gen_random_uuid(),
  user_id            uuid not null references public.profiles (id) on delete cascade,
  review_item_id     uuid not null references public.review_items (id) on delete cascade,
  rating             smallint not null check (rating between 1 and 4),
  state_before       smallint not null,
  state_after        smallint not null,
  due_before         timestamptz,
  due_after          timestamptz not null,
  stability_before   numeric(10, 4) not null default 0,
  stability_after    numeric(10, 4) not null default 0,
  difficulty_before  numeric(10, 4) not null default 0,
  difficulty_after   numeric(10, 4) not null default 0,
  stability          numeric(10, 4) not null default 0,
  difficulty         numeric(10, 4) not null default 0,
  scheduled_days     numeric(10, 2) not null default 0,
  learning_step      smallint not null default 0,
  review_time        timestamptz not null default now(),
  duration_ms        integer check (duration_ms is null or duration_ms between 0 and 3600000),
  created_at         timestamptz not null default now()
);
comment on table public.review_logs is 'Append-only revision history with FSRS rating (1 Again, 2 Hard, 3 Good, 4 Easy).';
create index if not exists review_logs_user_time_idx on public.review_logs (user_id, review_time desc);
create index if not exists review_logs_item_idx on public.review_logs (review_item_id, review_time desc);

-- --------------------------------------------------------- study planner

create table if not exists public.study_plans (
  id               uuid primary key default gen_random_uuid(),
  user_id          uuid not null references public.profiles (id) on delete cascade,
  goal_id          uuid references public.learning_goals (id) on delete set null,
  course_id        uuid references public.courses (id) on delete set null,
  title            text not null check (char_length(title) between 2 and 160),
  start_date       date not null default current_date,
  target_date      date,
  daily_minutes    integer not null check (daily_minutes between 10 and 240),
  session_minutes  integer not null check (session_minutes between 10 and 120),
  status           text not null default 'active' check (status in ('active', 'paused', 'archived')),
  feasibility      text not null default 'feasible' check (feasibility in ('feasible', 'tight', 'at_risk', 'impossible')),
  feasibility_note text,
  summary          jsonb not null default '{}'::jsonb,
  generated_at     timestamptz not null default now(),
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);
create index if not exists study_plans_user_status_idx on public.study_plans (user_id, status, updated_at desc);

create table if not exists public.study_plan_activities (
  id                uuid primary key default gen_random_uuid(),
  plan_id           uuid not null references public.study_plans (id) on delete cascade,
  user_id           uuid not null references public.profiles (id) on delete cascade,
  day               date not null,
  position          integer not null default 0,
  kind              text not null check (kind in ('new_learning', 'practice', 'revision', 'prerequisite_recovery', 'assessment', 'enrichment')),
  title             text not null check (char_length(title) between 2 and 200),
  description       text,
  reason            text,
  course_id         uuid references public.courses (id) on delete set null,
  objective_id      uuid references public.learning_objectives (id) on delete set null,
  review_item_id    uuid references public.review_items (id) on delete set null,
  estimated_minutes integer not null check (estimated_minutes between 1 and 240),
  status            text not null default 'planned' check (status in ('planned', 'completed', 'missed', 'skipped')),
  completed_at      timestamptz,
  metadata          jsonb not null default '{}'::jsonb,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);
create index if not exists study_plan_activities_plan_day_idx on public.study_plan_activities (plan_id, day, position);
create index if not exists study_plan_activities_user_day_idx on public.study_plan_activities (user_id, day, status);

-- -------------------------------------------------- recommendations and insights

create table if not exists public.learner_recommendations (
  id               uuid primary key default gen_random_uuid(),
  user_id          uuid not null references public.profiles (id) on delete cascade,
  kind             text not null check (kind in ('review', 'prerequisite', 'continue', 'challenge', 'practice', 'explore', 'diagnostic', 'goal', 'new_subject')),
  course_id        uuid references public.courses (id) on delete set null,
  objective_id     uuid references public.learning_objectives (id) on delete set null,
  review_item_id   uuid references public.review_items (id) on delete set null,
  title            text not null check (char_length(title) between 2 and 200),
  reason_code      text not null,
  reason_text      text not null,
  suggested_action text,
  suggested_approach text,
  estimated_minutes integer check (estimated_minutes is null or estimated_minutes between 1 and 240),
  score            numeric(6, 4) not null check (score >= 0 and score <= 1),
  score_breakdown  jsonb not null default '[]'::jsonb,
  status           text not null default 'active' check (status in ('active', 'dismissed', 'completed', 'expired')),
  dismissed_at     timestamptz,
  generated_at     timestamptz not null default now(),
  expires_at       timestamptz,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);
create index if not exists learner_recommendations_user_status_idx on public.learner_recommendations (user_id, status, score desc);
create index if not exists learner_recommendations_user_generated_idx on public.learner_recommendations (user_id, generated_at desc);

create table if not exists public.learner_insights (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references public.profiles (id) on delete cascade,
  kind          text not null check (kind in ('prerequisite_struggle', 'improving', 'stale_review', 'persistent_difficulty', 'goal_behind', 'advanced_ready', 'insufficient_evidence')),
  severity      text not null default 'info' check (severity in ('info', 'warning', 'high')),
  title         text not null check (char_length(title) between 2 and 200),
  body          text not null,
  objective_id  uuid references public.learning_objectives (id) on delete cascade,
  course_id     uuid references public.courses (id) on delete set null,
  evidence      jsonb not null default '{}'::jsonb,
  status        text not null default 'active' check (status in ('active', 'dismissed', 'replaced')),
  generated_at  timestamptz not null default now(),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
create index if not exists learner_insights_user_status_idx on public.learner_insights (user_id, status, generated_at desc);

-- ------------------------------------------------- adaptive difficulty policy

create table if not exists public.difficulty_policies (
  id             uuid primary key default gen_random_uuid(),
  subject_scope  text not null unique check (subject_scope ~ '^[a-z0-9_-]{2,60}$'),
  label          text not null,
  dimensions     jsonb not null default '[]'::jsonb,
  levels         jsonb not null default '[]'::jsonb,
  thresholds     jsonb not null default '{}'::jsonb,
  is_active      boolean not null default true,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);
comment on table public.difficulty_policies is 'Subject-specific difficulty dimensions and adaptation thresholds. Never one universal difficulty formula.';

create table if not exists public.learner_difficulty_states (
  id                 uuid primary key default gen_random_uuid(),
  user_id            uuid not null references public.profiles (id) on delete cascade,
  course_id          uuid references public.courses (id) on delete cascade,
  objective_id       uuid references public.learning_objectives (id) on delete cascade,
  policy_scope       text not null default 'default',
  current_level      smallint not null default 2 check (current_level between 1 and 5),
  recommended_level  smallint not null default 2 check (recommended_level between 1 and 5),
  action             text not null default 'maintain' check (action in ('increase', 'maintain', 'decrease', 'enrichment', 'prerequisite_revision')),
  reason             text not null,
  inputs             jsonb not null default '{}'::jsonb,
  updated_at         timestamptz not null default now(),
  created_at         timestamptz not null default now()
);
create unique index if not exists learner_difficulty_user_course_idx on public.learner_difficulty_states (user_id, course_id) where course_id is not null;
create index if not exists learner_difficulty_user_idx on public.learner_difficulty_states (user_id, updated_at desc);

-- ------------------------------------------------------------- seed configuration

insert into public.mastery_model_versions
  (key, version, algorithm, subject_scope, p_init, p_learn, p_guess, p_slip, retention_half_life_days, assumptions, is_active)
values
  ('bkt', 1, 'bkt', 'global', 0.2000, 0.1500, 0.2000, 0.1000, 30,
   'Standard four-parameter BKT. Independent attempts only; assisted attempts do not change the probability. Confidence is a heuristic based on posterior entropy and evidence count, not a statistical credible interval.', true),
  ('bkt', 1, 'bkt', 'mathematics', 0.1500, 0.1200, 0.1500, 0.0800, 45,
   'Mathematics prior: lower lucky-guess and slip rates, slower learning transition. Configurable defaults, not calibrated on real TOVYO data.', true),
  ('bkt', 1, 'bkt', 'languages', 0.1500, 0.1800, 0.2500, 0.1200, 14,
   'Language vocabulary prior: higher guess rate from recognition and faster forgetting. Not calibrated on real TOVYO data.', true),
  ('bkt', 1, 'bkt', 'computing', 0.1000, 0.1400, 0.1000, 0.0800, 30,
   'Computing prior: lower guess rate. Not calibrated on real TOVYO data.', true)
on conflict (key, version, subject_scope) do nothing;

insert into public.difficulty_policies (subject_scope, label, dimensions, levels, thresholds)
values
  ('default', 'General learning',
   '[{"key":"steps","label":"Number of steps"},{"key":"complexity","label":"Conceptual complexity"},{"key":"abstraction","label":"Abstraction"},{"key":"independence","label":"Required independence"}]'::jsonb,
   '[{"level":1,"name":"Introductory","guidance":"One idea, short steps, guided example."},{"level":2,"name":"Beginner","guidance":"Two-step tasks with familiar examples."},{"level":3,"name":"Intermediate","guidance":"Multi-step problems with less guidance."},{"level":4,"name":"Advanced","guidance":"Open-ended transfer to new contexts."},{"level":5,"name":"Expert","guidance":"Novel problems, formal reasoning and synthesis."}]'::jsonb,
   '{"minAttempts":3,"highMastery":0.75,"lowMastery":0.45,"highAccuracy":0.8,"lowAccuracy":0.5,"hintRateHigh":0.5,"confidenceMin":0.3,"streakUp":3,"streakDown":2}'::jsonb),
  ('mathematics', 'Mathematics',
   '[{"key":"steps","label":"Number of solution steps"},{"key":"complexity","label":"Conceptual complexity"},{"key":"abstraction","label":"Symbolic abstraction"},{"key":"independence","label":"Independent derivation"}]'::jsonb,
   '[{"level":1,"name":"Introductory","guidance":"Arithmetic and one-step tasks."},{"level":2,"name":"Beginner","guidance":"Two-step arithmetic and basic algebra."},{"level":3,"name":"Intermediate","guidance":"Multi-step algebra with justification."},{"level":4,"name":"Advanced","guidance":"Proof-style reasoning and function behaviour."},{"level":5,"name":"Expert","guidance":"Limits, derivatives and integration with formal arguments."}]'::jsonb,
   '{"minAttempts":3,"highMastery":0.78,"lowMastery":0.42,"highAccuracy":0.8,"lowAccuracy":0.5,"hintRateHigh":0.45,"confidenceMin":0.35,"streakUp":3,"streakDown":2}'::jsonb),
  ('languages', 'Languages',
   '[{"key":"vocabulary","label":"Vocabulary complexity"},{"key":"grammar","label":"Grammar complexity"},{"key":"comprehension","label":"Comprehension load"},{"key":"independence","label":"Independent production"}]'::jsonb,
   '[{"level":1,"name":"Introductory","guidance":"High-frequency words and single phrases."},{"level":2,"name":"Beginner","guidance":"Short sentences in familiar contexts."},{"level":3,"name":"Intermediate","guidance":"Connected text and varied tenses."},{"level":4,"name":"Advanced","guidance":"Nuanced vocabulary and register."},{"level":5,"name":"Expert","guidance":"Idiomatic, conceptual and literary text."}]'::jsonb,
   '{"minAttempts":4,"highMastery":0.72,"lowMastery":0.42,"highAccuracy":0.8,"lowAccuracy":0.5,"hintRateHigh":0.5,"confidenceMin":0.3,"streakUp":3,"streakDown":2}'::jsonb),
  ('computing', 'Computing',
   '[{"key":"problem","label":"Problem complexity"},{"key":"abstraction","label":"Abstraction level"},{"key":"skills","label":"Required skills"},{"key":"independence","label":"Independent debugging"}]'::jsonb,
   '[{"level":1,"name":"Introductory","guidance":"Single concept with worked code."},{"level":2,"name":"Beginner","guidance":"Small programs with clear input and output."},{"level":3,"name":"Intermediate","guidance":"Several components and edge cases."},{"level":4,"name":"Advanced","guidance":"Design trade-offs and performance limits."},{"level":5,"name":"Expert","guidance":"Novel algorithms and system-level reasoning."}]'::jsonb,
   '{"minAttempts":3,"highMastery":0.75,"lowMastery":0.45,"highAccuracy":0.8,"lowAccuracy":0.5,"hintRateHigh":0.45,"confidenceMin":0.35,"streakUp":3,"streakDown":2}'::jsonb)
on conflict (subject_scope) do nothing;

-- ------------------------------------------------------------- RLS policies

alter table public.personalization_profiles enable row level security;
alter table public.personalization_profiles force row level security;
alter table public.mastery_model_versions enable row level security;
alter table public.mastery_model_versions force row level security;
alter table public.learning_events enable row level security;
alter table public.learning_events force row level security;
alter table public.learner_knowledge_states enable row level security;
alter table public.learner_knowledge_states force row level security;
alter table public.mastery_history enable row level security;
alter table public.mastery_history force row level security;
alter table public.review_items enable row level security;
alter table public.review_items force row level security;
alter table public.review_logs enable row level security;
alter table public.review_logs force row level security;
alter table public.study_plans enable row level security;
alter table public.study_plans force row level security;
alter table public.study_plan_activities enable row level security;
alter table public.study_plan_activities force row level security;
alter table public.learner_recommendations enable row level security;
alter table public.learner_recommendations force row level security;
alter table public.learner_insights enable row level security;
alter table public.learner_insights force row level security;
alter table public.difficulty_policies enable row level security;
alter table public.difficulty_policies force row level security;
alter table public.learner_difficulty_states enable row level security;
alter table public.learner_difficulty_states force row level security;

-- personalization_profiles: owner only (admin may read for support, never write another learner's settings).
drop policy if exists p13n_profiles_select on public.personalization_profiles;
create policy p13n_profiles_select on public.personalization_profiles for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
drop policy if exists p13n_profiles_insert on public.personalization_profiles;
create policy p13n_profiles_insert on public.personalization_profiles for insert to authenticated
  with check (user_id = auth.uid());
drop policy if exists p13n_profiles_update on public.personalization_profiles;
create policy p13n_profiles_update on public.personalization_profiles for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists p13n_profiles_delete on public.personalization_profiles;
create policy p13n_profiles_delete on public.personalization_profiles for delete to authenticated
  using (user_id = auth.uid() or public.is_admin());

-- model configuration and difficulty policies: readable by signed-in users, writable by staff only.
drop policy if exists p13n_models_select on public.mastery_model_versions;
create policy p13n_models_select on public.mastery_model_versions for select to authenticated using (true);
drop policy if exists p13n_models_write on public.mastery_model_versions;
create policy p13n_models_write on public.mastery_model_versions for all to authenticated
  using (public.is_staff()) with check (public.is_staff());

drop policy if exists p13n_difficulty_policies_select on public.difficulty_policies;
create policy p13n_difficulty_policies_select on public.difficulty_policies for select to authenticated using (true);
drop policy if exists p13n_difficulty_policies_write on public.difficulty_policies;
create policy p13n_difficulty_policies_write on public.difficulty_policies for all to authenticated
  using (public.is_staff()) with check (public.is_staff());

-- Owner-only learner data with admin read for debugging. Never readable by other learners.
drop policy if exists p13n_events_select on public.learning_events;
create policy p13n_events_select on public.learning_events for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
drop policy if exists p13n_events_insert on public.learning_events;
create policy p13n_events_insert on public.learning_events for insert to authenticated
  with check (user_id = auth.uid());
drop policy if exists p13n_events_update on public.learning_events;
create policy p13n_events_update on public.learning_events for update to authenticated
  using (user_id = auth.uid() or public.is_admin()) with check (user_id = auth.uid() or public.is_admin());
drop policy if exists p13n_events_delete on public.learning_events;
create policy p13n_events_delete on public.learning_events for delete to authenticated
  using (user_id = auth.uid() or public.is_admin());

drop policy if exists p13n_knowledge_select on public.learner_knowledge_states;
create policy p13n_knowledge_select on public.learner_knowledge_states for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
drop policy if exists p13n_knowledge_insert on public.learner_knowledge_states;
create policy p13n_knowledge_insert on public.learner_knowledge_states for insert to authenticated
  with check (user_id = auth.uid());
drop policy if exists p13n_knowledge_update on public.learner_knowledge_states;
create policy p13n_knowledge_update on public.learner_knowledge_states for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists p13n_knowledge_delete on public.learner_knowledge_states;
create policy p13n_knowledge_delete on public.learner_knowledge_states for delete to authenticated
  using (user_id = auth.uid() or public.is_admin());

drop policy if exists p13n_history_select on public.mastery_history;
create policy p13n_history_select on public.mastery_history for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
drop policy if exists p13n_history_insert on public.mastery_history;
create policy p13n_history_insert on public.mastery_history for insert to authenticated
  with check (user_id = auth.uid());
drop policy if exists p13n_history_delete on public.mastery_history;
create policy p13n_history_delete on public.mastery_history for delete to authenticated
  using (user_id = auth.uid() or public.is_admin());

drop policy if exists p13n_review_items_all on public.review_items;
create policy p13n_review_items_all on public.review_items for all to authenticated
  using (user_id = auth.uid() or public.is_admin())
  with check (user_id = auth.uid() or public.is_admin());

drop policy if exists p13n_review_logs_select on public.review_logs;
create policy p13n_review_logs_select on public.review_logs for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
drop policy if exists p13n_review_logs_insert on public.review_logs;
create policy p13n_review_logs_insert on public.review_logs for insert to authenticated
  with check (user_id = auth.uid());
drop policy if exists p13n_review_logs_delete on public.review_logs;
create policy p13n_review_logs_delete on public.review_logs for delete to authenticated
  using (user_id = auth.uid() or public.is_admin());

drop policy if exists p13n_plans_all on public.study_plans;
create policy p13n_plans_all on public.study_plans for all to authenticated
  using (user_id = auth.uid() or public.is_admin())
  with check (user_id = auth.uid() or public.is_admin());

drop policy if exists p13n_activities_all on public.study_plan_activities;
create policy p13n_activities_all on public.study_plan_activities for all to authenticated
  using (user_id = auth.uid() or public.is_admin())
  with check (user_id = auth.uid() or public.is_admin());

drop policy if exists p13n_recommendations_all on public.learner_recommendations;
create policy p13n_recommendations_all on public.learner_recommendations for all to authenticated
  using (user_id = auth.uid() or public.is_admin())
  with check (user_id = auth.uid() or public.is_admin());

drop policy if exists p13n_insights_all on public.learner_insights;
create policy p13n_insights_all on public.learner_insights for all to authenticated
  using (user_id = auth.uid() or public.is_admin())
  with check (user_id = auth.uid() or public.is_admin());

drop policy if exists p13n_difficulty_states_all on public.learner_difficulty_states;
create policy p13n_difficulty_states_all on public.learner_difficulty_states for all to authenticated
  using (user_id = auth.uid() or public.is_admin())
  with check (user_id = auth.uid() or public.is_admin());

-- -------------------------------------------------------------- triggers

drop trigger if exists p13n_profiles_updated on public.personalization_profiles;
create trigger p13n_profiles_updated before update on public.personalization_profiles
  for each row execute function public.set_updated_at();
drop trigger if exists p13n_knowledge_updated on public.learner_knowledge_states;
create trigger p13n_knowledge_updated before update on public.learner_knowledge_states
  for each row execute function public.set_updated_at();
drop trigger if exists p13n_review_items_updated on public.review_items;
create trigger p13n_review_items_updated before update on public.review_items
  for each row execute function public.set_updated_at();
drop trigger if exists p13n_plans_updated on public.study_plans;
create trigger p13n_plans_updated before update on public.study_plans
  for each row execute function public.set_updated_at();
drop trigger if exists p13n_activities_updated on public.study_plan_activities;
create trigger p13n_activities_updated before update on public.study_plan_activities
  for each row execute function public.set_updated_at();
drop trigger if exists p13n_recommendations_updated on public.learner_recommendations;
create trigger p13n_recommendations_updated before update on public.learner_recommendations
  for each row execute function public.set_updated_at();
drop trigger if exists p13n_insights_updated_bu on public.learner_insights;
create trigger p13n_insights_updated_bu before update on public.learner_insights
  for each row execute function public.set_updated_at();
drop trigger if exists p13n_difficulty_policies_updated on public.difficulty_policies;
create trigger p13n_difficulty_policies_updated before update on public.difficulty_policies
  for each row execute function public.set_updated_at();
drop trigger if exists p13n_difficulty_states_updated on public.learner_difficulty_states;
create trigger p13n_difficulty_states_updated before update on public.learner_difficulty_states
  for each row execute function public.set_updated_at();

-- ------------------------------------------------ retention maintenance

-- Admin-only cleanup of learning events older than each learner's retention window.
-- It returns the number of deleted events. A scheduled job may call this function.
create or replace function public.purge_expired_learning_data()
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  removed integer;
begin
  if not public.is_admin() then
    raise exception 'admin only';
  end if;
  delete from public.learning_events e
  using public.personalization_profiles p
  where e.user_id = p.user_id
    and e.occurred_at < now() - make_interval(days => p.data_retention_days)
    and e.processing_status <> 'received';
  get diagnostics removed = row_count;
  return removed;
end;
$$;
revoke all on function public.purge_expired_learning_data() from public;
grant execute on function public.purge_expired_learning_data() to authenticated;
