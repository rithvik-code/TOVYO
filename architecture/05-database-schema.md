# 5. Database architecture

## 5.1 Principles

1. **One Postgres database.** Learning state, evidence, content, quotas and entitlements live together, so a single transaction can keep them consistent.
2. **Evidence is append-only.** `evidence_events` is never updated or deleted by application code. Mastery is a rebuildable projection.
3. **The database is the last security boundary.** RLS on every tenant table, not only checks in code.
4. **IDs are UUIDv7.** Time-ordered, index-friendly, safe to expose.
5. **Money is integer minor units.** No floats, anywhere.
6. **Time is `timestamptz`.** User time zones store separately. Dates displayed in the user's zone.
7. **Content is data, not code.** A new exam is rows, not a deploy.
8. **Soft delete on content, hard delete on request.** Deletion is a pipeline, not a `delete` statement.

## 5.2 Extensions and helpers

```sql
create extension if not exists pgcrypto;      -- hashing, random
create extension if not exists vector;        -- pgvector 0.8
create extension if not exists pg_trgm;       -- fuzzy text search
create extension if not exists citext;        -- case-insensitive email
create extension if not exists pg_stat_statements;

-- schema for helper functions, not exposed by the API
create schema if not exists app;

-- time-ordered ids
create or replace function public.uuid_generate_v7() returns uuid
language sql volatile as $$
  select encode(
    set_bit(set_bit(overlay(uuid_send(gen_random_uuid())
      placing substring(int8send((extract(epoch from clock_timestamp())*1000)::bigint) from 3)
      from 1 for 6), 52, 1), 53, 1), 'hex')::uuid
$$;
```

Access helpers, used inside policies:

```sql
create or replace function app.uid() returns uuid
language sql stable as $$ select nullif(current_setting('request.jwt.claims', true)::jsonb->>'sub','')::uuid $$;

create or replace function app.has_role(r text) returns boolean
language sql stable as $$ select coalesce((current_setting('request.jwt.claims', true)::jsonb->'app_metadata'->>'role') = r, false) $$;

create or replace function app.plan() returns text
language sql stable as $$ select coalesce(current_setting('request.jwt.claims', true)::jsonb->'app_metadata'->>'plan','free') $$;

create or replace function app.is_staff() returns boolean
language sql stable as $$ select app.has_role('admin') or app.has_role('support') $$;
```

## 5.3 ER diagram — identity, content and catalog

```mermaid
erDiagram
    PROFILES ||--o{ COURSES : owns
    PROFILES ||--o{ USER_PREFERENCES : has
    PROFILES ||--o{ USER_ROLES : has
    PROFILES ||--o{ CONSENTS : grants
    PROFILES ||--o| GUARDIAN_LINKS : guardian

    SUBJECTS ||--o{ CURRICULA : contains
    CURRICULA ||--o{ SYLLABUS_VERSIONS : versions
    SYLLABUS_VERSIONS ||--o{ TOPICS : defines
    TOPICS ||--o{ TOPIC_PREREQUISITES : requires
    TOPICS ||--o{ LEARNING_OBJECTIVES : states
    CURRICULA ||--o{ EXAM_PAPERS : has
    EXAM_PAPERS ||--o{ EXAM_PAPER_QUESTIONS : contains

    COURSES ||--o{ MODULES : has
    MODULES ||--o{ LESSONS : has
    LESSONS ||--o{ LESSON_BLOCKS : has
    COURSES ||--o{ COURSE_ENROLLMENTS : enrolls
    COURSES ||--o{ DOCUMENTS : uses
    DOCUMENTS ||--o{ DOCUMENT_VERSIONS : versions
    DOCUMENT_VERSIONS ||--o{ DOCUMENT_PAGES : pages
    DOCUMENT_VERSIONS ||--o{ DOCUMENT_CHUNKS : chunks
    DOCUMENT_CHUNKS ||--o{ CHUNK_EMBEDDINGS : embedded
    DOCUMENT_VERSIONS ||--o{ DOCUMENT_ASSETS : assets
```

## 5.4 ER diagram — learning, assessment and personalization

```mermaid
erDiagram
    GOALS ||--o{ PLANS : drives
    PLANS ||--o{ PLAN_SESSIONS : schedules
    PLAN_SESSIONS ||--o{ ATTEMPTS : contains
    PRACTICE_SETS ||--o{ PRACTICE_SET_ITEMS : contains
    QUESTIONS ||--o{ PRACTICE_SET_ITEMS : used_in
    QUESTIONS ||--o{ QUESTION_VERSIONS : versions
    QUESTION_VERSIONS ||--o{ QUESTION_OPTIONS : has
    QUESTION_VERSIONS ||--o{ RUBRICS : graded_by
    RUBRICS ||--o{ RUBRIC_CRITERIA : criteria
    ATTEMPTS ||--o{ RESPONSES : records
    RESPONSES ||--o{ MARKS : graded_as
    RESPONSES ||--o{ EVIDENCE_EVENTS : produces
    EVIDENCE_EVENTS ||--o{ TOPIC_MASTERY : updates
    TOPIC_MASTERY ||--o{ REVISION_ITEMS : schedules
    CONVERSATIONS ||--o{ MESSAGES : contains
    MESSAGES ||--o{ MESSAGE_CITATIONS : cites
    TOPIC_MASTERY ||--o{ RECOMMENDATIONS : informs
```

## 5.5 ER diagram — AI operations and billing

```mermaid
erDiagram
    AI_USAGE_EVENTS }o--|| PROFILES : attributed
    PROMPT_TEMPLATES ||--o{ PROMPT_VERSIONS : versions
    MODEL_REGISTRY ||--o{ AI_USAGE_EVENTS : billed_by
    PLANS ||--o{ PLAN_ENTITLEMENTS : grants
    PROFILES ||--o| SUBSCRIPTIONS : holds
    SUBSCRIPTIONS ||--o{ SUBSCRIPTION_EVENTS : logs
    SUBSCRIPTIONS ||--o{ PAYMENTS : pays
    PAYMENTS ||--o{ INVOICES : invoiced_as
    PROFILES ||--o{ USAGE_COUNTERS : consumes
    PROFILES ||--o{ CREDIT_LEDGER : credited
    PROFILES ||--o{ AUDIT_LOG : acted
```

