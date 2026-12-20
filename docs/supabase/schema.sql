-- Field Log — visits table + RLS (run in Supabase SQL editor).
-- No secrets in this file. Use the project URL and anon key only in dart-defines.

create table if not exists public.visits (
  id uuid primary key,
  user_id uuid not null default auth.uid(),
  shop_name text not null,
  outcome text not null,
  note text,
  created_at timestamptz not null,
  accepted_at timestamptz not null default now()
);

alter table public.visits enable row level security;

drop policy if exists visits_select_own on public.visits;
create policy visits_select_own
  on public.visits
  for select
  using (auth.uid() = user_id);

drop policy if exists visits_insert_own on public.visits;
create policy visits_insert_own
  on public.visits
  for insert
  with check (auth.uid() = user_id);

drop policy if exists visits_update_own on public.visits;
create policy visits_update_own
  on public.visits
  for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Dashboard: Authentication → Providers → Anonymous sign-ins → Enable.
-- Never put the service_role key in the Flutter app.
