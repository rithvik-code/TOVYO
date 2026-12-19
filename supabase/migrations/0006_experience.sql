-- TOVYO — Phase 09: Interactive Learning Experience Engine
-- Lessons, versioned blocks and activities, practice sessions, attempts,
-- progress, AI generated content records and optional gamification.
-- Reuses profiles, courses, objectives, learning_events and mastery tables.

create table if not exists public.experience_lessons (
  id                uuid primary key default gen_random_uuid(),
  course_id         uuid references public.courses (id) on delete cascade,
  objective_id      uuid references public.learning_objectives (id) on delete set null,
  owner_id          uuid references public.profiles (id) on delete set null,
  slug              text not null unique check (slug ~ '^[a-z0-9-]{3,90}$'),
  title             text not null check (char_length(title) between 3 and 160),
  summary           text,
  subject_area      text not null default 'general' check (subject_area in
                    ('mathematics', 'programming', 'science', 'languages', 'history', 'music', 'business', 'general')),
  lesson_type       text not null default 'guided' check (lesson_type in
                    ('guided', 'exploratory', 'practice', 'revision', 'project')),
  difficulty        smallint not null default 2 check (difficulty between 1 and 5),
  estimated_minutes integer not null default 15 check (estimated_minutes between 1 and 240),
  status            text not null default 'draft' check (status in
                    ('draft', 'generated', 'validated', 'reviewed', 'published', 'archived')),
  version           integer not null default 1 check (version >= 1),
  ai_generated      boolean not null default false,
  tags              text[] not null default '{}',
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);
create index if not exists experience_lessons_course_idx on public.experience_lessons (course_id, status);
create index if not exists experience_lessons_owner_idx on public.experience_lessons (owner_id, updated_at desc);

create table if not exists public.experience_lesson_versions (
  id          uuid primary key default gen_random_uuid(),
  lesson_id   uuid not null references public.experience_lessons (id) on delete cascade,
  version     integer not null check (version >= 1),
  snapshot    jsonb not null default '{}'::jsonb,
  created_by  uuid references public.profiles (id) on delete set null,
  change_note text,
  created_at  timestamptz not null default now(),
  unique (lesson_id, version)
);

create table if not exists public.experience_activities (
  id                  uuid primary key default gen_random_uuid(),
  lesson_id           uuid references public.experience_lessons (id) on delete set null,
  course_id           uuid references public.courses (id) on delete set null,
  objective_id        uuid references public.learning_objectives (id) on delete set null,
  owner_id            uuid references public.profiles (id) on delete set null,
  title               text not null check (char_length(title) between 3 and 160),
  instructions        text not null default '',
  activity_type       text not null check (activity_type in
                      ('multiple_choice', 'true_false', 'fill_blanks', 'matching', 'ordering',
                       'drag_drop', 'flashcard', 'short_answer', 'numerical', 'code',
                       'hotspot', 'branching_scenario')),
  difficulty          smallint not null default 2 check (difficulty between 1 and 5),
  estimated_minutes   integer not null default 5 check (estimated_minutes between 1 and 120),
  question            jsonb not null default '{}'::jsonb,
  answer              jsonb not null default '{}'::jsonb,
  interaction         jsonb not null default '{}'::jsonb,
  validation_rules    jsonb not null default '{}'::jsonb,
  feedback            jsonb not null default '{}'::jsonb,
  hints               jsonb not null default '[]'::jsonb,
  scoring             jsonb not null default '{}'::jsonb,
  completion          jsonb not null default '{}'::jsonb,
  accessibility       jsonb not null default '{}'::jsonb,
  version             integer not null default 1 check (version >= 1),
  status              text not null default 'draft' check (status in
                      ('draft', 'generated', 'validated', 'reviewed', 'published', 'archived')),
  ai_generated        boolean not null default false,
  generated_record_id uuid,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now()
);
create index if not exists experience_activities_lesson_idx on public.experience_activities (lesson_id);
create index if not exists experience_activities_owner_idx on public.experience_activities (owner_id, updated_at desc);
create index if not exists experience_activities_objective_idx on public.experience_activities (objective_id, status);

create table if not exists public.experience_activity_versions (
  id          uuid primary key default gen_random_uuid(),
  activity_id uuid not null references public.experience_activities (id) on delete cascade,
  version     integer not null check (version >= 1),
  snapshot    jsonb not null default '{}'::jsonb,
  created_by  uuid references public.profiles (id) on delete set null,
  created_at  timestamptz not null default now(),
  unique (activity_id, version)
);

