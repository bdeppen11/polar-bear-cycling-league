# Polar Bear Cycling League — 2027

A minimal Bowdoin-inspired fantasy cycling league starter built with Next.js and Supabase.

## Current starter features
- Responsive black-and-white collegiate homepage.
- League standings and rules views (currently demo/empty data).
- Supabase client helper.
- Initial SQL schema for profiles, league members, riders, snake-draft picks, trades, race results, and scoring views.
- Pogačar explicitly excluded from the draft pool.
- League settings default to 12 riders, seven scoring riders, and 90 seconds per pick.

## Important implementation notes
- The homepage is currently a visual foundation, not a connected production app.
- The 2026 UCI rider list is deliberately not fabricated. Import a verified end-of-2026 ranking CSV into `riders` once the final official list is available.
- `race_results` is designed to store points earned in 2027 by race. This is different from the UCI's rolling 52-week World Ranking.
- Draft order randomization, server-enforced 90-second pick deadlines, trade acceptance, authentication, and automated results ingestion are the next development milestones.
- The schema enables row-level security and exposes read-only public policies. Do not add client-side write operations until authenticated membership/admin policies and server-side validation are implemented.

## Run locally
1. Install Node.js 20.9+.
2. Copy `.env.example` to `.env.local`.
3. Add your Supabase project URL and anon key.
4. In Supabase SQL Editor, run `supabase/schema.sql`.
5. Install and run:

```bash
npm install
npm run dev
```

Open http://localhost:3000.

## Deploy
1. Push this folder to a new GitHub repository.
2. Import that repository into Vercel.
3. Add `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY` to Vercel Environment Variables.
4. Redeploy.

Never commit service-role keys or other secrets to GitHub.

## Next build milestones
1. Auth, invite-only league membership, admin controls.
2. Verified 2026 UCI rider import and Pogačar exclusion.
3. Draft room with randomized order revealed exactly 24 hours before draft, snake order, 90-second server-side pick timer, and auto-pick fallback.
4. Trade proposal/acceptance workflow.
5. 2027 race-points import pipeline and weekly refresh.
6. Live standings using top-seven team scoring.
