-- TOVYO — Phase 10: Complete Examination Intelligence Engine
-- Syllabuses, past papers, universal question bank, blueprints, examinations,
-- attempts, responses, evaluation results, analytics, readiness, revision plans,
-- imports, accommodations and audit logs. Reuses profiles, courses, objectives,
-- learning_events/learner_knowledge_states and Phase 09 lesson content.
--
-- Answer keys live in exam_questions.snapshot and exam_question_bank_items.
-- Learners have no select policy on those tables. They read question content
-- only through exam_get_attempt(), which strips answer, rubric, explanation,
-- solution and steps. Results are returned only by exam_get_results() after
-- release.

-- --------------------------------------------------------------- syllabuses

create table if not exists public.exam_syllabuses (
  id               uuid primary key default gen_random_uuid(),
  owner_id         uuid references public.profiles (id) on delete set null,
  course_id        uuid references public.courses (id) on delete set null,
  slug             text not null unique check (slug ~ '^[a-z0-9-]{3,90}$'),
  title            text not null check (char_length(title) between 3 and 160),
  country          text check (country is null or char_length(country) <= 80),
  education_board  text check (education_board is null or char_length(education_board) <= 120),
  university       text check (university is null or char_length(university) <= 160),
  institution      text check (institution is null or char_length(institution) <= 160),
  degree           text check (degree is null or char_length(degree) <= 120),
  course_name      text check (course_name is null or char_length(course_name) <= 160),
  exam_type        text check (exam_type is null or char_length(exam_type) <= 80),
  academic_year    text check (academic_year is null or char_length(academic_year) <= 40),
  syllabus_version text not null default '1' check (char_length(syllabus_version) between 1 and 40),
  status           text not null default 'draft' check (status in ('draft', 'published', 'archived')),
  structure        jsonb not null default '{}'::jsonb,
  source_note      text,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);
comment on table public.exam_syllabuses is 'Syllabus identity includes country, board, university, degree, course, exam type, year and version so same-named courses never collide.';
-- Never assume two courses with the same name share a syllabus.
create unique index if not exists exam_syllabuses_identity_idx on public.exam_syllabuses
  (title, syllabus_version, coalesce(university, ''), coalesce(education_board, ''), coalesce(academic_year, ''));
create index if not exists exam_syllabuses_owner_idx on public.exam_syllabuses (owner_id, updated_at desc);
create index if not exists exam_syllabuses_course_idx on public.exam_syllabuses (course_id, status);

create table if not exists public.exam_syllabus_topics (
  id              uuid primary key default gen_random_uuid(),
  syllabus_id     uuid not null references public.exam_syllabuses (id) on delete cascade,
  unit_code       text check (unit_code is null or char_length(unit_code) <= 40),
  unit_title      text not null check (char_length(unit_title) between 1 and 160),
  topic_code      text not null check (char_length(topic_code) between 1 and 60),
  topic_title     text not null check (char_length(topic_title) between 1 and 200),
  subtopic_title  text check (subtopic_title is null or char_length(subtopic_title) <= 200),
  objective_id    uuid references public.learning_objectives (id) on delete set null,
  position        integer not null default 0,
  created_at      timestamptz not null default now(),
  unique (syllabus_id, topic_code)
);
create index if not exists exam_syllabus_topics_syllabus_idx on public.exam_syllabus_topics (syllabus_id, position);
create index if not exists exam_syllabus_topics_objective_idx on public.exam_syllabus_topics (objective_id);

-- --------------------------------------------------------------- past papers

create table if not exists public.exam_papers (
  id                    uuid primary key default gen_random_uuid(),
  owner_id              uuid references public.profiles (id) on delete set null,
  syllabus_id           uuid references public.exam_syllabuses (id) on delete set null,
  title                 text not null check (char_length(title) between 3 and 200),
  institution           text check (institution is null or char_length(institution) <= 160),
  subject               text check (subject is null or char_length(subject) <= 120),
  academic_year         text check (academic_year is null or char_length(academic_year) <= 40),
  exam_session          text check (exam_session is null or char_length(exam_session) <= 60),
  duration_minutes      integer check (duration_minutes is null or duration_minutes between 1 and 600),
  total_marks           numeric(8, 2) check (total_marks is null or total_marks > 0),
  source_type           text not null default 'json' check (source_type in ('json', 'csv', 'qti', 'moodle', 'manual')),
  source_name           text check (source_name is null or char_length(source_name) <= 200),
  source_meta           jsonb not null default '{}'::jsonb,
  extraction_confidence numeric(4, 3) check (extraction_confidence is null or (extraction_confidence >= 0 and extraction_confidence <= 1)),
  status                text not null default 'draft' check (status in ('draft', 'reviewed', 'published', 'archived')),
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now()
);
create index if not exists exam_papers_syllabus_idx on public.exam_papers (syllabus_id, academic_year);
create index if not exists exam_papers_owner_idx on public.exam_papers (owner_id, updated_at desc);

create table if not exists public.exam_paper_questions (
  id                    uuid primary key default gen_random_uuid(),
  paper_id              uuid not null references public.exam_papers (id) on delete cascade,
  section_title         text check (section_title is null or char_length(section_title) <= 120),
  question_number       text not null check (char_length(question_number) between 1 and 20),
  sub_number            text check (sub_number is null or char_length(sub_number) <= 10),
  question_text         text not null check (char_length(question_text) between 1 and 8000),
  marks                 numeric(6, 2) check (marks is null or marks > 0),
  question_type         text check (question_type is null or question_type in (
                          'single_choice', 'multiple_select', 'true_false', 'fill_blanks', 'numerical',
                          'math_expression', 'short_answer', 'long_answer', 'essay', 'matching', 'ordering',
                          'diagram', 'image_based', 'case_study', 'scenario', 'programming', 'code_output',
                          'multi_part', 'unknown')),
  difficulty            smallint check (difficulty is null or difficulty between 1 and 5),
  topic_id              uuid references public.exam_syllabus_topics (id) on delete set null,
  concept_tags          text[] not null default '{}',
  either_or_group       text check (either_or_group is null or char_length(either_or_group) <= 60),
  answer_key            text,
  marking_scheme        text,
  extraction_confidence numeric(4, 3) not null default 1 check (extraction_confidence >= 0 and extraction_confidence <= 1),
  review_status         text not null default 'needs_review' check (review_status in ('needs_review', 'confirmed', 'rejected')),
  position              integer not null default 0,
  source_page           integer check (source_page is null or source_page >= 1),
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now()
);
create index if not exists exam_paper_questions_paper_idx on public.exam_paper_questions (paper_id, position);
create index if not exists exam_paper_questions_topic_idx on public.exam_paper_questions (topic_id);

-- ----------------------------------------------------------- question bank

create table if not exists public.exam_question_bank_items (
  id                  uuid primary key default gen_random_uuid(),
  owner_id            uuid references public.profiles (id) on delete set null,
  syllabus_id         uuid references public.exam_syllabuses (id) on delete set null,
  topic_id            uuid references public.exam_syllabus_topics (id) on delete set null,
  course_id           uuid references public.courses (id) on delete set null,
  objective_id        uuid references public.learning_objectives (id) on delete set null,
  title               text not null check (char_length(title) between 3 and 200),
  statement           text not null check (char_length(statement) between 3 and 12000),
  question_type       text not null check (question_type in (
                        'single_choice', 'multiple_select', 'true_false', 'fill_blanks', 'numerical',
                        'math_expression', 'short_answer', 'long_answer', 'essay', 'matching', 'ordering',
                        'diagram', 'image_based', 'case_study', 'scenario', 'programming', 'code_output',
                        'multi_part')),
  difficulty          smallint not null default 2 check (difficulty between 1 and 5),
  marks               numeric(6, 2) not null default 1 check (marks > 0 and marks <= 100),
  estimated_minutes   integer not null default 2 check (estimated_minutes between 1 and 240),
  cognitive_skill     text not null default 'understand' check (cognitive_skill in
                        ('remember', 'understand', 'apply', 'analyse', 'evaluate', 'create')),
  unit_title          text check (unit_title is null or char_length(unit_title) <= 160),
  topic_title         text check (topic_title is null or char_length(topic_title) <= 200),
  snapshot            jsonb not null default '{}'::jsonb,
  answer_config       jsonb not null default '{}'::jsonb,
  rubric              jsonb not null default '[]'::jsonb,
  explanation         text,
  partial_credit      boolean not null default false,
  negative_marks      numeric(5, 2) not null default 0 check (negative_marks >= 0 and negative_marks <= 100),
  source              text not null default 'manual' check (source in ('manual', 'ai_generated', 'imported')),
  source_name         text check (source_name is null or char_length(source_name) <= 200),
  source_year         text check (source_year is null or char_length(source_year) <= 20),
  verification_status text not null default 'draft' check (verification_status in
                        ('ai_generated', 'imported', 'draft', 'awaiting_review', 'verified', 'published', 'archived')),
  version             integer not null default 1 check (version >= 1),
  fingerprint         text check (fingerprint is null or char_length(fingerprint) <= 80),
  ai_generated        boolean not null default false,
  media               jsonb not null default '{}'::jsonb,
  provenance          jsonb not null default '{}'::jsonb,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now()
);
comment on table public.exam_question_bank_items is 'Educator question bank. Not readable by learners. AI-generated items start as awaiting_review and are never labelled verified automatically.';
create index if not exists exam_question_bank_owner_idx on public.exam_question_bank_items (owner_id, updated_at desc);
create index if not exists exam_question_bank_topic_idx on public.exam_question_bank_items (topic_id, verification_status);
create index if not exists exam_question_bank_type_idx on public.exam_question_bank_items (question_type, difficulty);
create index if not exists exam_question_bank_fingerprint_idx on public.exam_question_bank_items (fingerprint);

create table if not exists public.exam_question_versions (
  id          uuid primary key default gen_random_uuid(),
  item_id     uuid not null references public.exam_question_bank_items (id) on delete cascade,
  version     integer not null check (version >= 1),
  snapshot    jsonb not null default '{}'::jsonb,
  created_by  uuid references public.profiles (id) on delete set null,
  change_note text check (change_note is null or char_length(change_note) <= 300),
  created_at  timestamptz not null default now(),
  unique (item_id, version)
);

create table if not exists public.exam_question_reviews (
  id          uuid primary key default gen_random_uuid(),
  item_id     uuid not null references public.exam_question_bank_items (id) on delete cascade,
  reviewer_id uuid references public.profiles (id) on delete set null,
  action      text not null check (action in ('created', 'edited', 'submitted', 'approved', 'rejected', 'published', 'archived', 'ai_flagged')),
  from_status text,
  to_status   text,
  note        text check (note is null or char_length(note) <= 600),
  created_at  timestamptz not null default now()
);
create index if not exists exam_question_reviews_item_idx on public.exam_question_reviews (item_id, created_at desc);

-- --------------------------------------------------------------- blueprints

