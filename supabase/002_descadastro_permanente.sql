-- Descadastro permanente: lembra o telefone de quem pediu para sair,
-- mesmo que o cliente seja excluído e importado de novo.
-- Rode uma vez no SQL Editor do Supabase. Pode ser repetido sem problema.
begin;
do $$ begin
 if to_regclass('public.contacts') is null or to_regclass('public.campaigns') is null
    or to_regclass('public.campaign_recipients') is null then
  raise exception 'Faltam tabelas do schema.sql (contacts, campaigns ou campaign_recipients).';
 end if;
end $$;
create table if not exists public.opt_outs (
 owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 phone text not null,
 created_at timestamptz not null default now(),
 primary key(owner_id,phone)
);
alter table public.opt_outs enable row level security;
revoke all on public.opt_outs from anon;
grant select,insert,update,delete on public.opt_outs to authenticated;
drop policy if exists owner_access on public.opt_outs;
create policy owner_access on public.opt_outs for all to authenticated
 using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));

-- Telefone já descadastrado volta sempre bloqueado; bloqueado nunca tem consentimento.
create or replace function public.apply_opt_out() returns trigger
language plpgsql set search_path = '' as $$
begin
 if tg_op = 'INSERT' or new.phone is distinct from old.phone then
  if exists (select 1 from public.opt_outs o where o.owner_id = new.owner_id and o.phone = new.phone) then
   new.opted_out := true;
  end if;
 end if;
 if new.opted_out then new.consent := false; end if;
 return new;
end $$;

-- Registra o descadastro; só a edição manual que desmarca "Descadastrado" o remove.
create or replace function public.record_opt_out() returns trigger
language plpgsql set search_path = '' as $$
begin
 if new.opted_out then
  insert into public.opt_outs(owner_id,phone) values (new.owner_id,new.phone) on conflict do nothing;
 elsif tg_op = 'UPDATE' and old.opted_out then
  delete from public.opt_outs o where o.owner_id = new.owner_id and o.phone = new.phone;
 end if;
 return null;
end $$;

drop trigger if exists contacts_apply_opt_out on public.contacts;
create trigger contacts_apply_opt_out before insert or update on public.contacts
 for each row execute function public.apply_opt_out();
drop trigger if exists contacts_record_opt_out on public.contacts;
create trigger contacts_record_opt_out after insert or update on public.contacts
 for each row execute function public.record_opt_out();

insert into public.opt_outs(owner_id,phone)
 select owner_id,phone from public.contacts where opted_out on conflict do nothing;
commit;
