-- Melodix F6: playlists + favorites with strict owner RLS
-- Model: separate `favorites` table (not a special playlist) + `playlists` / `playlist_tracks`
-- Track metadata denormalized (no Melodix catalog): video_id, title, channel_title, thumbnail_url

-- —— Favorites (“Canciones que te gustan”) ——

create table public.favorites (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  video_id text not null,
  title text not null,
  channel_title text not null default '',
  thumbnail_url text,
  created_at timestamptz not null default now(),
  constraint favorites_user_video_unique unique (user_id, video_id)
);

comment on table public.favorites is 'Per-user liked tracks; metadata cached from YouTube/search/player';

create index favorites_user_id_created_at_idx
  on public.favorites (user_id, created_at desc);

grant select, insert, delete on table public.favorites to authenticated;
revoke all on table public.favorites from anon;

alter table public.favorites enable row level security;
alter table public.favorites force row level security;

create policy "favorites_select_own"
  on public.favorites
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "favorites_insert_own"
  on public.favorites
  for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "favorites_delete_own"
  on public.favorites
  for delete
  to authenticated
  using ((select auth.uid()) = user_id);

-- —— Playlists ——

create table public.playlists (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  name text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint playlists_name_not_blank check (char_length(trim(name)) > 0)
);

comment on table public.playlists is 'User-owned playlists (CRUD in app Biblioteca)';

create index playlists_user_id_updated_at_idx
  on public.playlists (user_id, updated_at desc);

grant select, insert, update, delete on table public.playlists to authenticated;
revoke all on table public.playlists from anon;

alter table public.playlists enable row level security;
alter table public.playlists force row level security;

create policy "playlists_select_own"
  on public.playlists
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "playlists_insert_own"
  on public.playlists
  for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "playlists_update_own"
  on public.playlists
  for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "playlists_delete_own"
  on public.playlists
  for delete
  to authenticated
  using ((select auth.uid()) = user_id);

create or replace function public.set_playlists_updated_at()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger playlists_set_updated_at
  before update on public.playlists
  for each row
  execute function public.set_playlists_updated_at();

-- —— Playlist tracks ——

create table public.playlist_tracks (
  id uuid primary key default gen_random_uuid(),
  playlist_id uuid not null references public.playlists (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  video_id text not null,
  title text not null,
  channel_title text not null default '',
  thumbnail_url text,
  position integer not null default 0,
  added_at timestamptz not null default now(),
  constraint playlist_tracks_playlist_video_unique unique (playlist_id, video_id),
  constraint playlist_tracks_position_nonneg check (position >= 0)
);

comment on table public.playlist_tracks is 'Tracks in a playlist; user_id denormalized for RLS + ownership checks';

create index playlist_tracks_playlist_id_position_idx
  on public.playlist_tracks (playlist_id, position);

create index playlist_tracks_user_id_idx
  on public.playlist_tracks (user_id);

grant select, insert, update, delete on table public.playlist_tracks to authenticated;
revoke all on table public.playlist_tracks from anon;

alter table public.playlist_tracks enable row level security;
alter table public.playlist_tracks force row level security;

-- Owner via denormalized user_id; WITH CHECK also verifies playlist ownership
create policy "playlist_tracks_select_own"
  on public.playlist_tracks
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "playlist_tracks_insert_own"
  on public.playlist_tracks
  for insert
  to authenticated
  with check (
    (select auth.uid()) = user_id
    and exists (
      select 1
      from public.playlists p
      where p.id = playlist_id
        and p.user_id = (select auth.uid())
    )
  );

create policy "playlist_tracks_update_own"
  on public.playlist_tracks
  for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check (
    (select auth.uid()) = user_id
    and exists (
      select 1
      from public.playlists p
      where p.id = playlist_id
        and p.user_id = (select auth.uid())
    )
  );

create policy "playlist_tracks_delete_own"
  on public.playlist_tracks
  for delete
  to authenticated
  using ((select auth.uid()) = user_id);

-- Touch parent playlist.updated_at when tracks change
create or replace function public.touch_playlist_on_track_change()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
declare
  target_playlist uuid;
begin
  target_playlist := coalesce(new.playlist_id, old.playlist_id);
  update public.playlists
  set updated_at = now()
  where id = target_playlist;
  return coalesce(new, old);
end;
$$;

create trigger playlist_tracks_touch_playlist
  after insert or update or delete on public.playlist_tracks
  for each row
  execute function public.touch_playlist_on_track_change();
