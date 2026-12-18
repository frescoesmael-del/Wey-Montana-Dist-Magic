-- WEY MONTANA DIST MAGIC — esquema inicial Supabase
-- Executa no SQL Editor do teu projeto Supabase.
-- Segurança: RLS ativa; utilizadores só consultam/alteram os próprios registos.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  artist_name text,
  role text not null default 'artist' check (role in ('artist','producer','client')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.release_submissions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  release_type text not null check (release_type in ('single','ep','album')),
  artist_name text not null,
  release_title text not null,
  genre text,
  planned_release_date date,
  status text not null default 'submitted'
    check (status in ('submitted','under_review','approved','rejected','distributed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.release_submissions enable row level security;

drop policy if exists "Users can view own profile" on public.profiles;
create policy "Users can view own profile" on public.profiles
  for select to authenticated using (auth.uid() = id);
drop policy if exists "Users can create own profile" on public.profiles;
create policy "Users can create own profile" on public.profiles
  for insert to authenticated with check (auth.uid() = id);
drop policy if exists "Users can update own profile" on public.profiles;
create policy "Users can update own profile" on public.profiles
  for update to authenticated using (auth.uid() = id) with check (auth.uid() = id);

drop policy if exists "Users can view own submissions" on public.release_submissions;
create policy "Users can view own submissions" on public.release_submissions
  for select to authenticated using (auth.uid() = user_id);
drop policy if exists "Users can create own submissions" on public.release_submissions;
create policy "Users can create own submissions" on public.release_submissions
  for insert to authenticated with check (auth.uid() = user_id);

-- Não permitir que utilizadores alterem o estado de distribuição.
-- Alterações administrativas devem ser feitas por backend seguro com service_role.
