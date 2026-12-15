-- TOVYO — Universal Learning Engine
-- Phase 06. Adds the subject taxonomy, curriculum architecture, course graph,
-- resources, enrollment and progress. Every table has RLS enabled and forced.
--
-- Run after 0001_init.sql.  supabase db push

-- ------------------------------------------------------------ role upgrade

-- Phase 05 allowed four roles. The learning engine adds two: `content_manager`
-- (curates subjects, curricula and public resources) and `educator` (may author
-- courses and submit them for review). Both are still ordinary learners.
alter table public.profiles drop constraint if exists profiles_role_check;
alter table public.profiles
  add constraint profiles_role_check
  check (role in ('learner', 'educator', 'content_manager', 'support', 'admin', 'system'));

-- ------------------------------------------------- permission helper functions
-- These read tables that are themselves protected, so each one is SECURITY
-- DEFINER with a pinned search_path. They answer one question and return a
-- boolean; no row data leaves the database through them.

create or replace function public.current_role()
returns text
language sql
stable
security definer
set search_path = public
as $$
  select coalesce((select p.role from public.profiles p where p.id = auth.uid()), 'anon');
$$;

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select public.current_role() in ('admin', 'system');
$$;

create or replace function public.is_staff()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select public.current_role() in ('admin', 'system', 'content_manager', 'support');
$$;

-- ------------------------------------------------------------- taxonomy

