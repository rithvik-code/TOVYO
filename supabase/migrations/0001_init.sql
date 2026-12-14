-- TOVYO — initial schema
-- Phase 05. One migration, applied in order. Every table has RLS enabled and a
-- policy set, so the anon key cannot read another learner's rows.
--
-- Run against a Supabase project with:  supabase db push
-- Or by hand with psql inside a transaction.

-- gen_random_uuid() is in core PostgreSQL from version 13, so no extension is
-- needed. Supabase also provides pgcrypto if a future migration wants it.

-- ---------------------------------------------------------------- profiles

create table if not exists public.profiles (
  id                 uuid primary key references auth.users (id) on delete cascade,
  display_name       text,
  avatar_url         text,
  locale             text not null default 'en',
  timezone           text not null default 'UTC',
  role               text not null default 'learner'
                     check (role in ('learner', 'support', 'admin', 'system')),
  status             text not null default 'active'
                     check (status in ('active', 'pending_deletion')),
  adult_confirmed_at timestamptz,
  terms_accepted_at  timestamptz,
  onboarding_completed_at timestamptz,
  scheduled_deletion_at   timestamptz,
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now()
);

comment on table public.profiles is 'One row per auth user. Created by trigger.';

-- ------------------------------------------------------- user_preferences

create table if not exists public.user_preferences (
  user_id           uuid primary key references public.profiles (id) on delete cascade,
  theme             text not null default 'system' check (theme in ('light', 'dark', 'system')),
  reduced_motion    boolean not null default false,
  explanation_level text not null default 'standard'
                    check (explanation_level in ('simpler', 'standard', 'formal')),
  daily_minutes     integer not null default 20 check (daily_minutes in (10, 20, 30, 60)),
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);

-- ---------------------------------------------- notification_preferences

create table if not exists public.notification_preferences (
  user_id        uuid primary key references public.profiles (id) on delete cascade,
  email_plan     boolean not null default true,
  email_review   boolean not null default true,
  email_weekly   boolean not null default true,
  email_product  boolean not null default false,
  in_app_plan    boolean not null default true,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);

-- -------------------------------------------------------- learning_goals