## 5.6 Core table specifications

Notation: `pk` primary key, `fk` foreign key, `uq` unique. All tables carry `created_at timestamptz default now()` and most carry `updated_at`.

### Identity

```sql
-- Mirrors auth.users. Created by trigger on signup.
create table profiles (
  id uuid pk references auth.users(id) on delete cascade,
  display_name text,
  locale text not null default 'en',
  timezone text not null default 'UTC',
  country_code char(2),
  age_band text not null default 'adult'
    check (age_band in ('adult','teen','child')),
  onboarding_state jsonb not null default '{}'::jsonb,
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index profiles_deleted_idx on profiles (deleted_at) where deleted_at is not null;

create table user_preferences (
  user_id uuid pk references profiles(id) on delete cascade,
  explanation_level text not null default 'standard'
    check (explanation_level in ('simpler','standard','formal')),
  tutor_verbosity text not null default 'normal',
  accessibility jsonb not null default '{}'::jsonb,  -- large text, reduced motion, dyslexia font
  notification jsonb not null default '{"weekly_report":true}'::jsonb,
  updated_at timestamptz not null default now()
);

create table user_roles (
  id uuid pk default uuid_generate_v7(),
  user_id uuid fk references profiles(id) on delete cascade,
  role text not null check (role in ('learner','teacher','guardian','support','admin','system')),
  org_id uuid fk references organizations(id),   -- null for consumer
  granted_by uuid fk references profiles(id),
  granted_at timestamptz not null default now(),
  revoked_at timestamptz,
  unique (user_id, role, coalesce(org_id, '00000000-0000-0000-0000-000000000000'))
);

create table consents (
  id uuid pk default uuid_generate_v7(),
  user_id uuid fk references profiles(id) on delete cascade,
  kind text not null,            -- terms, privacy, ai_processing, outcome_report, marketing
  version text not null,
  granted boolean not null,
  granted_at timestamptz not null default now(),
  ip_hash text,
  unique (user_id, kind, version)
);

-- Reserved for V1.5. Unused at MVP, present so the schema does not need reshaping.
create table guardian_links (
  id uuid pk default uuid_generate_v7(),
  guardian_user_id uuid fk references profiles(id) on delete cascade,
  child_user_id uuid fk references profiles(id) on delete cascade,
  status text not null default 'pending'
    check (status in ('pending','active','revoked')),
  consent_method text,
  created_at timestamptz not null default now(),
  unique (guardian_user_id, child_user_id)
);

-- Reserved for V2 institutions.
create table organizations (
  id uuid pk default uuid_generate_v7(),
  name text not null,
  kind text not null check (kind in ('university','school','company','other')),
  country_code char(2),
  sso_config jsonb,
  created_at timestamptz not null default now()
);
```

### Catalog

```sql
create table subjects (
  id uuid pk default uuid_generate_v7(),
  slug text not null unique,              -- mathematics, physics, cs
  name text not null,
  family text not null
    check (family in ('math','physical_science','engineering','life_science',
                      'language','code','humanities','professional','arts')),
  representation jsonb not null default '{}'::jsonb,  -- see §7.4
  created_at timestamptz not null default now()
);

create table curricula (
  id uuid pk default uuid_generate_v7(),
  subject_id uuid fk references subjects(id),
  country_code char(2) not null,
  board text,                              -- university name, exam board, vendor
  code text not null,                      -- stable local code
  title text not null,
  level text not null check (level in ('school','undergraduate','postgraduate',
                                       'professional','vocational','open')),
  language text not null default 'en',
  metadata jsonb not null default '{}'::jsonb,
  unique (code, language)
);

create table syllabus_versions (
  id uuid pk default uuid_generate_v7(),
  curriculum_id uuid fk references curricula(id) on delete cascade,
  year int not null,
  version_label text,
  source_document_id uuid fk references documents(id),   -- provenance
  is_current boolean not null default true,
  published_at timestamptz,
  unique (curriculum_id, year, version_label)
);
create unique index syllabus_one_current on syllabus_versions (curriculum_id)
  where is_current;

create table topics (
  id uuid pk default uuid_generate_v7(),
  curriculum_id uuid fk references curricula(id) on delete cascade,
  parent_topic_id uuid fk references topics(id) on delete cascade,   -- subtopics
  slug text not null,
  title text not null,
  locale text not null default 'en',
  cognitive_level text,                   -- recall, apply, analyse
  exam_weight numeric(5,2),               -- percent of marks, from past-paper analysis
  estimated_minutes int,
  metadata jsonb not null default '{}'::jsonb,
  unique (curriculum_id, slug, locale)
);
create index topics_curriculum_idx on topics (curriculum_id);
create index topics_parent_idx on topics (parent_topic_id);

create table topic_prerequisites (
  topic_id uuid fk references topics(id) on delete cascade,
  requires_topic_id uuid fk references topics(id) on delete cascade,
  strength numeric(3,2) not null default 1.0 check (strength between 0 and 1),
  pk (topic_id, requires_topic_id),
  check (topic_id <> requires_topic_id)
);
-- A cycle check runs in a trigger; a cyclic prerequisite graph breaks planning.

create table learning_objectives (
  id uuid pk default uuid_generate_v7(),
  topic_id uuid fk references topics(id) on delete cascade,
  statement text not null,
  locale text not null default 'en',
  bloom_level text,
  is_assessable boolean not null default true
);

create table exam_papers (
  id uuid pk default uuid_generate_v7(),
  curriculum_id uuid fk references curricula(id) on delete cascade,
  year int,
  session text,                           -- e.g. 'may', 'nov'
  paper_code text,
  total_marks int,
  duration_minutes int,
  document_version_id uuid fk references document_versions(id),
  rights_status text not null default 'user_uploaded'
    check (rights_status in ('public','licensed','user_uploaded','restricted')),
  created_at timestamptz not null default now()
);

create table exam_paper_questions (
  id uuid pk default uuid_generate_v7(),
  exam_paper_id uuid fk references exam_papers(id) on delete cascade,
  question_number text not null,
  marks int,
  topic_id uuid fk references topics(id),
  question_version_id uuid fk references question_versions(id),
  page_ref int,
  unique (exam_paper_id, question_number)
);
```

