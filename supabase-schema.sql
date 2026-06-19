-- ============================================================
--  OOK Classroom Planner — databaseschema
-- ------------------------------------------------------------
--  Plak dit complete bestand in Supabase:
--    Supabase -> SQL Editor -> New query -> plakken -> Run.
--  Je hoeft niets aan te passen.
-- ============================================================

-- 1. Tabel met de gedeelde planning (alles in één rij, als JSON).
create table if not exists public.planner_state (
  id          text primary key,
  state       jsonb       not null default '{}'::jsonb,
  updated_at  timestamptz not null default now(),
  updated_by  text
);

-- 2. Beveiliging aanzetten (Row Level Security).
alter table public.planner_state enable row level security;

-- 3. Toegangsregels: alleen ingelogde @maascollege.nl-accounts
--    mogen de planning lezen en bewerken.
drop policy if exists "maascollege kan lezen"     on public.planner_state;
drop policy if exists "maascollege kan toevoegen" on public.planner_state;
drop policy if exists "maascollege kan wijzigen"  on public.planner_state;

create policy "maascollege kan lezen"
  on public.planner_state for select
  using ( (auth.jwt() ->> 'email') ilike '%@maascollege.nl' );

create policy "maascollege kan toevoegen"
  on public.planner_state for insert
  with check ( (auth.jwt() ->> 'email') ilike '%@maascollege.nl' );

create policy "maascollege kan wijzigen"
  on public.planner_state for update
  using      ( (auth.jwt() ->> 'email') ilike '%@maascollege.nl' )
  with check ( (auth.jwt() ->> 'email') ilike '%@maascollege.nl' );
