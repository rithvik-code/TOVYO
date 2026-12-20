-- Phase 12: Multimodal Learning Intelligence Engine.
-- 16 new tables, forced RLS, owner-only data. Media binaries stay in object
-- storage; PostgreSQL stores metadata, extracted structure, chunks and
-- provenance only. Every row belongs to one user (staff can read for support).

create table if not exists public.media_collections (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references public.profiles (id) on delete cascade,
  name        text not null check (char_length(name) between 1 and 120),
  description text not null default '' check (char_length(description) <= 1000),
  created_at  timestamptz not null default now(),
  unique (user_id, name)
);

create table if not exists public.media_assets (
  id               uuid primary key default gen_random_uuid(),
  user_id          uuid not null references public.profiles (id) on delete cascade,
  collection_id    uuid references public.media_collections (id) on delete set null,
  filename         text not null check (char_length(filename) between 1 and 240),
  mime_type        text not null check (char_length(mime_type) between 3 and 120),
  media_category   text not null check (media_category in ('text','document','image','audio','video','presentation','data')),
  size_bytes       bigint not null default 0 check (size_bytes between 0 and 52428800),
  sha256           text not null check (sha256 ~ '^[0-9a-f]{64}$'),
  storage_path     text check (storage_path is null or (char_length(storage_path) <= 600 and storage_path ~ '^[a-zA-Z0-9/_.-]+$')),
  language         text not null default 'unknown',
  title            text not null default '' check (char_length(title) <= 240),
  status           text not null default 'uploaded' check (status in ('uploaded','queued','processing','needs_engine','ready','failed','cancelled')),
  extraction_confidence numeric(4,3) check (extraction_confidence is null or (extraction_confidence >= 0 and extraction_confidence <= 1)),
  page_count       integer not null default 0 check (page_count between 0 and 5000),
  duration_seconds numeric(10,2) not null default 0 check (duration_seconds >= 0 and duration_seconds <= 86400),
  warnings         jsonb not null default '[]'::jsonb,
  metadata         jsonb not null default '{}'::jsonb,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now(),
  check (char_length(warnings::text) <= 10000 and char_length(metadata::text) <= 10000)
);
create index if not exists media_assets_user_idx on public.media_assets (user_id, created_at desc);
create index if not exists media_assets_sha_idx on public.media_assets (user_id, sha256);

create table if not exists public.media_processing_jobs (
  id           uuid primary key default gen_random_uuid(),
  asset_id     uuid not null references public.media_assets (id) on delete cascade,
  user_id      uuid not null references public.profiles (id) on delete cascade,
  pipeline     text not null check (pipeline in ('text','document','pdf','office','image','audio','video','transcript_import')),
  status       text not null default 'queued' check (status in ('queued','running','succeeded','failed','needs_engine','cancelled')),
  progress     smallint not null default 0 check (progress between 0 and 100),
  stage        text not null default 'queued' check (char_length(stage) <= 60),
  attempts     smallint not null default 0 check (attempts between 0 and 5),
  error_code   text,
  error_message text check (error_message is null or char_length(error_message) <= 600),
  idempotency_key text check (idempotency_key is null or char_length(idempotency_key) <= 160),
  started_at   timestamptz,
  finished_at  timestamptz,
  created_at   timestamptz not null default now(),
  unique (asset_id, idempotency_key)
);
create index if not exists media_jobs_asset_idx on public.media_processing_jobs (asset_id, created_at);
create index if not exists media_jobs_user_idx on public.media_processing_jobs (user_id, status);

