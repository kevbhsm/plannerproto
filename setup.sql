-- Einmal im SQL Editor von Supabase ausführen.
create table if not exists public.planner_households (
  id text primary key,            -- Prüfsumme des Codes, nie der Code selbst
  version integer not null,
  data jsonb not null,
  updated_at timestamptz not null default now()
);
-- Niemand darf direkt auf die Tabelle zugreifen, nur über die beiden Funktionen.
alter table public.planner_households enable row level security;
revoke all on public.planner_households from anon, authenticated;

create or replace function public.planner_load(p_code text, p_known integer)
returns jsonb language sql stable security definer set search_path = '' as $$
  select case when h.version = p_known
    then jsonb_build_object('v', h.version)
    else jsonb_build_object('v', h.version, 'd', h.data) end
  from public.planner_households h
  where h.id = encode(sha256(convert_to(p_code, 'UTF8')), 'hex');
$$;

create or replace function public.planner_save(p_code text, p_version integer, p_data jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_id text := encode(sha256(convert_to(p_code, 'UTF8')), 'hex');
  v_row public.planner_households;
begin
  if p_code is null or length(p_code) < 20 then raise exception 'Code zu kurz'; end if;
  if p_data is null or octet_length(p_data::text) > 300000 then raise exception 'Daten ungültig'; end if;

  if p_version = 0 then
    perform pg_advisory_xact_lock(727001);
    if (select count(*) from public.planner_households) >= 3 then
      raise exception 'Es gibt schon genug Haushalte';
    end if;
    insert into public.planner_households (id, version, data) values (v_id, 1, p_data)
      on conflict (id) do nothing returning * into v_row;
  else
    update public.planner_households set version = version + 1, data = p_data, updated_at = now()
      where id = v_id and version = p_version returning * into v_row;
  end if;
  if v_row.id is not null then return jsonb_build_object('ok', true, 'v', v_row.version); end if;

  select * into v_row from public.planner_households where id = v_id;
  if v_row.id is null then raise exception 'Code unbekannt'; end if;
  return jsonb_build_object('ok', false, 'v', v_row.version, 'd', v_row.data);
end $$;

revoke all on function public.planner_load(text, integer) from public;
revoke all on function public.planner_save(text, integer, jsonb) from public;
grant execute on function public.planner_load(text, integer) to anon;
grant execute on function public.planner_save(text, integer, jsonb) to anon;
