create extension if not exists pgcrypto;
create extension if not exists moddatetime;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  full_name text null,
  avatar_url text null,
  gmail_access_token text null,
  gmail_refresh_token text null,
  token_expires_at timestamptz null,
  daily_send_limit int not null default 50,
  current_daily_sends int not null default 0,
  last_send_date date default current_date,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

comment on column public.profiles.gmail_access_token is 'Encrypted at application layer';

create table if not exists public.prospects (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  email text not null,
  first_name text null,
  last_name text null,
  company_name text null,
  linkedin_url text null,
  status text not null default 'new',
  reply_likelihood_score int default 0,
  hiring_signal_detected boolean default false,
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  constraint prospects_user_email_key unique (user_id, email),
  constraint prospects_status_check check (
    status in (
      'new',
      'enriching',
      'enriched',
      'drafted',
      'scheduled',
      'sent',
      'replied',
      'bounced',
      'ignored'
    )
  ),
  constraint prospects_reply_likelihood_score_check check (
    reply_likelihood_score between 0 and 100
  )
);

create table if not exists public.job_queue (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  task_type text not null,
  payload jsonb default '{}'::jsonb,
  status text not null default 'pending',
  attempts int default 0,
  last_error text null,
  created_at timestamptz default now(),
  constraint job_queue_task_type_check check (
    task_type in ('enrich_prospect', 'generate_email', 'send_email', 'sync_replies')
  ),
  constraint job_queue_status_check check (
    status in ('pending', 'processing', 'completed', 'failed')
  )
);

create table if not exists public.outreach_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  prospect_id uuid not null references public.prospects(id) on delete cascade,
  event_type text not null,
  metadata jsonb default '{}'::jsonb,
  occurred_at timestamptz default now(),
  constraint outreach_logs_event_type_check check (
    event_type in ('email_sent', 'reply_received', 'status_change')
  )
);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, email, full_name)
  values (
    new.id,
    new.email,
    new.raw_user_meta_data ->> 'full_name'
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row
execute function public.handle_new_user();

drop trigger if exists set_profiles_updated_at on public.profiles;
create trigger set_profiles_updated_at
before update on public.profiles
for each row
execute procedure moddatetime(updated_at);

drop trigger if exists set_prospects_updated_at on public.prospects;
create trigger set_prospects_updated_at
before update on public.prospects
for each row
execute procedure moddatetime(updated_at);

alter table public.profiles enable row level security;
alter table public.prospects enable row level security;
alter table public.job_queue enable row level security;
alter table public.outreach_logs enable row level security;

drop policy if exists profiles_select_own on public.profiles;
create policy profiles_select_own
on public.profiles
for select
to authenticated
using (auth.uid() = id);

drop policy if exists profiles_update_own on public.profiles;
create policy profiles_update_own
on public.profiles
for update
to authenticated
using (auth.uid() = id)
with check (auth.uid() = id);

drop policy if exists prospects_all_own on public.prospects;
create policy prospects_all_own
on public.prospects
for all
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

drop policy if exists job_queue_select_own on public.job_queue;
create policy job_queue_select_own
on public.job_queue
for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists job_queue_insert_own on public.job_queue;
create policy job_queue_insert_own
on public.job_queue
for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists outreach_logs_select_own on public.outreach_logs;
create policy outreach_logs_select_own
on public.outreach_logs
for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists outreach_logs_insert_own on public.outreach_logs;
create policy outreach_logs_insert_own
on public.outreach_logs
for insert
to authenticated
with check (auth.uid() = user_id);

create index if not exists idx_prospects_user_id on public.prospects using btree (user_id);
create index if not exists idx_prospects_email on public.prospects using btree (email);
create index if not exists idx_prospects_status on public.prospects using btree (status);
create index if not exists idx_job_queue_status on public.job_queue using btree (status);
create index if not exists idx_outreach_logs_prospect_id on public.outreach_logs using btree (prospect_id);
