-- Blocking users (Play UGC policy, ADR-019).
-- Run once in the Supabase SQL editor. Idempotent: safe to re-run.
--
-- Why: Play requires apps with 1:1 messaging to let a user block another.
-- A block must hold server-side (an old build or a direct API call must not
-- get around it), so it is enforced here, not only hidden in the UI.
--
-- Adds:
--   * blocks(blocker_id, blocked_id, created_at)   one row per "I blocked X".
--     Both ids cascade with the profile (ADR-014: account deletion needs no
--     extra step).
--   * my_block_ids()   everyone I blocked plus everyone who blocked me, for
--     auth.uid() only. Deliberately takes NO user id argument: a
--     (a uuid, b uuid) helper would let anyone ask who blocked whom.
--   * guard_block()    trigger on messages (sender_id AND receiver_id) and
--     matches (player1_id AND player2_id, any status: match request, lobby
--     join and Log Result all insert a matches row). Fires BEFORE INSERT and
--     BEFORE UPDATE OF those id columns (status-only updates don't fire it).
--     Raises 'user_blocked' when a block exists in either direction between
--     auth.uid() and either participant. The app maps that text to
--     DataError.blocked, a neutral "this player isn't available" message
--     (the blocked side is never told they were blocked). Null ids (guest
--     opponents, ADR-004/005) never match; a null auth.uid() (service role,
--     SQL editor, n8n) skips the check.
--   * notifications: a RESTRICTIVE insert policy for authenticated clients,
--     no notification to someone across a block. A policy rather than a
--     trigger on purpose: SECURITY DEFINER functions (lobby_on_close,
--     delete_my_account) and the service role bypass RLS and must keep
--     working, e.g. "Lobi Kapandı" to a requester who blocked the organiser.
--   * list_players() and my_conversations() re-created from
--     2026-12-12_scalable_lists_applied.sql with ONE added filter each:
--     ids in my_block_ids() are left out. Signatures, bodies and grants are
--     otherwise unchanged. IF THE LIVE DEFINITIONS DIFFER FROM THAT FILE
--     (check with: SELECT pg_get_functiondef('public.list_players'::regproc);
--     and the same for my_conversations), tell us before running this, or
--     the difference is lost.
--
-- Not filtered (ADR-019): profiles stay publicly readable, notifications
-- already received, lobby rosters, and lobbies created by a blocked user.
--
-- RLS on blocks: a user sees and deletes only the rows they created
-- (blocker_id = auth.uid()), inserts only as themselves and never for
-- themselves; no UPDATE policy (unblock = delete). Who blocked *me* is only
-- reachable through my_block_ids(), as bare ids. Anon has no access.
--
-- App flag: kBlocksTable in lib/services/data_service.dart stays false until
-- this has run (the block menu is hidden and no blocks query is sent). Flip
-- it right after, together with the tripwire test in test/block_user_test.dart.
--
-- Rollback (in this order: the RPCs and the policy reference my_block_ids):
--   1. Re-run sections 2 and 3 of 2026-12-12_scalable_lists_applied.sql
--      (list_players / my_conversations without the block filter).
--   2. DROP POLICY IF EXISTS "No notifications across a block" ON public.notifications;
--      DROP TRIGGER IF EXISTS guard_block_messages_trg ON public.messages;
--      DROP TRIGGER IF EXISTS guard_block_matches_trg ON public.matches;
--      DROP FUNCTION IF EXISTS public.guard_block();
--      DROP FUNCTION IF EXISTS public.my_block_ids();
--      DROP TABLE IF EXISTS public.blocks;
--      NOTIFY pgrst, 'reload schema';
-- (Set kBlocksTable back to false first.)

-- ── 1. Table ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.blocks (
  blocker_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  blocked_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (blocker_id, blocked_id),
  CONSTRAINT blocks_not_self CHECK (blocker_id <> blocked_id)
);
-- The PK covers lookups by blocker; "who blocked me" needs this one.
CREATE INDEX IF NOT EXISTS blocks_blocked_id_idx ON public.blocks (blocked_id);

-- ── 2. RLS ───────────────────────────────────────────────────────────────────
ALTER TABLE public.blocks ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON public.blocks FROM anon, authenticated;
GRANT SELECT, INSERT, DELETE ON public.blocks TO authenticated;

DROP POLICY IF EXISTS "Users see own blocks" ON public.blocks;
CREATE POLICY "Users see own blocks" ON public.blocks
  FOR SELECT TO authenticated
  USING (blocker_id = auth.uid());

DROP POLICY IF EXISTS "Users block others as themselves" ON public.blocks;
CREATE POLICY "Users block others as themselves" ON public.blocks
  FOR INSERT TO authenticated
  WITH CHECK (blocker_id = auth.uid() AND blocked_id <> auth.uid());

DROP POLICY IF EXISTS "Users remove own blocks" ON public.blocks;
CREATE POLICY "Users remove own blocks" ON public.blocks
  FOR DELETE TO authenticated
  USING (blocker_id = auth.uid());

-- ── 3. Both directions, for me only ──────────────────────────────────────────
-- SECURITY DEFINER so it also sees rows where I am the blocked one (RLS
-- hides those from me). Returns ids only, never who did the blocking.
CREATE OR REPLACE FUNCTION public.my_block_ids()
RETURNS SETOF uuid
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT blocked_id FROM public.blocks WHERE blocker_id = auth.uid()
  UNION
  SELECT blocker_id FROM public.blocks WHERE blocked_id = auth.uid();
$$;

REVOKE EXECUTE ON FUNCTION public.my_block_ids() FROM public, anon;
GRANT EXECUTE ON FUNCTION public.my_block_ids() TO authenticated;

-- ── 4. Writes across a block are refused ─────────────────────────────────────
-- Checks BOTH participant columns, so a direct API call can't get around it
-- by putting the blocker in the other slot (e.g. player1 = the person who
-- blocked me). The caller is normally one of the two; their own id in the
-- array never matches (blocks_not_self). NULLs (guests) never match either.
-- One function for both tables. Each branch only touches its own table's
-- columns (PL/pgSQL plans a statement when it first runs it, so the other
-- table's fields are never looked up).
CREATE OR REPLACE FUNCTION public.guard_block() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  me     uuid := auth.uid();
  others uuid[];
BEGIN
  IF me IS NULL THEN
    RETURN NEW;  -- service role, SQL editor, n8n
  END IF;

  IF TG_TABLE_NAME = 'messages' THEN
    others := ARRAY[NEW.sender_id, NEW.receiver_id];
  ELSE
    others := ARRAY[NEW.player1_id, NEW.player2_id];
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.blocks b
     WHERE (b.blocker_id = me AND b.blocked_id = ANY (others))
        OR (b.blocked_id = me AND b.blocker_id = ANY (others))
  ) THEN
    RAISE EXCEPTION 'user_blocked';
  END IF;
  RETURN NEW;
END $$;

-- INSERT, plus an UPDATE that changes a participant (e.g. a guest match whose
-- player2_id is later set to the blocker). Status-only updates (accept,
-- decline, cancel, lobby close, mark as read) don't fire it.
-- Names don't clash with lobby_guard_match_trg / lobby_recount_match_trg
-- (2026-10-04_lobby_v2.sql). Same-event triggers fire in name order, so this
-- check runs before lobby_guard_match_trg takes its lobby row lock.
DROP TRIGGER IF EXISTS guard_block_messages_trg ON public.messages;
CREATE TRIGGER guard_block_messages_trg
  BEFORE INSERT OR UPDATE OF sender_id, receiver_id ON public.messages
  FOR EACH ROW EXECUTE FUNCTION public.guard_block();

DROP TRIGGER IF EXISTS guard_block_matches_trg ON public.matches;
CREATE TRIGGER guard_block_matches_trg
  BEFORE INSERT OR UPDATE OF player1_id, player2_id ON public.matches
  FOR EACH ROW EXECUTE FUNCTION public.guard_block();

-- ── 5. No notifications across a block (client inserts only) ─────────────────
-- RESTRICTIVE: ANDed with the existing permissive insert policies, so it can
-- only take rights away. Goes through my_block_ids() because a direct read of
-- blocks here would run under the caller's RLS and miss "they blocked me".
DROP POLICY IF EXISTS "No notifications across a block" ON public.notifications;
CREATE POLICY "No notifications across a block" ON public.notifications
  AS RESTRICTIVE
  FOR INSERT TO authenticated
  WITH CHECK (
    NOT EXISTS (
      SELECT 1 FROM public.my_block_ids() AS b(id)
       WHERE b.id = notifications.user_id
    )
  );

-- ── 6. Player list without blocked players ───────────────────────────────────
-- Body copied from 2026-12-12_scalable_lists_applied.sql; the only change is
-- the "AND p.id NOT IN (SELECT public.my_block_ids())" line.
CREATE OR REPLACE FUNCTION public.list_players(
  p_min_ntrp       real   DEFAULT NULL,
  p_max_ntrp       real   DEFAULT NULL,
  p_query          text   DEFAULT NULL,
  p_location_codes text[] DEFAULT NULL,
  p_sort           text   DEFAULT 'match',
  p_limit          int    DEFAULT 20,
  p_offset         int    DEFAULT 0
)
RETURNS TABLE (profile jsonb, match_score int, total_count bigint)
LANGUAGE sql STABLE SECURITY INVOKER SET search_path = public AS $$
  WITH me AS (
    SELECT coalesce(
      (SELECT ntrp_rating FROM profiles WHERE id = auth.uid()), 3.0
    )::real AS ntrp
  ),
  q AS (
    SELECT nullif(fold_tr(coalesce(p_query, '')), '') AS term
  ),
  candidates AS (
    SELECT p.*,
           abs(coalesce(p.ntrp_rating, 3.0) - me.ntrp) AS diff
      FROM profiles p, me, q
     WHERE p.id IS DISTINCT FROM auth.uid()
       -- blocked in either direction (ADR-019)
       AND p.id NOT IN (SELECT public.my_block_ids())
       -- finished profiles only (isProfileComplete in profile_check.dart)
       AND btrim(coalesce(p.name, '')) <> ''
       AND btrim(p.name) <> 'New Player'
       AND btrim(coalesce(p.location, '')) <> ''
       AND (p_min_ntrp IS NULL OR coalesce(p.ntrp_rating, 3.0) >= p_min_ntrp)
       AND (p_max_ntrp IS NULL OR coalesce(p.ntrp_rating, 3.0) <  p_max_ntrp)
       AND (
         q.term IS NULL
         OR strpos(fold_tr(p.name), q.term) > 0
         OR strpos(fold_tr(p.location), q.term) > 0
         OR EXISTS (
           SELECT 1 FROM unnest(coalesce(p_location_codes, '{}')) AS c(code)
            WHERE c.code <> ''
              AND right(p.location, length(c.code) + 2) = ', ' || c.code
         )
       )
  )
  SELECT to_jsonb(c) - 'diff',
         greatest(0, least(100, round(100 - c.diff::numeric * 40)))::int,
         count(*) OVER ()
    FROM candidates c
   ORDER BY
     CASE WHEN p_sort = 'ntrp' THEN coalesce(c.ntrp_rating, 3.0) END DESC,
     CASE WHEN p_sort = 'wins' THEN coalesce(c.win_rate, 0) END DESC,
     CASE WHEN p_sort IS NULL OR p_sort NOT IN ('ntrp', 'wins') THEN c.diff END ASC,
     c.id
   LIMIT greatest(1, least(coalesce(p_limit, 20), 100))
  OFFSET greatest(coalesce(p_offset, 0), 0);
$$;

-- ── 7. Inbox without blocked players ─────────────────────────────────────────
-- Body copied from 2026-12-12_scalable_lists_applied.sql; the only change is
-- the "AND other_id NOT IN (SELECT public.my_block_ids())" line. The thread
-- itself stays readable (messages RLS is unchanged); it just leaves the inbox.
CREATE OR REPLACE FUNCTION public.my_conversations(p_limit int DEFAULT 200)
RETURNS TABLE (
  other_id        uuid,
  last_id         uuid,
  last_text       text,
  last_sender_id  uuid,
  last_created_at timestamptz,
  last_is_read    boolean,
  unread_count    bigint
)
LANGUAGE sql STABLE SECURITY INVOKER SET search_path = public AS $$
  WITH mine AS (
    SELECT m.id, m.sender_id, m.receiver_id, m.text, m.is_read, m.created_at,
           CASE WHEN m.sender_id = auth.uid() THEN m.receiver_id
                ELSE m.sender_id END AS other_id
      FROM messages m
     WHERE m.sender_id = auth.uid() OR m.receiver_id = auth.uid()
  ),
  last_msg AS (
    SELECT DISTINCT ON (other_id) *
      FROM mine
     WHERE other_id IS NOT NULL
       -- blocked in either direction (ADR-019)
       AND other_id NOT IN (SELECT public.my_block_ids())
     ORDER BY other_id, created_at DESC, id DESC
  ),
  unread AS (
    SELECT other_id, count(*) AS n
      FROM mine
     WHERE receiver_id = auth.uid() AND sender_id = other_id AND NOT is_read
     GROUP BY other_id
  )
  SELECT l.other_id, l.id, l.text, l.sender_id, l.created_at, l.is_read,
         coalesce(u.n, 0)
    FROM last_msg l
    LEFT JOIN unread u USING (other_id)
   ORDER BY l.created_at DESC, l.id DESC
   LIMIT greatest(1, least(coalesce(p_limit, 200), 1000));
$$;

-- CREATE OR REPLACE keeps existing grants; repeated so this file stands alone.
REVOKE EXECUTE ON FUNCTION public.list_players(real, real, text, text[], text, int, int) FROM anon, public;
REVOKE EXECUTE ON FUNCTION public.my_conversations(int) FROM anon, public;
GRANT EXECUTE ON FUNCTION public.list_players(real, real, text, text[], text, int, int) TO authenticated;
GRANT EXECUTE ON FUNCTION public.my_conversations(int) TO authenticated;

NOTIFY pgrst, 'reload schema';

-- ── Verification ─────────────────────────────────────────────────────────────
-- After this has run, open 2026-12-13_blocks_verify.sql, paste two test user
-- ids into it and run it as a separate query. It is one self-checking DO
-- block that always rolls back; its result line is "OK: all block checks
-- passed (rolled back)" or "FAIL: <what>". Kept in its own file because it
-- ends with an exception on purpose and must never run with this migration.
