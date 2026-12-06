# Headcount & Cost Planner

View-only dashboard for HR and Finance to decide on additional hiring and cost.
Department-wise **plan vs actual**, **approved vs utilised budget**, and **frozen hiring vs cost saved**,
with role-based access for Recruiters, HRBPs and Business Heads. Data lives in Supabase.

## Structure
- `supabase/schema.sql` – tables (`hr_planner_*`), Row Level Security, recruiter pipeline view
- `supabase/seed.sql` – 230 requisitions from the Excel sheet
- `supabase/access.example.sql` – how to grant roles
- `web/` – static dashboard (no build step): `index.html` + `config.js`

## Setup
1. Run `supabase/schema.sql`, then `supabase/seed.sql` in the Supabase SQL editor.
2. Create users in Supabase → Authentication → Users, then add them with `supabase/access.example.sql`
   (or from the dashboard's Admin tab once an admin is signed in).
3. Edit `web/config.js` with your project URL and **publishable** key.
4. Serve `web/` with any static host (GitHub Pages, Netlify, or `npx serve web`).

## Access model (enforced by the database, not the page)
| Role | Sees |
|---|---|
| admin | everything, can edit rows and manage access |
| bh (Business Head) | all requisitions, or one department |
| hrbp | only requisitions where HRBP = their name |
| recruiter | pipeline via `hr_planner_pipeline`, no budget columns |

Everyone else, including anonymous visitors, gets nothing.

## Definitions
- **Plan** = AOP positions (New, Replacement, EEdge transfers); **Out of AOP** is tracked separately.
- **Frozen** = status "Position not hiring"; its approved budget counts as cost saved. On Hold is potential saving.
- **Utilised** = actual CTC of joined AOP hires (falls back to revised, then approved budget). All values annual CTC.

## Updating data
Edit rows in the Tracker (admin), or upload a new Excel file in Admin → Data source. Viewers refresh within a minute.