### Courses and content

```sql
create table courses (
  id uuid pk default uuid_generate_v7(),
  owner_user_id uuid fk references profiles(id) on delete cascade,  -- null = system course
  org_id uuid fk references organizations(id),
  curriculum_id uuid fk references curricula(id),
  title text not null,
  goal_type text not null
    check (goal_type in ('credential','capability','comprehension','curiosity')),
  visibility text not null default 'private'
    check (visibility in ('private','shared_link','system')),
  locale text not null default 'en',
  status text not null default 'draft'
    check (status in ('draft','generating','ready','failed','archived')),
  topic_map_version int not null default 1,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  deleted_at timestamptz
);
create index courses_owner_idx on courses (owner_user_id) where deleted_at is null;
create index courses_curriculum_idx on courses (curriculum_id);

create table course_enrollments (
  id uuid pk default uuid_generate_v7(),
  course_id uuid fk references courses(id) on delete cascade,
  user_id uuid fk references profiles(id) on delete cascade,
  role text not null default 'learner' check (role in ('learner','teacher','observer')),
  enrolled_at timestamptz not null default now(),
  unique (course_id, user_id)
);
create index enrollments_user_idx on course_enrollments (user_id);

create table modules (
  id uuid pk default uuid_generate_v7(),
  course_id uuid fk references courses(id) on delete cascade,
  position int not null,
  title text not null,
  summary text,
  unique (course_id, position)
);

create table lessons (
  id uuid pk default uuid_generate_v7(),
  course_id uuid fk references courses(id) on delete cascade,
  module_id uuid fk references modules(id) on delete cascade,
  topic_id uuid fk references topics(id),
  position int not null,
  title text not null,
  status text not null default 'generated'
    check (status in ('draft','generated','published','stale','archived')),
  generation_meta jsonb not null default '{}'::jsonb,  -- model, prompt_version, sources
  version int not null default 1,
  unique (course_id, module_id, position)
);
create index lessons_topic_idx on lessons (topic_id);

create table lesson_blocks (
  id uuid pk default uuid_generate_v7(),
  lesson_id uuid fk references lessons(id) on delete cascade,
  position int not null,
  kind text not null
    check (kind in ('explanation','worked_example','check_question','figure',
                    'summary','callout','practice_link')),
  content jsonb not null,
  source_refs jsonb not null default '[]'::jsonb,
  verification_level text not null default 'L2'
    check (verification_level in ('L1','L2','L3','L4')),
  edited_by_user_id uuid fk references profiles(id),
  unique (lesson_id, position)
);
```

### Documents, pages, chunks, assets

```sql
create table documents (
  id uuid pk default uuid_generate_v7(),
  owner_user_id uuid fk references profiles(id) on delete cascade,
  course_id uuid fk references courses(id) on delete set null,
  original_filename text not null,
  byte_size bigint not null check (byte_size > 0),
  mime text not null,
  sha256 text not null,
  storage_path text not null,
  kind text not null default 'unknown'
    check (kind in ('syllabus','past_paper','textbook','notes','paper','unknown')),
  language text,
  page_count int,
  status text not null default 'pending'
    check (status in ('pending','uploaded','scanning','extracting','chunking',
                      'embedding','ready','failed','quarantined')),
  failure_reason text,
  rights_status text not null default 'user_uploaded'
    check (rights_status in ('public','licensed','user_uploaded','restricted')),
  takedown_state text not null default 'none'
    check (takedown_state in ('none','requested','removed')),
  has_ocr boolean not null default false,
  created_at timestamptz not null default now(),
  deleted_at timestamptz,
  unique (owner_user_id, sha256)      -- duplicate detection per owner
);
create index documents_course_idx on documents (course_id) where deleted_at is null;
create index documents_status_idx on documents (status);
create index documents_name_trgm on documents using gin (original_filename gin_trgm_ops);

create table document_versions (
  id uuid pk default uuid_generate_v7(),
  document_id uuid fk references documents(id) on delete cascade,
  version int not null,
  storage_path text not null,
  sha256 text not null,
  extracted_text_path text,
  created_at timestamptz not null default now(),
  unique (document_id, version)
);

create table document_pages (
  id uuid pk default uuid_generate_v7(),
  document_version_id uuid fk references document_versions(id) on delete cascade,
  page_number int not null,
  text text,
  char_count int,
  layout jsonb,             -- headings, columns, tables detected
  ocr_confidence numeric(4,3),
  unique (document_version_id, page_number)
);

create table document_chunks (
  id uuid pk default uuid_generate_v7(),
  document_version_id uuid fk references document_versions(id) on delete cascade,
  course_id uuid fk references courses(id) on delete cascade,
  owner_user_id uuid fk references profiles(id) on delete cascade,   -- denormalised for RLS speed
  page_start int not null,
  page_end int not null,
  chunk_index int not null,
  kind text not null default 'text'
    check (kind in ('text','table','formula','figure_caption','heading')),
  text text not null,
  token_count int not null,
  tsv tsvector generated always as (to_tsvector('simple', text)) stored,
  metadata jsonb not null default '{}'::jsonb,
  unique (document_version_id, chunk_index)
);
create index chunks_course_idx on document_chunks (course_id);
create index chunks_owner_idx on document_chunks (owner_user_id);
create index chunks_tsv_idx on document_chunks using gin (tsv);

create table chunk_embeddings (
  chunk_id uuid pk fk references document_chunks(id) on delete cascade,
  model text not null,                 -- e.g. text-embedding-3-small
  dim smallint not null,               -- 1536
  embedding vector(1536) not null,
  created_at timestamptz not null default now()
);
create index chunk_embeddings_hnsw on chunk_embeddings
  using hnsw (embedding vector_cosine_ops) with (m = 16, ef_construction = 64);
-- Set hnsw.ef_search and hnsw.iterative_scan per session in the retriever.

create table document_assets (
  id uuid pk default uuid_generate_v7(),
  document_version_id uuid fk references document_versions(id) on delete cascade,
  page_number int not null,
  kind text not null check (kind in ('figure','table','formula','diagram')),
  storage_path text,
  caption text,
  alt_text text,               -- accessibility requirement, generated then reviewed
  bbox jsonb,
  metadata jsonb not null default '{}'::jsonb
);
```

