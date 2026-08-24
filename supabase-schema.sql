-- ============================================================
--  Online Onderwijsmateriaal Planner — databaseschema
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

-- ============================================================
--  Bibliotheek: flashcards & quizzen (elk item is een eigen rij)
-- ------------------------------------------------------------
--  Deze tabel maakt de losse, deelbare links mogelijk: leerlingen
--  klikken een link naar precies één flashcards- of quizset, zonder
--  in te loggen. Daarom mag IEDEREEN deze tabel lezen (select), maar
--  alleen @maascollege.nl mag items aanmaken/wijzigen/verwijderen.
-- ============================================================
--  `type` bepaalt welke publieke speelpagina het item toont (quiz.html,
--  flashcards.html, ...). Komt er later een werkvorm bij, breid dan deze lijst
--  uit -- zie de migratie onderaan dit bestand -- en voeg hem toe aan
--  WERKVORM_TYPES in index.html plus een eigen speelpagina.
create table if not exists public.library_items (
  id          text primary key,
  type        text not null check (type in ('flashcards','quiz')),
  title       text not null default '',
  data        jsonb not null default '{}'::jsonb,
  program     text,
  block       text,
  week        text,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

alter table public.library_items enable row level security;

drop policy if exists "iedereen kan lezen"        on public.library_items;
drop policy if exists "maascollege kan schrijven"  on public.library_items;
drop policy if exists "maascollege kan wijzigen"   on public.library_items;
drop policy if exists "maascollege kan verwijderen" on public.library_items;

-- Ook niet-ingelogde bezoekers (leerlingen die op een link klikken) mogen lezen.
create policy "iedereen kan lezen"
  on public.library_items for select
  using ( true );

create policy "maascollege kan schrijven"
  on public.library_items for insert
  with check ( (auth.jwt() ->> 'email') ilike '%@maascollege.nl' );

create policy "maascollege kan wijzigen"
  on public.library_items for update
  using      ( (auth.jwt() ->> 'email') ilike '%@maascollege.nl' )
  with check ( (auth.jwt() ->> 'email') ilike '%@maascollege.nl' );

create policy "maascollege kan verwijderen"
  on public.library_items for delete
  using ( (auth.jwt() ->> 'email') ilike '%@maascollege.nl' );

-- ============================================================
--  Migratie: een nieuwe werkvorm toestaan
-- ------------------------------------------------------------
--  Draai dit in de SQL Editor zodra er een werkvorm bijkomt. Vervang
--  'nieuwe-werkvorm' door de type-sleutel die je ook in index.html
--  (WERKVORM_TYPES) en in de webapp gebruikt.
--
--    alter table public.library_items drop constraint library_items_type_check;
--    alter table public.library_items add constraint library_items_type_check
--      check (type in ('flashcards','quiz','nieuwe-werkvorm'));
--
--  Meerdere items van hetzelfde type in dezelfde week hoeven niets: `id` is de
--  enige sleutel, dus een week kan er zoveel bevatten als nodig.
-- ============================================================