create table if not exists public.subject_categories (
  id          uuid primary key default gen_random_uuid(),
  slug        text not null unique check (slug ~ '^[a-z0-9-]{2,60}$'),
  name        text not null check (char_length(name) between 2 and 80),
  description text,
  icon        text,
  parent_id   uuid references public.subject_categories (id) on delete set null,
  position    integer not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

comment on table public.subject_categories is
  'Hierarchical but shallow. A category may sit under another one without a fixed depth.';

create index if not exists subject_categories_parent_idx on public.subject_categories (parent_id, position);

create table if not exists public.subjects (
  id                uuid primary key default gen_random_uuid(),
  slug              text not null unique check (slug ~ '^[a-z0-9-]{2,80}$'),
  name              text not null check (char_length(name) between 2 and 120),
  summary           text,
  description       text,
  icon              text,
  -- Ordered difficulty band the subject is usually taught at. Free text so a
  -- new scale does not need a migration.
  level_scale       text,
  tags              text[] not null default '{}',
  search_keywords   text[] not null default '{}',
  visibility        text not null default 'draft'
                    check (visibility in ('draft', 'published', 'archived')),
  is_featured       boolean not null default false,
  created_by        uuid references public.profiles (id) on delete set null,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);

comment on table public.subjects is
  'Any field of knowledge: academic, professional, practical or personal. Not tied to one country.';

create index if not exists subjects_visibility_idx on public.subjects (visibility, name);
create index if not exists subjects_tags_idx on public.subjects using gin (tags);

-- A subject may belong to several categories, which is the common case:
-- "Statistics" is both Mathematics and Data Science.
create table if not exists public.subject_category_links (
  subject_id  uuid not null references public.subjects (id) on delete cascade,
  category_id uuid not null references public.subject_categories (id) on delete cascade,
  is_primary  boolean not null default false,
  primary key (subject_id, category_id)
);

create index if not exists subject_category_links_category_idx
  on public.subject_category_links (category_id);

create table if not exists public.subject_relations (
  id                uuid primary key default gen_random_uuid(),
  subject_id        uuid not null references public.subjects (id) on delete cascade,
  related_subject_id uuid not null references public.subjects (id) on delete cascade,
  kind              text not null default 'related'
                    check (kind in ('related', 'builds_on', 'feeds_into')),
  note              text,
  unique (subject_id, related_subject_id, kind),
  check (subject_id <> related_subject_id)
);

-- ------------------------------------------------- curricula and institutions

create table if not exists public.institutions (
  id            uuid primary key default gen_random_uuid(),
  slug          text not null unique check (slug ~ '^[a-z0-9-]{2,80}$'),
  name          text not null check (char_length(name) between 2 and 160),
  kind          text not null default 'other'
                check (kind in ('board', 'university', 'certification_body', 'school',
                                'government', 'independent', 'other')),
  country_code  text,
  website       text,
  description   text,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

create index if not exists institutions_kind_idx on public.institutions (kind, name);

create table if not exists public.curricula (
  id                  uuid primary key default gen_random_uuid(),
  slug                text not null unique check (slug ~ '^[a-z0-9-]{2,80}$'),
  name                text not null check (char_length(name) between 3 and 160),
  description         text,
  country_code        text,
  region              text,
  institution_id      uuid references public.institutions (id) on delete set null,
  issuing_authority   text,
  qualification_level text,
  source_url          text,
  provenance          text,
  visibility          text not null default 'draft'
                      check (visibility in ('draft', 'published', 'archived')),
  owner_id            uuid references public.profiles (id) on delete set null,
  is_custom           boolean not null default false,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now()
);

comment on table public.curricula is
  'A framework, not a country switch. CBSE, IB, a university programme and a personal pathway are all curricula.';

create index if not exists curricula_visibility_idx on public.curricula (visibility, country_code);
create index if not exists curricula_owner_idx on public.curricula (owner_id);

create table if not exists public.curriculum_versions (
  id            uuid primary key default gen_random_uuid(),
  curriculum_id uuid not null references public.curricula (id) on delete cascade,
  version_label text not null check (char_length(version_label) between 1 and 40),
  effective_from date,
  effective_to   date,
  notes          text,
  status         text not null default 'draft'
                 check (status in ('draft', 'published', 'superseded', 'archived')),
  is_current     boolean not null default false,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  unique (curriculum_id, version_label),
  check (effective_to is null or effective_from is null or effective_to >= effective_from)
);

create index if not exists curriculum_versions_curriculum_idx
  on public.curriculum_versions (curriculum_id, effective_from desc);

-- Only one current version per curriculum.
create unique index if not exists curriculum_versions_one_current_idx
  on public.curriculum_versions (curriculum_id) where is_current;

create table if not exists public.programmes (
  id                    uuid primary key default gen_random_uuid(),
  curriculum_version_id uuid not null references public.curriculum_versions (id) on delete cascade,
  subject_id            uuid references public.subjects (id) on delete set null,
  code                  text,
  name                  text not null check (char_length(name) between 2 and 160),
  description           text,
  level                 text,
  position              integer not null default 0,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now()
);

create index if not exists programmes_version_idx on public.programmes (curriculum_version_id, position);

-- ------------------------------------------------------------------- courses

create table if not exists public.courses (
  id                    uuid primary key default gen_random_uuid(),
  slug                  text not null unique check (slug ~ '^[a-z0-9-]{2,90}$'),
  title                 text not null check (char_length(title) between 3 and 160),
  summary               text check (summary is null or char_length(summary) <= 280),
  description           text,
  cover_url             text,
  subject_id            uuid references public.subjects (id) on delete set null,
  curriculum_version_id uuid references public.curriculum_versions (id) on delete set null,
  programme_id          uuid references public.programmes (id) on delete set null,
  audience              text,
  level                 text not null default 'beginner'
                        check (level in ('beginner', 'intermediate', 'advanced', 'professional')),
  difficulty            integer check (difficulty between 1 and 5),
  estimated_minutes     integer check (estimated_minutes is null or estimated_minutes between 5 and 100000),
  language              text not null default 'en',
  -- visibility: what the catalogue does with the course
  visibility            text not null default 'draft'
                        check (visibility in ('draft', 'in_review', 'published', 'archived')),
  -- access: who may enroll once it is published
  access                text not null default 'public'
                        check (access in ('public', 'unlisted', 'private')),
  owner_id              uuid references public.profiles (id) on delete set null,
  owner_kind            text not null default 'learner'
                        check (owner_kind in ('tovyo', 'institution', 'educator', 'learner', 'community')),
  institution_id        uuid references public.institutions (id) on delete set null,
  learning_outcomes     text[] not null default '{}',
  prerequisites_summary text[] not null default '{}',
  tags                  text[] not null default '{}',
  -- Set when the row is reference content shipped with the engine, so a sample
  -- can never be mistaken for a reviewed syllabus.
  is_sample             boolean not null default false,
  published_at          timestamptz,
  archived_at           timestamptz,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now()
);

comment on table public.courses is
  'A course belongs to one subject and may cite a curriculum version. Structure lives in modules, units, topics and objectives.';

create index if not exists courses_subject_idx on public.courses (subject_id, published_at desc);
create index if not exists courses_owner_idx on public.courses (owner_id, updated_at desc);
create index if not exists courses_published_idx
  on public.courses (visibility, access, published_at desc) where visibility = 'published';
create index if not exists courses_level_idx on public.courses (level, difficulty);
create index if not exists courses_language_idx on public.courses (language);
create index if not exists courses_tags_idx on public.courses using gin (tags);

create table if not exists public.course_collaborators (
  course_id  uuid not null references public.courses (id) on delete cascade,
  user_id    uuid not null references public.profiles (id) on delete cascade,
  role       text not null default 'editor' check (role in ('owner', 'editor', 'viewer')),
  added_by   uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  primary key (course_id, user_id)
);

create index if not exists course_collaborators_user_idx on public.course_collaborators (user_id);

-- Append-only log of what a course looked like at a moment. The live structure
-- is the source of truth; this keeps history without forking every row.
create table if not exists public.course_versions (
  id           uuid primary key default gen_random_uuid(),
  course_id    uuid not null references public.courses (id) on delete cascade,
  version_label text not null check (char_length(version_label) between 1 and 40),
  change_note  text,
  snapshot     jsonb not null default '{}'::jsonb,
  created_by   uuid references public.profiles (id) on delete set null,
  created_at   timestamptz not null default now()
);

create index if not exists course_versions_course_idx on public.course_versions (course_id, created_at desc);

-- ------------------------------------------------------- knowledge structure

create table if not exists public.modules (
  id                uuid primary key default gen_random_uuid(),
  course_id         uuid not null references public.courses (id) on delete cascade,
  title             text not null check (char_length(title) between 2 and 160),
  summary           text,
  position          integer not null default 0,
  estimated_minutes integer check (estimated_minutes is null or estimated_minutes >= 0),
  is_optional       boolean not null default false,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);

create index if not exists modules_course_idx on public.modules (course_id, position);

create table if not exists public.units (
  id                uuid primary key default gen_random_uuid(),
  module_id         uuid not null references public.modules (id) on delete cascade,
  title             text not null check (char_length(title) between 2 and 160),
  summary           text,
  position          integer not null default 0,
  estimated_minutes integer check (estimated_minutes is null or estimated_minutes >= 0),
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);

create index if not exists units_module_idx on public.units (module_id, position);

create table if not exists public.topics (
  id                uuid primary key default gen_random_uuid(),
  unit_id           uuid not null references public.units (id) on delete cascade,
  title             text not null check (char_length(title) between 2 and 160),
  summary           text,
  position          integer not null default 0,
  estimated_minutes integer check (estimated_minutes is null or estimated_minutes >= 0),
  difficulty        integer check (difficulty between 1 and 5),
  -- Not every subject uses "topic". A language course may use `vocabulary`,
  -- a music course `rhythm`. The kind is data, not a branch in the code.
  kind              text not null default 'concept'
                    check (kind in ('concept', 'skill', 'exercise', 'project', 'challenge',
                                    'vocabulary', 'grammar', 'listening', 'speaking',
                                    'reading', 'writing', 'theory', 'rhythm', 'technique',
                                    'performance', 'other')),
  metadata          jsonb not null default '{}'::jsonb,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);

create index if not exists topics_unit_idx on public.topics (unit_id, position);
create index if not exists topics_kind_idx on public.topics (kind);

create table if not exists public.learning_objectives (
  id                  uuid primary key default gen_random_uuid(),
  topic_id            uuid not null references public.topics (id) on delete cascade,
  title               text not null check (char_length(title) between 3 and 200),
  description         text,
  outcome             text,
  difficulty          integer check (difficulty between 1 and 5),
  estimated_minutes   integer check (estimated_minutes is null or estimated_minutes >= 0),
  assessment_criteria text[] not null default '{}',
  -- How completion is decided. `mark` needs the learner to mark it; `assessment`
  -- needs evidence, which Phase 09 will supply; `view` is not used yet.
  completion_rule     text not null default 'mark'
                      check (completion_rule in ('mark', 'assessment')),
  source_ref          text,
  position            integer not null default 0,
  visibility          text not null default 'published'
                      check (visibility in ('draft', 'published', 'archived')),
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now()
);

create index if not exists objectives_topic_idx on public.learning_objectives (topic_id, position);

create table if not exists public.skills (
  id          uuid primary key default gen_random_uuid(),
  slug        text not null unique check (slug ~ '^[a-z0-9-]{2,80}$'),
  name        text not null check (char_length(name) between 2 and 120),
  description text,
  created_at  timestamptz not null default now()
);

create table if not exists public.objective_skills (
  objective_id uuid not null references public.learning_objectives (id) on delete cascade,
  skill_id     uuid not null references public.skills (id) on delete cascade,
  weight       numeric(4, 2) not null default 1 check (weight > 0 and weight <= 10),
  primary key (objective_id, skill_id)
);

-- Prerequisite edges: objective_id requires prerequisite_id.
create table if not exists public.objective_prerequisites (
  objective_id    uuid not null references public.learning_objectives (id) on delete cascade,
  prerequisite_id uuid not null references public.learning_objectives (id) on delete cascade,
  is_required     boolean not null default true,
  note            text,
  primary key (objective_id, prerequisite_id),
  check (objective_id <> prerequisite_id)
);

create index if not exists objective_prerequisites_prereq_idx
  on public.objective_prerequisites (prerequisite_id);

create table if not exists public.objective_relations (
  objective_id          uuid not null references public.learning_objectives (id) on delete cascade,
  related_objective_id  uuid not null references public.learning_objectives (id) on delete cascade,
  kind                  text not null default 'related'
                        check (kind in ('related', 'enrichment', 'alternative')),
  primary key (objective_id, related_objective_id, kind),
  check (objective_id <> related_objective_id)
);

-- ------------------------------------------------------------- resources

create table if not exists public.resources (
  id               uuid primary key default gen_random_uuid(),
  title            text not null check (char_length(title) between 2 and 200),
  description      text,
  kind             text not null default 'link'
                   check (kind in ('pdf', 'text', 'image', 'video', 'audio', 'link',
                                   'website', 'slides', 'code', 'dataset', 'activity', 'other')),
  url              text,
  storage_path     text,
  subject_id       uuid references public.subjects (id) on delete set null,
  course_id        uuid references public.courses (id) on delete cascade,
  topic_id         uuid references public.topics (id) on delete cascade,
  objective_id     uuid references public.learning_objectives (id) on delete cascade,
  owner_id         uuid references public.profiles (id) on delete set null,
  source           text,
  licence          text,
  -- Nobody may claim a resource is verified without a review. The default is
  -- honest: unverified.
  verification     text not null default 'unverified'
                   check (verification in ('unverified', 'reviewed', 'verified', 'rejected')),
  verified_by      uuid references public.profiles (id) on delete set null,
  verified_at      timestamptz,
  visibility       text not null default 'course'
                   check (visibility in ('public', 'course', 'private')),
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now(),
  check (url is not null or storage_path is not null)
);

create index if not exists resources_course_idx on public.resources (course_id);
create index if not exists resources_topic_idx on public.resources (topic_id);
create index if not exists resources_objective_idx on public.resources (objective_id);
create index if not exists resources_verification_idx on public.resources (verification, visibility);

-- ------------------------------------------------------ enrollment and progress

create table if not exists public.enrollments (
  id               uuid primary key default gen_random_uuid(),
  course_id        uuid not null references public.courses (id) on delete cascade,
  user_id          uuid not null references public.profiles (id) on delete cascade,
  status           text not null default 'active'
                   check (status in ('active', 'completed', 'withdrawn')),
  source           text not null default 'self'
                   check (source in ('self', 'invitation', 'admin')),
  enrolled_at      timestamptz not null default now(),
  started_at       timestamptz,
  completed_at     timestamptz,
  last_activity_at timestamptz,
  unique (course_id, user_id)
);

create index if not exists enrollments_user_idx on public.enrollments (user_id, last_activity_at desc);
create index if not exists enrollments_course_idx on public.enrollments (course_id, status);

-- One row per completed or started node. Aggregates are computed, never stored,
-- so a learner can never "have" 80% of a course that does not exist.
create table if not exists public.progress_records (
  id            uuid primary key default gen_random_uuid(),
  enrollment_id uuid not null references public.enrollments (id) on delete cascade,
  node_kind     text not null check (node_kind in ('module', 'unit', 'topic', 'objective')),
  node_id       uuid not null,
  state         text not null default 'in_progress'
                check (state in ('in_progress', 'completed')),
  minutes_spent integer not null default 0 check (minutes_spent between 0 and 100000),
  evidence      jsonb not null default '{}'::jsonb,
  completed_at  timestamptz,
  updated_at    timestamptz not null default now(),
  unique (enrollment_id, node_kind, node_id)
);

create index if not exists progress_enrollment_idx on public.progress_records (enrollment_id, node_kind);

create table if not exists public.course_invitations (
  id          uuid primary key default gen_random_uuid(),
  course_id   uuid not null references public.courses (id) on delete cascade,
  email       text not null check (position('@' in email) > 1),
  token       uuid not null default gen_random_uuid() unique,
  role        text not null default 'learner' check (role in ('learner', 'editor')),
  invited_by  uuid references public.profiles (id) on delete set null,
  expires_at  timestamptz,
  accepted_at timestamptz,
  accepted_by uuid references public.profiles (id) on delete set null,
  created_at  timestamptz not null default now()
);

create index if not exists course_invitations_course_idx on public.course_invitations (course_id);
create index if not exists course_invitations_email_idx on public.course_invitations (lower(email));

-- ------------------------------------------------------------- functions

-- Deeper structure tables have no course_id of their own. These helpers answer
-- "which course does this row belong to?" for policies and triggers.
create or replace function public.topic_course(p_topic uuid)
returns uuid
language sql
stable
security definer
set search_path = public
as $$
  select m.course_id
  from public.topics t
  join public.units u on u.id = t.unit_id
  join public.modules m on m.id = u.module_id
  where t.id = p_topic;
$$;

create or replace function public.unit_course(p_unit uuid)
returns uuid
language sql
stable
security definer
set search_path = public
as $$
  select m.course_id
  from public.units u join public.modules m on m.id = u.module_id
  where u.id = p_unit;
$$;

create or replace function public.can_view_course(p_course uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.courses c
    where c.id = p_course
      and (
        (c.visibility = 'published' and c.access <> 'private')
        or c.owner_id = auth.uid()
        or public.is_staff()
        or exists (
          select 1 from public.course_collaborators cc
          where cc.course_id = c.id and cc.user_id = auth.uid()
        )
      )
  );
$$;

create or replace function public.can_edit_course(p_course uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.courses c
    where c.id = p_course
      and (
        c.owner_id = auth.uid()
        or public.is_admin()
        or exists (
          select 1 from public.course_collaborators cc
          where cc.course_id = c.id and cc.user_id = auth.uid()
            and cc.role in ('owner', 'editor')
        )
      )
  );
$$;

create or replace function public.can_enroll_in_course(p_course uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.courses c
    where c.id = p_course
      and c.visibility = 'published'
      and (
        c.access = 'public'
        or c.owner_id = auth.uid()
        or exists (
          select 1 from public.course_invitations i
          where i.course_id = c.id
            and lower(i.email) = lower(coalesce(auth.jwt() ->> 'email', ''))
            and i.accepted_at is not null
        )
      )
  );
$$;

create or replace function public.is_enrolled(p_course uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.enrollments e
    where e.course_id = p_course and e.user_id = auth.uid() and e.status <> 'withdrawn'
  );
$$;

-- A prerequisite must not close a loop. Enforced on write, so bad data cannot
-- be created even by a direct SQL client.
create or replace function public.check_prerequisite_cycle()
returns trigger
language plpgsql
as $$
declare
  creates_cycle boolean;
begin
  if new.objective_id = new.prerequisite_id then
    raise exception 'An objective cannot be its own prerequisite.'
      using errcode = '23514';
  end if;

  with recursive chain(id) as (
    select new.prerequisite_id
    union
    select p.prerequisite_id
    from public.objective_prerequisites p
    join chain c on p.objective_id = c.id
  )
  select exists (select 1 from chain where id = new.objective_id)
  into creates_cycle;

  if creates_cycle then
    raise exception 'That prerequisite would create a cycle.'
      using errcode = '23514';
  end if;

  return new;
end;
$$;

drop trigger if exists objective_prerequisites_no_cycle on public.objective_prerequisites;
create trigger objective_prerequisites_no_cycle
  before insert or update on public.objective_prerequisites
  for each row execute function public.check_prerequisite_cycle();

-- A progress row must point at a node inside its own course. An id from another
-- course is rejected by the database, not only by the service layer.
create or replace function public.validate_progress_node()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  belongs boolean := false;
  v_course uuid;
begin
  select e.course_id into v_course from public.enrollments e where e.id = new.enrollment_id;
  if v_course is null then
    raise exception 'Unknown enrollment.' using errcode = '23503';
  end if;

  if new.node_kind = 'module' then
    select exists (select 1 from public.modules m
                   where m.id = new.node_id and m.course_id = v_course) into belongs;
  elsif new.node_kind = 'unit' then
    select exists (select 1 from public.units u
                   join public.modules m on m.id = u.module_id
                   where u.id = new.node_id and m.course_id = v_course) into belongs;
  elsif new.node_kind = 'topic' then
    select exists (select 1 from public.topics t
                   join public.units u on u.id = t.unit_id
                   join public.modules m on m.id = u.module_id
                   where t.id = new.node_id and m.course_id = v_course) into belongs;
  else
    select exists (select 1 from public.learning_objectives o
                   join public.topics t on t.id = o.topic_id
                   join public.units u on u.id = t.unit_id
                   join public.modules m on m.id = u.module_id
                   where o.id = new.node_id and m.course_id = v_course) into belongs;
  end if;

  if not belongs then
    raise exception 'That item does not belong to this course.' using errcode = '23514';
  end if;

  return new;
end;
$$;

drop trigger if exists progress_records_node_check on public.progress_records;
create trigger progress_records_node_check
  before insert or update on public.progress_records
  for each row execute function public.validate_progress_node();

-- A progress row can only be written by the learner who owns the enrollment.
create or replace function public.owns_enrollment(p_enrollment uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.enrollments e
    where e.id = p_enrollment and e.user_id = auth.uid()
  );
$$;

-- Accept an invitation atomically: mark it used and enroll the caller. Runs as
-- definer because the invitee cannot read their own invitation row.
create or replace function public.accept_course_invitation(p_token uuid)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_invitation public.course_invitations%rowtype;
  v_email text;
  v_user uuid := auth.uid();
begin
  if v_user is null then
    raise exception 'Sign in to accept an invitation.' using errcode = '28000';
  end if;

  select email into v_email from auth.users where id = v_user;

  select * into v_invitation
  from public.course_invitations
  where token = p_token
  for update;

  if v_invitation.id is null then
    raise exception 'That invitation does not exist.' using errcode = '22P02';
  end if;
  if v_invitation.accepted_at is not null then
    raise exception 'That invitation was already used.' using errcode = '23505';
  end if;
  if v_invitation.expires_at is not null and v_invitation.expires_at < now() then
    raise exception 'That invitation has expired.' using errcode = '23514';
  end if;
  if lower(v_invitation.email) <> lower(coalesce(v_email, '')) then
    raise exception 'That invitation is for a different email address.' using errcode = '28000';
  end if;

  insert into public.enrollments (course_id, user_id, source)
  values (v_invitation.course_id, v_user, 'invitation')
  on conflict (course_id, user_id) do update set status = 'active';

  if v_invitation.role = 'editor' then
    insert into public.course_collaborators (course_id, user_id, role)
    values (v_invitation.course_id, v_user, 'editor')
    on conflict (course_id, user_id) do nothing;
  end if;

  update public.course_invitations
    set accepted_at = now(), accepted_by = v_user
    where id = v_invitation.id;

  return v_invitation.course_id;
end;
$$;

revoke all on function public.accept_course_invitation(uuid) from public;
grant execute on function public.accept_course_invitation(uuid) to authenticated;

-- Only staff may publish a course or claim the TOVYO owner kind. An author can
-- submit for review; publishing is a review decision. This closes a gap that a
-- plain owner policy would leave open.
create or replace function public.guard_course_publish()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if public.is_staff() then
    return new;
  end if;

  if new.visibility = 'published' and (old.visibility is distinct from 'published') then
    raise exception 'Only staff can publish a course.' using errcode = '42501';
  end if;

  if new.owner_kind = 'tovyo' and old.owner_kind is distinct from 'tovyo' then
    raise exception 'Only staff can mark a course as TOVYO-owned.' using errcode = '42501';
  end if;

  return new;
end;
$$;

drop trigger if exists courses_guard_publish on public.courses;
create trigger courses_guard_publish
  before update on public.courses
  for each row execute function public.guard_course_publish();

-- Keep updated_at honest on the new tables.
do $$
declare
  t text;
begin
  foreach t in array array[
    'subject_categories', 'subjects', 'institutions', 'curricula', 'curriculum_versions',
    'programmes', 'courses', 'modules', 'units', 'topics', 'learning_objectives',
    'resources', 'progress_records'
  ]
  loop
    execute format('drop trigger if exists %I_set_updated_at on public.%I', t, t);
    execute format(
      'create trigger %I_set_updated_at before update on public.%I
       for each row execute function public.set_updated_at()', t, t);
  end loop;
end;
$$;

-- --------------------------------------------------------------- RLS

alter table public.subject_categories      enable row level security;
alter table public.subjects                enable row level security;
alter table public.subject_category_links  enable row level security;
alter table public.subject_relations       enable row level security;
alter table public.institutions            enable row level security;
alter table public.curricula               enable row level security;
alter table public.curriculum_versions     enable row level security;
alter table public.programmes              enable row level security;
alter table public.courses                 enable row level security;
alter table public.course_collaborators    enable row level security;
alter table public.course_versions         enable row level security;
alter table public.modules                 enable row level security;
alter table public.units                   enable row level security;
alter table public.topics                  enable row level security;
alter table public.learning_objectives     enable row level security;
alter table public.skills                  enable row level security;
alter table public.objective_skills        enable row level security;
alter table public.objective_prerequisites enable row level security;
alter table public.objective_relations     enable row level security;
alter table public.resources               enable row level security;
alter table public.enrollments             enable row level security;
alter table public.progress_records        enable row level security;
alter table public.course_invitations      enable row level security;

alter table public.subject_categories      force row level security;
alter table public.subjects                force row level security;
alter table public.subject_category_links  force row level security;
alter table public.subject_relations       force row level security;
alter table public.institutions            force row level security;
alter table public.curricula               force row level security;
alter table public.curriculum_versions     force row level security;
alter table public.programmes              force row level security;
alter table public.courses                 force row level security;
alter table public.course_collaborators    force row level security;
alter table public.course_versions         force row level security;
alter table public.modules                 force row level security;
alter table public.units                   force row level security;
alter table public.topics                  force row level security;
alter table public.learning_objectives     force row level security;
alter table public.skills                  force row level security;
alter table public.objective_skills        force row level security;
alter table public.objective_prerequisites force row level security;
alter table public.objective_relations     force row level security;
alter table public.resources               force row level security;
alter table public.enrollments             force row level security;
alter table public.progress_records        force row level security;
alter table public.course_invitations      force row level security;

-- Catalogue: published rows are readable by everyone, drafts only by staff and
-- the owner. Writing is staff work.
drop policy if exists categories_read on public.subject_categories;
create policy categories_read on public.subject_categories
  for select to anon, authenticated using (true);

drop policy if exists categories_write on public.subject_categories;
create policy categories_write on public.subject_categories
  for all to authenticated using (public.is_staff()) with check (public.is_staff());

drop policy if exists subjects_read on public.subjects;
create policy subjects_read on public.subjects
  for select to anon, authenticated
  using (visibility = 'published' or public.is_staff() or created_by = auth.uid());

drop policy if exists subjects_write on public.subjects;
create policy subjects_write on public.subjects
  for all to authenticated
  using (public.is_staff() or created_by = auth.uid())
  with check (public.is_staff() or created_by = auth.uid());

drop policy if exists subject_links_read on public.subject_category_links;
create policy subject_links_read on public.subject_category_links
  for select to anon, authenticated using (true);

drop policy if exists subject_links_write on public.subject_category_links;
create policy subject_links_write on public.subject_category_links
  for all to authenticated using (public.is_staff()) with check (public.is_staff());

drop policy if exists subject_relations_read on public.subject_relations;
create policy subject_relations_read on public.subject_relations
  for select to anon, authenticated using (true);

drop policy if exists subject_relations_write on public.subject_relations;
create policy subject_relations_write on public.subject_relations
  for all to authenticated using (public.is_staff()) with check (public.is_staff());

drop policy if exists institutions_read on public.institutions;
create policy institutions_read on public.institutions
  for select to anon, authenticated using (true);

drop policy if exists institutions_write on public.institutions;
create policy institutions_write on public.institutions
  for all to authenticated using (public.is_staff()) with check (public.is_staff());

drop policy if exists curricula_read on public.curricula;
create policy curricula_read on public.curricula
  for select to anon, authenticated
  using (visibility = 'published' or public.is_staff() or owner_id = auth.uid());

drop policy if exists curricula_write on public.curricula;
create policy curricula_write on public.curricula
  for all to authenticated
  using (public.is_staff() or owner_id = auth.uid())
  with check (public.is_staff() or owner_id = auth.uid());

drop policy if exists curriculum_versions_read on public.curriculum_versions;
create policy curriculum_versions_read on public.curriculum_versions
  for select to anon, authenticated
  using (
    status in ('published', 'superseded')
    or public.is_staff()
    or exists (select 1 from public.curricula c where c.id = curriculum_id and c.owner_id = auth.uid())
  );

drop policy if exists curriculum_versions_write on public.curriculum_versions;
create policy curriculum_versions_write on public.curriculum_versions
  for all to authenticated
  using (public.is_staff() or exists (
    select 1 from public.curricula c where c.id = curriculum_id and c.owner_id = auth.uid()))
  with check (public.is_staff() or exists (
    select 1 from public.curricula c where c.id = curriculum_id and c.owner_id = auth.uid()));

drop policy if exists programmes_read on public.programmes;
create policy programmes_read on public.programmes
  for select to anon, authenticated using (true);

drop policy if exists programmes_write on public.programmes;
create policy programmes_write on public.programmes
  for all to authenticated using (public.is_staff()) with check (public.is_staff());

-- Courses
drop policy if exists courses_read on public.courses;
create policy courses_read on public.courses
  for select to anon, authenticated
  using (
    (visibility = 'published' and access <> 'private')
    or owner_id = auth.uid()
    or public.is_staff()
    or exists (
      select 1 from public.course_collaborators cc
      where cc.course_id = id and cc.user_id = auth.uid())
  );

drop policy if exists courses_insert on public.courses;
create policy courses_insert on public.courses
  for insert to authenticated
  with check (
    owner_id = auth.uid()
    and owner_kind in ('learner', 'educator', 'community', 'tovyo', 'institution')
    and (public.is_staff() or owner_kind in ('learner', 'educator', 'community'))
  );

drop policy if exists courses_update on public.courses;
create policy courses_update on public.courses
  for update to authenticated
  using (public.can_edit_course(id))
  with check (public.can_edit_course(id));

drop policy if exists courses_delete on public.courses;
create policy courses_delete on public.courses
  for delete to authenticated
  using (owner_id = auth.uid() or public.is_admin());

drop policy if exists course_collaborators_read on public.course_collaborators;
create policy course_collaborators_read on public.course_collaborators
  for select to authenticated
  using (user_id = auth.uid() or public.can_edit_course(course_id) or public.is_staff());

drop policy if exists course_collaborators_write on public.course_collaborators;
create policy course_collaborators_write on public.course_collaborators
  for all to authenticated
  using (public.can_edit_course(course_id))
  with check (public.can_edit_course(course_id));

drop policy if exists course_versions_read on public.course_versions;
create policy course_versions_read on public.course_versions
  for select to authenticated
  using (public.can_view_course(course_id) or public.is_staff());

drop policy if exists course_versions_insert on public.course_versions;
create policy course_versions_insert on public.course_versions
  for insert to authenticated
  with check (public.can_edit_course(course_id));

-- Structure, by course
drop policy if exists modules_read on public.modules;
create policy modules_read on public.modules
  for select to authenticated using (public.can_view_course(course_id));

drop policy if exists modules_write on public.modules;
create policy modules_write on public.modules
  for all to authenticated
  using (public.can_edit_course(course_id))
  with check (public.can_edit_course(course_id));

drop policy if exists units_read on public.units;
create policy units_read on public.units
  for select to authenticated using (public.can_view_course(public.unit_course(id)));

drop policy if exists units_write on public.units;
create policy units_write on public.units
  for all to authenticated
  using (public.can_edit_course(public.unit_course(id)))
  with check (public.can_edit_course(public.unit_course(id)));

drop policy if exists topics_read on public.topics;
create policy topics_read on public.topics
  for select to authenticated using (public.can_view_course(public.topic_course(id)));

drop policy if exists topics_write on public.topics;
create policy topics_write on public.topics
  for all to authenticated
  using (public.can_edit_course(public.topic_course(id)))
  with check (public.can_edit_course(public.topic_course(id)));

drop policy if exists objectives_read on public.learning_objectives;
create policy objectives_read on public.learning_objectives
  for select to authenticated using (public.can_view_course(public.topic_course(topic_id)));

drop policy if exists objectives_write on public.learning_objectives;
create policy objectives_write on public.learning_objectives
  for all to authenticated
  using (public.can_edit_course(public.topic_course(topic_id)))
  with check (public.can_edit_course(public.topic_course(topic_id)));

drop policy if exists skills_read on public.skills;
create policy skills_read on public.skills
  for select to anon, authenticated using (true);

drop policy if exists skills_write on public.skills;
create policy skills_write on public.skills
  for all to authenticated using (public.is_staff()) with check (public.is_staff());

drop policy if exists objective_skills_read on public.objective_skills;
create policy objective_skills_read on public.objective_skills
  for select to authenticated
  using (exists (
    select 1 from public.learning_objectives o
    where o.id = objective_id and public.can_view_course(public.topic_course(o.topic_id))));

drop policy if exists objective_skills_write on public.objective_skills;
create policy objective_skills_write on public.objective_skills
  for all to authenticated
  using (exists (
    select 1 from public.learning_objectives o
    where o.id = objective_id and public.can_edit_course(public.topic_course(o.topic_id))))
  with check (exists (
    select 1 from public.learning_objectives o
    where o.id = objective_id and public.can_edit_course(public.topic_course(o.topic_id))));

drop policy if exists prerequisites_read on public.objective_prerequisites;
create policy prerequisites_read on public.objective_prerequisites
  for select to authenticated
  using (exists (
    select 1 from public.learning_objectives o
    where o.id = objective_id and public.can_view_course(public.topic_course(o.topic_id))));

drop policy if exists prerequisites_write on public.objective_prerequisites;
create policy prerequisites_write on public.objective_prerequisites
  for all to authenticated
  using (exists (
    select 1 from public.learning_objectives o
    where o.id = objective_id and public.can_edit_course(public.topic_course(o.topic_id))))
  with check (exists (
    select 1 from public.learning_objectives o
    where o.id = objective_id and public.can_edit_course(public.topic_course(o.topic_id))));

drop policy if exists objective_relations_read on public.objective_relations;
create policy objective_relations_read on public.objective_relations
  for select to authenticated
  using (exists (
    select 1 from public.learning_objectives o
    where o.id = objective_id and public.can_view_course(public.topic_course(o.topic_id))));

drop policy if exists objective_relations_write on public.objective_relations;
create policy objective_relations_write on public.objective_relations
  for all to authenticated
  using (exists (
    select 1 from public.learning_objectives o
    where o.id = objective_id and public.can_edit_course(public.topic_course(o.topic_id))))
  with check (exists (
    select 1 from public.learning_objectives o
    where o.id = objective_id and public.can_edit_course(public.topic_course(o.topic_id))));

-- Resources
drop policy if exists resources_read on public.resources;
create policy resources_read on public.resources
  for select to anon, authenticated
  using (
    (visibility = 'public' and verification <> 'rejected')
    or owner_id = auth.uid()
    or public.is_staff()
    or (course_id is not null and public.can_view_course(course_id))
  );

drop policy if exists resources_write on public.resources;
create policy resources_write on public.resources
  for all to authenticated
  using (
    owner_id = auth.uid()
    or public.is_staff()
    or (course_id is not null and public.can_edit_course(course_id))
  )
  with check (
    owner_id = auth.uid()
    or public.is_staff()
    or (course_id is not null and public.can_edit_course(course_id))
  );

-- Enrollments: own rows, plus read access for the people who teach the course.
drop policy if exists enrollments_read on public.enrollments;
create policy enrollments_read on public.enrollments
  for select to authenticated
  using (user_id = auth.uid() or public.can_edit_course(course_id) or public.is_staff());

drop policy if exists enrollments_insert on public.enrollments;
create policy enrollments_insert on public.enrollments
  for insert to authenticated
  with check (user_id = auth.uid() and public.can_enroll_in_course(course_id));

drop policy if exists enrollments_update on public.enrollments;
create policy enrollments_update on public.enrollments
  for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

drop policy if exists enrollments_delete on public.enrollments;
create policy enrollments_delete on public.enrollments
  for delete to authenticated using (user_id = auth.uid());

-- Progress: only the learner who owns the enrollment may read or write it.
drop policy if exists progress_read on public.progress_records;
create policy progress_read on public.progress_records
  for select to authenticated
  using (public.owns_enrollment(enrollment_id) or public.is_staff());

drop policy if exists progress_write on public.progress_records;
create policy progress_write on public.progress_records
  for all to authenticated
  using (public.owns_enrollment(enrollment_id))
  with check (public.owns_enrollment(enrollment_id));

-- Invitations: the course team manages them. The invitee never reads them
-- directly; the definer function above does the accepting.
drop policy if exists invitations_read on public.course_invitations;
create policy invitations_read on public.course_invitations
  for select to authenticated
  using (public.can_edit_course(course_id) or public.is_staff());

drop policy if exists invitations_write on public.course_invitations;
create policy invitations_write on public.course_invitations
  for all to authenticated
  using (public.can_edit_course(course_id))
  with check (public.can_edit_course(course_id));
