-- Appliquée au projet Supabase le 30 novembre 2026 (copie de référence, pour savoir ce qui existe en base).
-- Mesure d'audience anonyme : un total d'appareils par jour (heure de Paris), sans aucun identifiant.
create table public.visites (
  jour date primary key,
  appareils integer not null default 0 check (appareils >= 0)
);
comment on table public.visites is 'Mesure d''audience anonyme de Gratte Quest : nombre d''appareils ayant ouvert le site chaque jour (heure de Paris). Aucun identifiant, aucune adresse.';

-- Aucune lecture ni écriture directe depuis le site (RLS sans politique) : seule la fonction ci-dessous ajoute 1 au jour courant.
alter table public.visites enable row level security;
revoke all on table public.visites from anon, authenticated;

create or replace function public.compter_visite()
returns void
language sql
security definer
set search_path = ''
as $$
  insert into public.visites (jour, appareils)
  values ((now() at time zone 'Europe/Paris')::date, 1)
  on conflict (jour) do update set appareils = public.visites.appareils + 1;
$$;
comment on function public.compter_visite() is 'Ajoute 1 au compteur anonyme du jour. Appelée au plus une fois par jour et par appareil par le site.';
revoke all on function public.compter_visite() from public;
grant execute on function public.compter_visite() to anon, authenticated;
