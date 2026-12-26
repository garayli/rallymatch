-- Drop the word "lobi" from server-written notification text.
--
-- Purpose: the product no longer says "lobi" (lobby); the feature is now
-- "Açık Maçlar" (open matches). The only live server-side function that
-- writes a user-facing "lobi" string is public.lobby_on_close() (trigger
-- lobby_on_close_trg on public.lobbies, also fired by delete_my_account()
-- when it closes the caller's open lobbies). This migration rewords its
-- notification title/body only. Logic, signature, SECURITY DEFINER,
-- search_path and the trigger binding are unchanged (CREATE OR REPLACE keeps
-- the existing trigger, owner and grants; nothing is dropped or recreated).
-- Internal identifiers (table lobbies, column lobby_id, function/trigger
-- names, RAISE EXCEPTION codes like 'lobby_full') are not user-facing and
-- stay as they are.
--
--   'Lobi Kapandı'
--     -> 'Maç Kapandı'
--   'Organizatör lobiyi kapattı, katılma isteğin sona erdi.'
--     -> 'Organizatör maçı kapattı, katılma isteğin sona erdi.'
--
-- Status: APPLIED 2026-12-26 in the Supabase SQL editor (production);
--   verified: new_title = true, old_text_left = false, trigger enabled.
--
-- Applied via the Supabase SQL editor; kept for the record (idempotent,
--   safe to re-run).
--
-- Verify:
--   SELECT prosrc LIKE '%Maç Kapandı%'  AS new_title,
--          prosrc ILIKE '%lobi%kapat%'  AS old_text_left
--     FROM pg_proc WHERE proname = 'lobby_on_close';
--   -- expect new_title = true, old_text_left = false
--   SELECT tgname, tgenabled FROM pg_trigger WHERE tgname = 'lobby_on_close_trg';
--   -- expect one row, still enabled
--
-- Rollback: re-run section 5 ("Closing a lobby") of
--   docs/migrations/2026-10-04_lobby_v2.sql (the previous definition of
--   public.lobby_on_close()).

BEGIN;

CREATE OR REPLACE FUNCTION public.lobby_on_close() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE m record;
BEGIN
  IF NEW.status = 'closed' AND OLD.status IS DISTINCT FROM 'closed' THEN
    FOR m IN SELECT id, player1_id FROM public.matches
             WHERE lobby_id = NEW.id AND status = 'pending' LOOP
      UPDATE public.matches SET status = 'cancelled' WHERE id = m.id;
      INSERT INTO public.notifications (user_id, type, title, body, action_id)
        VALUES (m.player1_id, 'matchDeclined', 'Maç Kapandı',
                'Organizatör maçı kapattı, katılma isteğin sona erdi.', m.id);
      -- the organiser's Kabul/Reddet card for this request must not stay live
      UPDATE public.notifications
         SET type = 'matchDeclined', title = 'İstek Sona Erdi', is_read = true
       WHERE user_id = NEW.creator_id AND type = 'matchRequest'
         AND action_id::text = m.id::text;
    END LOOP;
  END IF;
  RETURN NULL;
END $$;

-- OPTIONAL (not run by default): reword notifications already written with
-- the old text. Uncomment only if existing rows should change too; it
-- rewrites history in users' notification lists (no push is re-sent).
--
-- UPDATE public.notifications
--    SET title = 'Maç Kapandı',
--        body  = 'Organizatör maçı kapattı, katılma isteğin sona erdi.'
--  WHERE type = 'matchDeclined'
--    AND title = 'Lobi Kapandı'
--    AND body  = 'Organizatör lobiyi kapattı, katılma isteğin sona erdi.';

COMMIT;

NOTIFY pgrst, 'reload schema';
