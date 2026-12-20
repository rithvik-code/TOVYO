-- Phase: Manual UPI payments with owner approval.
--
-- Adds UPI reference (UTR) tracking to payment_orders and an audit table
-- for submit/approve/reject events. Existing Razorpay and mock flows are
-- unchanged.

alter table public.payment_orders
  add column if not exists upi_utr text;

alter table public.payment_orders
  add column if not exists upi_submitted_at timestamptz;

-- Block duplicate UTR numbers.
create unique index if not exists payment_orders_upi_utr_unique
  on public.payment_orders (upi_utr)
  where upi_utr is not null;

-- Audit trail for manual UPI submissions and decisions.
create table if not exists public.upi_payment_events (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.payment_orders (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  actor_user_id uuid references public.profiles (id) on delete set null,
  action text not null check (action in ('submitted', 'approved', 'rejected')),
  utr text,
  note text check (note is null or char_length(note) <= 500),
  created_at timestamptz not null default now()
);
create index if not exists upi_payment_events_order_idx
  on public.upi_payment_events (order_id, created_at desc);
create index if not exists upi_payment_events_user_idx
  on public.upi_payment_events (user_id, created_at desc);

-- RLS (owner or staff can read; admin or owner can insert).
alter table public.upi_payment_events enable row level security;
alter table public.upi_payment_events force row level security;

drop policy if exists upi_payment_events_select on public.upi_payment_events;
create policy upi_payment_events_select on public.upi_payment_events
  for select to authenticated
  using (user_id = auth.uid() or public.is_staff());

drop policy if exists upi_payment_events_insert on public.upi_payment_events;
create policy upi_payment_events_insert on public.upi_payment_events
  for insert to authenticated
  with check (public.is_admin() or user_id = auth.uid());

-- Allow admins to record payment transactions when approving a UPI order.
drop policy if exists payment_transactions_insert on public.payment_transactions;
create policy payment_transactions_insert on public.payment_transactions
  for insert to authenticated
  with check (user_id = auth.uid() or public.is_admin());
