-- ROAMM quick demo integration: create trips and expenses atomically.
-- Run once in Supabase SQL Editor AFTER the earlier Phase 2 migration.
begin;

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
  values (v_trip_id, v_uid, 'Admin', now(), null);

  return v_trip_id;
end;
$$;

revoke all on function public.create_trip(text,text,text,date,date,bigint,text) from public;
grant execute on function public.create_trip(text,text,text,date,date,bigint,text) to authenticated;

create or replace function public.add_trip_expense(
  p_trip_id uuid,
  p_title text,
  p_amount_paise bigint,
  p_category text,
  p_expense_date date,
  p_split_user_ids uuid[]
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_expense_id uuid;
  v_count integer;
  v_base bigint;
  v_remainder bigint;
  v_user uuid;
  v_i integer := 0;
begin
  if v_uid is null then raise exception 'Please sign in first'; end if;
  if not public.is_trip_member(p_trip_id) then raise exception 'You are not a trip member'; end if;
  if coalesce(trim(p_title),'') = '' then raise exception 'Expense title is required'; end if;
  if p_amount_paise is null or p_amount_paise <= 0 then raise exception 'Amount must be greater than zero'; end if;
  if p_split_user_ids is null or cardinality(p_split_user_ids) = 0 then
    raise exception 'Select at least one member to split this expense';
  end if;

  select count(distinct x) into v_count from unnest(p_split_user_ids) x;
  if v_count <> cardinality(p_split_user_ids) then
    raise exception 'Duplicate split participants';
  end if;

  if exists (
    select 1 from unnest(p_split_user_ids) x
    where not exists (
      select 1 from public.trip_members tm
      where tm.trip_id = p_trip_id and tm.user_id = x and tm.left_at is null
    )
  ) then raise exception 'Every split participant must be an active trip member'; end if;

  insert into public.expenses
    (trip_id, title, amount, category, expense_date, paid_by, split_type)
  values
    (p_trip_id, trim(p_title), p_amount_paise,
     coalesce(nullif(trim(p_category),''),'Others'),
     coalesce(p_expense_date,current_date), v_uid, 'equal')
  returning id into v_expense_id;

  v_base := p_amount_paise / v_count;
  v_remainder := p_amount_paise % v_count;
  foreach v_user in array p_split_user_ids loop
    v_i := v_i + 1;
    insert into public.expense_splits (expense_id, user_id, share_amount)
    values (v_expense_id, v_user, v_base + case when v_i <= v_remainder then 1 else 0 end);
  end loop;

  return v_expense_id;
end;
$$;

revoke all on function public.add_trip_expense(uuid,text,bigint,text,date,uuid[]) from public;
grant execute on function public.add_trip_expense(uuid,text,bigint,text,date,uuid[]) to authenticated;

-- Enable Supabase Realtime for the tables used by the demo (safe to run repeatedly).
do $$
declare t text;
begin
  foreach t in array array['trips','trip_members','trip_stops','expenses','expense_splits'] loop
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = t
    ) then
      execute format('alter publication supabase_realtime add table public.%I', t);
    end if;
  end loop;
exception when undefined_object then
  raise notice 'supabase_realtime publication not found; enable Realtime in Supabase Dashboard';
end $$;

commit;