create table if not exists public.media_extractions (
  id            uuid primary key default gen_random_uuid(),
  asset_id      uuid not null references public.media_assets (id) on delete cascade,
  user_id       uuid not null references public.profiles (id) on delete cascade,
  extraction_method text not null check (extraction_method in ('native_text','structured_parse','zip_xml','pdf_text','manual_transcript','ai_interpreted','none')),
  content       jsonb not null default '{}'::jsonb check (char_length(content::text) <= 500000),
  confidence    numeric(4,3) check (confidence is null or (confidence >= 0 and confidence <= 1)),
  edited_by_user boolean not null default false,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
create index if not exists media_extractions_asset_idx on public.media_extractions (asset_id);

create table if not exists public.document_pages (
  id           uuid primary key default gen_random_uuid(),
  asset_id     uuid not null references public.media_assets (id) on delete cascade,
  user_id      uuid not null references public.profiles (id) on delete cascade,
  page_number  integer not null check (page_number between 1 and 5000),
  text_content text not null default '' check (char_length(text_content) <= 200000),
  width        integer,
  height       integer,
  extraction_method text not null default 'native_text',
  created_at   timestamptz not null default now(),
  unique (asset_id, page_number)
);

create table if not exists public.document_chunks (
  id           uuid primary key default gen_random_uuid(),
  asset_id     uuid not null references public.media_assets (id) on delete cascade,
  user_id      uuid not null references public.profiles (id) on delete cascade,
  chunk_index  integer not null check (chunk_index >= 0),
  text_content text not null check (char_length(text_content) between 1 and 8000),
  page_number  integer,
  slide_number integer,
  start_seconds numeric(10,2),
  end_seconds  numeric(10,2),
  token_count  integer not null default 0 check (token_count between 0 and 4000),
  created_at   timestamptz not null default now(),
  unique (asset_id, chunk_index)
);
create index if not exists document_chunks_asset_idx on public.document_chunks (asset_id, chunk_index);

create table if not exists public.document_elements (
  id           uuid primary key default gen_random_uuid(),
  asset_id     uuid not null references public.media_assets (id) on delete cascade,
  user_id      uuid not null references public.profiles (id) on delete cascade,
  element_type text not null check (element_type in ('heading','paragraph','list','table','equation','image','caption','reference','definition','formula','example')),
  position     integer not null default 0 check (position >= 0),
  page_number  integer,
  slide_number integer,
  content      text not null default '' check (char_length(content) <= 20000),
  level        smallint not null default 0 check (level between 0 and 6),
  bbox         jsonb,
  created_at   timestamptz not null default now()
);
create index if not exists document_elements_asset_idx on public.document_elements (asset_id, position);

create table if not exists public.image_regions (
  id           uuid primary key default gen_random_uuid(),
  asset_id     uuid not null references public.media_assets (id) on delete cascade,
  user_id      uuid not null references public.profiles (id) on delete cascade,
  label        text not null default '' check (char_length(label) <= 160),
  region_kind  text not null default 'block' check (region_kind in ('block','diagram','chart','equation','handwriting','text')),
  bbox         jsonb not null default '{}'::jsonb,
  extracted_text text not null default '' check (char_length(extracted_text) <= 8000),
  confidence   numeric(4,3) check (confidence is null or (confidence >= 0 and confidence <= 1)),
  source       text not null default 'manual' check (source in ('manual','user','vision_model','ocr')),
  created_at   timestamptz not null default now()
);
create index if not exists image_regions_asset_idx on public.image_regions (asset_id);

create table if not exists public.audio_transcripts (
  id              uuid primary key default gen_random_uuid(),
  asset_id        uuid not null unique references public.media_assets (id) on delete cascade,
  user_id         uuid not null references public.profiles (id) on delete cascade,
  language        text not null default 'unknown',
  full_text       text not null default '' check (char_length(full_text) <= 500000),
  source          text not null default 'manual' check (source in ('manual','speech_model')),
  model_name      text not null default '',
  speaker_labels  jsonb not null default '[]'::jsonb,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now()
);

create table if not exists public.audio_segments (
  id           uuid primary key default gen_random_uuid(),
  transcript_id uuid not null references public.audio_transcripts (id) on delete cascade,
  asset_id     uuid not null references public.media_assets (id) on delete cascade,
  user_id      uuid not null references public.profiles (id) on delete cascade,
  segment_index integer not null check (segment_index >= 0),
  start_seconds numeric(10,2) not null check (start_seconds >= 0),
  end_seconds   numeric(10,2) not null check (end_seconds >= start_seconds),
  speaker_label text not null default '' check (char_length(speaker_label) <= 40),
  text_content  text not null default '' check (char_length(text_content) <= 8000),
  unique (transcript_id, segment_index)
);

create table if not exists public.video_segments (
  id            uuid primary key default gen_random_uuid(),
  asset_id      uuid not null references public.media_assets (id) on delete cascade,
  user_id       uuid not null references public.profiles (id) on delete cascade,
  segment_index integer not null check (segment_index >= 0),
  start_seconds numeric(10,2) not null check (start_seconds >= 0),
  end_seconds   numeric(10,2) not null check (end_seconds >= start_seconds),
  title         text not null default '' check (char_length(title) <= 160),
  text_content  text not null default '' check (char_length(text_content) <= 8000),
  created_at    timestamptz not null default now(),
  unique (asset_id, segment_index)
);

create table if not exists public.video_frames (
  id            uuid primary key default gen_random_uuid(),
  asset_id      uuid not null references public.media_assets (id) on delete cascade,
  user_id       uuid not null references public.profiles (id) on delete cascade,
  timestamp_seconds numeric(10,2) not null check (timestamp_seconds >= 0),
  storage_path  text,
  caption       text not null default '' check (char_length(caption) <= 2000),
  created_at    timestamptz not null default now()
);

create table if not exists public.presentation_slides (
  id            uuid primary key default gen_random_uuid(),
  asset_id      uuid not null references public.media_assets (id) on delete cascade,
  user_id       uuid not null references public.profiles (id) on delete cascade,
  slide_number  integer not null check (slide_number between 1 and 1000),
  title         text not null default '' check (char_length(title) <= 300),
  body_text     text not null default '' check (char_length(body_text) <= 40000),
  speaker_notes text not null default '' check (char_length(speaker_notes) <= 20000),
  image_refs    jsonb not null default '[]'::jsonb,
  created_at    timestamptz not null default now(),
  unique (asset_id, slide_number)
);

create table if not exists public.generated_learning_content (
  id            uuid primary key default gen_random_uuid(),
  asset_id      uuid not null references public.media_assets (id) on delete cascade,
  user_id       uuid not null references public.profiles (id) on delete cascade,
  kind          text not null check (kind in ('summary','notes','flashcards','quiz','formulas','glossary','questions','concept_map','revision_sheet','translation')),
  title         text not null default '' check (char_length(title) <= 200),
  content       jsonb not null default '{}'::jsonb check (char_length(content::text) <= 200000),
  generator     text not null default 'deterministic' check (generator in ('deterministic','ai')),
  model_name    text not null default '',
  review_status text not null default 'unreviewed' check (review_status in ('unreviewed','accepted','rejected')),
  created_at    timestamptz not null default now()
);
create index if not exists generated_content_asset_idx on public.generated_learning_content (asset_id, kind);

create table if not exists public.processing_usage (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references public.profiles (id) on delete cascade,
  asset_id      uuid references public.media_assets (id) on delete set null,
  operation     text not null check (operation in ('upload','extract','transcribe','generate','query','tts')),
  units         numeric(12,3) not null default 0 check (units >= 0),
  unit_name     text not null default 'count',
  created_at    timestamptz not null default now()
);
create index if not exists processing_usage_user_idx on public.processing_usage (user_id, created_at desc);

create table if not exists public.media_source_references (
  id            uuid primary key default gen_random_uuid(),
  asset_id      uuid not null references public.media_assets (id) on delete cascade,
  user_id       uuid not null references public.profiles (id) on delete cascade,
  generated_id  uuid references public.generated_learning_content (id) on delete set null,
  chunk_id      uuid references public.document_chunks (id) on delete set null,
  page_number   integer,
  slide_number  integer,
  start_seconds numeric(10,2),
  end_seconds   numeric(10,2),
  quote         text not null default '' check (char_length(quote) <= 2000),
  created_at    timestamptz not null default now()
);
create index if not exists media_source_refs_asset_idx on public.media_source_references (asset_id);

-- Triggers --------------------------------------------------------------
create or replace function public.media_touch_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;
drop trigger if exists media_assets_touch on public.media_assets;
create trigger media_assets_touch before update on public.media_assets for each row execute function public.media_touch_updated_at();
drop trigger if exists media_extractions_touch on public.media_extractions;
create trigger media_extractions_touch before update on public.media_extractions for each row execute function public.media_touch_updated_at();
drop trigger if exists audio_transcripts_touch on public.audio_transcripts;
create trigger audio_transcripts_touch before update on public.audio_transcripts for each row execute function public.media_touch_updated_at();

-- RLS -------------------------------------------------------------------
do $$
declare t text;
begin
  foreach t in array array[
    'media_collections','media_assets','media_processing_jobs','media_extractions','document_pages',
    'document_chunks','document_elements','image_regions','audio_transcripts','audio_segments',
    'video_segments','video_frames','presentation_slides','generated_learning_content',
    'processing_usage','media_source_references'
  ] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('alter table public.%I force row level security', t);
  end loop;
end;
$$;

-- Collections: owner only.
create policy media_collections_owner on public.media_collections for all to authenticated
  using (user_id = auth.uid() or public.is_staff()) with check (user_id = auth.uid());

-- Assets: owner only. Staff read for support. Any signed-in learner can create
-- rows only for themselves.
create policy media_assets_select on public.media_assets for select to authenticated
  using (user_id = auth.uid() or public.is_staff());
create policy media_assets_insert on public.media_assets for insert to authenticated
  with check (user_id = auth.uid());
create policy media_assets_update on public.media_assets for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy media_assets_delete on public.media_assets for delete to authenticated
  using (user_id = auth.uid() or public.is_admin());

-- Child tables: owner only for all actions; staff can read for support.
do $$
declare t text;
begin
  foreach t in array array[
    'media_processing_jobs','media_extractions','document_pages','document_chunks','document_elements',
    'image_regions','audio_transcripts','audio_segments','video_segments','video_frames',
    'presentation_slides','generated_learning_content','media_source_references'
  ] loop
    execute format('create policy %I_select on public.%I for select to authenticated using (user_id = auth.uid() or public.is_staff())', t, t);
    execute format('create policy %I_insert on public.%I for insert to authenticated with check (user_id = auth.uid() and exists (select 1 from public.media_assets a where a.id = asset_id and a.user_id = auth.uid()))', t, t);
  end loop;
end;
$$;

create policy media_processing_jobs_update on public.media_processing_jobs for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy media_extractions_update on public.media_extractions for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy image_regions_update on public.image_regions for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy image_regions_delete on public.image_regions for delete to authenticated
  using (user_id = auth.uid() or public.is_admin());
create policy audio_transcripts_update on public.audio_transcripts for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy video_frames_delete on public.video_frames for delete to authenticated
  using (user_id = auth.uid() or public.is_admin());
create policy generated_learning_content_update on public.generated_learning_content for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy generated_learning_content_delete on public.generated_learning_content for delete to authenticated
  using (user_id = auth.uid() or public.is_admin());

-- Usage: owner can read and add own usage rows; never update or delete.
create policy processing_usage_select on public.processing_usage for select to authenticated
  using (user_id = auth.uid() or public.is_staff());
create policy processing_usage_insert on public.processing_usage for insert to authenticated
  with check (user_id = auth.uid());
