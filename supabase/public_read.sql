-- Public, read-only access to the planner data (no sign-in). Writes stay admin-only.
grant select on public.hr_planner_requisitions to anon;
drop policy if exists hr_planner_req_public on public.hr_planner_requisitions;
create policy hr_planner_req_public on public.hr_planner_requisitions
  for select to anon, authenticated using (true);
