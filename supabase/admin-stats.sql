-- The League of Smiling DMs: member tally for moderators.
-- Returns totals only (no emails or names), and only to accounts in public.admins.
create or replace function public.league_tally() returns json
language plpgsql stable security definer set search_path = public as $$
begin
  if not exists (select 1 from admins where user_id = auth.uid()) then
    return null;
  end if;
  return json_build_object(
    'members',  (select count(*) from auth.users where email_confirmed_at is not null),
    'week',     (select count(*) from auth.users where email_confirmed_at is not null and created_at > now() - interval '7 days'),
    'month',    (select count(*) from auth.users where email_confirmed_at is not null and created_at > now() - interval '30 days'),
    'monsters', (select count(*) from archive)
  );
end
$$;
revoke all on function public.league_tally() from public, anon;
grant execute on function public.league_tally() to authenticated;
