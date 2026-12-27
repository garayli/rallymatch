-- Open matches: organiser-chosen roster size (lobbies.players_needed).
--
-- Purpose: an open match ("lobby") gets a roster size picked by the organiser:
-- players_needed = 1..3 players besides the organiser. This replaces the fixed
-- singles(1) / doubles(3) rule. Old app builds only send `format`, so when
-- players_needed is NULL the server falls back to the format rule:
--   cap := COALESCE(players_needed, CASE WHEN format = 'doubles' THEN 3 ELSE 1 END)
-- The two places that compute the cap are public.lobby_guard_match() and
-- public.lobby_recount(uuid); both are redefined below with only that line
-- changed (lobby_recount also reads players_needed alongside format).
-- Triggers (lobby_guard_match_trg, lobby_recount_match_trg) are NOT touched:
-- CREATE OR REPLACE keeps their bindings, owner and grants.
--
-- Status: APPLIED 2026-12-27 in the Supabase SQL editor (production), after
--   the pre-apply check showed the live bodies equal the 2026-10-04 ones.
--   Verified: column smallint nullable; lobbies_players_needed_check =
--   CHECK (players_needed IS NULL OR 1..3); both functions use
--   players_needed; lobby_guard_match_trg and lobby_recount_match_trg
--   enabled (O); 0 existing rows have players_needed set.
--
-- MUST be applied before deploying any app/web build that writes
--   players_needed (PostgREST rejects inserts with an unknown column).
--
-- Additive and backward compatible: new nullable column, existing rows stay
--   NULL and keep the format rule; old builds keep working unchanged.
--   Idempotent: safe to re-run.
--
-- ── REQUIRED pre-apply check ────────────────────────────────────────────────
-- The function bodies below are copied from 2026-10-04_lobby_v2.sql
-- (sections 3 and 4). Before applying, confirm the live bodies still match:
--
--   SELECT pg_get_functiondef('public.lobby_guard_match'::regproc);
--   SELECT pg_get_functiondef('public.lobby_recount(uuid)'::regprocedure);
--
-- If either differs from the 2026-10-04 body (beyond whitespace), do NOT run
-- this file as is: merge the cap change into the live body instead.
--
-- ── Verify (after apply) ─────────────────────────────────────────────────────
--   -- column exists, smallint, nullable
--   SELECT column_name, data_type, is_nullable
--     FROM information_schema.columns
--    WHERE table_schema = 'public' AND table_name = 'lobbies'
--      AND column_name = 'players_needed';
--   -- check constraint present
--   SELECT conname, pg_get_constraintdef(oid)
--     FROM pg_constraint
--    WHERE conrelid = 'public.lobbies'::regclass
--      AND conname = 'lobbies_players_needed_check';
--   -- both functions use the new column (expect two rows, both true)
--   SELECT proname, prosrc LIKE '%players_needed%' AS uses_players_needed
--     FROM pg_proc
--    WHERE pronamespace = 'public'::regnamespace
--      AND proname IN ('lobby_guard_match', 'lobby_recount');
--   -- triggers still bound and enabled
--   SELECT tgname, tgenabled FROM pg_trigger
--    WHERE tgname IN ('lobby_guard_match_trg', 'lobby_recount_match_trg');
--
-- Smoke test idea (in a transaction you ROLLBACK, or with test accounts):
--   create a 'singles' lobby with players_needed = 2; accept one request ->
--   lobby stays 'open' (old rule would have made it 'full'); accept a second
--   -> 'full'; a third accept raises 'lobby_full'. Also: a lobby with
--   players_needed NULL and format 'doubles' still fills at 3.
--   UPDATE ... SET players_needed = 4 must fail on the check constraint.
--
-- ── Rollback (order matters) ─────────────────────────────────────────────────
--   1. Restore the 2026-10-04 bodies of public.lobby_guard_match() and
--      public.lobby_recount(uuid) (re-run sections 3 and 4 of
--      2026-10-04_lobby_v2.sql, the CREATE OR REPLACE FUNCTION statements).
--      Must come first: dropping the column while the functions still read
--      l.players_needed / players_needed makes every lobby request and
--      accept fail at runtime.
--   2. ALTER TABLE public.lobbies DROP CONSTRAINT IF EXISTS lobbies_players_needed_check;
--      ALTER TABLE public.lobbies DROP COLUMN IF EXISTS players_needed;
--   3. NOTIFY pgrst, 'reload schema';
--   Only roll back after app builds that write players_needed are withdrawn.
--   Lobbies whose open/full status was computed with players_needed keep it
--   until their next request change triggers lobby_recount.

