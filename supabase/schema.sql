-- Headcount & Cost Planner schema (all objects prefixed hr_planner_ to stay isolated)
create table if not exists public.hr_planner_requisitions (
  id int primary key,
  sl int,
  role text not null,
  gender text,
  type text,
  emp text,
  loc text,
  dept text,
  month text,
  raised date,
  offered date,
  doj date,
  status text,
  hrbp text,
  approved numeric,
  revised numeric,
  actual numeric,
  updated_at timestamptz not null default now()
);

create table if not exists public.hr_planner_access (
  email text primary key,
  role text not null check (role in ('admin','bh','hrbp','recruiter')),
  name text,   -- HRBP name to match (role = hrbp)
  dept text    -- optional department scope (role = bh)
);

alter table public.hr_planner_requisitions enable row level security;
alter table public.hr_planner_access enable row level security;

revoke all on public.hr_planner_requisitions, public.hr_planner_access from anon, authenticated;
grant select, insert, update, delete on public.hr_planner_requisitions to authenticated;
grant select, insert, update, delete on public.hr_planner_access to authenticated;

create or replace function public.hr_planner_role() returns text
language sql stable security definer set search_path = public as $$
  select role from hr_planner_access where lower(email) = lower(coalesce(auth.jwt()->>'email','')) limit 1
$$;

-- Admins: everything. Business heads: all or one department. HRBPs: only their own requisitions.
drop policy if exists hr_planner_req_select on public.hr_planner_requisitions;
create policy hr_planner_req_select on public.hr_planner_requisitions for select to authenticated using (
  exists (select 1 from hr_planner_access a
    where lower(a.email) = lower(coalesce(auth.jwt()->>'email',''))
      and ( a.role = 'admin'
         or (a.role = 'bh' and (a.dept is null or a.dept = hr_planner_requisitions.dept))
         or (a.role = 'hrbp' and lower(a.name) = lower(hr_planner_requisitions.hrbp)) ))
);
drop policy if exists hr_planner_req_write on public.hr_planner_requisitions;
create policy hr_planner_req_write on public.hr_planner_requisitions for all to authenticated
  using (public.hr_planner_role() = 'admin') with check (public.hr_planner_role() = 'admin');

drop policy if exists hr_planner_access_self on public.hr_planner_access;
create policy hr_planner_access_self on public.hr_planner_access for select to authenticated
  using (lower(email) = lower(coalesce(auth.jwt()->>'email','')) or public.hr_planner_role() = 'admin');
drop policy if exists hr_planner_access_admin on public.hr_planner_access;
create policy hr_planner_access_admin on public.hr_planner_access for all to authenticated
  using (public.hr_planner_role() = 'admin') with check (public.hr_planner_role() = 'admin');

-- Recruiters see the pipeline without any budget columns (view runs as owner, filters by role itself).
create or replace view public.hr_planner_pipeline as
  select id, sl, role, gender, type, emp, loc, dept, month, raised, offered, doj, status, hrbp
  from public.hr_planner_requisitions
  where public.hr_planner_role() in ('admin','bh','hrbp','recruiter');
revoke all on public.hr_planner_pipeline from anon, authenticated;
grant select on public.hr_planner_pipeline to authenticated;
