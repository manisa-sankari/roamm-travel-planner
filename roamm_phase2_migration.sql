-- ROAMM Phase 2: conservative database hardening + secure invite joining
-- Generated against the schema exported on 2026-12-08.
-- Run in Supabase SQL Editor after backing up your project.
-- This migration does NOT rename columns, drop tables, or drop existing helper functions.

begin;

-- Ensure the helper functions retain the existing argument name (tid).
-- These definitions match the functions in the supplied export.
create or replace function public.is_trip_member(tid uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.trip_members tm
    where tm.trip_id = tid
      and tm.user_id = (select auth.uid())
      and tm.left_at is null
  );
$$;

create or replace function public.is_trip_admin(tid uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.trip_members tm
    where tm.trip_id = tid
      and tm.user_id = (select auth.uid())
      and tm.role = 'Admin'
      and tm.left_at is null
  );
$$;

-- Add integrity constraints only where safe for existing data.
-- These are NOT added as unique constraints because existing duplicate rows
-- may exist; inspect and clean duplicates before adding uniqueness if desired.

-- Secure invitation joining. A user must be authenticated and provide a valid
-- invite_code. The function creates membership itself; clients cannot choose
-- another user's ID or assign themselves Admin.
create or replace function public.join_trip_by_code(p_invite_code text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_trip_id uuid;
  v_uid uuid := auth.uid();
begin
  if v_uid is null then
    raise exception 'You must be signed in to join a trip'
      using errcode = '28000';
  end if;

  if p_invite_code is null or length(trim(p_invite_code)) < 4 then
    raise exception 'Invalid invitation code'
      using errcode = '22023';
  end if;

  select t.id
    into v_trip_id
  from public.trips t
  where upper(t.invite_code) = upper(trim(p_invite_code))
  limit 1
  for update;

  if v_trip_id is null then
    raise exception 'Invitation code not found'
      using errcode = 'P0002';
  end if;

  if exists (
    select 1 from public.trip_members tm
    where tm.trip_id = v_trip_id
      and tm.user_id = v_uid
      and tm.left_at is null
  ) then
    return v_trip_id;
  end if;

  insert into public.trip_members (trip_id, user_id, role, joined_at, left_at)
  values (v_trip_id, v_uid, 'Member', now(), null);

  return v_trip_id;
end;
$$;

revoke all on function public.join_trip_by_code(text) from public;
grant execute on function public.join_trip_by_code(text) to authenticated;

-- Tighten expense_splits: the expense must belong to a trip the caller belongs
-- to, and the split participant must also be an active member of that trip.
drop policy if exists "Members add expense splits" on public.expense_splits;
create policy "Members add expense splits"
on public.expense_splits
for insert to authenticated
with check (
  exists (
    select 1
    from public.expenses e
    join public.trip_members tm
      on tm.trip_id = e.trip_id
     and tm.user_id = expense_splits.user_id
     and tm.left_at is null
    where e.id = expense_splits.expense_id
      and public.is_trip_member(e.trip_id)
  )
);

drop policy if exists "Members update expense splits" on public.expense_splits;
create policy "Members update expense splits"
on public.expense_splits
for update to authenticated
using (
  exists (
    select 1 from public.expenses e
    where e.id = expense_splits.expense_id
      and public.is_trip_member(e.trip_id)
  )
)
with check (
  exists (
    select 1
    from public.expenses e
    join public.trip_members tm
      on tm.trip_id = e.trip_id
     and tm.user_id = expense_splits.user_id
     and tm.left_at is null
    where e.id = expense_splits.expense_id
      and public.is_trip_member(e.trip_id)
  )
);

drop policy if exists "Members delete expense splits" on public.expense_splits;
create policy "Members delete expense splits"
on public.expense_splits
for delete to authenticated
using (
  exists (
    select 1 from public.expenses e
    where e.id = expense_splits.expense_id
      and public.is_trip_member(e.trip_id)
  )
);

-- Prevent a trip member from editing settlement records belonging to someone
-- else. The payer may update their own payment; admins may also manage them.
drop policy if exists "Members update settlements" on public.settlements;
create policy "Payer or admin updates settlements"
on public.settlements
for update to authenticated
using (
  public.is_trip_admin(trip_id)
  or from_user = (select auth.uid())
)
with check (
  public.is_trip_admin(trip_id)
  or from_user = (select auth.uid())
);

-- Make vote deletion membership-aware as well as ownership-aware.
drop policy if exists "Members remove own votes" on public.destination_votes;
create policy "Members remove own votes"
on public.destination_votes
for delete to authenticated
using (
  user_id = (select auth.uid())
  and exists (
    select 1
    from public.destination_suggestions ds
    where ds.id = destination_votes.suggestion_id
      and public.is_trip_member(ds.trip_id)
  )
);

commit;

-- IMPORTANT FOLLOW-UP:
-- 1. Ensure RLS is enabled on all ten public tables.
-- 2. Existing schema exports show destination_suggestions.trip_id is nullable.
--    Decide whether global (NULL trip_id) suggestions are intended before
--    making it NOT NULL.
-- 3. Add unique constraints only after checking for duplicate rows:
--      trip_members (trip_id, user_id)
--      expense_splits (expense_id, user_id)
--      destination_votes (suggestion_id, user_id)
-- 4. Validate expense amount/share precision and settlement rules in trusted
--    server-side transactions/RPCs before production use.
-- 5. This SQL does not migrate browser localStorage data or implement realtime
--    publication membership. Those require application changes and testing.