create table if not exists public.experience_lesson_blocks (
  id          uuid primary key default gen_random_uuid(),
  lesson_id   uuid not null references public.experience_lessons (id) on delete cascade,
  position    integer not null default 0,
  block_type  text not null check (block_type in
              ('introduction', 'objectives', 'explanation', 'example', 'analogy', 'image',
               'diagram', 'math', 'code', 'graph', 'activity', 'quiz', 'flashcard',
               'matching', 'drag_drop', 'hotspot', 'scenario', 'knowledge_check',
               'takeaways', 'reflection', 'resources', 'exploration', 'video')),
  content     jsonb not null default '{}'::jsonb,
  activity_id uuid references public.experience_activities (id) on delete set null,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index if not exists experience_lesson_blocks_lesson_idx on public.experience_lesson_blocks (lesson_id, position);

create table if not exists public.experience_generated_content (
  id                uuid primary key default gen_random_uuid(),
  user_id           uuid not null references public.profiles (id) on delete cascade,
  course_id         uuid references public.courses (id) on delete set null,
  lesson_id         uuid references public.experience_lessons (id) on delete set null,
  activity_id       uuid references public.experience_activities (id) on delete set null,
  objective_id      uuid references public.learning_objectives (id) on delete set null,
  kind              text not null check (kind in ('lesson', 'practice_set', 'flashcards', 'explanation', 'worked_example', 'activity', 'short_revision')),
  prompt            text not null,
  provider          text,
  model             text,
  payload           jsonb not null default '{}'::jsonb,
  validation_report jsonb not null default '{}'::jsonb,
  status            text not null default 'generated' check (status in
                    ('draft', 'generated', 'validated', 'reviewed', 'rejected', 'published', 'archived')),
  reviewed_by       uuid references public.profiles (id) on delete set null,
  reviewed_at       timestamptz,
  created_at        timestamptz not null default now()
);
create index if not exists experience_generated_user_idx on public.experience_generated_content (user_id, created_at desc);

create table if not exists public.experience_practice_sessions (
  id                 uuid primary key default gen_random_uuid(),
  user_id            uuid not null references public.profiles (id) on delete cascade,
  course_id          uuid references public.courses (id) on delete set null,
  objective_id       uuid references public.learning_objectives (id) on delete set null,
  mode               text not null default 'quick' check (mode in
                     ('quick', 'topic', 'weak_area', 'revision', 'mixed', 'challenge', 'guided', 'independent')),
  status             text not null default 'active' check (status in ('active', 'paused', 'completed', 'abandoned')),
  title              text not null default 'Practice session',
  config             jsonb not null default '{}'::jsonb,
  current_index      integer not null default 0 check (current_index >= 0),
  started_at         timestamptz not null default now(),
  last_activity_at   timestamptz not null default now(),
  completed_at       timestamptz,
  time_spent_seconds integer not null default 0 check (time_spent_seconds >= 0),
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now()
);
create index if not exists experience_sessions_user_idx on public.experience_practice_sessions (user_id, status, updated_at desc);

create table if not exists public.experience_practice_items (
  id          uuid primary key default gen_random_uuid(),
  session_id  uuid not null references public.experience_practice_sessions (id) on delete cascade,
  user_id     uuid not null references public.profiles (id) on delete cascade,
  position    integer not null default 0,
  activity_id uuid references public.experience_activities (id) on delete set null,
  activity_version integer not null default 1,
  snapshot    jsonb not null default '{}'::jsonb,
  status      text not null default 'pending' check (status in ('pending', 'answered', 'skipped')),
  attempts    integer not null default 0 check (attempts >= 0),
  hints_used  integer not null default 0 check (hints_used >= 0),
  response    jsonb,
  result      jsonb,
  answered_at timestamptz,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index if not exists experience_items_session_idx on public.experience_practice_items (session_id, position);

create table if not exists public.experience_attempts (
  id                uuid primary key default gen_random_uuid(),
  user_id           uuid not null references public.profiles (id) on delete cascade,
  lesson_id         uuid references public.experience_lessons (id) on delete set null,
  activity_id       uuid references public.experience_activities (id) on delete set null,
  session_id        uuid references public.experience_practice_sessions (id) on delete set null,
  session_item_id   uuid references public.experience_practice_items (id) on delete set null,
  activity_type     text not null,
  activity_version  integer not null default 1,
  activity_snapshot jsonb not null default '{}'::jsonb,
  response          jsonb not null default '{}'::jsonb,
  outcome           text not null check (outcome in ('correct', 'partial', 'incorrect', 'completed', 'needs_review')),
  score             numeric(5, 4) not null default 0 check (score >= 0 and score <= 1),
  max_score         numeric(5, 4) not null default 1 check (max_score > 0),
  feedback          jsonb not null default '{}'::jsonb,
  hints_used        integer not null default 0 check (hints_used >= 0),
  time_spent_ms     integer check (time_spent_ms is null or time_spent_ms between 0 and 3600000),
  evaluation_source text not null default 'deterministic' check (evaluation_source in
                    ('deterministic', 'self_report', 'ai_suggested', 'manual_review')),
  idempotency_key   text not null check (char_length(idempotency_key) between 1 and 160),
  created_at        timestamptz not null default now(),
  unique (user_id, idempotency_key)
);
create index if not exists experience_attempts_user_idx on public.experience_attempts (user_id, created_at desc);
create index if not exists experience_attempts_activity_idx on public.experience_attempts (activity_id, outcome);

create table if not exists public.experience_lesson_progress (
  user_id       uuid not null references public.profiles (id) on delete cascade,
  lesson_id     uuid not null references public.experience_lessons (id) on delete cascade,
  status        text not null default 'in_progress' check (status in ('in_progress', 'completed')),
  blocks_seen   jsonb not null default '[]'::jsonb,
  last_block_id uuid references public.experience_lesson_blocks (id) on delete set null,
  completed_at  timestamptz,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  primary key (user_id, lesson_id)
);

create table if not exists public.experience_gamification (
  user_id        uuid primary key references public.profiles (id) on delete cascade,
  enabled        boolean not null default true,
  xp             integer not null default 0 check (xp >= 0),
  streak_days    integer not null default 0 check (streak_days >= 0),
  last_active_on date,
  achievements   jsonb not null default '[]'::jsonb,
  updated_at     timestamptz not null default now(),
  created_at     timestamptz not null default now()
);

create table if not exists public.experience_achievement_awards (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references public.profiles (id) on delete cascade,
  key         text not null,
  title       text not null,
  description text not null,
  xp_awarded  integer not null default 0 check (xp_awarded >= 0),
  awarded_at  timestamptz not null default now(),
  unique (user_id, key)
);

-- ---------------------------------------------------------------- RLS helpers

alter table public.experience_lessons enable row level security;
alter table public.experience_lesson_versions enable row level security;
alter table public.experience_activities enable row level security;
alter table public.experience_activity_versions enable row level security;
alter table public.experience_lesson_blocks enable row level security;
alter table public.experience_generated_content enable row level security;
alter table public.experience_practice_sessions enable row level security;
alter table public.experience_practice_items enable row level security;
alter table public.experience_attempts enable row level security;
alter table public.experience_lesson_progress enable row level security;
alter table public.experience_gamification enable row level security;
alter table public.experience_achievement_awards enable row level security;

alter table public.experience_lessons force row level security;
alter table public.experience_lesson_versions force row level security;
alter table public.experience_activities force row level security;
alter table public.experience_activity_versions force row level security;
alter table public.experience_lesson_blocks force row level security;
alter table public.experience_generated_content force row level security;
alter table public.experience_practice_sessions force row level security;
alter table public.experience_practice_items force row level security;
alter table public.experience_attempts force row level security;
alter table public.experience_lesson_progress force row level security;
alter table public.experience_gamification force row level security;
alter table public.experience_achievement_awards force row level security;

-- Published content is readable by all signed-in users. Drafts belong to the
-- owner and staff. Only the owner or staff can write lessons and activities.
create policy experience_lessons_select on public.experience_lessons for select to authenticated
  using (status = 'published' or owner_id = auth.uid() or public.is_staff());
create policy experience_lessons_insert on public.experience_lessons for insert to authenticated
  with check (owner_id = auth.uid() or public.is_staff());
create policy experience_lessons_update on public.experience_lessons for update to authenticated
  using (owner_id = auth.uid() or public.is_staff()) with check (owner_id = auth.uid() or public.is_staff());
create policy experience_lessons_delete on public.experience_lessons for delete to authenticated
  using (owner_id = auth.uid() or public.is_admin());

create policy experience_lesson_versions_select on public.experience_lesson_versions for select to authenticated
  using (exists (
    select 1 from public.experience_lessons l
    where l.id = lesson_id and (l.status = 'published' or l.owner_id = auth.uid() or public.is_staff())
  ));
create policy experience_lesson_versions_insert on public.experience_lesson_versions for insert to authenticated
  with check (exists (
    select 1 from public.experience_lessons l
    where l.id = lesson_id and (l.owner_id = auth.uid() or public.is_staff())
  ));

create policy experience_blocks_select on public.experience_lesson_blocks for select to authenticated
  using (exists (
    select 1 from public.experience_lessons l
    where l.id = lesson_id and (l.status = 'published' or l.owner_id = auth.uid() or public.is_staff())
  ));
create policy experience_blocks_write on public.experience_lesson_blocks for all to authenticated
  using (exists (
    select 1 from public.experience_lessons l
    where l.id = lesson_id and (l.owner_id = auth.uid() or public.is_staff())
  )) with check (exists (
    select 1 from public.experience_lessons l
    where l.id = lesson_id and (l.owner_id = auth.uid() or public.is_staff())
  ));

create policy experience_activities_select on public.experience_activities for select to authenticated
  using (status = 'published' or owner_id = auth.uid() or public.is_staff());
create policy experience_activities_insert on public.experience_activities for insert to authenticated
  with check (owner_id = auth.uid() or public.is_staff());
create policy experience_activities_update on public.experience_activities for update to authenticated
  using (owner_id = auth.uid() or public.is_staff()) with check (owner_id = auth.uid() or public.is_staff());
create policy experience_activities_delete on public.experience_activities for delete to authenticated
  using (owner_id = auth.uid() or public.is_admin());

create policy experience_activity_versions_select on public.experience_activity_versions for select to authenticated
  using (exists (
    select 1 from public.experience_activities a
    where a.id = activity_id and (a.status = 'published' or a.owner_id = auth.uid() or public.is_staff())
  ));
create policy experience_activity_versions_insert on public.experience_activity_versions for insert to authenticated
  with check (exists (
    select 1 from public.experience_activities a
    where a.id = activity_id and (a.owner_id = auth.uid() or public.is_staff())
  ));

create policy experience_generated_select on public.experience_generated_content for select to authenticated
  using (user_id = auth.uid() or public.is_staff());
create policy experience_generated_insert on public.experience_generated_content for insert to authenticated
  with check (user_id = auth.uid());
create policy experience_generated_update on public.experience_generated_content for update to authenticated
  using (user_id = auth.uid() or public.is_staff()) with check (user_id = auth.uid() or public.is_staff());

create policy experience_sessions_all on public.experience_practice_sessions for all to authenticated
  using (user_id = auth.uid() or public.is_admin()) with check (user_id = auth.uid());
create policy experience_items_all on public.experience_practice_items for all to authenticated
  using (user_id = auth.uid() or public.is_admin()) with check (user_id = auth.uid());
create policy experience_attempts_select on public.experience_attempts for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
create policy experience_attempts_insert on public.experience_attempts for insert to authenticated
  with check (user_id = auth.uid());
create policy experience_progress_all on public.experience_lesson_progress for all to authenticated
  using (user_id = auth.uid() or public.is_admin()) with check (user_id = auth.uid());
create policy experience_gamification_all on public.experience_gamification for all to authenticated
  using (user_id = auth.uid() or public.is_admin()) with check (user_id = auth.uid());
create policy experience_awards_all on public.experience_achievement_awards for all to authenticated
  using (user_id = auth.uid() or public.is_admin()) with check (user_id = auth.uid());

-- updated_at triggers reuse the existing function.
create trigger experience_lessons_updated before update on public.experience_lessons
  for each row execute function public.set_updated_at();
create trigger experience_activities_updated before update on public.experience_activities
  for each row execute function public.set_updated_at();
create trigger experience_blocks_updated before update on public.experience_lesson_blocks
  for each row execute function public.set_updated_at();
create trigger experience_sessions_updated before update on public.experience_practice_sessions
  for each row execute function public.set_updated_at();
create trigger experience_items_updated before update on public.experience_practice_items
  for each row execute function public.set_updated_at();
create trigger experience_progress_updated before update on public.experience_lesson_progress
  for each row execute function public.set_updated_at();
create trigger experience_gamification_updated before update on public.experience_gamification
  for each row execute function public.set_updated_at();

-- --------------------------------------------------------------- seed lessons
-- Built-in sample lessons use fixed IDs and are published. They are content,
-- not learner data. Progress and attempts are never seeded.

insert into public.experience_lessons
  (id, course_id, objective_id, owner_id, slug, title, summary, subject_area, lesson_type, difficulty, estimated_minutes, status, version)
select '90900000-0000-4000-8000-000000000001'::uuid, c.id,
  (select lo.id from public.learning_objectives lo
   join public.topics t on t.id = lo.topic_id
   join public.units u on u.id = t.unit_id
   join public.modules m on m.id = u.module_id
   where m.course_id = c.id and lo.visibility = 'published' order by m.position, u.position, t.position, lo.position limit 1),
  null, 'interactive-linear-equations', 'Solving Linear Equations Interactively',
  'Build, balance and check solutions with graphs, worked hints and practice.', 'mathematics', 'guided', 1, 20, 'published', 1
from public.courses c where c.slug = 'linear-equations-foundations'
on conflict (id) do nothing;

insert into public.experience_lessons
  (id, course_id, objective_id, owner_id, slug, title, summary, subject_area, lesson_type, difficulty, estimated_minutes, status, version)
select '90900000-0000-4000-8000-000000000002'::uuid, c.id,
  (select lo.id from public.learning_objectives lo
   join public.topics t on t.id = lo.topic_id
   join public.units u on u.id = t.unit_id
   join public.modules m on m.id = u.module_id
   where m.course_id = c.id and lo.visibility = 'published' order by m.position, u.position, t.position, lo.position limit 1),
  null, 'interactive-sql-joins', 'SQL Joins: Read, Write, Debug',
  'Explore join results, fill in clauses and solve a browser-safe coding challenge.', 'programming', 'exploratory', 2, 25, 'published', 1
from public.courses c where c.slug = 'sql-joins-essential'
on conflict (id) do nothing;

insert into public.experience_lessons
  (id, course_id, objective_id, owner_id, slug, title, summary, subject_area, lesson_type, difficulty, estimated_minutes, status, version)
select '90900000-0000-4000-8000-000000000003'::uuid, c.id,
  (select lo.id from public.learning_objectives lo
   join public.topics t on t.id = lo.topic_id
   join public.units u on u.id = t.unit_id
   join public.modules m on m.id = u.module_id
   where m.course_id = c.id and lo.visibility = 'published' order by m.position, u.position, t.position, lo.position limit 1),
  null, 'interactive-music-intervals', 'Music Intervals: Hear, Match, Decide',
  'Match intervals, sort a process and work through a short branching scenario.', 'music', 'guided', 2, 20, 'published', 1
from public.courses c where c.slug = 'music-theory-intervals'
on conflict (id) do nothing;

-- Lesson 1 activities: multiple choice, numerical, ordering.
insert into public.experience_activities
  (id, lesson_id, course_id, objective_id, owner_id, title, instructions, activity_type, difficulty, estimated_minutes, question, answer, hints, status, version)
select '90910000-0000-4000-8000-000000000001'::uuid, l.id, l.course_id, l.objective_id, null,
  'Which step keeps the equation balanced?', 'Choose the best next step for 3x + 5 = 20.', 'multiple_choice', 1, 3,
  '{"prompt":"You have 3x + 5 = 20. Which step keeps the equation balanced?","options":[{"id":"a","text":"Subtract 5 from both sides"},{"id":"b","text":"Subtract 5 from the left side only"},{"id":"c","text":"Divide the left side by 3"}]}'::jsonb,
  '{"correctIds":["a"],"explanation":"If you subtract 5 from one side, you must subtract 5 from the other side too. This gives 3x = 15.","misconceptions":{"b":"Changing only one side breaks the balance. Apply the same operation to both sides.","c":"Dividing only one side breaks the balance, and 5 does not divide evenly by 3. Start by removing +5."}}'::jsonb,
  '[{"level":1,"text":"Think of a balance scale. Whatever you do to one side, do to the other."},{"level":2,"text":"To undo +5, use the inverse operation on both sides."},{"level":3,"text":"Subtract 5 from both sides: 3x + 5 - 5 = 20 - 5."},{"level":4,"text":"Worked example: for 2x + 3 = 11, subtract 3 from both sides to get 2x = 8, then divide by 2."}]'::jsonb,
  'published', 1
from public.experience_lessons l where l.id = '90900000-0000-4000-8000-000000000001' on conflict (id) do nothing;

insert into public.experience_activities
  (id, lesson_id, course_id, objective_id, owner_id, title, instructions, activity_type, difficulty, estimated_minutes, question, answer, hints, status, version)
select '90910000-0000-4000-8000-000000000002'::uuid, l.id, l.course_id, l.objective_id, null,
  'Solve 4x - 7 = 21', 'Enter the value of x. Do not type x = or letters.', 'numerical', 2, 4,
  '{"prompt":"Solve 4x - 7 = 21. Enter the value of x.","placeholder":"x = ?","unit":""}'::jsonb,
  '{"value":7,"tolerance":0.001,"unit":"","unitRequired":false,"steps":[{"step":"Add 7 to both sides","explanation":"4x - 7 + 7 = 21 + 7, so 4x = 28."},{"step":"Divide both sides by 4","explanation":"x = 28 / 4 = 7."}]}'::jsonb,
  '[{"level":1,"text":"First undo the -7."},{"level":2,"text":"Add 7 to both sides so the x term stands alone."},{"level":3,"text":"After adding 7, you have 4x = 28. Now use the inverse of multiplying by 4."},{"level":4,"text":"4x = 28, so x = 7. Check: 4(7) - 7 = 21."}]'::jsonb,
  'published', 1
from public.experience_lessons l where l.id = '90900000-0000-4000-8000-000000000001' on conflict (id) do nothing;

insert into public.experience_activities
  (id, lesson_id, course_id, objective_id, owner_id, title, instructions, activity_type, difficulty, estimated_minutes, question, answer, hints, status, version)
select '90910000-0000-4000-8000-000000000003'::uuid, l.id, l.course_id, l.objective_id, null,
  'Order the solving steps', 'Arrange the steps for solving 5x + 2 = 17 from first to last.', 'ordering', 1, 3,
  '{"items":[{"id":"c","text":"Divide both sides by 5 to get x = 3"},{"id":"a","text":"Subtract 2 from both sides to get 5x = 15"},{"id":"b","text":"Check the answer: 5(3) + 2 = 17"}]}'::jsonb,
  '{"order":["a","c","b"],"explanation":"Undo addition first, then undo multiplication, then check. Check: 5(3) + 2 = 17."}'::jsonb,
  '[{"level":1,"text":"Undo addition and subtraction before multiplication and division."},{"level":2,"text":"Start with the constant +2."},{"level":3,"text":"First subtract 2, then divide by 5."},{"level":4,"text":"5x + 2 = 17 -> 5x = 15 -> x = 3 -> check."}]'::jsonb,
  'published', 1
from public.experience_lessons l where l.id = '90900000-0000-4000-8000-000000000001' on conflict (id) do nothing;

-- Lesson 2 activities: fill blanks, code challenge, true/false, flashcard.
insert into public.experience_activities
  (id, lesson_id, course_id, objective_id, owner_id, title, instructions, activity_type, difficulty, estimated_minutes, question, answer, hints, status, version)
select '90910000-0000-4000-8000-000000000011'::uuid, l.id, l.course_id, l.objective_id, null,
  'Complete the JOIN query', 'Fill both blanks so the query lists every student and their course when a match exists.', 'fill_blanks', 2, 4,
  '{"prompt":"Complete the query: SELECT s.name, c.title FROM students s {{join}} JOIN enrollments e ON s.id = e.student_id {{join2}} JOIN courses c ON c.id = e.course_id;","blanks":[{"id":"join","label":"first join keyword"},{"id":"join2","label":"second join keyword"}]}'::jsonb,
  '{"blanks":[{"id":"join","accepted":["INNER","LEFT"],"caseSensitive":false},{"id":"join2","accepted":["INNER","LEFT"],"caseSensitive":false}],"explanation":"INNER JOIN returns matching rows. LEFT JOIN also keeps unmatched students; either is valid for the stated task here. The keyword must come before JOIN."}'::jsonb,
  '[{"level":1,"text":"Look at the words around each blank."},{"level":2,"text":"A join type such as INNER or LEFT goes before JOIN."},{"level":3,"text":"INNER keeps only matches. LEFT keeps all rows from the left table."},{"level":4,"text":"Example: FROM students s LEFT JOIN enrollments e ON s.id = e.student_id."}]'::jsonb,
  'published', 1
from public.experience_lessons l where l.id = '90900000-0000-4000-8000-000000000002' on conflict (id) do nothing;

insert into public.experience_activities
  (id, lesson_id, course_id, objective_id, owner_id, title, instructions, activity_type, difficulty, estimated_minutes, question, answer, hints, status, version)
select '90910000-0000-4000-8000-000000000012'::uuid, l.id, l.course_id, l.objective_id, null,
  'Code: filter matching rows', 'Write a JavaScript function that takes two arrays and returns the values from left that also appear in right, sorted ascending.', 'code', 3, 8,
  '{"prompt":"Write a function filterMatching(left, right) that returns the values in left that also appear in right, sorted in ascending order. Example: filterMatching([3,1,2],[2,3,5]) returns [2,3].","language":"javascript","starterCode":"function filterMatching(left, right) {\n  // Write your code here\n  return [];\n}","testCases":[{"id":"t1","name":"basic match","args":[[3,1,2],[2,3,5]],"expected":[2,3]},{"id":"t2","name":"no matches","args":[[1,2],[3,4]],"expected":[]},{"id":"t3","name":"duplicates in right","args":[[2,2,1],[2]],"expected":[2,2]}]}'::jsonb,
  '{"referenceSolution":"function filterMatching(left, right) {\n  const set = new Set(right);\n  return left.filter((v) => set.has(v)).sort((a, b) => a - b);\n}","solutionExplanation":"Put the right values in a Set for quick lookups. Filter left, then sort numerically with (a,b) => a-b.","supported":true}'::jsonb,
  '[{"level":1,"text":"You need fast membership checks."},{"level":2,"text":"A Set has an O(1) has() method."},{"level":3,"text":"Filter left with set.has, then sort the result."},{"level":4,"text":"Use sort((a, b) => a - b). Without a compare function, numbers sort as text."}]'::jsonb,
  'published', 1
from public.experience_lessons l where l.id = '90900000-0000-4000-8000-000000000002' on conflict (id) do nothing;

insert into public.experience_activities
  (id, lesson_id, course_id, objective_id, owner_id, title, instructions, activity_type, difficulty, estimated_minutes, question, answer, hints, status, version)
select '90910000-0000-4000-8000-000000000013'::uuid, l.id, l.course_id, l.objective_id, null,
  'INNER JOIN or LEFT JOIN?', 'Decide if the statement is true or false.', 'true_false', 2, 2,
  '{"statement":"A LEFT JOIN keeps every row from the left table, even when no row matches in the right table."}'::jsonb,
  '{"value":true,"explanation":"True. LEFT JOIN keeps left rows and fills right columns with NULL when there is no match.","misconceptions":{"false":"That describes an INNER JOIN. LEFT JOIN keeps unmatched left rows."}}'::jsonb,
  '[{"level":1,"text":"Think about which table gets all its rows kept."},{"level":2,"text":"INNER = only matches. LEFT = all left rows."},{"level":3,"text":"Unmatched left rows appear with NULL right columns."},{"level":4,"text":"LEFT JOIN keeps all rows from the table named before JOIN."}]'::jsonb,
  'published', 1
from public.experience_lessons l where l.id = '90900000-0000-4000-8000-000000000002' on conflict (id) do nothing;

insert into public.experience_activities
  (id, lesson_id, course_id, objective_id, owner_id, title, instructions, activity_type, difficulty, estimated_minutes, question, answer, hints, status, version)
select '90910000-0000-4000-8000-000000000014'::uuid, l.id, l.course_id, l.objective_id, null,
  'Flashcard: what does ON do?', 'Recall the answer, reveal it, then mark known or difficult.', 'flashcard', 1, 2,
  '{"front":"In a SQL JOIN, what does the ON clause do?","back":"ON states the condition that matches rows between the two tables, for example ON s.id = e.student_id."}'::jsonb,
  '{}'::jsonb,
  '[{"level":1,"text":"It is about matching rows."},{"level":2,"text":"It compares a key from each table."},{"level":3,"text":"ON s.id = e.student_id matches the student key."},{"level":4,"text":"ON specifies the join condition between columns of the joined tables."}]'::jsonb,
  'published', 1
from public.experience_lessons l where l.id = '90900000-0000-4000-8000-000000000002' on conflict (id) do nothing;

-- Lesson 3 activities: matching, drag-drop, hotspot, short answer, branching scenario.
insert into public.experience_activities
  (id, lesson_id, course_id, objective_id, owner_id, title, instructions, activity_type, difficulty, estimated_minutes, question, answer, hints, status, version)
select '90910000-0000-4000-8000-000000000021'::uuid, l.id, l.course_id, l.objective_id, null,
  'Match intervals to semitone counts', 'Match each interval with its number of semitones.', 'matching', 2, 4,
  '{"left":[{"id":"l1","text":"Major third"},{"id":"l2","text":"Perfect fifth"},{"id":"l3","text":"Octave"}],"right":[{"id":"r1","text":"7 semitones"},{"id":"r2","text":"4 semitones"},{"id":"r3","text":"12 semitones"}]}'::jsonb,
  '{"matches":{"l1":"r2","l2":"r1","l3":"r3"},"explanation":"Major third = 4, perfect fifth = 7, octave = 12 semitones."}'::jsonb,
  '[{"level":1,"text":"Start with the octave."},{"level":2,"text":"An octave doubles the frequency."},{"level":3,"text":"Octave = 12. Perfect fifth is 7, major third is 4."},{"level":4,"text":"Major third 4, perfect fifth 7, octave 12."}]'::jsonb,
  'published', 1
from public.experience_lessons l where l.id = '90900000-0000-4000-8000-000000000003' on conflict (id) do nothing;

insert into public.experience_activities
  (id, lesson_id, course_id, objective_id, owner_id, title, instructions, activity_type, difficulty, estimated_minutes, question, answer, hints, status, version)
select '90910000-0000-4000-8000-000000000022'::uuid, l.id, l.course_id, l.objective_id, null,
  'Sort intervals into groups', 'Place each interval into the correct group. Use the select menu on each card if you do not use drag and drop.', 'drag_drop', 2, 4,
  '{"categories":[{"id":"small","label":"Smaller than an octave"},{"id":"octave","label":"Exactly an octave"}],"items":[{"id":"i1","text":"Major third"},{"id":"i2","text":"Octave"},{"id":"i3","text":"Perfect fifth"}]}'::jsonb,
  '{"placement":{"i1":"small","i2":"octave","i3":"small"},"explanation":"A major third (4) and a perfect fifth (7) are smaller than 12 semitones. An octave is 12."}'::jsonb,
  '[{"level":1,"text":"An octave has 12 semitones."},{"level":2,"text":"Compare each interval with 12 semitones."},{"level":3,"text":"Major third and perfect fifth are below 12."},{"level":4,"text":"Small: major third, perfect fifth. Octave: octave."}]'::jsonb,
  'published', 1
from public.experience_lessons l where l.id = '90900000-0000-4000-8000-000000000003' on conflict (id) do nothing;

insert into public.experience_activities
  (id, lesson_id, course_id, objective_id, owner_id, title, instructions, activity_type, difficulty, estimated_minutes, question, answer, hints, status, version)
select '90910000-0000-4000-8000-000000000023'::uuid, l.id, l.course_id, l.objective_id, null,
  'Find the interval label', 'Select the label that correctly names the highlighted span.', 'hotspot', 2, 3,
  '{"prompt":"Select the keyboard span that shows an octave.","imageUrl":"/experience/keyboard-octave.svg","altText":"A piano keyboard diagram with three labelled spans: A from C to E, B from C to G, and C from C to the next C.","regions":[{"id":"a","label":"Span A: C to E","x":12,"y":55,"w":16,"h":20},{"id":"b","label":"Span B: C to G","x":12,"y":55,"w":28,"h":20},{"id":"c","label":"Span C: C to the next C","x":12,"y":55,"w":52,"h":20}],"mode":"single"}'::jsonb,
  '{"correctRegionIds":["c"],"explanation":"An octave spans from a note to the next note with the same name, 12 semitones apart."}'::jsonb,
  '[{"level":1,"text":"An octave starts and ends on notes with the same name."},{"level":2,"text":"From C, move 12 semitones to the next C."},{"level":3,"text":"Look at the widest labelled span."},{"level":4,"text":"Span C runs from C to the next C, so it is the octave."}]'::jsonb,
  'published', 1
from public.experience_lessons l where l.id = '90900000-0000-4000-8000-000000000003' on conflict (id) do nothing;

insert into public.experience_activities
  (id, lesson_id, course_id, objective_id, owner_id, title, instructions, activity_type, difficulty, estimated_minutes, question, answer, hints, status, version)
select '90910000-0000-4000-8000-000000000024'::uuid, l.id, l.course_id, l.objective_id, null,
  'Explain the octave in your own words', 'Write one or two sentences. A teacher or AI assistant may review the wording; different wording is not marked wrong.', 'short_answer', 2, 4,
  '{"prompt":"Explain in your own words why an octave sounds like the same note in a higher or lower register.","placeholder":"Use your own words..."}'::jsonb,
  '{"keywords":[{"term":"twelve","synonyms":["12"],"weight":0.25},{"term":"semitones","synonyms":["half steps"],"weight":0.25},{"term":"double","synonyms":["twice","2x","two times"],"weight":0.25},{"term":"frequency","synonyms":["pitch"],"weight":0.25}],"rubric":[{"criterion":"Mentions the interval size of 12 semitones","weight":0.25},{"criterion":"States that frequency doubles","weight":0.25},{"criterion":"Connects this to hearing the same note name","weight":0.5}],"minKeywordsForCredit":1}'::jsonb,
  '[{"level":1,"text":"Think about the number of semitones and the frequency ratio."},{"level":2,"text":"An octave has 12 semitones and doubles frequency."},{"level":3,"text":"The ear hears the doubled frequency as the same note name."},{"level":4,"text":"Example: moving 12 semitones doubles the frequency, so the note keeps its name but sounds higher."}]'::jsonb,
  'published', 1
from public.experience_lessons l where l.id = '90900000-0000-4000-8000-000000000003' on conflict (id) do nothing;

insert into public.experience_activities
  (id, lesson_id, course_id, objective_id, owner_id, title, instructions, activity_type, difficulty, estimated_minutes, question, answer, hints, status, version)
select '90910000-0000-4000-8000-000000000025'::uuid, l.id, l.course_id, l.objective_id, null,
  'Choose how to practise an interval', 'A learner plays C and G together but cannot name the interval. Choose your response.', 'branching_scenario', 2, 5,
  '{"title":"Naming a perfect fifth","startNodeId":"start","nodes":[{"id":"start","text":"A learner plays C and G together and says, I do not know the name. What do you do first?","choices":[{"id":"c1","text":"Tell them it is a perfect fifth and move on","nextId":"explain"},{"id":"c2","text":"Ask them to count semitones from C to G","nextId":"count"},{"id":"c3","text":"Say it is an octave","nextId":"wrong"}]},{"id":"count","text":"They count C to G and get 7 semitones. What next?","choices":[{"id":"c4","text":"Connect 7 semitones to the name perfect fifth","nextId":"end_good"},{"id":"c5","text":"Tell them count again until they guess","nextId":"end_ok"}]},{"id":"explain","text":"They can repeat the name but cannot build it. This is recall without understanding.","choices":[{"id":"c6","text":"Go back and count semitones together","nextId":"end_good"}]},{"id":"wrong","text":"C to the next C is an octave (12 semitones). C to G is not an octave.","choices":[{"id":"c7","text":"Count together from C to G","nextId":"end_good"}]},{"id":"end_good","text":"They connect 7 semitones with the name perfect fifth. Strong understanding step.","end":true,"outcome":"strong"},{"id":"end_ok","text":"Guessing slows learning. Guided counting works better.","end":true,"outcome":"okay"}]}'::jsonb,
  '{"scoringMode":"completion","explanation":"A strong path asks the learner to count semitones and then connects the count to the interval name."}'::jsonb,
  '[{"level":1,"text":"Think about active retrieval and counting."},{"level":2,"text":"Ask the learner to count semitones rather than guess."},{"level":3,"text":"C to G is 7 semitones, a perfect fifth."},{"level":4,"text":"Guided path: ask them to count, then name the interval from the count."}]'::jsonb,
  'published', 1
from public.experience_lessons l where l.id = '90900000-0000-4000-8000-000000000003' on conflict (id) do nothing;

-- Lesson blocks. Math, SQL and music lessons use different sequences.
insert into public.experience_lesson_blocks (id, lesson_id, position, block_type, content, activity_id) values
('90920000-0000-4000-8000-000000000001'::uuid, '90900000-0000-4000-8000-000000000001', 1, 'introduction', '{"title":"Why balance matters","body":"An equation is a balance. Keeping both sides equal lets us find an unknown step by step."}'::jsonb, null),
('90920000-0000-4000-8000-000000000002'::uuid, '90900000-0000-4000-8000-000000000001', 2, 'objectives', '{"items":["Explain why the same operation must apply to both sides.","Solve one-step and two-step linear equations.","Check a solution by substitution."]}'::jsonb, null),
('90920000-0000-4000-8000-000000000003'::uuid, '90900000-0000-4000-8000-000000000001', 3, 'math', '{"latex":"3x + 5 = 20","caption":"Subtract 5 from both sides, then divide by 3."}'::jsonb, null),
('90920000-0000-4000-8000-000000000004'::uuid, '90900000-0000-4000-8000-000000000001', 4, 'graph', '{"kind":"linear","slope":3,"intercept":-15,"xMin":-2,"xMax":8,"yMin":-10,"yMax":20,"label":"y = 3x - 15. Drag the slider for x and notice where y = 0."}'::jsonb, null),
('90920000-0000-4000-8000-000000000005'::uuid, '90900000-0000-4000-8000-000000000001', 5, 'example', '{"title":"Worked example","steps":["2x + 3 = 11","Subtract 3 from both sides: 2x = 8","Divide both sides by 2: x = 4","Check: 2(4) + 3 = 11"]}'::jsonb, null),
('90920000-0000-4000-8000-000000000006'::uuid, '90900000-0000-4000-8000-000000000001', 6, 'activity', '{}'::jsonb, '90910000-0000-4000-8000-000000000001'::uuid),
('90920000-0000-4000-8000-000000000007'::uuid, '90900000-0000-4000-8000-000000000001', 7, 'activity', '{}'::jsonb, '90910000-0000-4000-8000-000000000002'::uuid),
('90920000-0000-4000-8000-000000000008'::uuid, '90900000-0000-4000-8000-000000000001', 8, 'activity', '{}'::jsonb, '90910000-0000-4000-8000-000000000003'::uuid),
('90920000-0000-4000-8000-000000000009'::uuid, '90900000-0000-4000-8000-000000000001', 9, 'takeaways', '{"items":["Do the same operation to both sides.","Undo addition before multiplication.","Always check by substitution."]}'::jsonb, null),
('90920000-0000-4000-8000-000000000010'::uuid, '90900000-0000-4000-8000-000000000001', 10, 'reflection', '{"prompt":"Which step do you find easiest to forget, and how will you check it next time?"}'::jsonb, null),
('90920000-0000-4000-8000-000000000011'::uuid, '90900000-0000-4000-8000-000000000002', 1, 'introduction', '{"title":"Joins connect tables","body":"A join matches rows from two tables using a related key. The join type decides what happens when no row matches."}'::jsonb, null),
('90920000-0000-4000-8000-000000000012'::uuid, '90900000-0000-4000-8000-000000000002', 2, 'code', '{"language":"sql","code":"SELECT s.name, c.title\nFROM students s\nLEFT JOIN enrollments e ON s.id = e.student_id\nLEFT JOIN courses c ON c.id = e.course_id;","caption":"A LEFT JOIN keeps all students, even those without an enrollment."}'::jsonb, null),
('90920000-0000-4000-8000-000000000013'::uuid, '90900000-0000-4000-8000-000000000002', 3, 'activity', '{}'::jsonb, '90910000-0000-4000-8000-000000000011'::uuid),
('90920000-0000-4000-8000-000000000014'::uuid, '90900000-0000-4000-8000-000000000002', 4, 'activity', '{}'::jsonb, '90910000-0000-4000-8000-000000000013'::uuid),
('90920000-0000-4000-8000-000000000015'::uuid, '90900000-0000-4000-8000-000000000002', 5, 'activity', '{}'::jsonb, '90910000-0000-4000-8000-000000000012'::uuid),
('90920000-0000-4000-8000-000000000016'::uuid, '90900000-0000-4000-8000-000000000002', 6, 'activity', '{}'::jsonb, '90910000-0000-4000-8000-000000000014'::uuid),
('90920000-0000-4000-8000-000000000017'::uuid, '90900000-0000-4000-8000-000000000002', 7, 'takeaways', '{"items":["INNER JOIN keeps only matching rows.","LEFT JOIN keeps all left rows.","ON states the match condition."]}'::jsonb, null),
('90920000-0000-4000-8000-000000000021'::uuid, '90900000-0000-4000-8000-000000000003', 1, 'introduction', '{"title":"Intervals are distances in pitch","body":"An interval is the distance between two notes, measured in semitones. The distance helps explain why notes sound close, tense or like the same note."}'::jsonb, null),
('90920000-0000-4000-8000-000000000022'::uuid, '90900000-0000-4000-8000-000000000003', 2, 'activity', '{}'::jsonb, '90910000-0000-4000-8000-000000000023'::uuid),
('90920000-0000-4000-8000-000000000023'::uuid, '90900000-0000-4000-8000-000000000003', 3, 'activity', '{}'::jsonb, '90910000-0000-4000-8000-000000000021'::uuid),
('90920000-0000-4000-8000-000000000024'::uuid, '90900000-0000-4000-8000-000000000003', 4, 'activity', '{}'::jsonb, '90910000-0000-4000-8000-000000000022'::uuid),
('90920000-0000-4000-8000-000000000025'::uuid, '90900000-0000-4000-8000-000000000003', 5, 'activity', '{}'::jsonb, '90910000-0000-4000-8000-000000000024'::uuid),
('90920000-0000-4000-8000-000000000026'::uuid, '90900000-0000-4000-8000-000000000003', 6, 'activity', '{}'::jsonb, '90910000-0000-4000-8000-000000000025'::uuid),
('90920000-0000-4000-8000-000000000027'::uuid, '90900000-0000-4000-8000-000000000003', 7, 'takeaways', '{"items":["A major third is 4 semitones.","A perfect fifth is 7 semitones.","An octave is 12 semitones and doubles frequency."]}'::jsonb, null)
on conflict (id) do nothing;