### Tutor

```sql
create table conversations (
  id uuid pk default uuid_generate_v7(),
  user_id uuid fk references profiles(id) on delete cascade,
  course_id uuid fk references courses(id) on delete cascade,
  lesson_id uuid fk references lessons(id) on delete set null,
  mode text not null default 'tutor'
    check (mode in ('tutor','ask_documents','revision','exam_day')),
  title text,
  last_message_at timestamptz,
  created_at timestamptz not null default now()
);
create index conversations_user_idx on conversations (user_id, last_message_at desc);

create table messages (
  id uuid pk default uuid_generate_v7(),
  conversation_id uuid fk references conversations(id) on delete cascade,
  role text not null check (role in ('user','assistant','system_tool')),
  content text not null,
  token_count int,
  model text,
  prompt_version_id uuid fk references prompt_versions(id),
  safety_state text not null default 'ok'
    check (safety_state in ('ok','flagged','refused','redacted','unverified')),
  latency_ms int,
  created_at timestamptz not null default now()
);
create index messages_conversation_idx on messages (conversation_id, created_at);

create table message_citations (
  id uuid pk default uuid_generate_v7(),
  message_id uuid fk references messages(id) on delete cascade,
  chunk_id uuid fk references document_chunks(id) on delete set null,
  document_id uuid fk references documents(id) on delete set null,
  page_number int,
  quote text,
  claim_index int,             -- which sentence of the answer this supports
  verified boolean not null default false
);

create table message_feedback (
  id uuid pk default uuid_generate_v7(),
  message_id uuid fk references messages(id) on delete cascade,
  user_id uuid fk references profiles(id) on delete cascade,
  rating text check (rating in ('helpful','unhelpful','wrong','unsafe')),
  note text,
  created_at timestamptz not null default now(),
  unique (message_id, user_id)
);
```

### Assessment

```sql
create table questions (
  id uuid pk default uuid_generate_v7(),
  curriculum_id uuid fk references curricula(id),
  subject_id uuid fk references subjects(id),
  current_version_id uuid fk references question_versions(id),
  difficulty numeric(3,2) not null default 0.5 check (difficulty between 0 and 1),
  format text not null
    check (format in ('mcq','multi_select','numeric','short_answer',
                      'ordering','matching','symbolic','fill_blank')),
  status text not null default 'draft'
    check (status in ('draft','verified','rejected','retired')),
  source text not null default 'generated'
    check (source in ('generated','past_paper','curated')),
  created_at timestamptz not null default now()
);
create index questions_curriculum_idx on questions (curriculum_id, status);

create table question_versions (
  id uuid pk default uuid_generate_v7(),
  question_id uuid fk references questions(id) on delete cascade,
  version int not null,
  stem text not null,
  answer_key jsonb not null,          -- {value: ...} or {options: [...]}, format-specific
  explanation text,
  tolerance numeric,                   -- numeric answers
  units text,
  verification jsonb not null default '{}'::jsonb,  -- checker results
  verification_level text not null default 'L2'
    check (verification_level in ('L1','L2','L3','L4')),
  prompt_version_id uuid fk references prompt_versions(id),
  unique (question_id, version)
);

create table question_options (
  id uuid pk default uuid_generate_v7(),
  question_version_id uuid fk references question_versions(id) on delete cascade,
  position int not null,
  label text not null,
  is_correct boolean not null default false,
  misconception_tag text,
  unique (question_version_id, position)
);

create table question_topics (
  question_id uuid fk references questions(id) on delete cascade,
  topic_id uuid fk references topics(id) on delete cascade,
  weight numeric(3,2) not null default 1.0,
  pk (question_id, topic_id)
);

create table rubrics (
  id uuid pk default uuid_generate_v7(),
  question_version_id uuid fk references question_versions(id) on delete cascade,
  total_marks int not null,
  kind text not null default 'criteria' check (kind in ('criteria','exact','numeric'))
);

create table rubric_criteria (
  id uuid pk default uuid_generate_v7(),
  rubric_id uuid fk references rubrics(id) on delete cascade,
  position int not null,
  description text not null,
  marks int not null,
  unique (rubric_id, position)
);

create table practice_sets (
  id uuid pk default uuid_generate_v7(),
  course_id uuid fk references courses(id) on delete cascade,
  topic_id uuid fk references topics(id),
  kind text not null
    check (kind in ('drill','mixed','revision','mock','diagnostic')),
  target_count int not null default 10,
  status text not null default 'ready'
    check (status in ('draft','generating','ready','failed')),
  created_at timestamptz not null default now()
);

create table practice_set_items (
  id uuid pk default uuid_generate_v7(),
  practice_set_id uuid fk references practice_sets(id) on delete cascade,
  question_id uuid fk references questions(id),
  question_version_id uuid fk references question_versions(id) not null,
  position int not null,
  unique (practice_set_id, position)
);

create table attempts (
  id uuid pk default uuid_generate_v7(),
  user_id uuid fk references profiles(id) on delete cascade,
  practice_set_id uuid fk references practice_sets(id) on delete set null,
  plan_session_id uuid fk references plan_sessions(id) on delete set null,
  course_id uuid fk references courses(id) on delete cascade,
  kind text not null check (kind in ('diagnostic','practice','revision','mock','milestone')),
  started_at timestamptz not null default now(),
  submitted_at timestamptz,
  score numeric(5,2),
  max_score numeric(5,2),
  duration_seconds int,
  state text not null default 'open' check (state in ('open','submitted','abandoned','voided'))
);
create index attempts_user_idx on attempts (user_id, created_at desc);

create table responses (
  id uuid pk default uuid_generate_v7(),
  attempt_id uuid fk references attempts(id) on delete cascade,
  question_version_id uuid fk references question_versions(id) not null,
  answer jsonb not null,
  is_correct boolean,
  score numeric(5,2),
  marking_method text
    check (marking_method in ('exact','numeric','symbolic','rubric_ai','rubric_human','self')),
  confidence numeric(3,2),
  time_spent_ms int,
  hints_used int not null default 0,
  dispute_state text not null default 'none'
    check (dispute_state in ('none','open','upheld','overturned')),
  created_at timestamptz not null default now(),
  unique (attempt_id, question_version_id)
);
create index responses_question_idx on responses (question_version_id);

create table marks (
  id uuid pk default uuid_generate_v7(),
  response_id uuid fk references responses(id) on delete cascade,
  criterion_id uuid fk references rubric_criteria(id),
  awarded numeric(4,2) not null,
  evidence_quote text,
  reviewer text not null default 'ai' check (reviewer in ('ai','human'))
);
```

