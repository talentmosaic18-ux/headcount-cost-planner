-- Department-wise plan, budget and savings, calculated from the requisitions (public, read-only, aggregated).
-- Every requisition is an AOP position. Frozen = status 'On Hold'.
drop view if exists public.hr_planner_dept_summary;
create view public.hr_planner_dept_summary as
with r as (
  select *, lower(coalesce(status,'')) = 'on hold' as frozen,
            lower(coalesce(status,'')) = 'joined' as joined_f
  from public.hr_planner_requisitions
), b as (
  select dept,
    count(*) as aop_plan,
    count(*) filter (where frozen) as frozen_positions,
    count(*) filter (where not frozen) as net_plan,
    count(*) filter (where joined_f) as joined,
    count(*) filter (where not frozen and not joined_f) as in_pipeline,
    coalesce(sum(approved),0) as approved_budget,
    coalesce(sum(approved) filter (where frozen),0) as saved_by_freeze,
    coalesce(sum(approved) filter (where joined_f),0) as approved_for_joined,
    coalesce(sum(coalesce(actual,revised,approved)) filter (where joined_f),0) as utilised
  from r group by dept
)
select dept, aop_plan, frozen_positions, net_plan, joined, in_pipeline,
  approved_budget, saved_by_freeze, approved_for_joined, utilised,
  approved_for_joined - utilised as saved_on_hires,
  (approved_budget - saved_by_freeze) - utilised as available_budget,
  saved_by_freeze + (approved_for_joined - utilised) as total_saved
from b order by aop_plan desc;
grant select on public.hr_planner_dept_summary to anon, authenticated;
notify pgrst, 'reload schema';
