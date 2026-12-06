-- APPLIED 2026-12-06 against the RallyMatch production database via the
-- Supabase SQL editor. Survey (step 1) showed exactly "Baku" x2 and
-- "cyprus kyrenia" x1 as the only foreign free text (15 distinct values, 5
-- empty), so step 2 ran unchanged: 3 rows rewritten and backed up
-- ("Girne, KKTC" 1, "Baku, AZ" 2). Same session: the 2026-11-29 backup table
-- (10 rows) was dropped as scheduled.
-- Method: ADR-018 (survey first, then an explicit map) in
-- docs/project_notes/decisions.md.
--
-- Why: the app now understands locations outside Turkey
--   abroad = "<GeoNames city name>, <ISO2>"   e.g. "Baku, AZ"
--   KKTC   = "<Turkish name>, KKTC"           e.g. "Girne, KKTC"
-- The 2026-11-29 backfill left "cyprus kyrenia" and 2x "Baku" unreadable
-- (no "you" marker, map centred on İstanbul). This rewrites only those.
--
-- ── STEP 1: survey (read-only, values and counts only) ──────────────────────
-- Check that the values below are still there exactly as written. If the
-- survey shows other foreign free text, add it to the map in STEP 2 by hand.
--
--   SELECT location, count(*) FROM public.profiles
--    WHERE location IS NOT NULL GROUP BY location ORDER BY 2 DESC;
--
-- ── STEP 2: rewrite + backup in one statement ───────────────────────────────
-- Rollback (restores only rows still holding exactly what this wrote):
--   UPDATE public.profiles p SET location = b.location
--     FROM public.profiles_location_backup_20261206 b
--    WHERE p.id = b.id AND p.location = b.new_location;
-- Drop the backup table by 2027-01-31.

BEGIN;
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;

CREATE TABLE IF NOT EXISTS public.profiles_location_backup_20261206 (
  id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  location text,
  new_location text,
  taken_at timestamptz NOT NULL DEFAULT now());
ALTER TABLE public.profiles_location_backup_20261206 ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.profiles_location_backup_20261206 FROM anon, authenticated;

WITH m(old_loc, new_loc) AS (VALUES
  ('cyprus kyrenia', 'Girne, KKTC'),
  ('Baku',           'Baku, AZ')),
upd AS (
  UPDATE public.profiles p SET location = m.new_loc FROM m
   WHERE p.location = m.old_loc
  RETURNING p.id, m.old_loc AS prev, p.location AS curr)
INSERT INTO public.profiles_location_backup_20261206 (id, location, new_location)
SELECT id, prev, curr FROM upd;

-- Expect 3 rows (1 Girne, 2 Baku) if the survey matched.
SELECT new_location, count(*) FROM public.profiles_location_backup_20261206
 GROUP BY new_location;

COMMIT;