### Personalization

```sql
create table goals (
  id uuid pk default uuid_generate_v7(),
  user_id uuid fk references profiles(id) on delete cascade,
  course_id uuid fk references courses(id) on delete cascade,
  statement text not null,
  goal_type text not null
    check (goal_type in ('credential','capability','comprehension','curiosity')),
  target_date date,
  success_definition text,
  minutes_per_day int not null default 30,
  days_per_week int not null default 5,
  timezone text not null default 'UTC',
  state text not null default 'active'
    check (state in ('active','achieved','paused','abandoned')),
  created_at timestamptz not null default now()
);
create index goals_user_idx on goals (user_id, state);

create table plans (
  id uuid pk default uuid_generate_v7(),
  goal_id uuid fk references goals(id) on delete cascade,
  version int not null,
  algorithm_version text not null,
  horizon_start date not null,
  horizon_end date not null,
  total_sessions int not null,
  total_minutes int not null,
  shortfall_minutes int not null default 0,
  risk_note text,
  inputs jsonb not null,          -- what the compiler saw, for explainability
  is_current boolean not null default true,
  created_at timestamptz not null default now(),
  unique (goal_id, version)
);
create unique index plans_one_current on plans (goal_id) where is_current;

create table plan_sessions (
  id uuid pk default uuid_generate_v7(),
  plan_id uuid fk references plans(id) on delete cascade,
  sequence int not null,
  scheduled_date date not null,
  kind text not null
    check (kind in ('teach','practice','revision','mock','exam_day','buffer')),
  topic_id uuid fk references topics(id),
  lesson_id uuid fk references lessons(id),
  target_minutes int not null,
  state text not null default 'planned'
    check (state in ('planned','in_progress','done','skipped','moved')),
  completed_at timestamptz,
  unique (plan_id, sequence)
);
create index plan_sessions_date_idx on plan_sessions (scheduled_date) where state = 'planned';

-- Append-only. No updates, no deletes. This is the record of truth.
create table evidence_events (
  id uuid pk default uuid_generate_v7(),
  user_id uuid fk references profiles(id) on delete cascade,
  course_id uuid fk references courses(id) on delete cascade,
  topic_id uuid fk references topics(id) on delete cascade,
  source text not null
    check (source in ('practice','diagnostic','revision','mock','oral','self_report')),
  source_id uuid,                    -- response id, attempt id
  outcome text not null
    check (outcome in ('correct','partial','incorrect','skipped','hint_assisted')),
  difficulty numeric(3,2) not null,
  hints_used int not null default 0,
  weight numeric(3,2) not null default 1.0,
  occurred_at timestamptz not null default now(),
  ingested_at timestamptz not null default now(),
  meta jsonb not null default '{}'::jsonb
);
create index evidence_user_topic_time_idx
  on evidence_events (user_id, topic_id, occurred_at desc);
create index evidence_course_idx on evidence_events (course_id);

-- Derived projection. Rebuildable from evidence_events.
create table topic_mastery (
  user_id uuid fk references profiles(id) on delete cascade,
  topic_id uuid fk references topics(id) on delete cascade,
  state text not null default 'unknown'
    check (state in ('unknown','introduced','practising','proven','retained','fragile')),
  confidence numeric(3,2) not null default 0,
  evidence_count int not null default 0,
  consecutive_correct int not null default 0,
  last_evidence_at timestamptz,
  last_correct_at timestamptz,
  decayed_at timestamptz,
  algorithm_version text not null,
  misconception_tags text[] not null default '{}',
  pk (user_id, topic_id)
);
create index mastery_weak_idx on topic_mastery (user_id, confidence)
  where state in ('introduced','practising','fragile');

create table mastery_snapshots (
  id uuid pk default uuid_generate_v7(),
  user_id uuid fk references profiles(id) on delete cascade,
  course_id uuid fk references courses(id) on delete cascade,
  taken_on date not null,
  proven_count int not null,
  weak_count int not null,
  coverage jsonb not null,
  unique (user_id, course_id, taken_on)
);

create table revision_items (
  id uuid pk default uuid_generate_v7(),
  user_id uuid fk references profiles(id) on delete cascade,
  topic_id uuid fk references topics(id) on delete cascade,
  question_id uuid fk references questions(id) on delete set null,
  due_on date not null,
  interval_days int not null,
  repetition int not null default 1,
  ease numeric(3,2) not null default 2.5,
  state text not null default 'due'
    check (state in ('scheduled','due','done','lapsed','suspended')),
  updated_at timestamptz not null default now(),
  unique (user_id, topic_id, due_on)
);
create index revision_due_idx on revision_items (user_id, due_on) where state in ('scheduled','due');

create table recommendations (
  id uuid pk default uuid_generate_v7(),
  user_id uuid fk references profiles(id) on delete cascade,
  course_id uuid fk references courses(id) on delete cascade,
  kind text not null check (kind in ('next_topic','revise','drill','rest','next_course')),
  target_id uuid,
  reason text not null,
  score numeric(4,3),
  shown_at timestamptz,
  acted_at timestamptz,
  created_at timestamptz not null default now()
);

create table outcome_reports (
  id uuid pk default uuid_generate_v7(),
  user_id uuid fk references profiles(id) on delete cascade,
  course_id uuid fk references courses(id) on delete cascade,
  reported_outcome text check (reported_outcome in ('pass','fail','not_taken','unknown')),
  score numeric(6,2),
  predicted_score numeric(6,2),
  reported_at timestamptz not null default now(),
  consent_id uuid fk references consents(id)
);
```

