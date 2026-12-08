-- Fix ROAMM create_trip: avoid duplicate creator membership.
-- The database already creates the creator's membership (likely via a trigger).
-- Keep the insert idempotent in case that trigger is absent or runs differently.

create or replace function public.create_trip(
  p_name text,
  p_origin text,
  p_destination text,
  p_start_date date,
  p_end_date date,
  p_budget_paise bigint default 0,
  p_description text default ''
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_trip_id uuid;
begin
  if v_uid is null then
    raise exception 'Please sign in first';
  end if;
  if coalesce(trim(p_name),'') = '' or coalesce(trim(p_origin),'') = ''
     or coalesce(trim(p_destination),'') = '' then
    raise exception 'Trip name, origin and destination are required';
  end if;
  if p_end_date < p_start_date then
    raise exception 'End date must be on or after start date';
  end if;
  if coalesce(p_budget_paise,0) < 0 then
    raise exception 'Budget cannot be negative';
  end if;

  insert into public.trips
    (name, origin, destination, description, start_date, end_date,
     currency, budget, created_by, status)
  values
    (trim(p_name), trim(p_origin), trim(p_destination),
     coalesce(p_description,''), p_start_date, p_end_date,
     'INR', coalesce(p_budget_paise,0), v_uid, 'Upcoming')
  returning id into v_trip_id;

  insert into public.trip_members (trip_id, user_id, role, joined_at, left_at)
  values (v_trip_id, v_uid, 'Admin', now(), null)
  on conflict (trip_id, user_id) do nothing;

  return v_trip_id;
end;
$$;

revoke all on function public.create_trip(text,text,text,date,date,bigint,text) from public;
grant execute on function public.create_trip(text,text,text,date,date,bigint,text) to authenticated;