create table if not exists public.exam_blueprints (
  id          uuid primary key default gen_random_uuid(),
  owner_id    uuid references public.profiles (id) on delete cascade,
  title       text not null check (char_length(title) between 1 and 160),
  preset_key  text check (preset_key is null or char_length(preset_key) <= 60),
  config      jsonb not null default '{}'::jsonb,
  blueprint   jsonb not null default '{}'::jsonb,
  is_valid    boolean not null default false,
  issues      text[] not null default '{}',
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index if not exists exam_blueprints_owner_idx on public.exam_blueprints (owner_id, updated_at desc);

-- ------------------------------------------------------- examinations

create table if not exists public.exam_definitions (
  id               uuid primary key default gen_random_uuid(),
  owner_id         uuid references public.profiles (id) on delete set null,
  blueprint_id     uuid references public.exam_blueprints (id) on delete set null,
  syllabus_id      uuid references public.exam_syllabuses (id) on delete set null,
  course_id        uuid references public.courses (id) on delete set null,
  title            text not null check (char_length(title) between 3 and 200),
  description      text check (description is null or char_length(description) <= 4000),
  status           text not null default 'draft' check (status in ('draft', 'published', 'scheduled', 'archived')),
  exam_type        text not null default 'custom' check (exam_type in
                     ('quick_practice', 'topic_test', 'unit_test', 'full_mock', 'end_semester', 'competitive', 'certification', 'custom')),
  duration_minutes integer not null default 30 check (duration_minutes between 1 and 600),
  total_marks      numeric(8, 2) not null default 0 check (total_marks >= 0),
  attempted_marks  numeric(8, 2) not null default 0 check (attempted_marks >= 0),
  question_count   integer not null default 0 check (question_count >= 0),
  pass_marks       numeric(8, 2) check (pass_marks is null or pass_marks >= 0),
  settings         jsonb not null default '{}'::jsonb,
  available_from   timestamptz,
  available_until  timestamptz,
  version          integer not null default 1 check (version >= 1),
  ai_generated     boolean not null default false,
  published_at     timestamptz,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now(),
  check (available_until is null or available_from is null or available_until > available_from)
);
create index if not exists exam_definitions_owner_idx on public.exam_definitions (owner_id, updated_at desc);
create index if not exists exam_definitions_status_idx on public.exam_definitions (status, exam_type);
create index if not exists exam_definitions_syllabus_idx on public.exam_definitions (syllabus_id);

create table if not exists public.exam_sections (
  id              uuid primary key default gen_random_uuid(),
  exam_id         uuid not null references public.exam_definitions (id) on delete cascade,
  position        integer not null default 0 check (position >= 0),
  title           text not null check (char_length(title) between 1 and 160),
  instructions    text not null default '',
  available_marks numeric(8, 2) not null default 0 check (available_marks >= 0),
  attempted_marks numeric(8, 2) not null default 0 check (attempted_marks >= 0),
  optional_groups jsonb not null default '[]'::jsonb,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  unique (exam_id, position)
);

create table if not exists public.exam_questions (
  id                  uuid primary key default gen_random_uuid(),
  exam_id             uuid not null references public.exam_definitions (id) on delete cascade,
  section_id          uuid not null references public.exam_sections (id) on delete cascade,
  bank_item_id        uuid references public.exam_question_bank_items (id) on delete set null,
  position            integer not null default 0 check (position >= 0),
  marks               numeric(6, 2) not null check (marks > 0 and marks <= 200),
  question_type       text not null check (question_type in (
                        'single_choice', 'multiple_select', 'true_false', 'fill_blanks', 'numerical',
                        'math_expression', 'short_answer', 'long_answer', 'essay', 'matching', 'ordering',
                        'diagram', 'image_based', 'case_study', 'scenario', 'programming', 'code_output',
                        'multi_part')),
  difficulty          smallint not null default 2 check (difficulty between 1 and 5),
  topic_id            uuid references public.exam_syllabus_topics (id) on delete set null,
  objective_id        uuid references public.learning_objectives (id) on delete set null,
  optional_group      text check (optional_group is null or char_length(optional_group) <= 60),
  group_attempt_count integer check (group_attempt_count is null or (group_attempt_count >= 1 and group_attempt_count <= 50)),
  either_or_group     text check (either_or_group is null or char_length(either_or_group) <= 60),
  snapshot            jsonb not null default '{}'::jsonb,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  unique (section_id, position)
);
comment on table public.exam_questions is 'Exam question snapshots include answer keys. Learners have no direct SELECT policy; content is served stripped by exam_get_attempt().';
create index if not exists exam_questions_exam_idx on public.exam_questions (exam_id, position);
create index if not exists exam_questions_section_idx on public.exam_questions (section_id, position);
create index if not exists exam_questions_topic_idx on public.exam_questions (topic_id);

-- ---------------------------------------------------------------- attempts

create table if not exists public.exam_accommodations (
  id                 uuid primary key default gen_random_uuid(),
  user_id            uuid not null references public.profiles (id) on delete cascade,
  exam_id            uuid references public.exam_definitions (id) on delete cascade,
  extra_time_percent smallint not null default 0 check (extra_time_percent between 0 and 100),
  notes              text check (notes is null or char_length(notes) <= 400),
  granted_by         uuid references public.profiles (id) on delete set null,
  created_at         timestamptz not null default now(),
  unique (user_id, exam_id)
);
create index if not exists exam_accommodations_user_idx on public.exam_accommodations (user_id, exam_id);

create table if not exists public.exam_attempts (
  id                  uuid primary key default gen_random_uuid(),
  exam_id             uuid not null references public.exam_definitions (id) on delete cascade,
  user_id             uuid not null references public.profiles (id) on delete cascade,
  status              text not null default 'in_progress' check (status in ('in_progress', 'submitted', 'evaluated', 'released', 'expired')),
  started_at          timestamptz not null default now(),
  expires_at          timestamptz not null,
  submitted_at        timestamptz,
  evaluated_at        timestamptz,
  released_at         timestamptz,
  extra_time_percent  smallint not null default 0 check (extra_time_percent between 0 and 100),
  duration_seconds    integer check (duration_seconds is null or duration_seconds >= 0),
  score               numeric(8, 2),
  max_marks           numeric(8, 2),
  attempted_marks     numeric(8, 2),
  percentage          numeric(5, 2) check (percentage is null or (percentage >= 0 and percentage <= 100)),
  settings_snapshot   jsonb not null default '{}'::jsonb,
  result_status       text not null default 'pending' check (result_status in ('pending', 'released')),
  result_release_at   timestamptz,
  idempotency_key     text check (idempotency_key is null or char_length(idempotency_key) between 1 and 120),
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  unique (user_id, idempotency_key)
);
comment on table public.exam_attempts is 'Attempt lifecycle is controlled by security definer RPCs. Timing is server-authoritative through expires_at. Learners cannot update attempt rows directly.';
create index if not exists exam_attempts_user_idx on public.exam_attempts (user_id, started_at desc);
create index if not exists exam_attempts_exam_idx on public.exam_attempts (exam_id, user_id);
create index if not exists exam_attempts_status_idx on public.exam_attempts (status, result_release_at);

create table if not exists public.exam_responses (
  id                 uuid primary key default gen_random_uuid(),
  attempt_id         uuid not null references public.exam_attempts (id) on delete cascade,
  question_id        uuid not null references public.exam_questions (id) on delete cascade,
  answer             jsonb not null default '{}'::jsonb,
  visited            boolean not null default false,
  marked_for_review  boolean not null default false,
  time_spent_seconds integer not null default 0 check (time_spent_seconds >= 0 and time_spent_seconds <= 86400),
  revision           integer not null default 1 check (revision >= 1),
  saved_at           timestamptz not null default now(),
  unique (attempt_id, question_id)
);
create index if not exists exam_responses_attempt_idx on public.exam_responses (attempt_id);

create table if not exists public.exam_evaluation_results (
  id                   uuid primary key default gen_random_uuid(),
  attempt_id           uuid not null references public.exam_attempts (id) on delete cascade,
  question_id          uuid not null references public.exam_questions (id) on delete cascade,
  user_id              uuid not null references public.profiles (id) on delete cascade,
  awarded_marks        numeric(7, 2) not null default 0,
  max_marks            numeric(6, 2) not null default 0 check (max_marks >= 0),
  outcome              text not null default 'needs_review' check (outcome in ('correct', 'partial', 'incorrect', 'unattempted', 'needs_review')),
  evaluation_source    text not null default 'deterministic' check (evaluation_source in ('deterministic', 'ai_suggested', 'manual')),
  review_status        text not null default 'auto' check (review_status in ('auto', 'needs_review', 'reviewed')),
  criteria             jsonb not null default '[]'::jsonb,
  missing_concepts     jsonb not null default '[]'::jsonb,
  incorrect_statements jsonb not null default '[]'::jsonb,
  improvements         jsonb not null default '[]'::jsonb,
  evidence             jsonb not null default '[]'::jsonb,
  feedback             text,
  reviewed_by          uuid references public.profiles (id) on delete set null,
  reviewed_at          timestamptz,
  review_note          text check (review_note is null or char_length(review_note) <= 600),
  created_at           timestamptz not null default now(),
  updated_at           timestamptz not null default now(),
  unique (attempt_id, question_id)
);
create index if not exists exam_evaluation_attempt_idx on public.exam_evaluation_results (attempt_id);
create index if not exists exam_evaluation_review_idx on public.exam_evaluation_results (review_status);

create table if not exists public.exam_analytics (
  id                    uuid primary key default gen_random_uuid(),
  attempt_id            uuid not null unique references public.exam_attempts (id) on delete cascade,
  user_id               uuid not null references public.profiles (id) on delete cascade,
  exam_id               uuid not null references public.exam_definitions (id) on delete cascade,
  summary               jsonb not null default '{}'::jsonb,
  topic_performance     jsonb not null default '[]'::jsonb,
  unit_performance      jsonb not null default '[]'::jsonb,
  difficulty_performance jsonb not null default '[]'::jsonb,
  question_type_performance jsonb not null default '[]'::jsonb,
  time_analysis         jsonb not null default '{}'::jsonb,
  readiness             jsonb not null default '{}'::jsonb,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now()
);
create index if not exists exam_analytics_user_idx on public.exam_analytics (user_id, created_at desc);

create table if not exists public.exam_recommendations (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null references public.profiles (id) on delete cascade,
  exam_id      uuid references public.exam_definitions (id) on delete set null,
  attempt_id   uuid references public.exam_attempts (id) on delete set null,
  kind         text not null check (kind in ('weak_topic', 'time_management', 'question_type', 'difficulty', 'coverage', 'revision', 'confidence', 'strength')),
  title        text not null check (char_length(title) between 3 and 200),
  detail       text not null check (char_length(detail) between 3 and 1200),
  evidence     jsonb not null default '[]'::jsonb,
  action_label text check (action_label is null or char_length(action_label) <= 80),
  action_href  text check (action_href is null or (action_href like '/%' and char_length(action_href) <= 300)),
  priority     smallint not null default 3 check (priority between 1 and 5),
  status       text not null default 'active' check (status in ('active', 'done', 'dismissed')),
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);
create index if not exists exam_recommendations_user_idx on public.exam_recommendations (user_id, status, priority);

create table if not exists public.exam_revision_plans (
  id              uuid primary key default gen_random_uuid(),
  user_id         uuid not null references public.profiles (id) on delete cascade,
  exam_id         uuid references public.exam_definitions (id) on delete set null,
  exam_date       date not null,
  minutes_per_day integer not null check (minutes_per_day between 10 and 720),
  session_minutes integer not null default 30 check (session_minutes between 10 and 180),
  priorities      jsonb not null default '[]'::jsonb,
  schedule        jsonb not null default '[]'::jsonb,
  notes           jsonb not null default '[]'::jsonb,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now()
);
create index if not exists exam_revision_plans_user_idx on public.exam_revision_plans (user_id, exam_date desc);

create table if not exists public.exam_import_jobs (
  id             uuid primary key default gen_random_uuid(),
  owner_id       uuid references public.profiles (id) on delete set null,
  job_type       text not null check (job_type in ('past_paper', 'questions', 'exam')),
  format         text not null check (format in ('json', 'csv', 'qti', 'moodle')),
  status         text not null default 'completed' check (status in ('pending', 'completed', 'partial', 'failed')),
  source_name    text check (source_name is null or char_length(source_name) <= 200),
  total_items    integer not null default 0 check (total_items >= 0),
  imported_items integer not null default 0 check (imported_items >= 0),
  errors         jsonb not null default '[]'::jsonb,
  report         jsonb not null default '{}'::jsonb,
  created_at     timestamptz not null default now()
);
create index if not exists exam_import_jobs_owner_idx on public.exam_import_jobs (owner_id, created_at desc);

create table if not exists public.exam_audit_logs (
  id          bigserial primary key,
  actor_id    uuid references public.profiles (id) on delete set null,
  action      text not null check (char_length(action) between 2 and 80),
  entity_type text not null check (char_length(entity_type) between 2 and 60),
  entity_id   uuid,
  detail      jsonb not null default '{}'::jsonb,
  created_at  timestamptz not null default now()
);
create index if not exists exam_audit_logs_entity_idx on public.exam_audit_logs (entity_type, entity_id, created_at desc);
create index if not exists exam_audit_logs_actor_idx on public.exam_audit_logs (actor_id, created_at desc);

-- ------------------------------------------------------------------- RLS

alter table public.exam_syllabuses enable row level security;
alter table public.exam_syllabus_topics enable row level security;
alter table public.exam_papers enable row level security;
alter table public.exam_paper_questions enable row level security;
alter table public.exam_question_bank_items enable row level security;
alter table public.exam_question_versions enable row level security;
alter table public.exam_question_reviews enable row level security;
alter table public.exam_blueprints enable row level security;
alter table public.exam_definitions enable row level security;
alter table public.exam_sections enable row level security;
alter table public.exam_questions enable row level security;
alter table public.exam_accommodations enable row level security;
alter table public.exam_attempts enable row level security;
alter table public.exam_responses enable row level security;
alter table public.exam_evaluation_results enable row level security;
alter table public.exam_analytics enable row level security;
alter table public.exam_recommendations enable row level security;
alter table public.exam_revision_plans enable row level security;
alter table public.exam_import_jobs enable row level security;
alter table public.exam_audit_logs enable row level security;

alter table public.exam_syllabuses force row level security;
alter table public.exam_syllabus_topics force row level security;
alter table public.exam_papers force row level security;
alter table public.exam_paper_questions force row level security;
alter table public.exam_question_bank_items force row level security;
alter table public.exam_question_versions force row level security;
alter table public.exam_question_reviews force row level security;
alter table public.exam_blueprints force row level security;
alter table public.exam_definitions force row level security;
alter table public.exam_sections force row level security;
alter table public.exam_questions force row level security;
alter table public.exam_accommodations force row level security;
alter table public.exam_attempts force row level security;
alter table public.exam_responses force row level security;
alter table public.exam_evaluation_results force row level security;
alter table public.exam_analytics force row level security;
alter table public.exam_recommendations force row level security;
alter table public.exam_revision_plans force row level security;
alter table public.exam_import_jobs force row level security;
alter table public.exam_audit_logs force row level security;

-- Syllabuses: published are shared; drafts belong to the owner and staff.
create policy exam_syllabuses_select on public.exam_syllabuses for select to authenticated
  using (status = 'published' or owner_id = auth.uid() or public.is_staff());
create policy exam_syllabuses_insert on public.exam_syllabuses for insert to authenticated
  with check (owner_id = auth.uid() or public.is_staff());
create policy exam_syllabuses_update on public.exam_syllabuses for update to authenticated
  using (owner_id = auth.uid() or public.is_staff()) with check (owner_id = auth.uid() or public.is_staff());
create policy exam_syllabuses_delete on public.exam_syllabuses for delete to authenticated
  using (owner_id = auth.uid() or public.is_admin());

create policy exam_syllabus_topics_select on public.exam_syllabus_topics for select to authenticated
  using (exists (select 1 from public.exam_syllabuses s where s.id = syllabus_id and (s.status = 'published' or s.owner_id = auth.uid() or public.is_staff())));
create policy exam_syllabus_topics_write on public.exam_syllabus_topics for all to authenticated
  using (exists (select 1 from public.exam_syllabuses s where s.id = syllabus_id and (s.owner_id = auth.uid() or public.is_staff())))
  with check (exists (select 1 from public.exam_syllabuses s where s.id = syllabus_id and (s.owner_id = auth.uid() or public.is_staff())));

-- Past papers: published papers are visible to signed-in learners for analytics.
create policy exam_papers_select on public.exam_papers for select to authenticated
  using (status = 'published' or owner_id = auth.uid() or public.is_staff());
create policy exam_papers_insert on public.exam_papers for insert to authenticated
  with check (owner_id = auth.uid() or public.is_staff());
create policy exam_papers_update on public.exam_papers for update to authenticated
  using (owner_id = auth.uid() or public.is_staff()) with check (owner_id = auth.uid() or public.is_staff());
create policy exam_papers_delete on public.exam_papers for delete to authenticated
  using (owner_id = auth.uid() or public.is_admin());

create policy exam_paper_questions_select on public.exam_paper_questions for select to authenticated
  using (exists (select 1 from public.exam_papers p where p.id = paper_id and (p.status = 'published' or p.owner_id = auth.uid() or public.is_staff())));
create policy exam_paper_questions_write on public.exam_paper_questions for all to authenticated
  using (exists (select 1 from public.exam_papers p where p.id = paper_id and (p.owner_id = auth.uid() or public.is_staff())))
  with check (exists (select 1 from public.exam_papers p where p.id = paper_id and (p.owner_id = auth.uid() or public.is_staff())));

-- Question bank: educators only. No learner select policy keeps answer keys private.
create policy exam_bank_select on public.exam_question_bank_items for select to authenticated
  using (owner_id = auth.uid() or public.is_staff());
create policy exam_bank_insert on public.exam_question_bank_items for insert to authenticated
  with check (owner_id = auth.uid() or public.is_staff());
create policy exam_bank_update on public.exam_question_bank_items for update to authenticated
  using (owner_id = auth.uid() or public.is_staff()) with check (owner_id = auth.uid() or public.is_staff());
create policy exam_bank_delete on public.exam_question_bank_items for delete to authenticated
  using (owner_id = auth.uid() or public.is_admin());

create policy exam_question_versions_select on public.exam_question_versions for select to authenticated
  using (exists (select 1 from public.exam_question_bank_items i where i.id = item_id and (i.owner_id = auth.uid() or public.is_staff())));
create policy exam_question_versions_insert on public.exam_question_versions for insert to authenticated
  with check (exists (select 1 from public.exam_question_bank_items i where i.id = item_id and (i.owner_id = auth.uid() or public.is_staff())));

create policy exam_question_reviews_select on public.exam_question_reviews for select to authenticated
  using (exists (select 1 from public.exam_question_bank_items i where i.id = item_id and (i.owner_id = auth.uid() or public.is_staff())));
create policy exam_question_reviews_insert on public.exam_question_reviews for insert to authenticated
  with check (exists (select 1 from public.exam_question_bank_items i where i.id = item_id and (i.owner_id = auth.uid() or public.is_staff())));

create policy exam_blueprints_all on public.exam_blueprints for all to authenticated
  using (owner_id = auth.uid() or public.is_admin()) with check (owner_id = auth.uid());

-- Exams: published or scheduled exams are visible to signed-in users.
create policy exam_definitions_select on public.exam_definitions for select to authenticated
  using (status in ('published', 'scheduled') or owner_id = auth.uid() or public.is_staff());
create policy exam_definitions_insert on public.exam_definitions for insert to authenticated
  with check (owner_id = auth.uid() or public.is_staff());
create policy exam_definitions_update on public.exam_definitions for update to authenticated
  using (owner_id = auth.uid() or public.is_staff()) with check (owner_id = auth.uid() or public.is_staff());
create policy exam_definitions_delete on public.exam_definitions for delete to authenticated
  using (owner_id = auth.uid() or public.is_admin());

create policy exam_sections_select on public.exam_sections for select to authenticated
  using (exists (select 1 from public.exam_definitions e where e.id = exam_id and (e.status in ('published', 'scheduled') or e.owner_id = auth.uid() or public.is_staff())));
create policy exam_sections_write on public.exam_sections for all to authenticated
  using (exists (select 1 from public.exam_definitions e where e.id = exam_id and (e.owner_id = auth.uid() or public.is_staff())))
  with check (exists (select 1 from public.exam_definitions e where e.id = exam_id and (e.owner_id = auth.uid() or public.is_staff())));

-- Exam question snapshots hold answer keys: owner/staff only.
create policy exam_questions_select on public.exam_questions for select to authenticated
  using (exists (select 1 from public.exam_definitions e where e.id = exam_id and (e.owner_id = auth.uid() or public.is_staff())));
create policy exam_questions_write on public.exam_questions for all to authenticated
  using (exists (select 1 from public.exam_definitions e where e.id = exam_id and (e.owner_id = auth.uid() or public.is_staff())))
  with check (exists (select 1 from public.exam_definitions e where e.id = exam_id and (e.owner_id = auth.uid() or public.is_staff())));

create policy exam_accommodations_select on public.exam_accommodations for select to authenticated
  using (user_id = auth.uid() or public.is_staff() or exists (select 1 from public.exam_definitions e where e.id = exam_id and e.owner_id = auth.uid()));
create policy exam_accommodations_write on public.exam_accommodations for all to authenticated
  using (public.is_staff() or exists (select 1 from public.exam_definitions e where e.id = exam_id and e.owner_id = auth.uid()))
  with check (public.is_staff() or exists (select 1 from public.exam_definitions e where e.id = exam_id and e.owner_id = auth.uid()));

create policy exam_attempts_select on public.exam_attempts for select to authenticated
  using (user_id = auth.uid() or public.is_staff() or public.is_admin());
create policy exam_attempts_staff_update on public.exam_attempts for update to authenticated
  using (public.is_staff()) with check (public.is_staff());
create policy exam_attempts_admin_delete on public.exam_attempts for delete to authenticated
  using (public.is_admin());

create policy exam_responses_select on public.exam_responses for select to authenticated
  using (public.is_staff() or exists (select 1 from public.exam_attempts a where a.id = attempt_id and a.user_id = auth.uid()));

create policy exam_evaluation_select on public.exam_evaluation_results for select to authenticated
  using (user_id = auth.uid() or public.is_staff() or public.is_admin());
create policy exam_evaluation_staff_insert on public.exam_evaluation_results for insert to authenticated
  with check (public.is_staff());
create policy exam_evaluation_staff_update on public.exam_evaluation_results for update to authenticated
  using (public.is_staff()) with check (public.is_staff());
create policy exam_evaluation_admin_delete on public.exam_evaluation_results for delete to authenticated
  using (public.is_admin());

create policy exam_analytics_select on public.exam_analytics for select to authenticated
  using (
    (user_id = auth.uid() and exists (
      select 1 from public.exam_attempts a where a.id = attempt_id
      and (a.result_status = 'released' or a.status = 'released'
           or (a.result_release_at is not null and a.result_release_at <= now() and a.status in ('evaluated', 'released')))
    ))
    or public.is_staff() or public.is_admin()
  );
create policy exam_analytics_insert on public.exam_analytics for insert to authenticated
  with check (user_id = auth.uid() and exists (select 1 from public.exam_attempts a where a.id = attempt_id and a.user_id = auth.uid()));
create policy exam_analytics_update on public.exam_analytics for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy exam_recommendations_all on public.exam_recommendations for all to authenticated
  using (user_id = auth.uid() or public.is_admin()) with check (user_id = auth.uid());
create policy exam_recommendations_staff_select on public.exam_recommendations for select to authenticated
  using (public.is_staff());

create policy exam_revision_plans_all on public.exam_revision_plans for all to authenticated
  using (user_id = auth.uid() or public.is_admin()) with check (user_id = auth.uid());
create policy exam_revision_plans_staff_select on public.exam_revision_plans for select to authenticated
  using (public.is_staff());

create policy exam_import_jobs_select on public.exam_import_jobs for select to authenticated
  using (owner_id = auth.uid() or public.is_staff());
create policy exam_import_jobs_insert on public.exam_import_jobs for insert to authenticated
  with check (owner_id = auth.uid() or public.is_staff());

create policy exam_audit_logs_insert on public.exam_audit_logs for insert to authenticated
  with check (actor_id = auth.uid() or public.is_staff());
create policy exam_audit_logs_select on public.exam_audit_logs for select to authenticated
  using (public.is_staff() or public.is_admin());

-- Exam owners (educators who created an exam) can review submissions for it.
create policy exam_attempts_owner_select on public.exam_attempts for select to authenticated
  using (exists (select 1 from public.exam_definitions e where e.id = exam_id and e.owner_id = auth.uid()));
create policy exam_attempts_owner_update on public.exam_attempts for update to authenticated
  using (exists (select 1 from public.exam_definitions e where e.id = exam_id and e.owner_id = auth.uid()))
  with check (exists (select 1 from public.exam_definitions e where e.id = exam_id and e.owner_id = auth.uid()));
create policy exam_responses_owner_select on public.exam_responses for select to authenticated
  using (exists (select 1 from public.exam_attempts a join public.exam_definitions e on e.id = a.exam_id where a.id = attempt_id and e.owner_id = auth.uid()));
create policy exam_evaluation_owner_select on public.exam_evaluation_results for select to authenticated
  using (exists (select 1 from public.exam_attempts a join public.exam_definitions e on e.id = a.exam_id where a.id = attempt_id and e.owner_id = auth.uid()));
create policy exam_evaluation_owner_update on public.exam_evaluation_results for update to authenticated
  using (exists (select 1 from public.exam_attempts a join public.exam_definitions e on e.id = a.exam_id where a.id = attempt_id and e.owner_id = auth.uid()))
  with check (exists (select 1 from public.exam_attempts a join public.exam_definitions e on e.id = a.exam_id where a.id = attempt_id and e.owner_id = auth.uid()));
create policy exam_analytics_owner_select on public.exam_analytics for select to authenticated
  using (exists (select 1 from public.exam_definitions e where e.id = exam_id and e.owner_id = auth.uid()));
create policy exam_analytics_staff_update on public.exam_analytics for update to authenticated
  using (public.is_staff() or exists (select 1 from public.exam_definitions e where e.id = exam_id and e.owner_id = auth.uid()))
  with check (public.is_staff() or exists (select 1 from public.exam_definitions e where e.id = exam_id and e.owner_id = auth.uid()));

-- ------------------------------------------------------------- RPC functions

create or replace function public.exam_start_attempt(p_exam_id uuid, p_idempotency_key text default null)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $fn$
declare
  v_user uuid := auth.uid();
  v_exam public.exam_definitions%rowtype;
  v_existing public.exam_attempts%rowtype;
  v_attempt public.exam_attempts%rowtype;
  v_max integer;
  v_count integer;
  v_extra integer;
  v_duration integer;
  v_key text := nullif(left(trim(coalesce(p_idempotency_key, '')), 120), '');
begin
  if v_user is null then
    return jsonb_build_object('ok', false, 'code', 'unauthenticated');
  end if;
  if p_idempotency_key is not null and char_length(p_idempotency_key) > 120 then
    return jsonb_build_object('ok', false, 'code', 'invalid_input', 'error', 'Idempotency key is too long.');
  end if;
  select * into v_exam from public.exam_definitions where id = p_exam_id;
  if not found then
    return jsonb_build_object('ok', false, 'code', 'not_found', 'error', 'Examination not found.');
  end if;
  if not (v_exam.status in ('published', 'scheduled') or v_exam.owner_id = v_user or public.is_staff()) then
    return jsonb_build_object('ok', false, 'code', 'not_found', 'error', 'Examination not found.');
  end if;
  if v_exam.status = 'archived' then
    return jsonb_build_object('ok', false, 'code', 'closed', 'error', 'This examination is archived.');
  end if;
  if v_exam.status = 'scheduled' and v_exam.available_from is not null and v_exam.available_from > now() then
    return jsonb_build_object('ok', false, 'code', 'not_open', 'error', 'This examination has not opened yet.');
  end if;
  if v_exam.available_until is not null and v_exam.available_until < now() then
    return jsonb_build_object('ok', false, 'code', 'closed', 'error', 'This examination is closed.');
  end if;
  if v_key is not null then
    select * into v_existing from public.exam_attempts where user_id = v_user and idempotency_key = v_key;
    if found then
      return jsonb_build_object('ok', true, 'duplicate', true, 'attempt', to_jsonb(v_existing) - 'idempotency_key');
    end if;
  end if;
  select * into v_existing from public.exam_attempts
    where exam_id = p_exam_id and user_id = v_user and status = 'in_progress'
    order by started_at desc limit 1;
  if found then
    return jsonb_build_object('ok', true, 'duplicate', true, 'attempt', to_jsonb(v_existing) - 'idempotency_key');
  end if;
  v_max := greatest(1, least(50, coalesce(nullif(v_exam.settings->>'maxAttempts', '')::integer, 1)));
  select count(*) into v_count from public.exam_attempts
    where exam_id = p_exam_id and user_id = v_user and status <> 'in_progress';
  if v_count >= v_max then
    return jsonb_build_object('ok', false, 'code', 'attempt_limit', 'error', 'You have reached the attempt limit for this examination.');
  end if;
  select coalesce(max(extra_time_percent), 0) into v_extra
    from public.exam_accommodations
   where user_id = v_user and (exam_id = p_exam_id or exam_id is null);
  v_extra := least(100, greatest(0, coalesce(v_extra, 0)));
  v_duration := greatest(1, coalesce(v_exam.duration_minutes, 30));
  insert into public.exam_attempts
    (exam_id, user_id, expires_at, extra_time_percent, max_marks, attempted_marks, settings_snapshot, idempotency_key, result_release_at)
  values
    (p_exam_id, v_user,
     now() + ((v_duration * (1 + v_extra / 100.0)) * interval '1 minute'),
     v_extra, v_exam.total_marks, v_exam.attempted_marks,
     coalesce(v_exam.settings, '{}'::jsonb) || jsonb_build_object(
       'durationMinutes', v_duration, 'totalMarks', v_exam.total_marks,
       'attemptedMarks', v_exam.attempted_marks, 'examType', v_exam.exam_type),
     v_key,
     case when coalesce(v_exam.settings->>'releaseAt', '') ~ '^\d{4}-\d{2}-\d{2}'
          then (v_exam.settings->>'releaseAt')::timestamptz else null end)
  returning * into v_attempt;
  return jsonb_build_object('ok', true, 'duplicate', false, 'attempt', to_jsonb(v_attempt) - 'idempotency_key');
end;
$fn$;

create or replace function public.exam_get_attempt(p_attempt_id uuid)
returns jsonb
language sql
security definer
set search_path = public, pg_temp
as $fn$
  select case when a.id is null then jsonb_build_object('ok', false, 'code', 'not_found')
  else jsonb_build_object(
    'ok', true,
    'server_time', now(),
    'attempt', (to_jsonb(a) - 'idempotency_key')
      || case when a.result_status = 'released' then '{}'::jsonb
              else jsonb_build_object('score', null, 'percentage', null) end,
    'exam', jsonb_build_object('id', e.id, 'title', e.title, 'description', e.description,
      'exam_type', e.exam_type, 'duration_minutes', e.duration_minutes,
      'total_marks', e.total_marks, 'attempted_marks', e.attempted_marks, 'settings', e.settings),
    'sections', coalesce((
      select jsonb_agg(jsonb_build_object('id', s.id, 'title', s.title, 'instructions', s.instructions,
        'position', s.position, 'available_marks', s.available_marks, 'attempted_marks', s.attempted_marks)
        order by s.position)
      from public.exam_sections s where s.exam_id = a.exam_id), '[]'::jsonb),
    'questions', coalesce((
      select jsonb_agg(jsonb_build_object('id', q.id, 'section_id', q.section_id, 'position', q.position,
        'marks', q.marks, 'question_type', q.question_type, 'difficulty', q.difficulty,
        'topic_id', q.topic_id, 'optional_group', q.optional_group,
        'group_attempt_count', q.group_attempt_count, 'either_or_group', q.either_or_group,
        'content', (q.snapshot - 'answer' - 'rubric' - 'explanation' - 'solution' - 'steps' - 'modelAnswer')
          || case when q.question_type = 'fill_blanks' then jsonb_build_object('blankIds',
               coalesce((select jsonb_agg(b->>'id') from jsonb_array_elements(coalesce(q.snapshot->'answer'->'blanks', '[]'::jsonb)) b), '[]'::jsonb))
             else '{}'::jsonb end)
        order by q.position)
      from public.exam_questions q where q.exam_id = a.exam_id), '[]'::jsonb),
    'responses', coalesce((
      select jsonb_agg(to_jsonb(r) - 'id')
      from public.exam_responses r where r.attempt_id = a.id), '[]'::jsonb)
  ) end
  from public.exam_attempts a
  join public.exam_definitions e on e.id = a.exam_id
  where a.id = p_attempt_id and (a.user_id = auth.uid() or public.is_staff());
$fn$;

create or replace function public.exam_save_response(
  p_attempt_id uuid,
  p_question_id uuid,
  p_answer jsonb default '{}'::jsonb,
  p_visited boolean default true,
  p_marked boolean default false,
  p_time_spent integer default 0
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $fn$
declare
  v_user uuid := auth.uid();
  v_attempt public.exam_attempts%rowtype;
  v_row public.exam_responses%rowtype;
begin
  if v_user is null then
    return jsonb_build_object('ok', false, 'code', 'unauthenticated');
  end if;
  select * into v_attempt from public.exam_attempts where id = p_attempt_id and user_id = v_user;
  if not found then
    return jsonb_build_object('ok', false, 'code', 'not_found', 'error', 'Attempt not found.');
  end if;
  if v_attempt.status <> 'in_progress' then
    return jsonb_build_object('ok', false, 'code', 'submitted', 'error', 'This examination was already submitted.');
  end if;
  if now() > v_attempt.expires_at + interval '15 seconds' then
    return jsonb_build_object('ok', false, 'code', 'expired', 'error', 'Time is up. Submit the examination.');
  end if;
  if not exists (select 1 from public.exam_questions where id = p_question_id and exam_id = v_attempt.exam_id) then
    return jsonb_build_object('ok', false, 'code', 'not_found', 'error', 'Question not found.');
  end if;
  if p_answer is null or jsonb_typeof(p_answer) <> 'object' or char_length(p_answer::text) > 20000 then
    return jsonb_build_object('ok', false, 'code', 'invalid_input', 'error', 'The answer must be a JSON object under 20,000 characters.');
  end if;
  insert into public.exam_responses
    (attempt_id, question_id, answer, visited, marked_for_review, time_spent_seconds, revision, saved_at)
  values
    (p_attempt_id, p_question_id, p_answer, coalesce(p_visited, true), coalesce(p_marked, false),
     least(86400, greatest(0, coalesce(p_time_spent, 0))), 1, now())
  on conflict (attempt_id, question_id) do update set
    answer = excluded.answer,
    visited = exam_responses.visited or excluded.visited,
    marked_for_review = excluded.marked_for_review,
    time_spent_seconds = least(86400, greatest(exam_responses.time_spent_seconds, excluded.time_spent_seconds)),
    revision = exam_responses.revision + 1,
    saved_at = now()
  returning * into v_row;
  return jsonb_build_object('ok', true, 'question_id', v_row.question_id, 'revision', v_row.revision, 'saved_at', v_row.saved_at);
end;
$fn$;

create or replace function public.exam_submit_attempt(p_attempt_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $fn$
declare
  v_user uuid := auth.uid();
  v_attempt public.exam_attempts%rowtype;
  v_now timestamptz := now();
  v_duration integer;
begin
  if v_user is null then
    return jsonb_build_object('ok', false, 'code', 'unauthenticated');
  end if;
  select * into v_attempt from public.exam_attempts
    where id = p_attempt_id and user_id = v_user for update;
  if not found then
    return jsonb_build_object('ok', false, 'code', 'not_found', 'error', 'Attempt not found.');
  end if;
  if v_attempt.status <> 'in_progress' then
    return jsonb_build_object('ok', true, 'duplicate', true, 'attempt', to_jsonb(v_attempt) - 'idempotency_key');
  end if;
  v_duration := greatest(0,
    extract(epoch from (least(v_now, v_attempt.expires_at) - v_attempt.started_at))::integer);
  update public.exam_attempts
    set status = 'submitted', submitted_at = v_now, duration_seconds = v_duration
    where id = p_attempt_id
    returning * into v_attempt;
  return jsonb_build_object('ok', true, 'duplicate', false, 'attempt', to_jsonb(v_attempt) - 'idempotency_key');
end;
$fn$;

-- Answer keys for the evaluation step only. Available to the attempt owner
-- only while status = 'submitted' (before results are recorded).
create or replace function public.exam_evaluation_keys(p_attempt_id uuid)
returns jsonb
language sql
security definer
set search_path = public, pg_temp
as $fn$
  select case when not exists (
    select 1 from public.exam_attempts a
    where a.id = p_attempt_id and a.user_id = auth.uid() and a.status = 'submitted'
  ) then jsonb_build_array()
  else coalesce((
    select jsonb_agg(jsonb_build_object(
      'id', q.id, 'section_id', q.section_id, 'marks', q.marks, 'question_type', q.question_type,
      'difficulty', q.difficulty, 'topic_id', q.topic_id, 'topic_title', t.topic_title,
      'unit_title', t.unit_title, 'objective_id', q.objective_id, 'optional_group', q.optional_group,
      'group_attempt_count', q.group_attempt_count, 'either_or_group', q.either_or_group,
      'position', q.position, 'snapshot', q.snapshot) order by q.position)
    from public.exam_questions q
    left join public.exam_syllabus_topics t on t.id = q.topic_id
    where q.exam_id = (select exam_id from public.exam_attempts where id = p_attempt_id)
  ), '[]'::jsonb) end;
$fn$;

create or replace function public.exam_record_evaluation(
  p_attempt_id uuid,
  p_results jsonb,
  p_score numeric,
  p_max_marks numeric,
  p_percentage numeric,
  p_release_now boolean default false,
  p_release_at timestamptz default null
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $fn$
declare
  v_user uuid := auth.uid();
  v_attempt public.exam_attempts%rowtype;
begin
  if v_user is null then
    return jsonb_build_object('ok', false, 'code', 'unauthenticated');
  end if;
  select * into v_attempt from public.exam_attempts
    where id = p_attempt_id and user_id = v_user for update;
  if not found then
    return jsonb_build_object('ok', false, 'code', 'not_found', 'error', 'Attempt not found.');
  end if;
  if v_attempt.status in ('evaluated', 'released') then
    return jsonb_build_object('ok', true, 'duplicate', true, 'attempt', to_jsonb(v_attempt) - 'idempotency_key');
  end if;
  if v_attempt.status <> 'submitted' then
    return jsonb_build_object('ok', false, 'code', 'invalid_state', 'error', 'The attempt is not ready for evaluation.');
  end if;
  if p_results is null or jsonb_typeof(p_results) <> 'array' or jsonb_array_length(p_results) > 500 then
    return jsonb_build_object('ok', false, 'code', 'invalid_input', 'error', 'Invalid evaluation payload.');
  end if;
  insert into public.exam_evaluation_results
    (attempt_id, question_id, user_id, awarded_marks, max_marks, outcome, evaluation_source, review_status,
     criteria, missing_concepts, incorrect_statements, improvements, evidence, feedback)
  select p_attempt_id, x.question_id, v_user,
         round(coalesce(x.awarded_marks, 0)::numeric, 2),
         round(coalesce(x.max_marks, 0)::numeric, 2),
         case when x.outcome in ('correct', 'partial', 'incorrect', 'unattempted', 'needs_review') then x.outcome else 'needs_review' end,
         case when x.evaluation_source in ('deterministic', 'ai_suggested', 'manual') then x.evaluation_source else 'manual' end,
         case when x.review_status in ('auto', 'needs_review', 'reviewed') then x.review_status else 'needs_review' end,
         coalesce(x.criteria, '[]'::jsonb), coalesce(x.missing_concepts, '[]'::jsonb),
         coalesce(x.incorrect_statements, '[]'::jsonb), coalesce(x.improvements, '[]'::jsonb),
         coalesce(x.evidence, '[]'::jsonb), left(coalesce(x.feedback, ''), 2000)
  from jsonb_to_recordset(p_results) as x(
    question_id uuid, awarded_marks numeric, max_marks numeric, outcome text,
    evaluation_source text, review_status text, criteria jsonb, missing_concepts jsonb,
    incorrect_statements jsonb, improvements jsonb, evidence jsonb, feedback text)
  where exists (select 1 from public.exam_questions q where q.id = x.question_id and q.exam_id = v_attempt.exam_id)
  on conflict (attempt_id, question_id) do nothing;
  update public.exam_attempts set
    status = case when coalesce(p_release_now, false) then 'released' else 'evaluated' end,
    evaluated_at = now(),
    released_at = case when coalesce(p_release_now, false) then now() else null end,
    result_status = case when coalesce(p_release_now, false) then 'released' else 'pending' end,
    result_release_at = coalesce(p_release_at, result_release_at),
    score = round(greatest(0, coalesce(p_score, 0))::numeric, 2),
    max_marks = round(greatest(0, coalesce(p_max_marks, 0))::numeric, 2),
    percentage = round(least(100, greatest(0, coalesce(p_percentage, 0)))::numeric, 2)
  where id = p_attempt_id
  returning * into v_attempt;
  return jsonb_build_object('ok', true, 'duplicate', false, 'attempt', to_jsonb(v_attempt) - 'idempotency_key');
end;
$fn$;

create or replace function public.exam_get_results(p_attempt_id uuid)
returns jsonb
language sql
security definer
set search_path = public, pg_temp
as $fn$
  with visible as (
    select * from public.exam_attempts
    where id = p_attempt_id and (user_id = auth.uid() or public.is_staff())
  ),
  flags as (
    select v.*,
      (v.result_status = 'released' or v.status = 'released' or public.is_staff()
       or (v.result_release_at is not null and v.result_release_at <= now()
           and v.status in ('evaluated', 'released'))) as revealed
    from visible v
  )
  select case when not exists (select 1 from flags) then jsonb_build_object('ok', false, 'code', 'not_found')
  else (
    select jsonb_build_object(
      'ok', true,
      'released', f.revealed,
      'server_time', now(),
      'pending_release_at', case when f.revealed then null else f.result_release_at end,
      'attempt', jsonb_build_object(
        'id', f.id, 'exam_id', f.exam_id, 'status', f.status, 'result_status', f.result_status,
        'started_at', f.started_at, 'submitted_at', f.submitted_at, 'evaluated_at', f.evaluated_at,
        'released_at', f.released_at, 'duration_seconds', f.duration_seconds,
        'extra_time_percent', f.extra_time_percent, 'max_marks', f.max_marks,
        'attempted_marks', f.attempted_marks,
        'score', case when f.revealed then f.score else null end,
        'percentage', case when f.revealed then f.percentage else null end),
      'exam', jsonb_build_object('id', e.id, 'title', e.title, 'exam_type', e.exam_type,
        'duration_minutes', e.duration_minutes, 'settings', e.settings),
      'sections', coalesce((
        select jsonb_agg(jsonb_build_object('id', s.id, 'title', s.title, 'position', s.position
          , 'available_marks', s.available_marks, 'attempted_marks', s.attempted_marks)
          order by s.position)
        from public.exam_sections s where s.exam_id = f.exam_id), '[]'::jsonb),
      'results', case when f.revealed then coalesce((
        select jsonb_agg(to_jsonb(r) order by q.position)
        from public.exam_evaluation_results r
        join public.exam_questions q on q.id = r.question_id
        where r.attempt_id = f.id), '[]'::jsonb) else '[]'::jsonb end,
      'questions', case when f.revealed then coalesce((
        select jsonb_agg(jsonb_build_object(
          'id', q.id, 'section_id', q.section_id, 'position', q.position, 'marks', q.marks,
          'question_type', q.question_type, 'difficulty', q.difficulty, 'topic_id', q.topic_id,
          'topic_title', t.topic_title, 'unit_title', t.unit_title, 'objective_id', q.objective_id,
          'optional_group', q.optional_group, 'group_attempt_count', q.group_attempt_count,
          'either_or_group', q.either_or_group, 'snapshot', q.snapshot) order by q.position)
        from public.exam_questions q
        left join public.exam_syllabus_topics t on t.id = q.topic_id
        where q.exam_id = f.exam_id), '[]'::jsonb) else '[]'::jsonb end,
      'responses', coalesce((
        select jsonb_agg(to_jsonb(r) - 'id')
        from public.exam_responses r where r.attempt_id = f.id), '[]'::jsonb),
      'analytics', case when f.revealed then (
        select to_jsonb(an) - 'id' from public.exam_analytics an where an.attempt_id = f.id
      ) else null end
    )
    from flags f join public.exam_definitions e on e.id = f.exam_id
  ) end;
$fn$;

revoke all on function public.exam_start_attempt(uuid, text) from public, anon;
revoke all on function public.exam_get_attempt(uuid) from public, anon;
revoke all on function public.exam_save_response(uuid, uuid, jsonb, boolean, boolean, integer) from public, anon;
revoke all on function public.exam_submit_attempt(uuid) from public, anon;
revoke all on function public.exam_evaluation_keys(uuid) from public, anon;
revoke all on function public.exam_record_evaluation(uuid, jsonb, numeric, numeric, numeric, boolean, timestamptz) from public, anon;
revoke all on function public.exam_get_results(uuid) from public, anon;
grant execute on function public.exam_start_attempt(uuid, text) to authenticated;
grant execute on function public.exam_get_attempt(uuid) to authenticated;
grant execute on function public.exam_save_response(uuid, uuid, jsonb, boolean, boolean, integer) to authenticated;
grant execute on function public.exam_submit_attempt(uuid) to authenticated;
grant execute on function public.exam_evaluation_keys(uuid) to authenticated;
grant execute on function public.exam_record_evaluation(uuid, jsonb, numeric, numeric, numeric, boolean, timestamptz) to authenticated;
grant execute on function public.exam_get_results(uuid) to authenticated;

-- ------------------------------------------------------------- updated_at

create trigger exam_syllabuses_updated before update on public.exam_syllabuses
  for each row execute function public.set_updated_at();
create trigger exam_papers_updated before update on public.exam_papers
  for each row execute function public.set_updated_at();
create trigger exam_paper_questions_updated before update on public.exam_paper_questions
  for each row execute function public.set_updated_at();
create trigger exam_question_bank_updated before update on public.exam_question_bank_items
  for each row execute function public.set_updated_at();
create trigger exam_blueprints_updated before update on public.exam_blueprints
  for each row execute function public.set_updated_at();
create trigger exam_definitions_updated before update on public.exam_definitions
  for each row execute function public.set_updated_at();
create trigger exam_sections_updated before update on public.exam_sections
  for each row execute function public.set_updated_at();
create trigger exam_questions_updated before update on public.exam_questions
  for each row execute function public.set_updated_at();
create trigger exam_attempts_updated before update on public.exam_attempts
  for each row execute function public.set_updated_at();
create trigger exam_evaluation_results_updated before update on public.exam_evaluation_results
  for each row execute function public.set_updated_at();
create trigger exam_analytics_updated before update on public.exam_analytics
  for each row execute function public.set_updated_at();
create trigger exam_recommendations_updated before update on public.exam_recommendations
  for each row execute function public.set_updated_at();
create trigger exam_revision_plans_updated before update on public.exam_revision_plans
  for each row execute function public.set_updated_at();

-- ------------------------------------------------------------------- seeds

insert into public.exam_syllabuses
  (id, slug, title, country, university, degree, course_name, exam_type, academic_year, syllabus_version, status, structure, source_note)
values
  ('70000000-0000-4000-8000-000000000001', 'computer-organization-2024-v1', 'Computer Organization', 'India', 'Sample Technical University', 'B.E. Computer Science', 'Computer Organization', 'End-semester', '2024-25', '1', 'published',
   '{"units":[{"code":"U1","title":"Digital Logic and Number Systems"},{"code":"U2","title":"Computer Arithmetic"},{"code":"U3","title":"Memory and Pipelining"}]}'::jsonb,
   'Sample syllabus seed for the examination engine. Replace it with your institution syllabus.'),
  ('70000000-0000-4000-8000-000000000002', 'computer-organization-2025-v2', 'Computer Organization', 'India', 'Sample Technical University', 'B.E. Computer Science', 'Computer Organization', 'End-semester', '2025-26', '2', 'draft',
   '{"units":[{"code":"U1","title":"Digital Logic, Number Systems and K-maps"},{"code":"U2","title":"Computer Arithmetic"},{"code":"U3","title":"Memory, Pipelining and Cache"}]}'::jsonb,
   'Syllabus version 2 draft: shows that a changed syllabus is stored as a new version.');

insert into public.exam_syllabus_topics (id, syllabus_id, unit_code, unit_title, topic_code, topic_title, position) values
  ('71000000-0000-4000-8000-000000000001', '70000000-0000-4000-8000-000000000001', 'U1', 'Digital Logic and Number Systems', 'U1T1', 'Number systems', 1),
  ('71000000-0000-4000-8000-000000000002', '70000000-0000-4000-8000-000000000001', 'U1', 'Digital Logic and Number Systems', 'U1T2', 'Boolean algebra', 2),
  ('71000000-0000-4000-8000-000000000003', '70000000-0000-4000-8000-000000000001', 'U1', 'Digital Logic and Number Systems', 'U1T3', 'Logic gates', 3),
  ('71000000-0000-4000-8000-000000000004', '70000000-0000-4000-8000-000000000001', 'U1', 'Digital Logic and Number Systems', 'U1T4', 'Combinational circuits', 4),
  ('71000000-0000-4000-8000-000000000005', '70000000-0000-4000-8000-000000000001', 'U1', 'Digital Logic and Number Systems', 'U1T5', 'Karnaugh maps', 5),
  ('71000000-0000-4000-8000-000000000006', '70000000-0000-4000-8000-000000000001', 'U2', 'Computer Arithmetic', 'U2T1', 'Computer arithmetic', 6),
  ('71000000-0000-4000-8000-000000000007', '70000000-0000-4000-8000-000000000001', 'U2', 'Computer Arithmetic', 'U2T2', 'Multiplication algorithms', 7),
  ('71000000-0000-4000-8000-000000000008', '70000000-0000-4000-8000-000000000001', 'U2', 'Computer Arithmetic', 'U2T3', 'Division algorithms', 8),
  ('71000000-0000-4000-8000-000000000009', '70000000-0000-4000-8000-000000000001', 'U3', 'Memory and Pipelining', 'U3T1', 'Memory hierarchy', 9),
  ('71000000-0000-4000-8000-000000000010', '70000000-0000-4000-8000-000000000001', 'U3', 'Memory and Pipelining', 'U3T2', 'Pipeline basics', 10);

-- Past papers (published: visible for analytics; the 2022 draft is for review).
insert into public.exam_papers
  (id, syllabus_id, title, institution, subject, academic_year, exam_session, duration_minutes, total_marks, source_type, source_name, extraction_confidence, status)
values
  ('72000000-0000-4000-8000-000000000001', '70000000-0000-4000-8000-000000000001', 'Computer Organization End-Semester 2024', 'Sample Technical University', 'Computer Organization', '2023-24', 'May', 90, 25, 'json', 'seed-2024.json', 0.95, 'published'),
  ('72000000-0000-4000-8000-000000000002', '70000000-0000-4000-8000-000000000001', 'Computer Organization End-Semester 2023', 'Sample Technical University', 'Computer Organization', '2022-23', 'May', 90, 25, 'json', 'seed-2023.json', 0.9, 'published'),
  ('72000000-0000-4000-8000-000000000003', '70000000-0000-4000-8000-000000000001', 'Computer Organization 2022 (draft import)', 'Sample Technical University', 'Computer Organization', '2021-22', 'May', null, null, 'json', 'seed-2022-draft.txt', 0.55, 'draft');

insert into public.exam_paper_questions
  (id, paper_id, section_title, question_number, question_text, marks, question_type, difficulty, topic_id, answer_key, marking_scheme, extraction_confidence, review_status, position)
values
  ('72100000-0000-4000-8000-000000000001', '72000000-0000-4000-8000-000000000001', 'Section A', '1', 'Convert (11010) base 2 to decimal.', 2, 'numerical', 1, '71000000-0000-4000-8000-000000000001', '26', '1 mark for method, 1 mark for the value.', 0.95, 'confirmed', 1),
  ('72100000-0000-4000-8000-000000000002', '72000000-0000-4000-8000-000000000001', 'Section A', '2', 'State and prove the absorption law A + A·B = A.', 4, 'short_answer', 2, '71000000-0000-4000-8000-000000000002', 'A + A·B = A(1 + B) = A·1 = A', '2 marks for statement, 2 marks for proof.', 0.92, 'confirmed', 2),
  ('72100000-0000-4000-8000-000000000003', '72000000-0000-4000-8000-000000000001', 'Section A', '3', 'Draw the truth table of a 2-input XOR gate.', 3, 'diagram', 2, '71000000-0000-4000-8000-000000000003', 'Output is 1 when inputs differ.', 'All four rows correct for 3 marks.', 0.9, 'confirmed', 3),
  ('72100000-0000-4000-8000-000000000004', '72000000-0000-4000-8000-000000000001', 'Section B', '4', 'Design a 4:1 multiplexer using logic gates.', 6, 'long_answer', 3, '71000000-0000-4000-8000-000000000004', 'Y = S1''S0''I0 + S1''S0I1 + S1S0''I2 + S1S0I3', '2 marks expression, 4 marks diagram.', 0.88, 'confirmed', 4),
  ('72100000-0000-4000-8000-000000000005', '72000000-0000-4000-8000-000000000001', 'Section B', '5', 'Simplify F(A,B,C) = sum m(0,1,2,5,6,7) using a Karnaugh map.', 5, 'long_answer', 3, '71000000-0000-4000-8000-000000000005', 'F = A''B'' + AC + BC''? Check grouping: F = B''C''? Use grouping: pairs (0,1), (5,7), (6,7), (0,2) gives A''B'' + AC + AB''? Accept equivalent minimal forms.', '2 marks K-map, 3 marks groups and expression.', 0.85, 'confirmed', 5),
  ('72100000-0000-4000-8000-000000000006', '72000000-0000-4000-8000-000000000001', 'Section C', '6', 'Explain Booth''s multiplication algorithm with an example.', 5, 'essay', 3, '71000000-0000-4000-8000-000000000007', 'Recoding runs of ones; example 6 x -3.', '2 marks recoding, 2 marks example, 1 mark correctness.', 0.9, 'confirmed', 6),
  ('72100000-0000-4000-8000-000000000007', '72000000-0000-4000-8000-000000000002', 'Section A', '1', 'Convert -5 to 8-bit two''s complement. Give the decimal value of the unsigned pattern.', 2, 'numerical', 2, '71000000-0000-4000-8000-000000000006', '251', '2 marks for the correct value.', 0.9, 'confirmed', 1),
  ('72100000-0000-4000-8000-000000000008', '72000000-0000-4000-8000-000000000002', 'Section A', '2', 'Why is NAND called a universal gate?', 3, 'short_answer', 2, '71000000-0000-4000-8000-000000000003', 'Any Boolean function can be built from NAND gates alone.', '1 mark universality, 2 marks for example constructions.', 0.93, 'confirmed', 2),
  ('72100000-0000-4000-8000-000000000009', '72000000-0000-4000-8000-000000000002', 'Section B', '3', 'Compare restoring and non-restoring division.', 5, 'long_answer', 3, '71000000-0000-4000-8000-000000000008', 'Restoring restores on negative remainder; non-restoring adds instead.', '3 marks comparison, 2 marks algorithm outline.', 0.88, 'confirmed', 3),
  ('72100000-0000-4000-8000-000000000010', '72000000-0000-4000-8000-000000000002', 'Section A', '4', 'Convert (101101) base 2 to decimal.', 2, 'numerical', 1, '71000000-0000-4000-8000-000000000001', '45', '2 marks for the correct value.', 0.95, 'confirmed', 4),
  ('72100000-0000-4000-8000-000000000011', '72000000-0000-4000-8000-000000000002', 'Section A', '5', 'Simplify A + A''B.', 3, 'short_answer', 2, '71000000-0000-4000-8000-000000000002', 'A + B', '2 marks result, 1 mark steps.', 0.92, 'confirmed', 5),
  ('72100000-0000-4000-8000-000000000012', '72000000-0000-4000-8000-000000000002', 'Section B', '6', 'Explain the memory hierarchy with a diagram.', 5, 'long_answer', 2, '71000000-0000-4000-8000-000000000009', 'Registers, cache, main memory, secondary storage.', '3 marks diagram, 2 marks explanation.', 0.86, 'confirmed', 6),
  ('72100000-0000-4000-8000-000000000013', '72000000-0000-4000-8000-000000000002', 'Section B', '7', 'Design a full adder and give its sum and carry expressions.', 5, 'long_answer', 3, '71000000-0000-4000-8000-000000000004', 'Sum = A xor B xor Cin; Carry = AB + Cin(A xor B).', '2 marks expressions, 3 marks circuit.', 0.9, 'confirmed', 7),
  ('72100000-0000-4000-8000-000000000014', '72000000-0000-4000-8000-000000000003', 'Section A', '1', 'Convert (2A) base 16 to binary.', 2, 'short_answer', 1, null, null, null, 0.5, 'needs_review', 1),
  ('72100000-0000-4000-8000-000000000015', '72000000-0000-4000-8000-000000000003', 'Section B', '2', 'Explain any two multiplication algorithms.', null, 'short_answer', null, null, null, null, 0.4, 'needs_review', 2);

-- Question bank seeds (published sample items with fixed ids).
insert into public.exam_question_bank_items
  (id, title, statement, question_type, difficulty, marks, estimated_minutes, cognitive_skill, unit_title, topic_title, syllabus_id, topic_id,
   snapshot, answer_config, rubric, explanation, partial_credit, negative_marks, source, source_name, source_year, verification_status, version, fingerprint)
values
  ('73000000-0000-4000-8000-000000000001', 'Binary to decimal', 'What is the decimal value of the binary number 101101 (base 2)?', 'single_choice', 1, 2, 1, 'remember', 'Digital Logic and Number Systems', 'Number systems', '70000000-0000-4000-8000-000000000001', '71000000-0000-4000-8000-000000000001',
   $j${"title":"Binary to decimal","statement":"What is the decimal value of the binary number 101101 (base 2)?","questionType":"single_choice","options":[{"id":"a","text":"45"},{"id":"b","text":"43"},{"id":"c","text":"53"},{"id":"d","text":"41"}],"answer":{"choiceIds":["a"],"explanation":"32 + 8 + 4 + 1 = 45."},"explanation":"32 + 8 + 4 + 1 = 45.","rubric":[],"partialCredit":false,"negativeMarks":0,"marks":2,"difficulty":1,"estimatedSeconds":60}$j$::jsonb,
   $j${"choiceIds":["a"]}$j$::jsonb, '[]'::jsonb, '32 + 8 + 4 + 1 = 45.', false, 0, 'manual', 'seed', '2024', 'published', 1, 'seed-bin-dec'),
  ('73000000-0000-4000-8000-000000000002', 'Two''s complement of -13', 'Express -13 in 8-bit two''s complement. Enter the decimal value of the resulting unsigned 8-bit pattern.', 'numerical', 2, 2, 2, 'apply', 'Computer Arithmetic', 'Computer arithmetic', '70000000-0000-4000-8000-000000000001', '71000000-0000-4000-8000-000000000006',
   $j${"title":"Two''s complement of -13","statement":"Express -13 in 8-bit two''s complement. Enter the decimal value of the resulting unsigned 8-bit pattern.","questionType":"numerical","answer":{"value":243,"tolerance":0,"relativeTolerance":0,"unit":"","unitRequired":false,"explanation":"13 = 00001101; invert = 11110010; add 1 = 11110011 = 243."},"explanation":"13 = 00001101; invert = 11110010; add 1 = 11110011 = 243.","rubric":[],"partialCredit":false,"negativeMarks":0,"marks":2,"difficulty":2,"estimatedSeconds":90}$j$::jsonb,
   $j${"value":243,"tolerance":0}$j$::jsonb, '[]'::jsonb, '13 = 00001101; invert = 11110010; add 1 = 11110011 = 243.', false, 0, 'manual', 'seed', '2024', 'published', 1, 'seed-twos-comp'),
  ('73000000-0000-4000-8000-000000000003', 'Boolean absorption identity', 'The Boolean identity A + A''B = A + B is correct.', 'true_false', 2, 2, 1, 'understand', 'Digital Logic and Number Systems', 'Boolean algebra', '70000000-0000-4000-8000-000000000001', '71000000-0000-4000-8000-000000000002',
   $j${"title":"Boolean absorption identity","statement":"The Boolean identity A + A''B = A + B is correct.","questionType":"true_false","answer":{"value":true,"explanation":"A + A''B = (A + A'')(A + B) = 1*(A + B) = A + B."},"explanation":"A + A''B = (A + A'')(A + B) = A + B.","rubric":[],"partialCredit":false,"negativeMarks":0,"marks":2,"difficulty":2,"estimatedSeconds":45}$j$::jsonb,
   $j${"value":true}$j$::jsonb, '[]'::jsonb, 'A + A''B = (A + A'')(A + B) = A + B.', false, 0, 'manual', 'seed', '2024', 'published', 1, 'seed-bool-id'),
  ('73000000-0000-4000-8000-000000000004', 'AND gate output', 'Which logic gate outputs 1 only when all of its inputs are 1?', 'single_choice', 1, 2, 1, 'remember', 'Digital Logic and Number Systems', 'Logic gates', '70000000-0000-4000-8000-000000000001', '71000000-0000-4000-8000-000000000003',
   $j${"title":"AND gate output","statement":"Which logic gate outputs 1 only when all of its inputs are 1?","questionType":"single_choice","options":[{"id":"a","text":"OR"},{"id":"b","text":"AND"},{"id":"c","text":"XOR"},{"id":"d","text":"NAND"}],"answer":{"choiceIds":["b"],"explanation":"An AND gate outputs 1 only for the all-ones input row."},"explanation":"An AND gate outputs 1 only for the all-ones input row.","rubric":[],"partialCredit":false,"negativeMarks":0,"marks":2,"difficulty":1,"estimatedSeconds":45}$j$::jsonb,
   $j${"choiceIds":["b"]}$j$::jsonb, '[]'::jsonb, 'An AND gate outputs 1 only for the all-ones input row.', false, 0, 'manual', 'seed', '2024', 'published', 1, 'seed-and-gate'),
  ('73000000-0000-4000-8000-000000000005', 'Combinational circuits', 'Which of these are combinational circuits? Select all that apply.', 'multiple_select', 2, 2, 2, 'understand', 'Digital Logic and Number Systems', 'Combinational circuits', '70000000-0000-4000-8000-000000000001', '71000000-0000-4000-8000-000000000004',
   $j${"title":"Combinational circuits","statement":"Which of these are combinational circuits? Select all that apply.","questionType":"multiple_select","options":[{"id":"a","text":"Half adder"},{"id":"b","text":"Full adder"},{"id":"c","text":"JK flip-flop"},{"id":"d","text":"4:1 multiplexer"}],"answer":{"choiceIds":["a","b","d"],"explanation":"A JK flip-flop stores state, so it is sequential. Adders and multiplexers depend only on current inputs."},"explanation":"A JK flip-flop stores state, so it is sequential. Adders and multiplexers depend only on current inputs.","rubric":[],"partialCredit":true,"negativeMarks":0,"marks":2,"difficulty":2,"estimatedSeconds":60}$j$::jsonb,
   $j${"choiceIds":["a","b","d"]}$j$::jsonb, '[]'::jsonb, 'A JK flip-flop stores state. Adders and multiplexers depend only on current inputs.', true, 0, 'manual', 'seed', '2024', 'published', 1, 'seed-combi'),
  ('73000000-0000-4000-8000-000000000006', 'Why Karnaugh maps help', 'Explain why Karnaugh maps are useful for simplifying Boolean expressions.', 'short_answer', 2, 2, 3, 'understand', 'Digital Logic and Number Systems', 'Karnaugh maps', '70000000-0000-4000-8000-000000000001', '71000000-0000-4000-8000-000000000005',
   $j${"title":"Why Karnaugh maps help","statement":"Explain why Karnaugh maps are useful for simplifying Boolean expressions.","questionType":"short_answer","answer":{"explanation":"Adjacent cells differ in one variable, so grouping them removes that variable and gives a simpler expression.","keywords":["adjacent","group","simplify"]},"explanation":"Adjacent cells differ in one variable, so grouping them removes that variable and gives a simpler expression.","rubric":[{"id":"r1","criterion":"Mentions grouping adjacent 1-cells","marks":1,"description":"Groups differ in one variable."},{"id":"r2","criterion":"Links grouping to a simpler expression","marks":1,"description":"Fewer literals or terms."}],"modelAnswer":"A Karnaugh map places minterms so that neighbouring cells differ in one variable. Grouping 1-cells in powers of two removes the variable that changes, which gives a simpler expression with fewer gates.","partialCredit":false,"negativeMarks":0,"marks":2,"difficulty":2,"estimatedSeconds":120}$j$::jsonb,
   $j${"keywords":["adjacent","group","simplify"]}$j$::jsonb, $j$[{"id":"r1","criterion":"Mentions grouping adjacent 1-cells","marks":1},{"id":"r2","criterion":"Links grouping to a simpler expression","marks":1}]$j$::jsonb, 'A Karnaugh map places minterms so that neighbouring cells differ in one variable. Grouping 1-cells in powers of two removes the variable that changes, which gives a simpler expression with fewer gates.', false, 0, 'manual', 'seed', '2024', 'published', 1, 'seed-kmap'),
  ('73000000-0000-4000-8000-000000000007', 'Memory hierarchy order', 'Order these memory levels from fastest to slowest.', 'ordering', 1, 2, 1, 'understand', 'Memory and Pipelining', 'Memory hierarchy', '70000000-0000-4000-8000-000000000001', '71000000-0000-4000-8000-000000000009',
   $j${"title":"Memory hierarchy order","statement":"Order these memory levels from fastest to slowest.","questionType":"ordering","items":[{"id":"a","text":"Registers"},{"id":"b","text":"L1 cache"},{"id":"c","text":"Main memory"},{"id":"d","text":"Secondary storage"}],"answer":{"order":["a","b","c","d"],"explanation":"Registers are inside the CPU; storage is the slowest level."},"explanation":"Registers are inside the CPU; L1 cache is next, then main memory, then secondary storage.","rubric":[],"partialCredit":true,"negativeMarks":0,"marks":2,"difficulty":1,"estimatedSeconds":45}$j$::jsonb,
   $j${"order":["a","b","c","d"]}$j$::jsonb, '[]'::jsonb, 'Registers, L1 cache, main memory, secondary storage.', true, 0, 'manual', 'seed', '2024', 'published', 1, 'seed-memory'),
  ('73000000-0000-4000-8000-000000000008', 'Booth multiplication', 'Explain Booth''s multiplication algorithm. Include why it works for signed two''s complement numbers and when it is efficient.', 'long_answer', 3, 4, 6, 'analyse', 'Computer Arithmetic', 'Multiplication algorithms', '70000000-0000-4000-8000-000000000001', '71000000-0000-4000-8000-000000000007',
   $j${"title":"Booth multiplication","statement":"Explain Booth''s multiplication algorithm. Include why it works for signed two''s complement numbers and when it is efficient.","questionType":"long_answer","answer":{"explanation":"Booth recodes the multiplier into 0, +1 and -1 decisions from bit pairs. It works directly in two''s complement and skips runs of ones, so it is fast when the multiplier has long runs."},"explanation":"Booth recodes the multiplier into 0, +1 and -1 decisions from adjacent bit pairs. It works directly in two''s complement and skips runs of ones, so it is efficient when the multiplier has long runs of ones.","rubric":[{"id":"r1","criterion":"Explains recoding with 0, +1 and -1 from bit pairs","marks":2},{"id":"r2","criterion":"Explains signed two''s complement operation","marks":1},{"id":"r3","criterion":"Notes efficiency for runs of ones","marks":1}],"modelAnswer":"Booth''s algorithm examines a multiplier bit and the bit to its right. A 0-to-1 transition starts a run of ones (-1), a 1-to-0 transition ends it (+1), and equal bits give 0. The multiplicand is added or subtracted according to these decisions and the result is shifted. Because it uses two''s complement arithmetic directly, it handles signed numbers without separate correction. It is efficient for multipliers with long runs of ones.","partialCredit":false,"negativeMarks":0,"marks":4,"difficulty":3,"estimatedSeconds":300}$j$::jsonb,
   $j${} $j$::jsonb, $j$[{"id":"r1","criterion":"Explains recoding with 0, +1 and -1 from bit pairs","marks":2},{"id":"r2","criterion":"Explains signed two''s complement operation","marks":1},{"id":"r3","criterion":"Notes efficiency for runs of ones","marks":1}]$j$::jsonb, 'Booth recodes the multiplier into 0, +1 and -1 decisions from adjacent bit pairs. It works directly in two''s complement and skips runs of ones, so it is efficient when the multiplier has long runs.', false, 0, 'manual', 'seed', '2024', 'published', 1, 'seed-booth'),
  ('73000000-0000-4000-8000-000000000009', 'Boolean simplification', 'Simplify the Boolean expression A + A·B. Enter the simplest equivalent expression.', 'math_expression', 1, 2, 1, 'apply', 'Digital Logic and Number Systems', 'Boolean algebra', '70000000-0000-4000-8000-000000000001', '71000000-0000-4000-8000-000000000002',
   $j${"title":"Boolean simplification","statement":"Simplify the Boolean expression A + A·B. Enter the simplest equivalent expression.","questionType":"math_expression","answer":{"expected":"A","variable":"A","equivalences":["A + A*B"],"explanation":"A + A*B = A*(1 + B) = A."},"explanation":"A + A*B = A*(1 + B) = A.","rubric":[],"partialCredit":false,"negativeMarks":0,"marks":2,"difficulty":1,"estimatedSeconds":45}$j$::jsonb,
   $j${"expected":"A","variable":"A"}$j$::jsonb, '[]'::jsonb, 'A + A*B = A*(1 + B) = A.', false, 0, 'manual', 'seed', '2024', 'published', 1, 'seed-bool-simp'),
  ('73000000-0000-4000-8000-000000000010', 'Integer remainder output', 'What does this pseudocode print? x = 5; y = 3; print x mod y', 'code_output', 1, 2, 1, 'apply', 'Computer Arithmetic', 'Computer arithmetic', '70000000-0000-4000-8000-000000000001', '71000000-0000-4000-8000-000000000006',
   $j${"title":"Integer remainder output","statement":"What does this pseudocode print?","code":"x = 5\ny = 3\nprint x mod y","questionType":"code_output","answer":{"expectedOutput":"2","explanation":"5 mod 3 is the remainder after integer division, which is 2."},"explanation":"5 mod 3 is the remainder after integer division, which is 2.","rubric":[],"partialCredit":false,"negativeMarks":0,"marks":2,"difficulty":1,"estimatedSeconds":45}$j$::jsonb,
   $j${"expectedOutput":"2"}$j$::jsonb, '[]'::jsonb, '5 mod 3 is the remainder after integer division, which is 2.', false, 0, 'manual', 'seed', '2024', 'published', 1, 'seed-mod-output');

-- A published sample examination built from the seeds.
insert into public.exam_definitions
  (id, syllabus_id, title, description, status, exam_type, duration_minutes, total_marks, attempted_marks, question_count, pass_marks, settings, published_at, version)
values
  ('74000000-0000-4000-8000-000000000001', '70000000-0000-4000-8000-000000000001', 'Computer Organization — End-Semester Mock', 'Sample seeded mock examination. Section A is compulsory. Section B has two questions; attempt any one.', 'published', 'end_semester', 45, 20, 16, 8, 8,
   $j${"instructions":"Answer all questions in Section A. In Section B, attempt any one question. Show your working for numerical answers.","openBook":false,"mode":"timed","immediateFeedback":false,"feedbackMode":"after_submission","resultRelease":"immediate","shuffleQuestions":false,"shuffleOptions":false,"maxAttempts":5,"negativeMarking":0,"reviewPolicy":"ai_suggested","allowCalculator":false,"showQuestionPalette":true}$j$::jsonb,
   now(), 1);

insert into public.exam_sections (id, exam_id, position, title, instructions, available_marks, attempted_marks, optional_groups) values
  ('75000000-0000-4000-8000-000000000001', '74000000-0000-4000-8000-000000000001', 0, 'Section A — Objective', 'Attempt all six questions. Each question carries 2 marks.', 12, 12, '[]'::jsonb),
  ('75000000-0000-4000-8000-000000000002', '74000000-0000-4000-8000-000000000001', 1, 'Section B — Written', 'Attempt any one question. Each question carries 4 marks.', 8, 4, $j$[{"group":"B-choice","attemptCount":1,"availableMarks":8,"attemptedMarks":4}]$j$::jsonb);

insert into public.exam_questions
  (id, exam_id, section_id, bank_item_id, position, marks, question_type, difficulty, topic_id, optional_group, group_attempt_count, snapshot)
select
  ('76000000-0000-4000-8000-000000000001')::uuid, '74000000-0000-4000-8000-000000000001', '75000000-0000-4000-8000-000000000001', i.id, 0, 2, i.question_type, i.difficulty, i.topic_id, null, null, i.snapshot
  from public.exam_question_bank_items i where i.id = '73000000-0000-4000-8000-000000000001';
insert into public.exam_questions
  (id, exam_id, section_id, bank_item_id, position, marks, question_type, difficulty, topic_id, optional_group, group_attempt_count, snapshot)
select
  '76000000-0000-4000-8000-000000000002', '74000000-0000-4000-8000-000000000001', '75000000-0000-4000-8000-000000000001', i.id, 1, 2, i.question_type, i.difficulty, i.topic_id, null, null, i.snapshot
  from public.exam_question_bank_items i where i.id = '73000000-0000-4000-8000-000000000002';
insert into public.exam_questions
  (id, exam_id, section_id, bank_item_id, position, marks, question_type, difficulty, topic_id, optional_group, group_attempt_count, snapshot)
select
  '76000000-0000-4000-8000-000000000003', '74000000-0000-4000-8000-000000000001', '75000000-0000-4000-8000-000000000001', i.id, 2, 2, i.question_type, i.difficulty, i.topic_id, null, null, i.snapshot
  from public.exam_question_bank_items i where i.id = '73000000-0000-4000-8000-000000000003';
insert into public.exam_questions
  (id, exam_id, section_id, bank_item_id, position, marks, question_type, difficulty, topic_id, optional_group, group_attempt_count, snapshot)
select
  '76000000-0000-4000-8000-000000000004', '74000000-0000-4000-8000-000000000001', '75000000-0000-4000-8000-000000000001', i.id, 3, 2, i.question_type, i.difficulty, i.topic_id, null, null, i.snapshot
  from public.exam_question_bank_items i where i.id = '73000000-0000-4000-8000-000000000004';
insert into public.exam_questions
  (id, exam_id, section_id, bank_item_id, position, marks, question_type, difficulty, topic_id, optional_group, group_attempt_count, snapshot)
select
  '76000000-0000-4000-8000-000000000005', '74000000-0000-4000-8000-000000000001', '75000000-0000-4000-8000-000000000001', i.id, 4, 2, i.question_type, i.difficulty, i.topic_id, null, null, i.snapshot
  from public.exam_question_bank_items i where i.id = '73000000-0000-4000-8000-000000000005';
insert into public.exam_questions
  (id, exam_id, section_id, bank_item_id, position, marks, question_type, difficulty, topic_id, optional_group, group_attempt_count, snapshot)
select
  '76000000-0000-4000-8000-000000000006', '74000000-0000-4000-8000-000000000001', '75000000-0000-4000-8000-000000000001', i.id, 5, 2, i.question_type, i.difficulty, i.topic_id, null, null, i.snapshot
  from public.exam_question_bank_items i where i.id = '73000000-0000-4000-8000-000000000007';
insert into public.exam_questions
  (id, exam_id, section_id, bank_item_id, position, marks, question_type, difficulty, topic_id, optional_group, group_attempt_count, snapshot)
select
  '76000000-0000-4000-8000-000000000007', '74000000-0000-4000-8000-000000000001', '75000000-0000-4000-8000-000000000002', i.id, 0, 4, i.question_type, i.difficulty, i.topic_id, 'B-choice', 1,
  jsonb_set(i.snapshot, '{marks}', '4'::jsonb)
  from public.exam_question_bank_items i where i.id = '73000000-0000-4000-8000-000000000006';
insert into public.exam_questions
  (id, exam_id, section_id, bank_item_id, position, marks, question_type, difficulty, topic_id, optional_group, group_attempt_count, snapshot)
select
  '76000000-0000-4000-8000-000000000008', '74000000-0000-4000-8000-000000000001', '75000000-0000-4000-8000-000000000002', i.id, 1, 4, i.question_type, i.difficulty, i.topic_id, 'B-choice', 1, i.snapshot
  from public.exam_question_bank_items i where i.id = '73000000-0000-4000-8000-000000000008';
