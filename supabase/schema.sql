begin;
create table public.contacts (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 name text not null,
 phone text not null check (phone ~ '^[1-9][0-9]{7,14}$'),
 consent boolean not null default false,
 opted_out boolean not null default false,
 created_at timestamptz not null default now(),
 unique(owner_id,phone), unique(owner_id,id)
);
create table public.audiences (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 name text not null,
 unique(owner_id,name), unique(owner_id,id)
);
create table public.audience_contacts (
 owner_id uuid not null default auth.uid(),
 audience_id uuid not null,
 contact_id uuid not null,
 primary key(owner_id,audience_id,contact_id),
 foreign key(owner_id,audience_id) references public.audiences(owner_id,id) on delete cascade,
 foreign key(owner_id,contact_id) references public.contacts(owner_id,id) on delete cascade
);
create table public.campaigns (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 name text not null, message text not null,
 created_at timestamptz not null default now(),
 unique(owner_id,id)
);
create table public.campaign_recipients (
 owner_id uuid not null default auth.uid(),
 campaign_id uuid not null,
 contact_id uuid not null,
 status text not null default 'pending' check(status in ('pending','confirmed','skipped')),
 confirmed_at timestamptz,
 primary key(owner_id,campaign_id,contact_id),
 foreign key(owner_id,campaign_id) references public.campaigns(owner_id,id) on delete cascade,
 foreign key(owner_id,contact_id) references public.contacts(owner_id,id) on delete cascade
);
do $$
declare t text;
begin
 foreach t in array array['contacts','audiences','audience_contacts','campaigns','campaign_recipients'] loop
 execute format('alter table public.%I enable row level security',t);
 execute format('revoke all on public.%I from anon',t);
 execute format('grant select,insert,update,delete on public.%I to authenticated',t);
 execute format('create policy owner_access on public.%I for all to authenticated using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()))',t);
 end loop;
end $$;
commit;
