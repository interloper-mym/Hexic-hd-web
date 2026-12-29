-- Hexic online leaderboard. Run once in Supabase: SQL Editor > New query > paste > Run.
-- Safe to run again: it keeps existing scores. Already ran the first version? Run this one too.

create table if not exists public.hexic_scores (
  player     uuid        not null,   -- private id from the player's browser, never sent to others
  mode       text        not null check (mode in ('Marathon','Timed','Survival')),
  name       text        not null check (char_length(name) between 1 and 16),
  diff       text        not null default '' check (char_length(diff) <= 24),
  score      bigint      not null check (score between 1 and 999999999999),
  updated_at timestamptz not null default now(),
  primary key (player, mode)         -- one row per player and mode: their best score
);
-- What the game's score panel shows: clusters,flowers,pearls,bombs,bonuses,bomb combos,star combos
alter table public.hexic_scores add column if not exists stats text not null default ''
  check (stats ~ '^([0-9]{1,7}(,[0-9]{1,7}){6})?$');

create index if not exists hexic_scores_rank on public.hexic_scores (mode, score desc, updated_at);

-- No direct access to the table. The game can only use the functions below.
alter table public.hexic_scores enable row level security;
revoke all on public.hexic_scores from anon, authenticated;

drop function if exists public.hexic_submit(uuid, text, text, text, bigint);
create or replace function public.hexic_submit(p_player uuid, p_name text, p_mode text, p_diff text, p_score bigint, p_stats text default '')
returns void language sql security definer set search_path = '' as $$
  insert into public.hexic_scores as s (player, mode, name, diff, score, stats)
  values (p_player, p_mode, coalesce(nullif(btrim(p_name), ''), 'Player'), coalesce(p_diff, ''), p_score, coalesce(p_stats, ''))
  on conflict (player, mode) do update set
    name       = excluded.name,
    diff       = case when excluded.score > s.score then excluded.diff else s.diff end,
    stats      = case when excluded.score > s.score then excluded.stats else s.stats end,
    updated_at = case when excluded.score > s.score then now() else s.updated_at end,
    score      = greatest(s.score, excluded.score);
$$;

create or replace function public.hexic_rename(p_player uuid, p_name text)
returns void language sql security definer set search_path = '' as $$
  update public.hexic_scores set name = btrim(p_name) where player = p_player;
$$;

-- Top 10 of each mode, plus the caller's own row if it is lower down.
create or replace function public.hexic_top(p_player uuid)
returns table (mode text, place bigint, name text, diff text, score bigint, me boolean)
language sql stable security definer set search_path = '' as $$
  select r.mode, r.place, r.name, r.diff, r.score, r.player = p_player
  from (select s.*, row_number() over (partition by s.mode order by s.score desc, s.updated_at, s.player) as place
        from public.hexic_scores s) r
  where r.place <= 10 or r.player = p_player
  order by r.mode, r.place;
$$;

-- Ten rows of one mode for the game's Leaderboards screen, starting at p_from.
-- p_from = 0 gives the page around the caller, or nothing if they have no score.
create or replace function public.hexic_page(p_player uuid, p_mode text, p_from int)
returns table (place bigint, total bigint, name text, diff text, score bigint, stats text, me boolean)
language sql stable security definer set search_path = '' as $$
  with r as (
    select s.*, row_number() over (order by s.score desc, s.updated_at, s.player) as place, count(*) over () as total
    from public.hexic_scores s where s.mode = p_mode
  ), f as (
    select case when p_from > 0 then p_from::bigint
                else (select greatest(1, r.place - 4) from r where r.player = p_player) end as first
  )
  select r.place, r.total, r.name, r.diff, r.score, r.stats, r.player = p_player
  from r, f where r.place >= f.first and r.place < f.first + 10
  order by r.place;
$$;

revoke all on function public.hexic_page(uuid, text, int) from public;
grant execute on function public.hexic_page(uuid, text, int) to anon, authenticated;
revoke all on function public.hexic_submit(uuid, text, text, text, bigint, text) from public;
revoke all on function public.hexic_rename(uuid, text) from public;
revoke all on function public.hexic_top(uuid) from public;
grant execute on function public.hexic_submit(uuid, text, text, text, bigint, text) to anon, authenticated;
grant execute on function public.hexic_rename(uuid, text) to anon, authenticated;
grant execute on function public.hexic_top(uuid) to anon, authenticated;

notify pgrst, 'reload schema';