### AI operations

```sql
create table prompt_templates (
  id uuid pk default uuid_generate_v7(),
  key text not null unique,            -- tutor.socratic, forge.plan, forge.items
  description text,
  created_at timestamptz not null default now()
);

create table prompt_versions (
  id uuid pk default uuid_generate_v7(),
  template_id uuid fk references prompt_templates(id) on delete cascade,
  version int not null,
  body text not null,
  variables jsonb not null default '[]'::jsonb,
  model_hint text,
  eval_score numeric(4,3),
  is_active boolean not null default false,
  created_by uuid fk references profiles(id),
  created_at timestamptz not null default now(),
  unique (template_id, version)
);
create unique index prompt_one_active on prompt_versions (template_id) where is_active;

create table model_registry (
  id text pk,                     -- deepseek-flash, deepseek-v4-pro, embedding-small
  provider text not null,
  kind text not null check (kind in ('chat','reasoning','embedding','vision','tts','stt')),
  input_price_micros_per_mtok int not null,
  cached_input_price_micros_per_mtok int,
  output_price_micros_per_mtok int not null,
  context_tokens int,
  is_enabled boolean not null default true,
  updated_at timestamptz not null default now()
);

create table ai_usage_events (
  id uuid pk default uuid_generate_v7(),
  user_id uuid fk references profiles(id) on delete set null,
  course_id uuid fk references courses(id) on delete set null,
  feature text not null,           -- tutor, forge.plan, forge.items, marking, report
  model_id text fk references model_registry(id),
  provider text not null,
  input_tokens int not null default 0,
  cached_tokens int not null default 0,
  output_tokens int not null default 0,
  cost_micros int not null default 0,      -- integer micro-dollars
  latency_ms int,
  status text not null check (status in ('ok','fallback','error','timeout','rejected')),
  request_id text,
  created_at timestamptz not null default now()
);
create index usage_user_time_idx on ai_usage_events (user_id, created_at desc);
create index usage_feature_time_idx on ai_usage_events (feature, created_at desc);
create index usage_cost_day_idx on ai_usage_events (created_at, cost_micros);
```

### Billing

```sql
create table plans (
  id text pk,                         -- free, student, pro, family
  name text not null,
  interval text not null check (interval in ('none','month','year')),
  price_minor int not null default 0,
  currency char(3) not null default 'USD',
  region text not null default 'global',
  is_active boolean not null default true
);

create table plan_entitlements (
  plan_id text fk references plans(id) on delete cascade,
  key text not null,                  -- courses.max, tutor.replies, ingest.pages, voice.enabled
  value jsonb not null,
  pk (plan_id, key)
);

create table subscriptions (
  id uuid pk default uuid_generate_v7(),
  user_id uuid fk references profiles(id) on delete cascade,
  plan_id text fk references plans(id),
  provider text not null check (provider in ('stripe','razorpay','manual')),
  provider_subscription_id text,
  status text not null
    check (status in ('trialing','active','past_due','canceled','paused','incomplete')),
  current_period_start timestamptz,
  current_period_end timestamptz,
  cancel_at_period_end boolean not null default false,
  trial_ends_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (provider, provider_subscription_id)
);
create index subs_user_idx on subscriptions (user_id, status);

create table subscription_events (
  id uuid pk default uuid_generate_v7(),
  subscription_id uuid fk references subscriptions(id) on delete cascade,
  event_type text not null,
  provider_event_id text unique,        -- idempotency
  payload jsonb not null,
  received_at timestamptz not null default now()
);

create table payments (
  id uuid pk default uuid_generate_v7(),
  user_id uuid fk references profiles(id) on delete set null,
  subscription_id uuid fk references subscriptions(id) on delete set null,
  provider text not null,
  provider_payment_id text,
  amount_minor int not null,
  currency char(3) not null,
  status text not null check (status in ('pending','succeeded','failed','refunded','partially_refunded')),
  failure_code text,
  paid_at timestamptz,
  created_at timestamptz not null default now(),
  unique (provider, provider_payment_id)
);

create table invoices (
  id uuid pk default uuid_generate_v7(),
  payment_id uuid fk references payments(id) on delete set null,
  user_id uuid fk references profiles(id) on delete set null,
  number text not null unique,
  period_start date, period_end date,
  amount_minor int not null,
  currency char(3) not null,
  tax_minor int not null default 0,
  storage_path text,
  issued_at timestamptz not null default now()
);

-- Atomic quota counters. One row per user, key, and bucket.
create table usage_counters (
  user_id uuid fk references profiles(id) on delete cascade,
  key text not null,                -- tutor.replies, ingest.pages, courses.created
  bucket text not null,             -- 2026-12, 2026-12-14
  used int not null default 0,
  limit_value int not null,
  reserved int not null default 0,
  updated_at timestamptz not null default now(),
  pk (user_id, key, bucket)
);

create table credit_ledger (
  id uuid pk default uuid_generate_v7(),
  user_id uuid fk references profiles(id) on delete cascade,
  delta int not null,
  reason text not null,
  reference_id uuid,
  expires_at timestamptz,
  created_at timestamptz not null default now()
);

create table promo_entitlements (
  id uuid pk default uuid_generate_v7(),
  user_id uuid fk references profiles(id) on delete cascade,
  key text not null,
  value jsonb not null,
  starts_at timestamptz not null default now(),
  ends_at timestamptz,
  granted_by uuid fk references profiles(id),
  reason text
);
```

### Operations