create table if not exists public.learning_goals (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references public.profiles (id) on delete cascade,
  title         text not null check (char_length(title) between 3 and 120),
  kind          text not null check (kind in ('exam', 'subject', 'skill', 'curiosity')),
  target_date   date,
  daily_minutes integer not null default 20 check (daily_minutes in (10, 20, 30, 60)),
  status        text not null default 'active' check (status in ('active', 'paused', 'done')),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

create index if not exists learning_goals_user_status_idx
  on public.learning_goals (user_id, status, created_at desc);

-- One active goal per learner. A partial unique index keeps the rule in the
-- database instead of trusting the user interface.
create unique index if not exists learning_goals_one_active_idx
  on public.learning_goals (user_id) where status = 'active';

-- --------------------------------------------------------- user_interests

create table if not exists public.user_interests (
  user_id    uuid not null references public.profiles (id) on delete cascade,
  subject    text not null check (subject in (
               'mathematics', 'sciences', 'computing', 'languages',
               'humanities', 'business', 'arts', 'professional')),
  level      text not null default 'new' check (level in ('new', 'some', 'confident')),
  created_at timestamptz not null default now(),
  primary key (user_id, subject)
);

-- ------------------------------------------------------- onboarding_state

create table if not exists public.onboarding_state (
  user_id      uuid primary key references public.profiles (id) on delete cascade,
  step         integer not null default 1 check (step between 1 and 6),
  answers      jsonb not null default '{}'::jsonb,
  completed_at timestamptz,
  updated_at   timestamptz not null default now()
);

-- ------------------------------------------------------------- functions

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

do $$
declare
  t text;
begin
  foreach t in array array[
    'profiles', 'user_preferences', 'notification_preferences',
    'learning_goals', 'onboarding_state'
  ]
  loop
    execute format(
      'drop trigger if exists %I_set_updated_at on public.%I', t, t);
    execute format(
      'create trigger %I_set_updated_at before update on public.%I
       for each row execute function public.set_updated_at()', t, t);
  end loop;
end;
$$;

-- Create the profile row, preferences and notification defaults for a new user.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, display_name, adult_confirmed_at, terms_accepted_at)
  values (
    new.id,
    nullif(new.raw_user_meta_data ->> 'display_name', ''),
    case when (new.raw_user_meta_data ->> 'adult_confirmed')::boolean then now() end,
    case when new.raw_user_meta_data ->> 'terms_accepted_at' is not null
         then (new.raw_user_meta_data ->> 'terms_accepted_at')::timestamptz end
  )
  on conflict (id) do nothing;

  insert into public.user_preferences (user_id) values (new.id)
  on conflict (user_id) do nothing;

  insert into public.notification_preferences (user_id) values (new.id)
  on conflict (user_id) do nothing;

  insert into public.onboarding_state (user_id) values (new.id)
  on conflict (user_id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- --------------------------------------------------------------- indexes

create index if not exists profiles_status_idx on public.profiles (status);
create index if not exists user_interests_subject_idx on public.user_interests (subject);

-- ------------------------------------------------------------------- RLS
-- Every table is owner-only. The service role bypasses RLS for admin work.

alter table public.profiles                 enable row level security;
alter table public.user_preferences         enable row level security;
alter table public.notification_preferences enable row level security;
alter table public.learning_goals           enable row level security;
alter table public.user_interests           enable row level security;
alter table public.onboarding_state         enable row level security;

alter table public.profiles                 force row level security;
alter table public.user_preferences         force row level security;
alter table public.notification_preferences force row level security;
alter table public.learning_goals           force row level security;
alter table public.user_interests           force row level security;
alter table public.onboarding_state         force row level security;

-- profiles: read and update own row. There is no insert policy: the trigger
-- owns row creation, so a client cannot create a profile for someone else.
drop policy if exists profiles_select_own on public.profiles;
create policy profiles_select_own on public.profiles
  for select to authenticated
  using ((select auth.uid()) = id);

drop policy if exists profiles_update_own on public.profiles;
create policy profiles_update_own on public.profiles
  for update to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

-- user_preferences
drop policy if exists preferences_select_own on public.user_preferences;
create policy preferences_select_own on public.user_preferences
  for select to authenticated using ((select auth.uid()) = user_id);

drop policy if exists preferences_insert_own on public.user_preferences;
create policy preferences_insert_own on public.user_preferences
  for insert to authenticated with check ((select auth.uid()) = user_id);

drop policy if exists preferences_update_own on public.user_preferences;
create policy preferences_update_own on public.user_preferences
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- notification_preferences
drop policy if exists notifications_select_own on public.notification_preferences;
create policy notifications_select_own on public.notification_preferences
  for select to authenticated using ((select auth.uid()) = user_id);

drop policy if exists notifications_insert_own on public.notification_preferences;
create policy notifications_insert_own on public.notification_preferences
  for insert to authenticated with check ((select auth.uid()) = user_id);

drop policy if exists notifications_update_own on public.notification_preferences;
create policy notifications_update_own on public.notification_preferences
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- learning_goals
drop policy if exists goals_select_own on public.learning_goals;
create policy goals_select_own on public.learning_goals
  for select to authenticated using ((select auth.uid()) = user_id);

drop policy if exists goals_insert_own on public.learning_goals;
create policy goals_insert_own on public.learning_goals
  for insert to authenticated with check ((select auth.uid()) = user_id);

drop policy if exists goals_update_own on public.learning_goals;
create policy goals_update_own on public.learning_goals
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists goals_delete_own on public.learning_goals;
create policy goals_delete_own on public.learning_goals
  for delete to authenticated using ((select auth.uid()) = user_id);

-- user_interests
drop policy if exists interests_select_own on public.user_interests;
create policy interests_select_own on public.user_interests
  for select to authenticated using ((select auth.uid()) = user_id);

drop policy if exists interests_insert_own on public.user_interests;
create policy interests_insert_own on public.user_interests
  for insert to authenticated with check ((select auth.uid()) = user_id);

drop policy if exists interests_delete_own on public.user_interests;
create policy interests_delete_own on public.user_interests
  for delete to authenticated using ((select auth.uid()) = user_id);

-- onboarding_state
drop policy if exists onboarding_select_own on public.onboarding_state;
create policy onboarding_select_own on public.onboarding_state
  for select to authenticated using ((select auth.uid()) = user_id);

drop policy if exists onboarding_insert_own on public.onboarding_state;
create policy onboarding_insert_own on public.onboarding_state
  for insert to authenticated with check ((select auth.uid()) = user_id);

drop policy if exists onboarding_update_own on public.onboarding_state;
create policy onboarding_update_own on public.onboarding_state
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
