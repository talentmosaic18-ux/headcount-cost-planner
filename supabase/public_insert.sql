-- Let anyone add a joiner from the website (INSERT only; no update or delete without an admin).
-- Run supabase/public_read.sql first. To turn this off again:
--   drop policy hr_planner_req_public_insert on public.hr_planner_requisitions;
--   revoke insert on public.hr_planner_requisitions from anon;
create sequence if not exists public.hr_planner_requisitions_id_seq;
select setval('public.hr_planner_requisitions_id_seq', (select coalesce(max(id),0)+1 from public.hr_planner_requisitions), false);
alter table public.hr_planner_requisitions alter column id set default nextval('public.hr_planner_requisitions_id_seq');
alter sequence public.hr_planner_requisitions_id_seq owned by public.hr_planner_requisitions.id;
grant usage, select on sequence public.hr_planner_requisitions_id_seq to anon, authenticated;
grant insert on public.hr_planner_requisitions to anon;
drop policy if exists hr_planner_req_public_insert on public.hr_planner_requisitions;
create policy hr_planner_req_public_insert on public.hr_planner_requisitions for insert to anon with check (
  char_length(coalesce(role,'')) between 1 and 80
  and char_length(coalesce(dept,'')) between 1 and 60
  and coalesce(char_length(loc),0) <= 80 and coalesce(char_length(hrbp),0) <= 60
  and coalesce(approved,0) between 0 and 100000000 and coalesce(actual,0) between 0 and 100000000
  and status in ('Joined','Offered','Interview stage','Sourcing','On Hold')
);
