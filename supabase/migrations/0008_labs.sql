-- Phase 11: TOVYO Labs — interactive simulation and experiment universe.
-- 16 new tables, forced RLS, triggers, seeds. Reuses profiles, roles and the
-- existing learning event and AI systems. No learner answer logic lives here.

create table if not exists public.lab_categories (
  id          uuid primary key default gen_random_uuid(),
  slug        text not null unique check (slug ~ '^[a-z0-9-]{2,60}$'),
  title       text not null check (char_length(title) between 2 and 80),
  description text not null default '',
  colour      text not null default '#2563eb',
  icon        text not null default 'atom',
  position    integer not null default 0,
  created_at  timestamptz not null default now()
);

create table if not exists public.labs (
  id            uuid primary key default gen_random_uuid(),
  slug          text not null unique check (slug ~ '^[a-z0-9-]{2,60}$'),
  title         text not null check (char_length(title) between 2 and 120),
  description   text not null default '',
  category_slug text not null references public.lab_categories (slug) on update cascade,
  icon          text not null default 'flask',
  accent        text not null default '#2563eb',
  position      integer not null default 0,
  created_at    timestamptz not null default now()
);

create table if not exists public.simulations (
  id                  uuid primary key default gen_random_uuid(),
  slug                text not null unique check (slug ~ '^[a-z0-9-]{2,80}$'),
  owner_id            uuid references public.profiles (id) on delete set null,
  category_slug       text not null references public.lab_categories (slug) on update cascade,
  title               text not null check (char_length(title) between 3 and 140),
  summary             text not null default '',
  subject             text not null default '',
  topic               text not null default '',
  level               text not null default 'secondary' check (level in ('middle','secondary','high_school','undergraduate','graduate','all')),
  sim_type            text not null default 'simulation' check (sim_type in ('simulation','experiment','explorer','builder','model','game')),
  engine              text not null default 'svg2d' check (engine in ('svg2d','canvas2d','webgl','three','explorer','builder')),
  model_key           text not null check (model_key ~ '^[a-z0-9_]{2,60}$'),
  config              jsonb not null default '{}'::jsonb,
  objectives          jsonb not null default '[]'::jsonb,
  prerequisites       jsonb not null default '[]'::jsonb,
  tags                jsonb not null default '[]'::jsonb,
  controls            jsonb not null default '[]'::jsonb,
  learning_outcomes   jsonb not null default '[]'::jsonb,
  source_refs         jsonb not null default '[]'::jsonb,
  verification_status text not null default 'illustrative' check (verification_status in ('illustrative','checked_against_closed_form','reviewed','unverified')),
  version             integer not null default 1 check (version >= 1),
  licence             text not null default 'CC-BY-4.0',
  status              text not null default 'draft' check (status in ('draft','awaiting_review','published','archived')),
  ai_generated        boolean not null default false,
  published_at        timestamptz,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  check (char_length(config::text) <= 20000)
);
create index if not exists simulations_category_idx on public.simulations (category_slug, status);
create index if not exists simulations_owner_idx on public.simulations (owner_id, updated_at desc);
create index if not exists simulations_status_idx on public.simulations (status, updated_at desc);

create table if not exists public.simulation_versions (
  id            uuid primary key default gen_random_uuid(),
  simulation_id uuid not null references public.simulations (id) on delete cascade,
  version       integer not null check (version >= 1),
  snapshot      jsonb not null default '{}'::jsonb,
  created_by    uuid references public.profiles (id) on delete set null,
  created_at    timestamptz not null default now(),
  unique (simulation_id, version)
);

create table if not exists public.simulation_parameters (
  id            uuid primary key default gen_random_uuid(),
  simulation_id uuid not null references public.simulations (id) on delete cascade,
  key           text not null check (key ~ '^[a-zA-Z0-9_]{1,40}$'),
  label         text not null,
  unit          text not null default '',
  min_value     numeric,
  max_value     numeric,
  step_value    numeric,
  default_value numeric,
  description   text not null default '',
  position      integer not null default 0,
  unique (simulation_id, key)
);

create table if not exists public.simulation_assets (
  id            uuid primary key default gen_random_uuid(),
  simulation_id uuid not null references public.simulations (id) on delete cascade,
  owner_id      uuid references public.profiles (id) on delete set null,
  kind          text not null default 'image' check (kind in ('image','model','data','other')),
  name          text not null check (char_length(name) between 1 and 160),
  url           text not null check (url ~ '^(https://|/)' and char_length(url) <= 800),
  mime          text not null default '',
  size_bytes    integer not null default 0 check (size_bytes between 0 and 50000000),
  licence       text not null default '',
  created_at    timestamptz not null default now()
);

create table if not exists public.simulation_licenses (
  id            uuid primary key default gen_random_uuid(),
  simulation_id uuid references public.simulations (id) on delete cascade,
  asset_name    text not null,
  licence       text not null,
  source_url    text not null default '',
  attribution   text not null default '',
  commercial_use boolean not null default true,
  notes         text not null default '',
  created_at    timestamptz not null default now()
);