```sql
create table audit_log (
  id uuid pk default uuid_generate_v7(),
  actor_user_id uuid fk references profiles(id) on delete set null,
  actor_role text,
  action text not null,              -- user.plan_change, content.takedown, refund.issue
  target_type text,
  target_id text,
  before jsonb,
  after jsonb,
  ip_hash text,
  request_id text,
  created_at timestamptz not null default now()
);
create index audit_target_idx on audit_log (target_type, target_id);
create index audit_actor_idx on audit_log (actor_user_id, created_at desc);

create table notifications (
  id uuid pk default uuid_generate_v7(),
  user_id uuid fk references profiles(id) on delete cascade,
  kind text not null,
  payload jsonb not null,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create table email_log (
  id uuid pk default uuid_generate_v7(),
  user_id uuid fk references profiles(id) on delete set null,
  template text not null,
  provider_message_id text,
  status text not null check (status in ('queued','sent','delivered','bounced','complained')),
  sent_at timestamptz,
  created_at timestamptz not null default now()
);

create table feature_flags (
  key text pk,
  description text,
  enabled boolean not null default false,
  rollout_percent int not null default 0 check (rollout_percent between 0 and 100),
  updated_at timestamptz not null default now()
);
```

## 5.7 Tables summarised, not fully specified

| Table | Purpose | Key columns |
|---|---|---|
| `chunk_retrieval_cache` | Optional retrieval cache, TTL | `query_hash`, `course_id`, `chunk_ids`, `expires_at` |
| `lesson_sources` | Many-to-many lesson → chunk | `lesson_id`, `chunk_id` |
| `topic_translations` | Localised titles and objectives | `topic_id`, `locale`, `title` |
| `content_translations` | Long-form localisation for lessons | `entity_type`, `entity_id`, `locale`, `fields` |
| `syllabus_topic_map` | Maps a past-paper question to a syllabus point | `exam_paper_question_id`, `topic_id`, `confidence` |
| `paper_topic_stats` | Derived frequency and marks per topic per exam | `curriculum_id`, `topic_id`, `years`, `frequency`, `marks` |
| `document_jobs` | One row per ingest attempt | `document_id`, `stage`, `attempt`, `error` |
| `job_progress` | Learner-visible progress | `job_key`, `percent`, `stage`, `message` |
| `idempotency_keys` | Webhook and job dedupe | `key`, `scope`, `result`, `expires_at` |
| `tutor_refusals` | Integrity refusal log | `message_id`, `intent`, `policy_version` |
| `review_queue` | Human review for disputes and L2 items | `kind`, `ref_id`, `state`, `assignee` |
| `model_route_rules` | Config for task → model routing | `task`, `primary_model`, `fallback_model`, `max_cost_micros` |
| `ai_eval_runs` | Eval results per prompt version | `prompt_version_id`, `suite`, `passed`, `total` |
| `org_members` | V2 institutions | `org_id`, `user_id`, `role` |
| `course_shares` | Read-only share links | `course_id`, `token_hash`, `expires_at` |

Total: **58 tables** in the MVP schema, including 4 reserved for V1.5/V2.

## 5.8 Relationships that need a rule, not just a foreign key

| Relationship | Rule |
|---|---|
| `courses.owner_user_id` null | Means a system course. System courses are readable by everyone and writable by staff only |
| `documents.course_id` set null on course delete | Documents survive a course deletion until the user deletes them; this prevents accidental data loss |
| `chunks.owner_user_id` | Denormalised on purpose. It makes RLS a single-column check on the vector path, which is the hot path |
| `questions.current_version_id` ↔ `question_versions.question_id` | Circular by design. Both rows are inserted in one transaction; the pointer is updated only after the version exists |
| `attempts.practice_set_id` set null | A set may be deleted; the attempt and its evidence must remain |
| `evidence_events` | No `updated_at`, no delete policy for the app role. Only the erasure pipeline may delete |
| `topic_mastery` | Written only by the mastery service; guarded by a trigger that rejects writes from any other database role |
| `subscriptions` and `plans` | The profile's `plan` claim is a cache. The authoritative check reads `subscriptions` plus `promo_entitlements` |

## 5.9 Indexing strategy

| Pattern | Rule |
|---|---|
| Every foreign key | Indexed. Postgres does not do this for you |
| Tenant columns | Composite indexes leading with `user_id` or `course_id` |
| Partial indexes | For hot subsets: `where deleted_at is null`, `where state = 'planned'` |
| Soft-deleted rows | Excluded from primary indexes with partial predicates |
| Text search | `tsvector` generated column + GIN. Use `simple` config, not `english`, because material is multilingual |
| Fuzzy filename search | `pg_trgm` GIN |
| Vectors | HNSW with `m=16`, `ef_construction=64` at MVP; retune after measuring recall |
| JSONB | GIN only where queried by key; otherwise leave unindexed |
| Hypertable-style growth | `ai_usage_events` and `evidence_events` are the growth tables. Partition by month when either passes 20 million rows |
| Unused indexes | Reviewed monthly with `pg_stat_user_indexes`; an index with zero scans for 30 days is removed |

Query rules:
- No `select *` in application code.
- Every list endpoint is cursor-paginated, never offset-paginated past 1,000 rows.
- Any query over 50 ms in staging is explained with `EXPLAIN (ANALYZE, BUFFERS)`.

## 5.10 Row Level Security strategy

RLS is on for every table that holds learner data. The `anon` and `authenticated` roles get policies. The service role bypasses RLS and is used only by the worker and admin scripts.

**Pattern for a learner-owned row:**

```sql
alter table courses enable row level security;

create policy courses_select on courses for select to authenticated
  using (
    owner_user_id = app.uid()
    or visibility = 'system'
    or exists (select 1 from course_enrollments e
               where e.course_id = courses.id and e.user_id = app.uid())
  );

create policy courses_insert on courses for insert to authenticated
  with check (owner_user_id = app.uid());

create policy courses_update on courses for update to authenticated
  using (owner_user_id = app.uid())
  with check (owner_user_id = app.uid());

create policy courses_delete on courses for delete to authenticated
  using (owner_user_id = app.uid());
```

**Pattern for a child row (chunks):**

