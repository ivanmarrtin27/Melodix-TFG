-- Melodix F3: ad gate RPCs + protect last_ad_watched_at from client forgery

-- Block direct client UPDATE of last_ad_watched_at unless mark_ad_watched() opts in
create or replace function public.protect_last_ad_watched_at()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if new.last_ad_watched_at is distinct from old.last_ad_watched_at then
    if current_setting('melodix.allow_ad_mark', true) is distinct from 'on' then
      new.last_ad_watched_at := old.last_ad_watched_at;
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists profiles_protect_last_ad_watched_at on public.profiles;

create trigger profiles_protect_last_ad_watched_at
  before update on public.profiles
  for each row
  execute function public.protect_last_ad_watched_at();

-- Sets last_ad_watched_at = now() for the authenticated user (server clock)
create or replace function public.mark_ad_watched()
returns timestamptz
language plpgsql
security invoker
set search_path = ''
as $$
declare
  ts timestamptz;
  uid uuid := (select auth.uid());
begin
  if uid is null then
    raise exception 'not authenticated';
  end if;

  perform set_config('melodix.allow_ad_mark', 'on', true);

  update public.profiles
  set last_ad_watched_at = now()
  where id = uid
  returning last_ad_watched_at into ts;

  if ts is null then
    raise exception 'profile not found';
  end if;

  return ts;
end;
$$;

revoke all on function public.mark_ad_watched() from public;
grant execute on function public.mark_ad_watched() to authenticated;

comment on function public.mark_ad_watched() is
  'F3: stamp last_ad_watched_at with server now(); only path that may change the column';

-- Server-side 24h window check
create or replace function public.has_valid_ad_access()
returns boolean
language sql
stable
security invoker
set search_path = ''
as $$
  select exists (
    select 1
    from public.profiles
    where id = (select auth.uid())
      and last_ad_watched_at is not null
      and last_ad_watched_at > (now() - interval '24 hours')
  );
$$;

revoke all on function public.has_valid_ad_access() from public;
grant execute on function public.has_valid_ad_access() to authenticated;

comment on function public.has_valid_ad_access() is
  'F3: true if caller profile has last_ad_watched_at within the last 24 hours';
