# Headcount & Cost Planner

View-only dashboard for HR and Finance to decide on additional hiring and cost.
Department-wise **plan vs actual**, **approved vs utilised budget**, and **frozen hiring vs cost saved**,
with role-based access for Recruiters, HRBPs and Business Heads. Data lives in Supabase.

## Structure
- `supabase/schema.sql` – tables (`hr_planner_*`), Row Level Security, recruiter pipeline view
- `supabase/seed.sql` – 230 requisitions from the Excel sheet
- `supabase/access.example.sql` – how to grant roles
- `supabase/public_read.sql` – opens read-only public access (no sign-in)
- `supabase/public_insert.sql` – lets anyone add a joiner (insert only)
- `supabase/dept_summary.sql` – view `hr_planner_dept_summary`: department-wise plan, budget and savings
- `index.html` + `config.js` – the static dashboard at the repo root (no build step)

## Deploy on Vercel (no keys to upload)
Import the repo in Vercel, leave Framework as "Other", and deploy. `vercel.json` only sets headers; Vercel serves the repo root as a static site (no build step).
The page only needs the Supabase URL and the **publishable** key, which are public by design and already set in `config.js` (and as a fallback in `index.html`), so there are no environment variables to add.
Never put the secret key or any token in this repo or in Vercel for this app.

## Setup
1. Run `supabase/schema.sql`, then `supabase/seed.sql` in the Supabase SQL editor.
2. Create users in Supabase → Authentication → Users, then add them with `supabase/access.example.sql`
   (or from the dashboard's Admin tab once an admin is signed in).
3. Edit `config.js` with your project URL and **publishable** key.
4. Serve the repo root with any static host (GitHub Pages, Netlify, or `npx serve .`).

## Access model
The site is **fully public, with no sign-in**. Anyone can read all data (including budgets) and add a joiner with the "Add new joiner" form. Public users can only INSERT (with basic validation); they cannot edit or delete rows. Edits and deletes are done by an admin in the Supabase dashboard (or via the admin policies in `supabase/schema.sql`).
To lock it down: see the comments in `supabase/public_insert.sql` (drops the insert policy) and `supabase/public_read.sql`.

## Definitions
- **Plan** = AOP positions (New, Replacement, EEdge transfers); **Out of AOP** is tracked separately.
- **Frozen** = AOP positions with status "On Hold"; their approved budget counts as cost saved.
- **Utilised** = actual CTC of joined AOP hires (falls back to revised, then approved budget). All values annual CTC.
- **Available budget** = net approved (approved − frozen) − utilised, overall and per department.

## Updating data
Edit rows in the Tracker (admin), or upload a new Excel file in Admin → Data source. Viewers refresh within a minute.
