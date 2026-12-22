-- =====================================================================
-- RA Sales Board — Supabase Database Schema & Strict Security Rules (RLS)
-- =====================================================================
-- IMPORTANT: Replace BOTH occurrences of kuberalpharesearchra@gmail.com below
-- with the EXACT same Admin Gmail you put in supabase-config.js.
-- Paste this whole file into Supabase Dashboard -> SQL Editor -> Run.
-- =====================================================================

-- 1. Profiles table (employee approval & block control)
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  name text not null,
  email text not null,
  disabled boolean not null default false,
  approved boolean not null default false,
  created_at bigint not null default (extract(epoch from now()) * 1000)::bigint,
  updated_at bigint not null default (extract(epoch from now()) * 1000)::bigint
);

-- 2. Leads table (strict per-employee privacy + soft-delete Trash)
create table if not exists public.leads (
  id uuid primary key default gen_random_uuid(),
  owner_uid uuid not null,
  owner_email text not null,
  employee text not null,
  client text not null check (char_length(client) > 0 and char_length(client) <= 150),
  phone text not null default '',
  capital numeric not null default 0,
  segment text not null default 'Equity Cash',
  start_date text not null default '',
  value numeric not null default 0,
  stage text not null default 'New' check (stage in ('New', 'Contacted', 'Demo', 'KYC', 'Won', 'Lost')),
  follow_up text not null default '',
  notes text not null default '',
  history jsonb not null default '[]'::jsonb,
  deleted boolean not null default false,
  deleted_at bigint,
  deleted_by text not null default '',
  created_at bigint not null default (extract(epoch from now()) * 1000)::bigint,
  updated_at bigint not null default (extract(epoch from now()) * 1000)::bigint
);

create index if not exists idx_leads_owner_uid on public.leads(owner_uid);
create index if not exists idx_leads_updated_at on public.leads(updated_at desc);

-- 3. Security helper functions
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from auth.users u
    where u.id = auth.uid()
      and lower(u.email) = lower('kuberalpharesearchra@gmail.com')
      and u.email_confirmed_at is not null
  );
$$;

-- Employee office hours check (server-side IST clock: 08:30 AM to 06:30 PM)
create or replace function public.is_within_work_hours()
returns boolean
language sql
stable
as $$
  select (now() at time zone 'Asia/Kolkata')::time
    between time '08:30:00' and time '18:30:00';
$$;

create or replace function public.is_active_user()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select public.is_admin()
    or (
      public.is_within_work_hours()
      and exists (
        select 1
        from public.profiles p
        where p.id = auth.uid()
          and p.disabled = false
          and p.approved = true
      )
    );
$$;

-- 4. Auto-create profile row on every new user signup
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_name text;
  v_admin boolean;
  v_now bigint;
begin
  v_name := coalesce(nullif(trim(new.raw_user_meta_data ->> 'name'), ''), split_part(new.email, '@', 1));
  v_admin := lower(new.email) = lower('kuberalpharesearchra@gmail.com');
  v_now := (extract(epoch from now()) * 1000)::bigint;

  insert into public.profiles (id, name, email, disabled, approved, created_at, updated_at)
  values (new.id, v_name, lower(new.email), false, v_admin, v_now, v_now)
  on conflict (id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- 5. Enable Row Level Security (RLS)
alter table public.profiles enable row level security;
alter table public.leads enable row level security;

-- Drop old policies if re-running script
drop policy if exists "profiles_select" on public.profiles;
drop policy if exists "profiles_update_admin" on public.profiles;
drop policy if exists "profiles_delete_admin" on public.profiles;

create policy "profiles_select" on public.profiles
  for select using (public.is_admin() or id = auth.uid());

-- Only Admin can approve/block/edit profile access flags
create policy "profiles_update_admin" on public.profiles
  for update using (public.is_admin()) with check (public.is_admin());

create policy "profiles_delete_admin" on public.profiles
  for delete using (public.is_admin());

-- Leads policies
drop policy if exists "leads_select" on public.leads;
drop policy if exists "leads_insert" on public.leads;
drop policy if exists "leads_update_admin" on public.leads;
drop policy if exists "leads_update_owner" on public.leads;
drop policy if exists "leads_delete_admin" on public.leads;

-- Employee sees ONLY their own leads; verified Admin sees EVERYONE's leads
create policy "leads_select" on public.leads
  for select using (
    public.is_admin()
    or (public.is_active_user() and owner_uid = auth.uid())
  );

-- Active & approved employee can create leads only for themselves (not pre-deleted)
create policy "leads_insert" on public.leads
  for insert with check (
    public.is_admin()
    or (
      public.is_active_user()
      and owner_uid = auth.uid()
      and lower(owner_email) = lower(coalesce(auth.jwt() ->> 'email', ''))
      and deleted = false
    )
  );

-- Admin can update/transfer/restore any lead
create policy "leads_update_admin" on public.leads
  for update using (public.is_admin()) with check (public.is_admin());

-- Active employee can update or soft-delete ONLY their own leads (cannot reassign ownership)
create policy "leads_update_owner" on public.leads
  for update
  using (public.is_active_user() and owner_uid = auth.uid())
  with check (
    public.is_active_user()
    and owner_uid = auth.uid()
    and lower(owner_email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );

-- Only Admin can permanently delete leads (prevents ex-employees wiping client data)
create policy "leads_delete_admin" on public.leads
  for delete using (public.is_admin());

-- 6. Enable Realtime updates (so Admin dashboard & live blocking update instantly)
do $$
begin
  begin
    alter publication supabase_realtime add table public.leads;
  exception when duplicate_object then null;
  end;
  begin
    alter publication supabase_realtime add table public.profiles;
  exception when duplicate_object then null;
  end;
end $$;
