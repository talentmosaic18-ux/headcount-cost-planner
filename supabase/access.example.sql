-- Give people access (replace the emails). Create each person first in Supabase → Authentication → Users.
-- roles: admin | bh (business head; dept optional) | hrbp (name must match the HRBP column) | recruiter
insert into hr_planner_access (email, role, name, dept) values
  ('admin@example.com',   'admin',     null,     null),
  ('head@example.com',    'bh',        null,     null),
  ('hrbp1@example.com',   'hrbp',      'Rishab', null),
  ('recruiter@example.com','recruiter', null,     null)
on conflict (email) do update set role = excluded.role, name = excluded.name, dept = excluded.dept;