BEGIN;

-- ── 1. Column + check ────────────────────────────────────────────────────────
ALTER TABLE public.lobbies
  ADD COLUMN IF NOT EXISTS players_needed smallint;

ALTER TABLE public.lobbies DROP CONSTRAINT IF EXISTS lobbies_players_needed_check;
ALTER TABLE public.lobbies
  ADD CONSTRAINT lobbies_players_needed_check
  CHECK (players_needed IS NULL OR players_needed BETWEEN 1 AND 3);

-- ── 2. Guard new / accepted requests (race-free: locks the lobby row) ─────────
CREATE OR REPLACE FUNCTION public.lobby_guard_match() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  l public.lobbies%ROWTYPE;
  cap integer;
BEGIN
  IF NEW.lobby_id IS NULL THEN RETURN NEW; END IF;

  SELECT * INTO l FROM public.lobbies WHERE id = NEW.lobby_id FOR UPDATE;
  IF NOT FOUND THEN RETURN NEW; END IF;
  cap := COALESCE(l.players_needed, CASE WHEN l.format = 'doubles' THEN 3 ELSE 1 END);

  IF TG_OP = 'INSERT' THEN
    IF NEW.player2_id IS DISTINCT FROM l.creator_id THEN
      RAISE EXCEPTION 'lobby_mismatch';
    END IF;
    IF NEW.player1_id = l.creator_id THEN RAISE EXCEPTION 'lobby_own'; END IF;
    IF l.status NOT IN ('open', 'full') THEN RAISE EXCEPTION 'lobby_closed'; END IF;
    IF EXISTS (SELECT 1 FROM public.matches m
               WHERE m.lobby_id = l.id AND m.player1_id = NEW.player1_id
                 AND m.status <> 'cancelled') THEN
      RAISE EXCEPTION 'lobby_already_requested';
    END IF;
    IF l.accepted_count >= cap THEN RAISE EXCEPTION 'lobby_full'; END IF;
    IF l.pending_count >= 10 THEN RAISE EXCEPTION 'lobby_queue_full'; END IF;
  ELSIF TG_OP = 'UPDATE' THEN
    -- accepting: only while there is room (a cancelled request can't be revived)
    IF NEW.status = 'confirmed' AND OLD.status IS DISTINCT FROM 'confirmed' THEN
      IF OLD.status = 'cancelled' THEN RAISE EXCEPTION 'lobby_request_ended'; END IF;
      IF l.accepted_count >= cap THEN RAISE EXCEPTION 'lobby_full'; END IF;
    END IF;
  END IF;
  RETURN NEW;
END $$;

-- ── 3. Keep the counters + open/full status in sync ───────────────────────────
CREATE OR REPLACE FUNCTION public.lobby_recount(lid uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  p integer; a integer; cap integer; f text; pn smallint;
BEGIN
  IF lid IS NULL THEN RETURN; END IF;
  SELECT count(*) FILTER (WHERE status = 'pending'),
         count(*) FILTER (WHERE status IN ('confirmed', 'completed'))
    INTO p, a FROM public.matches WHERE lobby_id = lid;
  SELECT format, players_needed INTO f, pn FROM public.lobbies WHERE id = lid;
  IF NOT FOUND THEN RETURN; END IF;
  cap := COALESCE(pn, CASE WHEN f = 'doubles' THEN 3 ELSE 1 END);
  UPDATE public.lobbies
     SET pending_count = p,
         accepted_count = a,
         status = CASE
           WHEN status IN ('open', 'full') THEN (CASE WHEN a >= cap THEN 'full' ELSE 'open' END)
           ELSE status END
   WHERE id = lid;
END $$;

COMMIT;

NOTIFY pgrst, 'reload schema';
