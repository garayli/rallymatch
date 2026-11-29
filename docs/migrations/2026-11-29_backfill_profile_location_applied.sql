-- APPLIED 2026-11-29 against the RallyMatch production database (25 profile
-- rows; 10 changed). This is the statement that actually ran, kept as the
-- record of what the DB received.
--
-- Why an explicit 10-row map instead of the generic rule engine in
-- 2026-11-29_backfill_profile_location.sql: the survey
--   SELECT location, count(*) FROM public.profiles
--    WHERE location IS NOT NULL GROUP BY location;
-- returned only 20 distinct values, so every change could be listed and read
-- in full rather than derived. The generic file stays for a larger future run.
--
-- The three mahalle -> ilçe rows (Kurtköy, Tarabya, Ataköy) are hand mappings
-- the user approved after seeing the survey; the rule engine leaves those
-- alone by design.
--
-- Result: canonical, parseable locations went from 4 rows to 14. Untouched:
-- 5 empty, 2 "Baku", "cyprus kyrenia", "istanbul", "Ata mah Ankara",
-- "Kardelen mah Ankara" — none of them resolvable to a Turkish ilçe.
--
-- Rollback (restores only rows still holding exactly what this wrote):
--   UPDATE public.profiles p SET location = b.location
--     FROM public.profiles_location_backup_20261129 b
--    WHERE p.id = b.id AND p.location = b.new_location;
-- Drop the backup table by 2026-12-31.

BEGIN;
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;

CREATE TABLE IF NOT EXISTS public.profiles_location_backup_20261129 (
  id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  location text,
  new_location text,
  taken_at timestamptz NOT NULL DEFAULT now());
ALTER TABLE public.profiles_location_backup_20261129 ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.profiles_location_backup_20261129 FROM anon, authenticated;

WITH m(old_loc, new_loc) AS (VALUES
  ('Ankara Çankaya',    'Çankaya, Ankara'),
  ('kartal istanbul',   'Kartal, İstanbul'),
  ('Kadıköy,İstanbul',  'Kadıköy, İstanbul'),
  ('Pendik',            'Pendik, İstanbul'),
  ('Kurtkoy',           'Pendik, İstanbul'),
  ('Kurtköy',           'Pendik, İstanbul'),
  ('Kurtköy istanbul',  'Pendik, İstanbul'),
  ('Kurtköy, İstanbul', 'Pendik, İstanbul'),
  ('Tarabya',           'Sarıyer, İstanbul'),
  ('Ataköy İstanbul',   'Bakırköy, İstanbul')),
upd AS (
  UPDATE public.profiles p SET location = m.new_loc FROM m
   WHERE p.location = m.old_loc
  RETURNING p.id, m.old_loc AS prev, p.location AS curr)
INSERT INTO public.profiles_location_backup_20261129 (id, location, new_location)
SELECT id, prev, curr FROM upd;

COMMIT;
