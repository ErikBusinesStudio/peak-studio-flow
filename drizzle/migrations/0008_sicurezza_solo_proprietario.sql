-- SICUREZZA (30/11/2026): il gestionale diventa accessibile SOLO ai proprietari.
--
-- Problemi chiusi:
--  1) Le tabelle del vecchio gestionale (clients, incomes, costs, savings, diary_entries, ...) avevano
--     la policy "public all": chiunque con la chiave pubblica del sito (visibile nel codice) poteva
--     leggere, modificare e cancellare tutto, anche senza account.
--  2) Le tabelle nuove (clienti, pagamenti, manutenzioni, ...) erano aperte a QUALSIASI utente
--     autenticato, e la registrazione era aperta a chiunque dalla pagina di login.
--
-- Soluzione: tabella gestionale_admin con gli utenti autorizzati; tutte le policy richiedono di essere
-- in quella tabella. Vengono autorizzati gli account già esistenti oggi (quindi il tuo) e, in futuro,
-- solo l'email del titolare. Un account nuovo creato da qualcun altro non vede nulla.
-- Il server MCP del gestionale usa il token dell'utente: rispetta le stesse regole.

create table if not exists public.gestionale_admin (
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text,
  aggiunto_il timestamptz not null default now()
);
alter table public.gestionale_admin enable row level security;
revoke all on public.gestionale_admin from anon, authenticated;
grant select on public.gestionale_admin to authenticated;
grant all on public.gestionale_admin to service_role;
drop policy if exists "vede solo se stesso" on public.gestionale_admin;
create policy "vede solo se stesso" on public.gestionale_admin for select to authenticated using (user_id = auth.uid());

-- autorizza gli account esistenti al momento della migrazione (nessuno resta chiuso fuori)
insert into public.gestionale_admin (user_id, email)
select id, lower(email) from auth.users
on conflict (user_id) do nothing;

-- in futuro: solo l'email del titolare, e solo dopo la conferma dell'email
create or replace function public.gestionale_autorizza_titolare()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if lower(new.email) = 'erikbaraca119@gmail.com' and new.email_confirmed_at is not null then
    insert into public.gestionale_admin (user_id, email) values (new.id, lower(new.email))
    on conflict (user_id) do nothing;
  end if;
  return new;
end $$;
revoke execute on function public.gestionale_autorizza_titolare() from anon, authenticated, public;
drop trigger if exists gestionale_autorizza_titolare on auth.users;
create trigger gestionale_autorizza_titolare
  after insert or update of email_confirmed_at on auth.users
  for each row execute function public.gestionale_autorizza_titolare();

create or replace function public.is_gestionale_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.gestionale_admin where user_id = auth.uid());
$$;
revoke execute on function public.is_gestionale_admin() from anon, public;
grant execute on function public.is_gestionale_admin() to authenticated;

-- applica la regola a tutte le tabelle del gestionale (vecchie e nuove), se esistono
do $$
declare
  t text;
  p record;
begin
  foreach t in array array[
    -- gestionale v2
    'clienti','contatti_log','servizi_venduti','pagamenti','manutenzioni','impostazioni',
    -- vecchio gestionale
    'clients','projects','managements','incomes','costs','savings','todos','events',
    'diary_entries','settings','updates','savings_targets'
  ] loop
    if to_regclass('public.' || t) is null then continue; end if;
    execute format('alter table public.%I enable row level security', t);
    -- via tutte le policy esistenti (anche "public all" e "autenticati ...")
    for p in select policyname from pg_policies where schemaname = 'public' and tablename = t loop
      execute format('drop policy %I on public.%I', p.policyname, t);
    end loop;
    execute format('revoke all on public.%I from anon', t);
    execute format('grant select, insert, update, delete on public.%I to authenticated', t);
    execute format(
      'create policy "solo proprietario" on public.%I for all to authenticated using (public.is_gestionale_admin()) with check (public.is_gestionale_admin())',
      t);
  end loop;
end $$;