create table if not exists public.experiment_templates (
  id             uuid primary key default gen_random_uuid(),
  simulation_id  uuid references public.simulations (id) on delete set null,
  owner_id       uuid references public.profiles (id) on delete set null,
  title          text not null check (char_length(title) between 3 and 140),
  prompt         text not null default '',
  default_params jsonb not null default '{}'::jsonb,
  challenge      jsonb not null default '{}'::jsonb,
  created_at     timestamptz not null default now()
);

create table if not exists public.experiment_sessions (
  id              uuid primary key default gen_random_uuid(),
  simulation_id   uuid references public.simulations (id) on delete set null,
  simulation_slug text not null,
  user_id         uuid not null references public.profiles (id) on delete cascade,
  title           text not null check (char_length(title) between 1 and 160),
  hypothesis      text not null default '' check (char_length(hypothesis) <= 2000),
  status          text not null default 'active' check (status in ('active','completed','archived')),
  params_snapshot jsonb not null default '{}'::jsonb,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now()
);
create index if not exists experiment_sessions_user_idx on public.experiment_sessions (user_id, updated_at desc);

create table if not exists public.experiment_runs (
  id               uuid primary key default gen_random_uuid(),
  session_id       uuid not null references public.experiment_sessions (id) on delete cascade,
  user_id          uuid not null references public.profiles (id) on delete cascade,
  simulation_slug  text not null,
  label            text not null default 'Run',
  params           jsonb not null default '{}'::jsonb,
  outputs          jsonb not null default '{}'::jsonb,
  duration_seconds numeric(10, 2) not null default 0,
  seed             bigint,
  notes            text not null default '' check (char_length(notes) <= 2000),
  created_at       timestamptz not null default now()
);
create index if not exists experiment_runs_session_idx on public.experiment_runs (session_id, created_at);

create table if not exists public.experiment_observations (
  id            uuid primary key default gen_random_uuid(),
  run_id        uuid references public.experiment_runs (id) on delete cascade,
  session_id    uuid not null references public.experiment_sessions (id) on delete cascade,
  user_id       uuid not null references public.profiles (id) on delete cascade,
  kind          text not null default 'text' check (kind in ('text','measurement','question')),
  label         text not null check (char_length(label) between 1 and 160),
  value_text    text not null default '' check (char_length(value_text) <= 4000),
  value_numeric numeric,
  unit          text not null default '',
  created_at    timestamptz not null default now()
);
create index if not exists experiment_observations_session_idx on public.experiment_observations (session_id, created_at);

