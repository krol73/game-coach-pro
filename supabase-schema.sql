-- Game Coach Pro Supabase Schema
-- Run this in Supabase SQL Editor after creating the project.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  display_name text,
  membership_type text not null default 'free',
  onboarding_completed boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.user_games (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  game_id text not null,
  title text not null,
  platforms text[] not null default '{}',
  status text check (status in ('own','playing','want','saved')),
  saved boolean not null default false,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(user_id, game_id)
);

create table if not exists public.accessibility_preferences (
  user_id uuid primary key references auth.users(id) on delete cascade,
  theme text not null default 'dark',
  high_contrast boolean not null default false,
  large_buttons boolean not null default false,
  reduced_motion boolean not null default false,
  updated_at timestamptz not null default now()
);

create table if not exists public.compatibility_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  platforms text[] not null default '{}',
  controller_setups text[] not null default '{}',
  hand_use text,
  preferred_pace text,
  updated_at timestamptz not null default now()
);

create table if not exists public.user_submitted_games (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  title text not null,
  platforms text[] not null default '{}',
  accessibility_notes text,
  review_status text not null default 'pending' check (review_status in ('pending','approved','rejected')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.coach_memory (
  user_id uuid primary key references auth.users(id) on delete cascade,
  preferred_controller text,
  preferred_coaching_style text,
  known_struggles text[] not null default '{}',
  favorite_game_types text[] not null default '{}',
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.user_games enable row level security;
alter table public.accessibility_preferences enable row level security;
alter table public.compatibility_profiles enable row level security;
alter table public.user_submitted_games enable row level security;
alter table public.coach_memory enable row level security;

create policy "Users can read own profile" on public.profiles for select using (auth.uid() = id);
create policy "Users can insert own profile" on public.profiles for insert with check (auth.uid() = id);
create policy "Users can update own profile" on public.profiles for update using (auth.uid() = id);

create policy "Users can manage own games" on public.user_games for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users can manage own accessibility preferences" on public.accessibility_preferences for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users can manage own compatibility profile" on public.compatibility_profiles for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users can create submitted games" on public.user_submitted_games for insert with check (auth.uid() = user_id);
create policy "Users can read own submitted games" on public.user_submitted_games for select using (auth.uid() = user_id);
create policy "Users can manage own coach memory" on public.coach_memory for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create or replace function public.set_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

drop trigger if exists profiles_updated_at on public.profiles;
create trigger profiles_updated_at before update on public.profiles for each row execute function public.set_updated_at();

drop trigger if exists user_games_updated_at on public.user_games;
create trigger user_games_updated_at before update on public.user_games for each row execute function public.set_updated_at();
