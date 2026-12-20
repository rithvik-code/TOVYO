-- Phase 13: Monetization, payments and revenue intelligence.

create table if not exists public.billing_products (
  id uuid primary key default gen_random_uuid(),
  code text not null unique check (char_length(code) between 1 and 80),
  name text not null check (char_length(name) between 1 and 160),
  description text not null default '' check (char_length(description) <= 2000),
  product_type text not null check (product_type in ('subscription','one_time','credit_pack','institution','family')),
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.billing_plans (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.billing_products (id) on delete cascade,
  code text not null unique check (char_length(code) between 1 and 80),
  name text not null check (char_length(name) between 1 and 160),
  description text not null default '' check (char_length(description) <= 2000),
  billing_interval text not null check (billing_interval in ('monthly','quarterly','annual','one_time','custom')),
  price_cents integer not null check (price_cents >= 0),
  currency text not null default 'INR' check (char_length(currency) = 3),
  trial_days integer not null default 0 check (trial_days between 0 and 90),
  active boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists billing_plans_product_idx on public.billing_plans (product_id);

create table if not exists public.plan_entitlements (
  id uuid primary key default gen_random_uuid(),
  plan_id uuid not null references public.billing_plans (id) on delete cascade,
  key text not null check (char_length(key) between 1 and 120),
  value_numeric numeric(18,4),
  value_boolean boolean,
  value_text text,
  created_at timestamptz not null default now(),
  unique (plan_id, key)
);
create index if not exists plan_entitlements_plan_idx on public.plan_entitlements (plan_id);

create table if not exists public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  plan_id uuid not null references public.billing_plans (id),
  organisation_id uuid,
  status text not null default 'pending' check (status in ('pending','trialing','active','past_due','paused','cancelled','expired','failed')),
  current_period_start timestamptz,
  current_period_end timestamptz,
  cancel_at_period_end boolean not null default false,
  cancelled_at timestamptz,
  trial_end timestamptz,
  payment_provider text not null default 'none',
  provider_subscription_id text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists subscriptions_user_idx on public.subscriptions (user_id, created_at desc);
create index if not exists subscriptions_status_idx on public.subscriptions (status);

create table if not exists public.subscription_events (
  id uuid primary key default gen_random_uuid(),
  subscription_id uuid not null references public.subscriptions (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  event_type text not null check (char_length(event_type) between 1 and 80),
  from_status text,
  to_status text,
  metadata jsonb not null default '{}'::jsonb check (char_length(metadata::text) <= 10000),
  created_at timestamptz not null default now()
);
create index if not exists subscription_events_sub_idx on public.subscription_events (subscription_id, created_at desc);

create table if not exists public.payment_orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  subscription_id uuid references public.subscriptions (id) on delete set null,
  plan_id uuid references public.billing_plans (id) on delete set null,
  amount_cents integer not null check (amount_cents >= 0),
  currency text not null default 'INR',
  status text not null default 'created' check (status in ('created','pending','paid','failed','cancelled','refunded')),
  provider text not null default 'none',
  provider_order_id text,
  idempotency_key text check (idempotency_key is null or char_length(idempotency_key) <= 160),
  metadata jsonb not null default '{}'::jsonb check (char_length(metadata::text) <= 10000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (provider, provider_order_id)
);
create index if not exists payment_orders_user_idx on public.payment_orders (user_id, created_at desc);

create table if not exists public.payment_transactions (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.payment_orders (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  amount_cents integer not null check (amount_cents >= 0),
  currency text not null default 'INR',
  status text not null check (status in ('success','failed','pending','refunded')),
  provider text not null default 'none',
  provider_payment_id text,
  provider_signature text,
  raw_event_id uuid,
  created_at timestamptz not null default now(),
  unique (provider, provider_payment_id)
);
create index if not exists payment_transactions_order_idx on public.payment_transactions (order_id);

create table if not exists public.payment_webhook_events (
  id uuid primary key default gen_random_uuid(),
  provider text not null,
  event_id text not null,
  event_type text not null,
  payload jsonb not null default '{}'::jsonb check (char_length(payload::text) <= 50000),
  processed boolean not null default false,
  processed_at timestamptz,
  created_at timestamptz not null default now(),
  unique (provider, event_id)
);

create table if not exists public.invoices (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  subscription_id uuid references public.subscriptions (id) on delete set null,
  order_id uuid references public.payment_orders (id) on delete set null,
  invoice_number text not null unique,
  status text not null default 'draft' check (status in ('draft','issued','paid','void','refunded')),
  subtotal_cents integer not null default 0,
  tax_cents integer not null default 0,
  total_cents integer not null default 0,
  currency text not null default 'INR',
  issued_at timestamptz,
  due_at timestamptz,
  paid_at timestamptz,
  metadata jsonb not null default '{}'::jsonb check (char_length(metadata::text) <= 10000),
  created_at timestamptz not null default now()
);
create index if not exists invoices_user_idx on public.invoices (user_id, created_at desc);

create table if not exists public.invoice_items (
  id uuid primary key default gen_random_uuid(),
  invoice_id uuid not null references public.invoices (id) on delete cascade,
  description text not null check (char_length(description) <= 300),
  quantity integer not null default 1 check (quantity >= 1),
  unit_price_cents integer not null check (unit_price_cents >= 0),
  total_cents integer not null check (total_cents >= 0),
  created_at timestamptz not null default now()
);

create table if not exists public.credit_wallets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references public.profiles (id) on delete cascade,
  balance numeric(18,4) not null default 0 check (balance >= 0),
  reserved numeric(18,4) not null default 0 check (reserved >= 0),
  lifetime_earned numeric(18,4) not null default 0,
  lifetime_spent numeric(18,4) not null default 0,
  updated_at timestamptz not null default now()
);

create table if not exists public.credit_transactions (
  id uuid primary key default gen_random_uuid(),
  wallet_id uuid not null references public.credit_wallets (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  amount numeric(18,4) not null,
  direction text not null check (direction in ('credit','debit','reserve','release')),
  reason text not null check (char_length(reason) <= 120),
  reference_type text,
  reference_id uuid,
  idempotency_key text check (idempotency_key is null or char_length(idempotency_key) <= 160),
  expires_at timestamptz,
  created_at timestamptz not null default now(),
  unique (user_id, idempotency_key)
);
create index if not exists credit_transactions_user_idx on public.credit_transactions (user_id, created_at desc);

create table if not exists public.usage_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  subscription_id uuid references public.subscriptions (id) on delete set null,
  feature text not null check (char_length(feature) between 1 and 80),
  provider text not null default '',
  model text not null default '',
  operation text not null check (char_length(operation) between 1 and 80),
  input_tokens integer not null default 0 check (input_tokens >= 0),
  output_tokens integer not null default 0 check (output_tokens >= 0),
  cached_tokens integer not null default 0 check (cached_tokens >= 0),
  audio_minutes numeric(10,4) not null default 0 check (audio_minutes >= 0),
  video_minutes numeric(10,4) not null default 0 check (video_minutes >= 0),
  document_pages integer not null default 0 check (document_pages >= 0),
  image_count integer not null default 0 check (image_count >= 0),
  estimated_cost_usd numeric(18,6) not null default 0 check (estimated_cost_usd >= 0),
  actual_cost_usd numeric(18,6) not null default 0 check (actual_cost_usd >= 0),
  status text not null default 'success' check (status in ('success','failed','cancelled')),
  request_id text,
  idempotency_key text check (idempotency_key is null or char_length(idempotency_key) <= 160),
  created_at timestamptz not null default now(),
  unique (user_id, idempotency_key)
);
create index if not exists usage_events_user_idx on public.usage_events (user_id, created_at desc);
create index if not exists usage_events_feature_idx on public.usage_events (feature, created_at desc);

create table if not exists public.usage_reservations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  feature text not null,
  estimated_units numeric(18,4) not null default 0,
  status text not null default 'reserved' check (status in ('reserved','committed','released')),
  idempotency_key text check (idempotency_key is null or char_length(idempotency_key) <= 160),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, idempotency_key)
);

create table if not exists public.coupons (
  id uuid primary key default gen_random_uuid(),
  code text not null unique check (char_length(code) between 1 and 60),
  description text not null default '' check (char_length(description) <= 500),
  discount_type text not null check (discount_type in ('percent','fixed')),
  discount_value numeric(18,4) not null check (discount_value >= 0),
  currency text not null default 'INR',
  starts_at timestamptz,
  expires_at timestamptz,
  max_redemptions integer,
  per_user_limit integer not null default 1,
  min_purchase_cents integer not null default 0,
  eligible_plans jsonb not null default '[]'::jsonb,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.coupon_redemptions (
  id uuid primary key default gen_random_uuid(),
  coupon_id uuid not null references public.coupons (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  order_id uuid references public.payment_orders (id) on delete set null,
  redeemed_at timestamptz not null default now(),
  unique (coupon_id, user_id, order_id)
);
create index if not exists coupon_redemptions_coupon_idx on public.coupon_redemptions (coupon_id);

create table if not exists public.referrals (
  id uuid primary key default gen_random_uuid(),
  referrer_user_id uuid not null references public.profiles (id) on delete cascade,
  referred_user_id uuid references public.profiles (id) on delete set null,
  code text not null unique check (char_length(code) between 4 and 40),
  status text not null default 'pending' check (status in ('pending','qualified','rewarded','rejected')),
  qualified_at timestamptz,
  created_at timestamptz not null default now()
);
create index if not exists referrals_referrer_idx on public.referrals (referrer_user_id);

create table if not exists public.referral_rewards (
  id uuid primary key default gen_random_uuid(),
  referral_id uuid not null references public.referrals (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  reward_type text not null check (reward_type in ('credit','discount','trial_extension')),
  amount numeric(18,4) not null default 0,
  status text not null default 'pending' check (status in ('pending','granted','revoked')),
  created_at timestamptz not null default now()
);

create table if not exists public.organisations (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 200),
  owner_user_id uuid not null references public.profiles (id) on delete cascade,
  billing_email text not null default '',
  seats integer not null default 1 check (seats between 1 and 100000),
  subscription_id uuid references public.subscriptions (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.organisation_members (
  id uuid primary key default gen_random_uuid(),
  organisation_id uuid not null references public.organisations (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  role text not null default 'member' check (role in ('owner','admin','educator','member')),
  created_at timestamptz not null default now(),
  unique (organisation_id, user_id)
);

create table if not exists public.billing_profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references public.profiles (id) on delete cascade,
  full_name text not null default '',
  billing_address text not null default '',
  gstin text not null default '',
  country text not null default 'IN',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.financial_audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_user_id uuid references public.profiles (id) on delete set null,
  action text not null check (char_length(action) between 1 and 120),
  entity_type text not null check (char_length(entity_type) between 1 and 80),
  entity_id uuid,
  metadata jsonb not null default '{}'::jsonb check (char_length(metadata::text) <= 10000),
  created_at timestamptz not null default now()
);
create index if not exists financial_audit_logs_created_idx on public.financial_audit_logs (created_at desc);

-- RLS
do $$
declare t text;
begin
  foreach t in array array[
    'billing_products','billing_plans','plan_entitlements','subscriptions','subscription_events',
    'payment_orders','payment_transactions','payment_webhook_events','invoices','invoice_items',
    'credit_wallets','credit_transactions','usage_events','usage_reservations','coupons',
    'coupon_redemptions','referrals','referral_rewards','organisations','organisation_members',
    'billing_profiles','financial_audit_logs'
  ] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('alter table public.%I force row level security', t);
  end loop;
end;
$$;

-- Products/plans readable by all authenticated; admin writes.
create policy billing_products_select on public.billing_products for select to authenticated using (true);
create policy billing_plans_select on public.billing_plans for select to authenticated using (true);
create policy plan_entitlements_select on public.plan_entitlements for select to authenticated using (true);

-- Subscriptions owner.
create policy subscriptions_select on public.subscriptions for select to authenticated using (user_id = auth.uid() or public.is_staff());
create policy subscriptions_insert on public.subscriptions for insert to authenticated with check (user_id = auth.uid());
create policy subscriptions_update on public.subscriptions for update to authenticated using (user_id = auth.uid() or public.is_admin()) with check (user_id = auth.uid() or public.is_admin());

create policy subscription_events_select on public.subscription_events for select to authenticated using (user_id = auth.uid() or public.is_staff());
create policy subscription_events_insert on public.subscription_events for insert to authenticated with check (user_id = auth.uid());

-- Payment orders/transactions owner.
create policy payment_orders_select on public.payment_orders for select to authenticated using (user_id = auth.uid() or public.is_staff());
create policy payment_orders_insert on public.payment_orders for insert to authenticated with check (user_id = auth.uid());
create policy payment_orders_update on public.payment_orders for update to authenticated using (user_id = auth.uid() or public.is_admin()) with check (user_id = auth.uid() or public.is_admin());

create policy payment_transactions_select on public.payment_transactions for select to authenticated using (user_id = auth.uid() or public.is_staff());
create policy payment_transactions_insert on public.payment_transactions for insert to authenticated with check (user_id = auth.uid());

create policy payment_webhook_events_select on public.payment_webhook_events for select to authenticated using (public.is_staff());

-- Invoices owner.
create policy invoices_select on public.invoices for select to authenticated using (user_id = auth.uid() or public.is_staff());
create policy invoices_insert on public.invoices for insert to authenticated with check (user_id = auth.uid() or public.is_admin());
create policy invoices_update on public.invoices for update to authenticated using (user_id = auth.uid() or public.is_admin()) with check (user_id = auth.uid() or public.is_admin());

create policy invoice_items_select on public.invoice_items for select to authenticated using (exists (select 1 from public.invoices i where i.id = invoice_id and (i.user_id = auth.uid() or public.is_staff())));
create policy invoice_items_insert on public.invoice_items for insert to authenticated with check (exists (select 1 from public.invoices i where i.id = invoice_id and (i.user_id = auth.uid() or public.is_admin())));

-- Credit wallet/transactions owner.
create policy credit_wallets_select on public.credit_wallets for select to authenticated using (user_id = auth.uid() or public.is_staff());
create policy credit_wallets_insert on public.credit_wallets for insert to authenticated with check (user_id = auth.uid());
create policy credit_wallets_update on public.credit_wallets for update to authenticated using (user_id = auth.uid() or public.is_admin()) with check (user_id = auth.uid() or public.is_admin());

create policy credit_transactions_select on public.credit_transactions for select to authenticated using (user_id = auth.uid() or public.is_staff());
create policy credit_transactions_insert on public.credit_transactions for insert to authenticated with check (user_id = auth.uid());

-- Usage events owner.
create policy usage_events_select on public.usage_events for select to authenticated using (user_id = auth.uid() or public.is_staff());
create policy usage_events_insert on public.usage_events for insert to authenticated with check (user_id = auth.uid());

create policy usage_reservations_select on public.usage_reservations for select to authenticated using (user_id = auth.uid() or public.is_staff());
create policy usage_reservations_insert on public.usage_reservations for insert to authenticated with check (user_id = auth.uid());
create policy usage_reservations_update on public.usage_reservations for update to authenticated using (user_id = auth.uid() or public.is_admin()) with check (user_id = auth.uid() or public.is_admin());

-- Coupons readable.
create policy coupons_select on public.coupons for select to authenticated using (true);

create policy coupon_redemptions_select on public.coupon_redemptions for select to authenticated using (user_id = auth.uid() or public.is_staff());
create policy coupon_redemptions_insert on public.coupon_redemptions for insert to authenticated with check (user_id = auth.uid());

-- Referrals owner.
create policy referrals_select on public.referrals for select to authenticated using (referrer_user_id = auth.uid() or referred_user_id = auth.uid() or public.is_staff());
create policy referrals_insert on public.referrals for insert to authenticated with check (referrer_user_id = auth.uid());

create policy referral_rewards_select on public.referral_rewards for select to authenticated using (user_id = auth.uid() or public.is_staff());

-- Organisations.
create policy organisations_select on public.organisations for select to authenticated using (owner_user_id = auth.uid() or public.is_staff() or exists (select 1 from public.organisation_members m where m.organisation_id = id and m.user_id = auth.uid()));
create policy organisations_insert on public.organisations for insert to authenticated with check (owner_user_id = auth.uid());
create policy organisations_update on public.organisations for update to authenticated using (owner_user_id = auth.uid() or public.is_admin()) with check (owner_user_id = auth.uid() or public.is_admin());

create policy organisation_members_select on public.organisation_members for select to authenticated using (user_id = auth.uid() or public.is_staff() or exists (select 1 from public.organisations o where o.id = organisation_id and o.owner_user_id = auth.uid()));
create policy organisation_members_insert on public.organisation_members for insert to authenticated with check (exists (select 1 from public.organisations o where o.id = organisation_id and o.owner_user_id = auth.uid()) or public.is_admin());

-- Billing profiles owner.
create policy billing_profiles_select on public.billing_profiles for select to authenticated using (user_id = auth.uid() or public.is_staff());
create policy billing_profiles_insert on public.billing_profiles for insert to authenticated with check (user_id = auth.uid());
create policy billing_profiles_update on public.billing_profiles for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Audit logs staff read.
create policy financial_audit_logs_select on public.financial_audit_logs for select to authenticated using (public.is_staff());
create policy financial_audit_logs_insert on public.financial_audit_logs for insert to authenticated with check (true);

-- Seed products/plans.
insert into public.billing_products (code, name, description, product_type) values
 ('core','TOVYO Core','Core learning platform','subscription'),
 ('ai_credits','AI Credits','Additional AI usage credits','credit_pack'),
 ('family','Family Plan','Family billing','family'),
 ('institution','Institution Plan','Organisation billing','institution')
on conflict (code) do nothing;

insert into public.billing_plans (product_id, code, name, description, billing_interval, price_cents, currency, trial_days, sort_order)
select p.id, v.code, v.name, v.description, v.interval, v.price, 'INR', v.trial, v.sort
from public.billing_products p
cross join (values
 ('free','Free','Basic learning and limited AI','monthly',0,0,0),
 ('student','Student','Higher AI and exam prep','monthly',49900,7,1),
 ('plus','Plus','Advanced multimodal learning','monthly',99900,7,2),
 ('professional','Professional','Professional learning','monthly',199900,7,3),
 ('student_annual','Student Annual','Student billed annually','annual',499000,14,4),
 ('plus_annual','Plus Annual','Plus billed annually','annual',999000,14,5)
) as v(code,name,description,interval,price,trial,sort)
where p.code = 'core'
on conflict (code) do nothing;

-- Entitlements for free plan.
insert into public.plan_entitlements (plan_id, key, value_numeric, value_boolean)
select pl.id, e.key, e.val, e.bool from public.billing_plans pl
cross join (values
 ('ai_requests_per_day',10::numeric,null::boolean),
 ('document_uploads_per_week',2::numeric,null::boolean),
 ('voice_sessions_per_day',2::numeric,null::boolean),
 ('simulation_access',null::numeric,true)
) as e(key,val,bool)
where pl.code = 'free'
on conflict (plan_id,key) do nothing;

insert into public.plan_entitlements (plan_id, key, value_text)
select pl.id, 'simulation_access', 'basic' from public.billing_plans pl where pl.code = 'free'
on conflict (plan_id,key) do nothing;

insert into public.plan_entitlements (plan_id, key, value_numeric, value_boolean)
select pl.id, e.key, e.val, e.bool from public.billing_plans pl
cross join (values
 ('ai_requests_per_day',100::numeric,null::boolean),
 ('document_uploads_per_week',20::numeric,null::boolean),
 ('voice_sessions_per_day',20::numeric,null::boolean),
 ('exam_prep',null::numeric,true)
) as e(key,val,bool)
where pl.code = 'student'
on conflict (plan_id,key) do nothing;

insert into public.plan_entitlements (plan_id, key, value_numeric, value_boolean)
select pl.id, e.key, e.val, e.bool from public.billing_plans pl
cross join (values
 ('ai_requests_per_day',300::numeric,null::boolean),
 ('document_uploads_per_week',60::numeric,null::boolean),
 ('voice_sessions_per_day',60::numeric,null::boolean),
 ('multimodal_advanced',null::numeric,true)
) as e(key,val,bool)
where pl.code = 'plus'
on conflict (plan_id,key) do nothing;

insert into public.plan_entitlements (plan_id, key, value_numeric, value_boolean)
select pl.id, e.key, e.val, e.bool from public.billing_plans pl
cross join (values
 ('ai_requests_per_day',1000::numeric,null::boolean),
 ('document_uploads_per_week',200::numeric,null::boolean),
 ('voice_sessions_per_day',200::numeric,null::boolean),
 ('research_mode',null::numeric,true)
) as e(key,val,bool)
where pl.code = 'professional'
on conflict (plan_id,key) do nothing;

-- Triggers
create or replace function public.billing_touch_updated_at()
returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end;
$$;
drop trigger if exists billing_plans_touch on public.billing_plans;
create trigger billing_plans_touch before update on public.billing_plans for each row execute function public.billing_touch_updated_at();
drop trigger if exists subscriptions_touch on public.subscriptions;
create trigger subscriptions_touch before update on public.subscriptions for each row execute function public.billing_touch_updated_at();
drop trigger if exists payment_orders_touch on public.payment_orders;
create trigger payment_orders_touch before update on public.payment_orders for each row execute function public.billing_touch_updated_at();
drop trigger if exists usage_reservations_touch on public.usage_reservations;
create trigger usage_reservations_touch before update on public.usage_reservations for each row execute function public.billing_touch_updated_at();
drop trigger if exists organisations_touch on public.organisations;
create trigger organisations_touch before update on public.organisations for each row execute function public.billing_touch_updated_at();
drop trigger if exists billing_profiles_touch on public.billing_profiles;
create trigger billing_profiles_touch before update on public.billing_profiles for each row execute function public.billing_touch_updated_at();
drop trigger if exists credit_wallets_touch on public.credit_wallets;
create trigger credit_wallets_touch before update on public.credit_wallets for each row execute function public.billing_touch_updated_at();
