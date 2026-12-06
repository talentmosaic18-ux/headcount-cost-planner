-- Department-wise plan, budget and savings, calculated from the requisitions (public, read-only, aggregated).
-- AOP = type not 'Out of AOP*'. Frozen = AOP positions with status 'On Hold'.
create or replace view public.hr_planner_dept_summary as
with b as (
  select dept,
    count(*) filter (where aop) as aop_plan,
    count(*) filter (where aop and frozen) as frozen_positions,
    count(*) filter (where aop and not frozen) as net_plan,
    count(*) filter (where aop and joined) as joined,
    count(*) filter (where aop and not frozen and not joined) as in_pipeline,
    coalesce(sum(approved) filter (where aop),0) as approved_budget,
    coalesce(sum(approved) filter (where aop and frozen),0) as saved_by_freeze,
    coalesce(sum(approved) filter (where aop and joined),0) as approved_for_joined,
    coalesce(sum(coalesce(actual,revised,approved)) filter (where aop and joined),0) as utilised,
    coalesce(sum(coalesce(actual,revised,approved)) filter (where not aop and joined),0) as out_of_aop_spend
  from (select *, coalesce(type,'') not ilike 'out of aop%' as aop,
               lower(coalesce(status,'')) = 'on hold' as frozen,
               lower(coalesce(status,'')) = 'joined' as joined
        from public.hr_planner_requisitions) r
  group by dept
)
select dept, aop_plan, frozen_positions, net_plan, joined, in_pipeline,
  approved_budget, saved_by_freeze, approved_for_joined, utilised,
  approved_for_joined - utilised as saved_on_hires,
  saved_by_freeze + (approved_for_joined - utilised) as total_saved,
  out_of_aop_spend,
  saved_by_freeze + (approved_for_joined - utilised) - out_of_aop_spend as net_saving
from b order by aop_plan desc;
grant select on public.hr_planner_dept_summary to anon, authenticated;