```sql
create policy chunks_select on document_chunks for select to authenticated
  using (owner_user_id = app.uid());

create policy chunks_staff_read on document_chunks for select to authenticated
  using (app.is_staff());
```

**Pattern for append-only evidence:**

```sql
create policy evidence_insert on evidence_events for insert to authenticated
  with check (user_id = app.uid());
create policy evidence_select on evidence_events for select to authenticated
  using (user_id = app.uid());
-- no update policy, no delete policy: app roles cannot modify history
```

**Pattern for projections:**

```sql
create policy mastery_select on topic_mastery for select to authenticated
  using (user_id = app.uid());
-- no insert/update/delete policy for authenticated: only the service role writes
```

Access matrix:

| Table group | Learner | Support | Admin | Service role |
|---|---|---|---|---|
| Own profile | read, update | read | read, update | full |
| Own courses and documents | full | read | read | full |
| System courses | read | read | full | full |
| Chunks and embeddings | read own | read | read | full |
| Evidence | insert + read own | read | read | full |
| Mastery projection | read own | read | read | full |
| Questions and rubrics | read published | read | full | full |
| Usage counters | read own | read | read | full |
| Subscriptions | read own | read | full | full |
| Audit log | none | read | read | insert |
| Prompt versions | none | none | full | full |

Testing: every table gets a pgTAP test asserting, for each role, which rows are visible. A new table without an RLS test fails CI. See [17](17-testing-strategy.md).

## 5.11 Migration strategy

1. **Forward only.** No down migrations in production. A mistake is fixed by a new migration.
2. **Expand, then contract.** Add column or table, deploy code that writes both, backfill in batches, then remove the old path in a later release.
3. **Never lock a big table.** No `alter table ... add column ... default <volatile>` on `evidence_events` or `ai_usage_events`. Add nullable, backfill, then set the default.
4. **Branch databases.** Every pull request gets a Supabase branch database, runs migrations and RLS tests, then is destroyed.
5. **Reviewed by two people** for anything that touches money, evidence, or RLS.
6. **Long backfills run in the worker**, in batches of 1,000 rows, with progress in `job_progress`.
7. **Migration names** are timestamped and descriptive: `20270115_add_plan_shortfall.sql`.
8. **Every migration records its purpose** in a header comment, plus a rollback note describing the forward fix if it fails.

## 5.12 Backup and recovery

| Item | Decision |
|---|---|
| Daily backups | Supabase Pro includes daily backups kept 7 days **[VERIFIED]** |
| Point-in-time recovery | Add-on, enable before the first paying user. Target RPO 5 minutes **[ESTIMATE, depends on plan]** |
| Storage backup | Nightly copy of the documents bucket to a second bucket or region |
| Restore drill | Quarterly. Restore into a staging project, run smoke tests, record the time |
| RTO / RPO | RTO 4 hours, RPO 15 minutes for MVP; tighten at V1 |
| Logical dumps | Weekly `pg_dump` of schema and reference data, stored off-provider |
| Secrets backup | Encrypted, in a password manager with two holders |
| Deleted user data | Restorable only from backups for 30 days, then gone from backups too |

## 5.13 Data retention

| Data | Retention | On account deletion |
|---|---|---|
| Profile and preferences | Until deletion | Deleted in 30 days, hard delete |
| Uploaded documents and chunks | Until user deletes | Deleted with account |
| Tutor messages | 12 months, then summarised or deleted **[ASSUMPTION: confirm with product]** | Deleted with account |
| Evidence events | Life of account | Deleted with account |
| Mastery projection | Life of account | Deleted with account |
| AI usage events | 24 months, aggregated after 90 days | User id set null, aggregate kept for cost accounting |
| Payments and invoices | 7 years (tax law, most jurisdictions) | Anonymised, amount kept |
| Audit log | 24 months | Actor id set null, action kept |
| Email log | 90 days | Deleted |
| Logs (Axiom) | 30 days | Automatic expiry |
| Backups | 7–30 days | Rolls off |

Erasure pipeline: request → confirm → soft delete with `deleted_at` → 30-day grace (user can recover) → hard delete job removes rows, objects, and vector rows → certificate of deletion recorded in `audit_log`.

## 5.14 Multi-country, multi-language, multi-timezone

| Concern | Design |
|---|---|
| Language of content | `locale` on topics, lessons, objectives; `content_translations` for long text |
| Language of interface | `profiles.locale`; message catalogs, one per locale |
| Language of explanation | Separate from material language; `user_preferences` and per-session override |
| Curriculum | `curricula.country_code`, `board`, `level`, `language`; many curricula per subject |
| Exam systems | Rows in `curricula` and `exam_papers`, no code changes |
| Currency | `payments.currency`, `plans.currency` and `plans.region` |
| Time zone | `profiles.timezone`; `goals.timezone`; all instants in UTC; plan dates computed in the user's zone |
| Week start | Derived from locale; used only in display |
| Right-to-left | Supported at the UI layer; content direction per locale |
| Legal region | `profiles.country_code` drives which terms and consent text are shown |

## 5.15 Known weaknesses of this schema

Stated so the team does not discover them later:

1. **`topic_mastery` is one row per user per topic.** At 100,000 users and 40 topics each, that is 4 million rows. Fine. At 1 million users it is 40 million. Partition by `user_id` hash or shard by course before that.
2. **`evidence_events` grows without bound.** It is the largest table. Monthly partitions and an archive of events older than two years into cold storage are planned, not implemented.
3. **RLS on the vector path costs query time.** Denormalising `owner_user_id` onto chunks avoids a join in the policy. It also means chunks must be updated if ownership ever changes, which it should not.
4. **The circular `current_version_id` reference** needs a deferred constraint or a two-step insert. Both are fine; a careless implementation will leave nulls.
5. **JSONB in `lesson_blocks.content` and `answer_key`** is flexible and unvalidated by the database. Validation lives in Zod, and a nightly job checks shapes against a schema.
6. **No row-level encryption of document text.** Encryption is at rest at the provider. Per-tenant encryption keys are a V2 project for institutional customers.
