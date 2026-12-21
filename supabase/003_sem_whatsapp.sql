-- Marca clientes cujo número não tem WhatsApp.
-- Rode uma vez no SQL Editor do Supabase. Pode ser repetido sem problema.
begin;
alter table public.contacts add column if not exists no_whatsapp boolean not null default false;

-- Ao trocar o telefone, a marca some: o número novo ainda não foi verificado.
create or replace function public.reset_no_whatsapp() returns trigger
language plpgsql set search_path = '' as $$
begin
 if new.phone is distinct from old.phone then new.no_whatsapp := false; end if;
 return new;
end $$;
drop trigger if exists contacts_reset_no_whatsapp on public.contacts;
create trigger contacts_reset_no_whatsapp before update on public.contacts
 for each row execute function public.reset_no_whatsapp();
commit;
notify pgrst, 'reload schema';
