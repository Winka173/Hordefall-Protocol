-- A call that touches the database and gives nothing away: the keep-alive job uses it so the free project is not paused.
create or replace function public.ping() returns integer language sql stable as $$ select 1 $$;
revoke all on function public.ping() from public;
grant execute on function public.ping() to anon, authenticated;
