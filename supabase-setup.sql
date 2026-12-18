create table if not exists public.resource_config (
  id integer primary key check (id = 1),
  settings jsonb not null,
  updated_at timestamptz not null default now()
);

insert into public.resource_config (id, settings)
values (
  1,
  '{
    "l13-book": {"visible": true, "clickable": true, "visibleUntil": "", "clickableUntil": ""},
    "l13-training": {"visible": true, "clickable": true, "visibleUntil": "", "clickableUntil": ""},
    "l13-vocabulary": {"visible": true, "clickable": true, "visibleUntil": "", "clickableUntil": ""},
    "l14-book": {"visible": true, "clickable": true, "visibleUntil": "", "clickableUntil": ""},
    "l14-vocabulary": {"visible": true, "clickable": true, "visibleUntil": "", "clickableUntil": ""},
    "l14-training": {"visible": true, "clickable": true, "visibleUntil": "", "clickableUntil": ""}
  }'::jsonb
)
on conflict (id) do nothing;

alter table public.resource_config enable row level security;
drop policy if exists "Anyone can read resource settings" on public.resource_config;
create policy "Anyone can read resource settings"
  on public.resource_config for select
  to anon, authenticated
  using (true);

revoke all on public.resource_config from anon, authenticated;
grant select on public.resource_config to anon, authenticated;

create table if not exists public.resource_admins (
  user_id uuid primary key references auth.users (id) on delete cascade
);

alter table public.resource_admins enable row level security;
revoke all on public.resource_admins from anon, authenticated;

create or replace function public.is_resource_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.resource_admins
    where user_id = auth.uid()
  );
$$;

revoke all on function public.is_resource_admin() from public;
grant execute on function public.is_resource_admin() to anon, authenticated;

create or replace function public.update_resource_settings(p_settings jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  resource_id text;
  resource_setting jsonb;
begin
  if auth.uid() is null or not public.is_resource_admin() then
    raise exception 'Admin access required' using errcode = '42501';
  end if;

  if jsonb_typeof(p_settings) is distinct from 'object'
     or not (p_settings ?& array[
       'l13-book', 'l13-training', 'l13-vocabulary',
       'l14-book', 'l14-vocabulary', 'l14-training'
     ]) then
    raise exception 'Invalid resource settings';
  end if;

  foreach resource_id in array array[
    'l13-book', 'l13-training', 'l13-vocabulary',
    'l14-book', 'l14-vocabulary', 'l14-training'
  ] loop
    resource_setting := p_settings -> resource_id;
    if jsonb_typeof(resource_setting) is distinct from 'object'
       or jsonb_typeof(resource_setting -> 'visible') is distinct from 'boolean'
       or jsonb_typeof(resource_setting -> 'clickable') is distinct from 'boolean'
       or jsonb_typeof(resource_setting -> 'visibleUntil') is distinct from 'string'
       or jsonb_typeof(resource_setting -> 'clickableUntil') is distinct from 'string' then
      raise exception 'Invalid settings for resource %', resource_id;
    end if;

    if (resource_setting ->> 'visibleUntil') <> ''
       and (resource_setting ->> 'visibleUntil') !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' then
      raise exception 'Invalid visibility date for resource %', resource_id;
    end if;

    if (resource_setting ->> 'clickableUntil') <> ''
       and (resource_setting ->> 'clickableUntil') !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' then
      raise exception 'Invalid clickable date for resource %', resource_id;
    end if;
  end loop;

  update public.resource_config
  set settings = p_settings, updated_at = now()
  where id = 1;
end;
$$;

revoke all on function public.update_resource_settings(jsonb) from public;
grant execute on function public.update_resource_settings(jsonb) to authenticated;

-- Nach dem Anlegen des Admin-Kontos dessen UID hier eintragen:
-- insert into public.resource_admins (user_id)
-- values ('HIER-DIE-USER-UID-EINTRAGEN')
-- on conflict do nothing;

notify pgrst, 'reload schema';
