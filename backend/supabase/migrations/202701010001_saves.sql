-- Hordefall Protocol: one save for each signed-in player.
-- The game writes the whole save as one document; the two numbers beside it let a phone compare without reading it.
create table if not exists public.saves (
  user_id uuid primary key references auth.users (id) on delete cascade,
  data jsonb not null,
  updated_at timestamptz not null default now(),
  constraint saves_small check (pg_column_size(data) < 600000)
);

alter table public.saves enable row level security;

drop policy if exists "a player reads their own save" on public.saves;
create policy "a player reads their own save" on public.saves
  for select to authenticated using ((select auth.uid()) = user_id);

drop policy if exists "a player creates their own save" on public.saves;
create policy "a player creates their own save" on public.saves
  for insert to authenticated with check ((select auth.uid()) = user_id);

drop policy if exists "a player updates their own save" on public.saves;
create policy "a player updates their own save" on public.saves
  for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

drop policy if exists "a player deletes their own save" on public.saves;
create policy "a player deletes their own save" on public.saves
  for delete to authenticated using ((select auth.uid()) = user_id);

revoke all on public.saves from anon;
grant select, insert, update, delete on public.saves to authenticated;
