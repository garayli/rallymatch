-- Reword notifications that were already written with the word "lobi".
--
-- Purpose: the product no longer says "lobi" (PR #61, PR #62,
-- 2026-12-26_no_lobi_wording_applied.sql), but rows written before that
-- still show the old text in users' notification lists. This rewrites those
-- rows to the wording the current app and trigger use. No push is re-sent;
-- only title/body change, nothing else (ids, type, action_id, read state,
-- created_at stay as they are).
--
-- The three texts that ever wrote "lobi" (git history, data_service.dart
-- before 8f95c78 and lobby_on_close() before the 2026-12-26 migration):
--
--   A. lobby_on_close() trigger, type matchDeclined
--      'Lobi Kapandı'
--      'Organizatör lobiyi kapattı, katılma isteğin sona erdi.'
--   -> 'Maç Kapandı'
--      'Organizatör maçı kapattı, katılma isteğin sona erdi.'
--
--   B. organiser removes a player (app), type matchDeclined
--      'Lobiden Çıkarıldın'
--      '<name> seni lobiden çıkardı.'
--   -> 'Maçtan Çıkarıldın'
--      '<name> seni maçtan çıkardı.'
--
--   C. join request to the organiser (app), type matchRequest,
--      title 'Yeni Maç İsteği'. Answering it keeps the body and only changes
--      type/title (respondToMatchRequest: 'Maç Kabul Edildi' /
--      'Maç Reddedildi'; lobby_on_close / delete_my_account:
--      'İstek Sona Erdi'), so C matches
--      all four titles (titles unchanged; survey 2026-12-27 found 2 + 8 rows)
--      '<name>, <sport> lobine katılmak istiyor (<court>).'
--   -> '<name>, açtığın <sport> maçına katılmak istiyor (<court>).'
--
-- B and C are written by the app, so builds up to 1.0.0 (11) keep writing
-- the old text until users update to (12). The script is idempotent: run it
-- again once (12) is at 100% and most installs have updated.
--
-- Status: APPLIED 2026-12-27 in the Supabase SQL editor (production).
--   Survey: 10 rows, all C (2 'Yeni Maç İsteği', 8 'Maç Kabul Edildi'),
--   no A/B, no 'other'. Verified: 0 notifications left with "lobi",
--   10 rows in the backup (backed_up_at set), RLS on, no anon/authenticated
--   grants. Re-run once (12) is at 100%: builds <= (11) still write C.
--
-- How to run (production SQL editor), in order:
--   1. SURVEY (read-only). If it lists any "lobi" text other than A/B/C
--      (e.g. from the n8n workflow), stop and add a rule for it first.
--   2. The BEGIN … COMMIT block (backup + update).
--   3. VERIFY. First run: rename the file to *_applied.sql (done). On a
--      re-run: steps 1–3 again, then add the new counts under Status.
--
-- Rollback (restores the exact old title/body of every changed row):
--   UPDATE public.notifications n
--      SET title = b.title, body = b.body
--     FROM public.notifications_lobi_backup_20261227 b
--    WHERE n.id = b.id;
-- Drop the backup table by 2027-01-31:
--   DROP TABLE public.notifications_lobi_backup_20261227;


-- 1. SURVEY (read-only) ------------------------------------------------------
-- Every distinct notification text still containing "lobi", grouped by
-- pattern. Expect only the A/B/C rows; anything in 'other' needs a rule.
--
-- SELECT CASE
--          WHEN title = 'Lobi Kapandı'                                  THEN 'A'
--          WHEN title = 'Lobiden Çıkarıldın'                            THEN 'B'
--          WHEN title IN ('Yeni Maç İsteği', 'Maç Kabul Edildi',
--                         'Maç Reddedildi', 'İstek Sona Erdi')
--           AND body ~ '^.*, .* lobine katılmak istiyor \(.*\)\.$'      THEN 'C'
--          ELSE 'other'
--        END AS pattern,
--        type,
--        count(*) AS n,
--        min(title) AS sample_title,
--        min(body)  AS sample_body
--   FROM public.notifications
--  WHERE title ILIKE '%lobi%' OR body ILIKE '%lobi%'
--  GROUP BY 1, 2
--  ORDER BY 1, 2;


-- 2. BACKUP + UPDATE ----------------------------------------------------------
BEGIN;

-- Old title/body of every row about to change (idempotent: a re-run adds
-- only rows not backed up yet).
-- Column types are copied from notifications (WITH NO DATA = structure only).
CREATE TABLE IF NOT EXISTS public.notifications_lobi_backup_20261227 AS
  SELECT id, title, body, now() AS backed_up_at
    FROM public.notifications
  WITH NO DATA;
CREATE UNIQUE INDEX IF NOT EXISTS notifications_lobi_backup_20261227_id
  ON public.notifications_lobi_backup_20261227 (id);
-- Backup holds message text: no client access (RLS on, no policies).
ALTER TABLE public.notifications_lobi_backup_20261227 ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.notifications_lobi_backup_20261227 FROM anon, authenticated;

-- backed_up_at is set here: CTAS copies no column defaults.
INSERT INTO public.notifications_lobi_backup_20261227 (id, title, body, backed_up_at)
SELECT id, title, body, now()
  FROM public.notifications
 WHERE title = 'Lobi Kapandı'
    OR title = 'Lobiden Çıkarıldın'
    OR (title IN ('Yeni Maç İsteği', 'Maç Kabul Edildi',
                  'Maç Reddedildi', 'İstek Sona Erdi')
        AND body ~ '^.*, .* lobine katılmak istiyor \(.*\)\.$')
ON CONFLICT (id) DO NOTHING;

-- A. Trigger text (exact match).
UPDATE public.notifications
   SET title = 'Maç Kapandı',
       body  = 'Organizatör maçı kapattı, katılma isteğin sona erdi.'
 WHERE title = 'Lobi Kapandı'
   AND body  = 'Organizatör lobiyi kapattı, katılma isteğin sona erdi.';

-- B. Removed from a match (name varies).
UPDATE public.notifications
   SET title = 'Maçtan Çıkarıldın',
       body  = regexp_replace(body, ' seni lobiden çıkardı\.$', ' seni maçtan çıkardı.')
 WHERE title = 'Lobiden Çıkarıldın'
   AND body ~ ' seni lobiden çıkardı\.$';

-- C. Join request (name, sport and court vary; title already fine).
UPDATE public.notifications
   SET body = regexp_replace(
         body,
         '^(.*), (.*) lobine katılmak istiyor \((.*)\)\.$',
         '\1, açtığın \2 maçına katılmak istiyor (\3).')
 WHERE title IN ('Yeni Maç İsteği', 'Maç Kabul Edildi',
                 'Maç Reddedildi', 'İstek Sona Erdi')
   AND body ~ '^.*, .* lobine katılmak istiyor \(.*\)\.$';

COMMIT;


-- 3. VERIFY -------------------------------------------------------------------
-- Expect 0 rows (or only 'other' rows the survey already showed):
--
-- SELECT id, type, title, body
--   FROM public.notifications
--  WHERE title ILIKE '%lobi%' OR body ILIKE '%lobi%';
--
-- Rows changed this run vs. backup:
--
-- SELECT count(*) FROM public.notifications_lobi_backup_20261227;
