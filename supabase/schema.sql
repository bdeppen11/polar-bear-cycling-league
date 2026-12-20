-- Polar Bear Cycling League — initial Supabase schema
-- Run this in Supabase SQL Editor. Keep RLS enabled; policies are intentionally
-- conservative until the league's authentication and admin model are configured.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.leagues (
  id uuid primary key default gen_random_uuid(),
  name text not null default 'Polar Bear Cycling League',
  season integer not null default 2027,
  draft_at timestamptz,
  draft_order_reveal_at timestamptz,
  roster_size integer not null default 12 check (roster_size between 10 and 12),
  counted_riders integer not null default 7 check (counted_riders = 7),
  pick_seconds integer not null default 90 check (pick_seconds = 90),
  status text not null default 'setup' check (status in ('setup','draft_scheduled','drafting','active','completed')),
  created_at timestamptz not null default now()
);

create table if not exists public.league_members (
  id uuid primary key default gen_random_uuid(),
  league_id uuid not null references public.leagues(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  team_name text not null,
  draft_position integer,
  joined_at timestamptz not null default now(),
  unique (league_id, user_id),
  unique (league_id, draft_position)
);

create table if not exists public.riders (
  id uuid primary key default gen_random_uuid(),
  uci_rider_id text unique,
  full_name text not null,
  nationality text,
  pro_team text,
  uci_rank_2026 integer,
  excluded_from_draft boolean not null default false,
  exclusion_reason text,
  created_at timestamptz not null default now()
);

-- Explicitly exclude Tadej Pogačar from the draft pool.
-- This row is a placeholder until the official 2026 rider import is loaded.
insert into public.riders (full_name, excluded_from_draft, exclusion_reason)
select 'Tadej Pogačar', true, 'League rule: excluded from 2027 draft'
where not exists (select 1 from public.riders where lower(full_name) = lower('Tadej Pogačar'));

create table if not exists public.draft_picks (
  id uuid primary key default gen_random_uuid(),
  league_id uuid not null references public.leagues(id) on delete cascade,
  member_id uuid not null references public.league_members(id) on delete cascade,
  rider_id uuid not null references public.riders(id),
  round integer not null,
  pick_number integer not null,
  picked_at timestamptz not null default now(),
  unique (league_id, rider_id),
  unique (league_id, pick_number)
);

create table if not exists public.trades (
  id uuid primary key default gen_random_uuid(),
  league_id uuid not null references public.leagues(id) on delete cascade,
  proposer_member_id uuid not null references public.league_members(id),
  recipient_member_id uuid not null references public.league_members(id),
  status text not null default 'pending' check (status in ('pending','accepted','rejected','cancelled')),
  message text,
  created_at timestamptz not null default now(),
  resolved_at timestamptz
);

create table if not exists public.trade_riders (
  id uuid primary key default gen_random_uuid(),
  trade_id uuid not null references public.trades(id) on delete cascade,
  from_member_id uuid not null references public.league_members(id),
  rider_id uuid not null references public.riders(id),
  unique (trade_id, rider_id)
);

create table if not exists public.race_results (
  id uuid primary key default gen_random_uuid(),
  rider_id uuid not null references public.riders(id) on delete cascade,
  race_name text not null,
  race_date date not null,
  uci_points integer not null check (uci_points >= 0),
  source text not null default 'manual_import',
  source_reference text,
  imported_at timestamptz not null default now(),
  unique (rider_id, race_name, race_date)
);

create index if not exists idx_race_results_date on public.race_results(race_date);
create index if not exists idx_draft_picks_member on public.draft_picks(member_id);
create index if not exists idx_trade_status on public.trades(status);

-- Season points are additive: race_results stores points earned in 2027,
-- not the rolling 52-week UCI ranking total.
create or replace view public.rider_season_points as
select r.id as rider_id, r.full_name,
       coalesce(sum(rr.uci_points), 0)::bigint as season_points
from public.riders r
left join public.race_results rr
  on rr.rider_id = r.id
 and rr.race_date >= date '2027-01-01'
 and rr.race_date < date '2028-01-01'
group by r.id, r.full_name;

-- Team score = sum of the top seven rider totals on that team's roster.
create or replace view public.team_scores as
with rider_totals as (
  select lm.id as member_id, lm.team_name, dp.rider_id,
         coalesce(sum(rr.uci_points), 0)::bigint as points
  from public.league_members lm
  left join public.draft_picks dp on dp.member_id = lm.id
  left join public.race_results rr
    on rr.rider_id = dp.rider_id
   and rr.race_date >= date '2027-01-01'
   and rr.race_date < date '2028-01-01'
  group by lm.id, lm.team_name, dp.rider_id
), ranked as (
  select *, row_number() over (partition by member_id order by points desc nulls last) as scoring_rank
  from rider_totals
)
select member_id, team_name,
       coalesce(sum(points) filter (where scoring_rank <= 7), 0)::bigint as team_points,
       count(*) filter (where scoring_rank <= 7 and rider_id is not null)::integer as counted_riders
from ranked
group by member_id, team_name;

-- Enable RLS. Add user/admin policies before connecting client-side writes.
alter table public.profiles enable row level security;
alter table public.leagues enable row level security;
alter table public.league_members enable row level security;
alter table public.riders enable row level security;
alter table public.draft_picks enable row level security;
alter table public.trades enable row level security;
alter table public.trade_riders enable row level security;
alter table public.race_results enable row level security;

-- Public read access is limited to non-sensitive league data.
create policy "riders are readable" on public.riders for select using (true);
create policy "leagues are readable" on public.leagues for select using (true);
create policy "league members are readable" on public.league_members for select using (true);
create policy "draft picks are readable" on public.draft_picks for select using (true);
create policy "race results are readable" on public.race_results for select using (true);
create policy "trades are readable" on public.trades for select using (true);
create policy "trade riders are readable" on public.trade_riders for select using (true);

-- Note: profile reads/writes and all mutations require authenticated policies
-- tailored to the chosen league admin and membership model before launch.
