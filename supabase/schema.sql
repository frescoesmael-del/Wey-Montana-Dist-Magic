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


-- Criar automaticamente o perfil quando uma conta é registada.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name, artist_name, role)
  values (
    new.id,
    nullif(trim(new.raw_user_meta_data ->> 'display_name'), ''),
    nullif(trim(new.raw_user_meta_data ->> 'artist_name'), ''),
    case
      when new.raw_user_meta_data ->> 'role' in ('artist', 'producer', 'client')
        then new.raw_user_meta_data ->> 'role'
      else 'artist'
    end
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- Impedir que um utilizador altere o seu próprio tipo de perfil.
create or replace function public.protect_profile_role()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if auth.uid() = old.id and new.role is distinct from old.role then
    raise exception 'O tipo de conta não pode ser alterado pelo próprio utilizador.';
  end if;
  return new;
end;
$$;

drop trigger if exists protect_profile_role_before_update on public.profiles;
create trigger protect_profile_role_before_update
  before update on public.profiles
  for each row execute procedure public.protect_profile_role();