create table if not exists public.experiment_notebooks (
  id            uuid primary key default gen_random_uuid(),
  session_id    uuid not null unique references public.experiment_sessions (id) on delete cascade,
  user_id       uuid not null references public.profiles (id) on delete cascade,
  title         text not null default 'Experiment notebook',
  content       jsonb not null default '{}'::jsonb check (char_length(content::text) <= 60000),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

create table if not exists public.experiment_results (
  id               uuid primary key default gen_random_uuid(),
  session_id       uuid not null references public.experiment_sessions (id) on delete cascade,
  user_id          uuid not null references public.profiles (id) on delete cascade,
  conclusion       text not null default '' check (char_length(conclusion) <= 4000),
  reflection       jsonb not null default '{}'::jsonb,
  challenge_passed boolean not null default false,
  created_at       timestamptz not null default now()
);

create table if not exists public.simulation_completions (
  id                   uuid primary key default gen_random_uuid(),
  simulation_id        uuid references public.simulations (id) on delete set null,
  simulation_slug      text not null,
  user_id              uuid not null references public.profiles (id) on delete cascade,
  session_id           uuid references public.experiment_sessions (id) on delete set null,
  objectives_completed jsonb not null default '[]'::jsonb,
  challenge_level      text not null default 'beginner' check (challenge_level in ('beginner','explorer','investigator','advanced','researcher')),
  completed_at         timestamptz not null default now(),
  unique (user_id, session_id, simulation_slug)
);
create index if not exists simulation_completions_user_idx on public.simulation_completions (user_id, completed_at desc);

create table if not exists public.simulation_reviews (
  id            uuid primary key default gen_random_uuid(),
  simulation_id uuid not null references public.simulations (id) on delete cascade,
  reviewer_id   uuid references public.profiles (id) on delete set null,
  decision      text not null check (decision in ('approved','changes_requested','rejected')),
  notes         text not null default '' check (char_length(notes) <= 4000),
  created_at    timestamptz not null default now()
);

create table if not exists public.simulation_audit_logs (
  id            uuid primary key default gen_random_uuid(),
  simulation_id uuid references public.simulations (id) on delete set null,
  actor_id      uuid references public.profiles (id) on delete set null,
  action        text not null check (char_length(action) between 2 and 60),
  detail        jsonb not null default '{}'::jsonb,
  created_at    timestamptz not null default now()
);

-- Triggers --------------------------------------------------------------
create or replace function public.labs_touch_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;
drop trigger if exists simulations_touch on public.simulations;
create trigger simulations_touch before update on public.simulations for each row execute function public.labs_touch_updated_at();
drop trigger if exists experiment_sessions_touch on public.experiment_sessions;
create trigger experiment_sessions_touch before update on public.experiment_sessions for each row execute function public.labs_touch_updated_at();
drop trigger if exists experiment_notebooks_touch on public.experiment_notebooks;
create trigger experiment_notebooks_touch before update on public.experiment_notebooks for each row execute function public.labs_touch_updated_at();

-- Keep a version snapshot when an authored simulation changes.
create or replace function public.simulations_snapshot_version()
returns trigger language plpgsql security definer set search_path = public, pg_temp as $$
begin
  if tg_op = 'UPDATE' and (old.title is distinct from new.title or old.config is distinct from new.config or old.model_key is distinct from new.model_key or old.objectives is distinct from new.objectives or old.status is distinct from new.status or old.version is distinct from new.version) then
    insert into public.simulation_versions (simulation_id, version, snapshot, created_by)
    values (old.id, old.version, jsonb_build_object('title', old.title, 'summary', old.summary, 'model_key', old.model_key, 'config', old.config, 'status', old.status, 'version', old.version), auth.uid())
    on conflict (simulation_id, version) do nothing;
  end if;
  return new;
end;
$$;
drop trigger if exists simulations_version_snapshot on public.simulations;
create trigger simulations_version_snapshot after update on public.simulations for each row execute function public.simulations_snapshot_version();

-- RLS -------------------------------------------------------------------
alter table public.lab_categories enable row level security;
alter table public.lab_categories force row level security;
alter table public.labs enable row level security;
alter table public.labs force row level security;
alter table public.simulations enable row level security;
alter table public.simulations force row level security;
alter table public.simulation_versions enable row level security;
alter table public.simulation_versions force row level security;
alter table public.simulation_parameters enable row level security;
alter table public.simulation_parameters force row level security;
alter table public.simulation_assets enable row level security;
alter table public.simulation_assets force row level security;
alter table public.simulation_licenses enable row level security;
alter table public.simulation_licenses force row level security;
alter table public.experiment_templates enable row level security;
alter table public.experiment_templates force row level security;
alter table public.experiment_sessions enable row level security;
alter table public.experiment_sessions force row level security;
alter table public.experiment_runs enable row level security;
alter table public.experiment_runs force row level security;
alter table public.experiment_observations enable row level security;
alter table public.experiment_observations force row level security;
alter table public.experiment_notebooks enable row level security;
alter table public.experiment_notebooks force row level security;
alter table public.experiment_results enable row level security;
alter table public.experiment_results force row level security;
alter table public.simulation_completions enable row level security;
alter table public.simulation_completions force row level security;
alter table public.simulation_reviews enable row level security;
alter table public.simulation_reviews force row level security;
alter table public.simulation_audit_logs enable row level security;
alter table public.simulation_audit_logs force row level security;

create policy lab_categories_read on public.lab_categories for select to authenticated using (true);
create policy lab_categories_staff_write on public.lab_categories for all to authenticated
  using (public.is_staff()) with check (public.is_staff());

create policy labs_read on public.labs for select to authenticated using (true);
create policy labs_staff_write on public.labs for all to authenticated
  using (public.is_staff()) with check (public.is_staff());

create policy simulations_read on public.simulations for select to authenticated
  using (status = 'published' or owner_id = auth.uid() or public.is_staff());
create policy simulations_owner_insert on public.simulations for insert to authenticated
  with check (owner_id = auth.uid() or public.is_staff());
create policy simulations_owner_update on public.simulations for update to authenticated
  using (owner_id = auth.uid() or public.is_staff()) with check (owner_id = auth.uid() or public.is_staff());
create policy simulations_owner_delete on public.simulations for delete to authenticated
  using (owner_id = auth.uid() or public.is_admin());

create policy simulation_versions_select on public.simulation_versions for select to authenticated
  using (exists (select 1 from public.simulations s where s.id = simulation_id and (s.status = 'published' or s.owner_id = auth.uid() or public.is_staff())));

create policy simulation_parameters_select on public.simulation_parameters for select to authenticated
  using (exists (select 1 from public.simulations s where s.id = simulation_id and (s.status = 'published' or s.owner_id = auth.uid() or public.is_staff())));
create policy simulation_parameters_write on public.simulation_parameters for all to authenticated
  using (exists (select 1 from public.simulations s where s.id = simulation_id and (s.owner_id = auth.uid() or public.is_staff())))
  with check (exists (select 1 from public.simulations s where s.id = simulation_id and (s.owner_id = auth.uid() or public.is_staff())));

create policy simulation_assets_select on public.simulation_assets for select to authenticated
  using (exists (select 1 from public.simulations s where s.id = simulation_id and (s.status = 'published' or s.owner_id = auth.uid() or public.is_staff())));
create policy simulation_assets_write on public.simulation_assets for all to authenticated
  using (exists (select 1 from public.simulations s where s.id = simulation_id and (s.owner_id = auth.uid() or public.is_staff())))
  with check (owner_id = auth.uid() and exists (select 1 from public.simulations s where s.id = simulation_id and (s.owner_id = auth.uid() or public.is_staff())));

create policy simulation_licenses_select on public.simulation_licenses for select to authenticated
  using (simulation_id is null or exists (select 1 from public.simulations s where s.id = simulation_id and (s.status = 'published' or s.owner_id = auth.uid() or public.is_staff())));
create policy simulation_licenses_write on public.simulation_licenses for all to authenticated
  using (public.is_staff() or exists (select 1 from public.simulations s where s.id = simulation_id and s.owner_id = auth.uid()))
  with check (public.is_staff() or exists (select 1 from public.simulations s where s.id = simulation_id and s.owner_id = auth.uid()));

create policy experiment_templates_read on public.experiment_templates for select to authenticated using (true);
create policy experiment_templates_write on public.experiment_templates for all to authenticated
  using (owner_id = auth.uid() or public.is_staff()) with check (owner_id = auth.uid() or public.is_staff());

create policy experiment_sessions_select on public.experiment_sessions for select to authenticated
  using (user_id = auth.uid() or public.is_staff());
create policy experiment_sessions_insert on public.experiment_sessions for insert to authenticated
  with check (user_id = auth.uid());
create policy experiment_sessions_update on public.experiment_sessions for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy experiment_sessions_delete on public.experiment_sessions for delete to authenticated
  using (user_id = auth.uid() or public.is_admin());

create policy experiment_runs_select on public.experiment_runs for select to authenticated
  using (user_id = auth.uid() or public.is_staff());
create policy experiment_runs_insert on public.experiment_runs for insert to authenticated
  with check (user_id = auth.uid() and exists (select 1 from public.experiment_sessions s where s.id = session_id and s.user_id = auth.uid()));
create policy experiment_runs_update on public.experiment_runs for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy experiment_runs_delete on public.experiment_runs for delete to authenticated
  using (user_id = auth.uid() or public.is_admin());

create policy experiment_observations_select on public.experiment_observations for select to authenticated
  using (user_id = auth.uid() or public.is_staff());
create policy experiment_observations_insert on public.experiment_observations for insert to authenticated
  with check (user_id = auth.uid() and exists (select 1 from public.experiment_sessions s where s.id = session_id and s.user_id = auth.uid()));
create policy experiment_observations_update on public.experiment_observations for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy experiment_observations_delete on public.experiment_observations for delete to authenticated
  using (user_id = auth.uid() or public.is_admin());

create policy experiment_notebooks_select on public.experiment_notebooks for select to authenticated
  using (user_id = auth.uid() or public.is_staff());
create policy experiment_notebooks_insert on public.experiment_notebooks for insert to authenticated
  with check (user_id = auth.uid() and exists (select 1 from public.experiment_sessions s where s.id = session_id and s.user_id = auth.uid()));
create policy experiment_notebooks_update on public.experiment_notebooks for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy experiment_notebooks_delete on public.experiment_notebooks for delete to authenticated
  using (user_id = auth.uid() or public.is_admin());

create policy experiment_results_select on public.experiment_results for select to authenticated
  using (user_id = auth.uid() or public.is_staff());
create policy experiment_results_insert on public.experiment_results for insert to authenticated
  with check (user_id = auth.uid() and exists (select 1 from public.experiment_sessions s where s.id = session_id and s.user_id = auth.uid()));

create policy simulation_completions_select on public.simulation_completions for select to authenticated
  using (user_id = auth.uid() or public.is_staff());
create policy simulation_completions_insert on public.simulation_completions for insert to authenticated
  with check (user_id = auth.uid() and (session_id is null or exists (select 1 from public.experiment_sessions s where s.id = session_id and s.user_id = auth.uid())));

create policy simulation_reviews_select on public.simulation_reviews for select to authenticated
  using (public.is_staff() or exists (select 1 from public.simulations s where s.id = simulation_id and s.owner_id = auth.uid()));
create policy simulation_reviews_insert on public.simulation_reviews for insert to authenticated
  with check (reviewer_id = auth.uid() and (public.is_staff() or exists (select 1 from public.simulations s where s.id = simulation_id and s.owner_id = auth.uid())));

create policy simulation_audit_logs_select on public.simulation_audit_logs for select to authenticated
  using (public.is_staff() or exists (select 1 from public.simulations s where s.id = simulation_id and s.owner_id = auth.uid()));
create policy simulation_audit_logs_insert on public.simulation_audit_logs for insert to authenticated
  with check (actor_id = auth.uid() and (public.is_staff() or exists (select 1 from public.simulations s where s.id = simulation_id and s.owner_id = auth.uid())));

-- Seeds -----------------------------------------------------------------
insert into public.lab_categories (id, slug, title, description, colour, icon, position) values
  ('7c000000-0000-4000-8000-000000000001', 'physics', 'Physics', 'Motion, forces, waves, electricity and heat.', '#2563eb', 'atom', 1),
  ('7c000000-0000-4000-8000-000000000002', 'chemistry', 'Chemistry', 'Atoms, molecules, reactions and equilibrium.', '#db2777', 'flask', 2),
  ('7c000000-0000-4000-8000-000000000003', 'biology', 'Biology', 'Cells, genetics, ecosystems and life.', '#16a34a', 'leaf', 3),
  ('7c000000-0000-4000-8000-000000000004', 'mathematics', 'Mathematics', 'Graphs, geometry, algebra and probability.', '#7c3aed', 'graph', 4),
  ('7c000000-0000-4000-8000-000000000005', 'astronomy', 'Astronomy and Space', 'Orbits, Moon phases, seasons and the night sky.', '#0f172a', 'orbit', 5),
  ('7c000000-0000-4000-8000-000000000006', 'computer-science', 'Computer Science', 'Logic gates, processors and caches.', '#0891b2', 'chip', 6),
  ('7c000000-0000-4000-8000-000000000007', 'electronics', 'Electronics and Electrical', 'Circuits, current and signal tools.', '#ea580c', 'bolt', 7),
  ('7c000000-0000-4000-8000-000000000008', 'mechanical-engineering', 'Mechanical Engineering', 'Gears, linkages and robots.', '#64748b', 'gear', 8),
  ('7c000000-0000-4000-8000-000000000009', 'civil-engineering', 'Civil Engineering', 'Beams, loads and structures.', '#a16207', 'bridge', 9),
  ('7c000000-0000-4000-8000-00000000000a', 'environmental-science', 'Environmental Science', 'Climate, carbon and ecosystems.', '#15803d', 'globe', 10),
  ('7c000000-0000-4000-8000-00000000000b', 'earth-science', 'Earth Science', 'Day length, tilt and the seasons.', '#0369a1', 'sun', 11),
  ('7c000000-0000-4000-8000-00000000000c', 'economics-finance', 'Economics and Finance', 'Growth, interest and inflation.', '#b45309', 'coin', 12),
  ('7c000000-0000-4000-8000-00000000000d', 'statistics-data', 'Statistics and Data', 'Sampling, regression and distributions.', '#be185d', 'bars', 13),
  ('7c000000-0000-4000-8000-00000000000e', 'music-acoustics', 'Music and Acoustics', 'Standing waves, harmonics and beats.', '#9333ea', 'wave', 14),
  ('7c000000-0000-4000-8000-00000000000f', 'psychology', 'Psychology and Cognition', 'Memory, forgetting and spaced review.', '#0d9488', 'brain', 15);

insert into public.labs (id, slug, title, description, category_slug, icon, accent, position) values
  ('7d000000-0000-4000-8000-000000000001', 'mechanics-bench', 'Mechanics Bench', 'Launch, swing, collide and slide objects under real equations.', 'physics', 'atom', '#2563eb', 1),
  ('7d000000-0000-4000-8000-000000000002', 'waves-optics-bench', 'Waves and Optics Bench', 'Watch waves add, bend and focus.', 'physics', 'wave', '#0ea5e9', 2),
  ('7d000000-0000-4000-8000-000000000003', 'molecule-studio', 'Molecule Studio', 'Rotate 3D molecules and explore elements.', 'chemistry', 'flask', '#db2777', 3),
  ('7d000000-0000-4000-8000-000000000004', 'digital-bench', 'Digital Logic Bench', 'Build and test logic circuits.', 'computer-science', 'chip', '#0891b2', 4),
  ('7d000000-0000-4000-8000-000000000005', 'orbital-desk', 'Orbital Desk', 'Explore orbits, moon phases and seasons.', 'astronomy', 'orbit', '#0f172a', 5);

-- Published seed simulations. The app registry (src/lib/labs/registry.ts) holds
-- the matching approved model and visual template for each model_key.
insert into public.simulations (id, slug, category_slug, title, summary, subject, topic, level, sim_type, engine, model_key, tags, verification_status, status, published_at, source_refs) values
  ('7b000000-0000-4000-8000-000000000001', 'projectile-motion', 'physics', 'Projectile Motion', 'Change angle, speed, gravity and height. Compare paths and read range, height and time.', 'Physics', 'Kinematics', 'high_school', 'simulation', 'svg2d', 'projectile', '["mechanics","trajectory"]'::jsonb, 'checked_against_closed_form', 'published', now(), '[{"title":"OpenStax College Physics","url":"https://openstax.org/books/college-physics-2e"}]'::jsonb),
  ('7b000000-0000-4000-8000-000000000002', 'pendulum', 'physics', 'Pendulum Experiment', 'Change length, mass, angle, gravity and damping. Measure the period.', 'Physics', 'Oscillations', 'high_school', 'experiment', 'svg2d', 'pendulum', '["mechanics","waves"]'::jsonb, 'checked_against_closed_form', 'published', now(), '[{"title":"OpenStax College Physics","url":"https://openstax.org/books/college-physics-2e"}]'::jsonb),
  ('7b000000-0000-4000-8000-000000000003', 'collision-lab', 'physics', 'Collision Laboratory', 'Collide two carts and compare momentum and kinetic energy.', 'Physics', 'Momentum', 'high_school', 'simulation', 'svg2d', 'collision', '["mechanics","momentum"]'::jsonb, 'checked_against_closed_form', 'published', now(), '[{"title":"OpenStax College Physics","url":"https://openstax.org/books/college-physics-2e"}]'::jsonb),
  ('7b000000-0000-4000-8000-000000000004', 'friction-ramp', 'physics', 'Friction Laboratory', 'Push a block on a surface and on a ramp. Read forces and motion.', 'Physics', 'Forces', 'high_school', 'simulation', 'svg2d', 'friction', '["mechanics","forces"]'::jsonb, 'checked_against_closed_form', 'published', now(), '[{"title":"OpenStax College Physics","url":"https://openstax.org/books/college-physics-2e"}]'::jsonb),
  ('7b000000-0000-4000-8000-000000000005', 'gas-laws', 'physics', 'Gas Particle Model', 'Change the number of particles, temperature and volume. Read pressure.', 'Physics', 'Thermodynamics', 'high_school', 'simulation', 'svg2d', 'gas', '["thermodynamics","gas"]'::jsonb, 'checked_against_closed_form', 'published', now(), '[{"title":"OpenStax College Physics","url":"https://openstax.org/books/college-physics-2e"}]'::jsonb),
  ('7b000000-0000-4000-8000-000000000006', 'wave-interference', 'physics', 'Wave Interference', 'Two sources add and cancel. Change wavelength and separation.', 'Physics', 'Waves', 'high_school', 'simulation', 'svg2d', 'waves', '["waves","interference"]'::jsonb, 'checked_against_closed_form', 'published', now(), '[{"title":"OpenStax College Physics","url":"https://openstax.org/books/college-physics-2e"}]'::jsonb),
  ('7b000000-0000-4000-8000-000000000007', 'refraction-snells-law', 'physics', 'Refraction and Snell''s Law', 'Send a ray across a boundary. Read the refracted angle and critical angle.', 'Physics', 'Optics', 'high_school', 'simulation', 'svg2d', 'refraction', '["optics","waves"]'::jsonb, 'checked_against_closed_form', 'published', now(), '[{"title":"OpenStax College Physics","url":"https://openstax.org/books/college-physics-2e"}]'::jsonb),
  ('7b000000-0000-4000-8000-000000000008', 'ohms-law-circuits', 'electronics', 'Ohm''s Law and Circuits', 'Change voltage and resistors in series or parallel. Read current and power.', 'Physics', 'Electricity', 'high_school', 'simulation', 'svg2d', 'circuits', '["electricity","circuits"]'::jsonb, 'checked_against_closed_form', 'published', now(), '[{"title":"OpenStax College Physics","url":"https://openstax.org/books/college-physics-2e"}]'::jsonb),
  ('7b000000-0000-4000-8000-000000000009', 'molecule-viewer', 'chemistry', '3D Molecule Viewer', 'Rotate and zoom small molecules. Inspect atoms, bonds and bond angles.', 'Chemistry', 'Molecular geometry', 'high_school', 'explorer', 'svg2d', 'molecule', '["molecules","3d","bonding"]'::jsonb, 'illustrative', 'published', now(), '[{"title":"PubChem","url":"https://pubchem.ncbi.nlm.nih.gov/"}]'::jsonb),
  ('7b000000-0000-4000-8000-00000000000a', 'titration-curve', 'chemistry', 'Acid-Base Titration', 'Add base to an acid. Watch pH change and find the equivalence point.', 'Chemistry', 'Acids and bases', 'high_school', 'experiment', 'svg2d', 'titration', '["acids","pH","titration"]'::jsonb, 'illustrative', 'published', now(), '[{"title":"OpenStax Chemistry 2e","url":"https://openstax.org/books/chemistry-2e"}]'::jsonb),
  ('7b000000-0000-4000-8000-00000000000b', 'periodic-table', 'chemistry', 'Interactive Periodic Table', 'Select elements. Compare mass, category and electron configuration.', 'Chemistry', 'Periodic table', 'middle', 'explorer', 'svg2d', 'periodic', '["elements","atomic structure"]'::jsonb, 'checked_against_closed_form', 'published', now(), '[{"title":"IUPAC Periodic Table","url":"https://iupac.org/what-we-do/periodic-table-of-elements/"}]'::jsonb),
  ('7b000000-0000-4000-8000-00000000000c', 'predator-prey', 'biology', 'Predator-Prey Ecosystem', 'Change birth, death and predation rates. Watch both populations change.', 'Biology', 'Ecosystems', 'high_school', 'simulation', 'svg2d', 'ecosystem', '["ecology","population"]'::jsonb, 'illustrative', 'published', now(), '[{"title":"Lotka-Volterra model","url":"https://en.wikipedia.org/wiki/Lotka%E2%80%93Volterra_equations"}]'::jsonb),
  ('7b000000-0000-4000-8000-00000000000d', 'population-growth', 'biology', 'Population Growth', 'Grow a population with limited resources. Compare logistic growth shapes.', 'Biology', 'Populations', 'high_school', 'simulation', 'svg2d', 'population', '["ecology","growth"]'::jsonb, 'checked_against_closed_form', 'published', now(), '[{"title":"OpenStax Biology 2e","url":"https://openstax.org/books/biology-2e"}]'::jsonb),
  ('7b000000-0000-4000-8000-00000000000e', 'natural-selection', 'biology', 'Natural Selection', 'Change selection pressure and population size. Watch allele frequency move.', 'Biology', 'Evolution', 'high_school', 'simulation', 'svg2d', 'selection', '["genetics","evolution"]'::jsonb, 'illustrative', 'published', now(), '[{"title":"OpenStax Biology 2e","url":"https://openstax.org/books/biology-2e"}]'::jsonb),
  ('7b000000-0000-4000-8000-00000000000f', 'cell-explorer', 'biology', 'Animal Cell Explorer', 'Select organelles in an animal cell and read what each part does.', 'Biology', 'Cell biology', 'middle', 'explorer', 'svg2d', 'cell', '["cell","organelles"]'::jsonb, 'illustrative', 'published', now(), '[{"title":"OpenStax Biology 2e","url":"https://openstax.org/books/biology-2e"}]'::jsonb),
  ('7b000000-0000-4000-8000-000000000010', 'dna-structure', 'biology', 'DNA Structure and Replication', 'Step through the DNA double helix and the main replication steps.', 'Biology', 'Molecular biology', 'high_school', 'explorer', 'svg2d', 'dna', '["dna","genetics"]'::jsonb, 'illustrative', 'published', now(), '[{"title":"OpenStax Biology 2e","url":"https://openstax.org/books/biology-2e"}]'::jsonb),
  ('7b000000-0000-4000-8000-000000000011', 'function-grapher', 'mathematics', 'Function Grapher', 'Plot functions, compare two curves and read derivative and area values.', 'Mathematics', 'Functions and calculus', 'high_school', 'model', 'svg2d', 'grapher', '["functions","calculus","graph"]'::jsonb, 'illustrative', 'published', now(), '[{"title":"Calculus Volume 1","url":"https://openstax.org/books/calculus-volume-1"}]'::jsonb),
  ('7b000000-0000-4000-8000-000000000012', 'triangle-geometry', 'mathematics', 'Triangle and Circle Geometry', 'Change sides and angles. See the cosine rule and area update.', 'Mathematics', 'Geometry', 'middle', 'model', 'svg2d', 'geometry', '["geometry","trigonometry"]'::jsonb, 'checked_against_closed_form', 'published', now(), '[{"title":"OpenStax Precalculus","url":"https://openstax.org/books/precalculus-2e"}]'::jsonb),
  ('7b000000-0000-4000-8000-000000000013', 'matrix-transforms', 'mathematics', '2D Matrix Transformations', 'Change a 2x2 matrix and watch how it moves and scales the plane.', 'Mathematics', 'Linear algebra', 'high_school', 'model', 'svg2d', 'matrix', '["matrices","linear algebra"]'::jsonb, 'checked_against_closed_form', 'published', now(), '[{"title":"Linear Algebra (OpenStax)","url":"https://openstax.org/books/college-algebra-2e"}]'::jsonb),
  ('7b000000-0000-4000-8000-000000000014', 'probability-lab', 'mathematics', 'Probability Experiments', 'Toss coins and roll dice. Compare results with the theory.', 'Mathematics', 'Probability', 'middle', 'experiment', 'svg2d', 'probability', '["probability","statistics"]'::jsonb, 'checked_against_closed_form', 'published', now(), '[{"title":"OpenStax Introductory Statistics","url":"https://openstax.org/books/introductory-statistics-2e"}]'::jsonb),
  ('7b000000-0000-4000-8000-000000000015', 'linear-regression', 'statistics-data', 'Linear Regression', 'Add noise and sample size. Watch the best-fit line and R-squared change.', 'Statistics', 'Regression', 'high_school', 'experiment', 'svg2d', 'regression', '["statistics","regression"]'::jsonb, 'checked_against_closed_form', 'published', now(), '[{"title":"OpenStax Introductory Statistics","url":"https://openstax.org/books/introductory-statistics-2e"}]'::jsonb),
  ('7b000000-0000-4000-8000-000000000016', 'solar-system', 'astronomy', 'Solar System Explorer', 'Change a planet''s orbit and compare orbital period and speed.', 'Astronomy', 'Orbital mechanics', 'middle', 'explorer', 'svg2d', 'orbit', '["space","kepler"]'::jsonb, 'checked_against_closed_form', 'published', now(), '[{"title":"NASA Solar System Exploration","url":"https://science.nasa.gov/solar-system/"}]'::jsonb),
  ('7b000000-0000-4000-8000-000000000017', 'moon-phases', 'astronomy', 'Moon Phases', 'Move the Moon around Earth and see the phase from Earth.', 'Astronomy', 'Earth and Moon', 'middle', 'explorer', 'svg2d', 'moon', '["moon","phases"]'::jsonb, 'illustrative', 'published', now(), '[{"title":"NASA Moon","url":"https://science.nasa.gov/moon/"}]'::jsonb),
  ('7b000000-0000-4000-8000-000000000018', 'logic-gates', 'computer-science', 'Logic Gate Workbench', 'Change gate inputs and read the output and truth table.', 'Computer Science', 'Digital logic', 'middle', 'builder', 'svg2d', 'logic', '["logic","circuits"]'::jsonb, 'checked_against_closed_form', 'published', now(), '[{"title":"Nand2Tetris","url":"https://www.nand2tetris.org/"}]'::jsonb),
  ('7b000000-0000-4000-8000-000000000019', 'cpu-cycle', 'computer-science', 'CPU Instruction Cycle', 'Step through fetch, decode and execute and watch registers change.', 'Computer Science', 'Computer architecture', 'high_school', 'simulation', 'svg2d', 'cpu', '["cpu","architecture"]'::jsonb, 'illustrative', 'published', now(), '[{"title":"Computer Organization and Design (concept reference)","url":"https://en.wikipedia.org/wiki/Instruction_cycle"}]'::jsonb),
  ('7b000000-0000-4000-8000-00000000001a', 'cache-simulator', 'computer-science', 'Cache Simulator', 'Change cache size and block size. Compare hit rate over a fixed address trace.', 'Computer Science', 'Memory hierarchy', 'high_school', 'simulation', 'svg2d', 'cache', '["cache","memory"]'::jsonb, 'checked_against_closed_form', 'published', now(), '[{"title":"Computer Architecture: A Quantitative Approach (concept reference)","url":"https://en.wikipedia.org/wiki/CPU_cache"}]'::jsonb),
  ('7b000000-0000-4000-8000-00000000001b', 'gear-train', 'mechanical-engineering', 'Gear Train', 'Change teeth counts and input speed. Read output speed and torque ratio.', 'Engineering', 'Mechanisms', 'high_school', 'simulation', 'svg2d', 'gears', '["gears","machines"]'::jsonb, 'checked_against_closed_form', 'published', now(), '[{"title":"MIT OpenCourseWare Mechanical Engineering","url":"https://ocw.mit.edu/"}]'::jsonb),
  ('7b000000-0000-4000-8000-00000000001c', 'robot-arm', 'mechanical-engineering', 'Robot Arm Kinematics', 'Set two joint angles or a target. Read the arm tip position.', 'Engineering', 'Robotics', 'high_school', 'simulation', 'svg2d', 'robot', '["robotics","kinematics"]'::jsonb, 'illustrative', 'published', now(), '[{"title":"Modern Robotics (concept reference)","url":"http://hades.mech.northwestern.edu/index.php/Modern_Robotics"}]'::jsonb),
  ('7b000000-0000-4000-8000-00000000001d', 'beam-bending', 'civil-engineering', 'Beam Bending', 'Change load, length and stiffness. Read deflection and bending stress.', 'Engineering', 'Structures', 'high_school', 'simulation', 'svg2d', 'beam', '["structures","engineering"]'::jsonb, 'illustrative', 'published', now(), '[{"title":"MIT OpenCourseWare Structural Mechanics","url":"https://ocw.mit.edu/"}]'::jsonb),
  ('7b000000-0000-4000-8000-00000000001e', 'carbon-climate', 'environmental-science', 'Carbon and Temperature', 'Change emissions and absorption. See a simple carbon box model and warming.', 'Environmental Science', 'Climate', 'high_school', 'simulation', 'svg2d', 'climate', '["climate","carbon"]'::jsonb, 'illustrative', 'published', now(), '[{"title":"NASA Climate","url":"https://climate.nasa.gov/"}]'::jsonb),
  ('7b000000-0000-4000-8000-00000000001f', 'day-length-seasons', 'earth-science', 'Day Length and Seasons', 'Change latitude and day of the year. See day length and Sun angle.', 'Earth Science', 'Seasons', 'middle', 'simulation', 'svg2d', 'seasons', '["earth","seasons"]'::jsonb, 'checked_against_closed_form', 'published', now(), '[{"title":"NOAA Solar Calculator","url":"https://gml.noaa.gov/grad/solcalc/"}]'::jsonb),
  ('7b000000-0000-4000-8000-000000000020', 'compound-growth', 'economics-finance', 'Compound Growth and Inflation', 'Change rate, years and inflation. Compare nominal and real growth.', 'Economics', 'Finance', 'high_school', 'model', 'svg2d', 'finance', '["finance","growth"]'::jsonb, 'checked_against_closed_form', 'published', now(), '[{"title":"OpenStax Principles of Finance","url":"https://openstax.org/books/principles-finance"}]'::jsonb),
  ('7b000000-0000-4000-8000-000000000021', 'standing-waves', 'music-acoustics', 'Standing Waves and Harmonics', 'Set string length, tension and harmonic. See wavelength and frequency.', 'Music', 'Acoustics', 'high_school', 'simulation', 'svg2d', 'acoustics', '["sound","waves"]'::jsonb, 'checked_against_closed_form', 'published', now(), '[{"title":"OpenStax College Physics","url":"https://openstax.org/books/college-physics-2e"}]'::jsonb),
  ('7b000000-0000-4000-8000-000000000022', 'forgetting-curve', 'psychology', 'Memory and Forgetting', 'Change review intervals and initial strength. Compare recall over days.', 'Psychology', 'Memory', 'high_school', 'model', 'svg2d', 'memory', '["memory","learning"]'::jsonb, 'illustrative', 'published', now(), '[{"title":"Ebbinghaus forgetting curve (concept reference)","url":"https://en.wikipedia.org/wiki/Forgetting_curve"}]'::jsonb);
