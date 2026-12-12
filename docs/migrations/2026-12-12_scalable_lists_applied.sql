-- Scalable lists: server-side paging for players and the inbox.
-- Run once in the Supabase SQL editor. Idempotent.
--
-- Why: the Data API caps every response at max_rows = 1000. The app read all
-- profiles and all of a user's messages in one select, so past 1000 rows
-- players went missing and a busy chat showed only its OLDEST 1000 messages
-- (ordered ascending). Each poll also re-downloaded everything (inbox every
-- 10 s, open chat every 4 s), far too much egress.
--
-- Adds:
--   * fold_tr(text)       Turkish-aware search folding, same as Dart foldTr().
--   * list_players(...)   one page of finished profiles (filter, search, sort)
--                         plus match_score and the total match count.
--   * my_conversations()  one row per counterpart: last message + my unread count.
--   * indexes for thread reads (both directions) and the notification list.
-- Both RPCs are SECURITY INVOKER, so the existing RLS policies still apply:
-- profiles SELECT is open to everyone, messages SELECT is sender/receiver only.
--
-- Rollback:
--   DROP FUNCTION IF EXISTS public.list_players(real, real, text, text[], text, int, int);
--   DROP FUNCTION IF EXISTS public.my_conversations(int);
--   DROP FUNCTION IF EXISTS public.fold_tr(text);
--   DROP INDEX IF EXISTS public.messages_sender_receiver_created_idx;
--   DROP INDEX IF EXISTS public.messages_receiver_sender_created_idx;
--   DROP INDEX IF EXISTS public.notifications_user_created_idx;
--   NOTIFY pgrst, 'reload schema';

-- ── 1. Search folding ────────────────────────────────────────────────────────
-- Mirrors foldTr() in lib/data/tr_locations.dart: map the uppercase Turkish
-- letters first (so 'I' becomes 'ı', not 'i'), lower(), strip the diacritics,
-- trim. 'İstanbul', 'ISTANBUL' and 'istanbul' all fold to 'istanbul'.
CREATE OR REPLACE FUNCTION public.fold_tr(s text)
RETURNS text
LANGUAGE sql IMMUTABLE PARALLEL SAFE SET search_path = public AS $$
  SELECT btrim(translate(lower(translate(s, 'İIÇĞÖŞÜ', 'iıçğöşü')),
                         'çğıöşü', 'cgiosu'));
$$;

-- ── 2. Player list ───────────────────────────────────────────────────────────
-- profile:     the full profiles row as jsonb (Player.fromJson keys).
-- match_score: 0..100, same formula as DataService._playerFromRow.
-- total_count: number of matching rows before limit/offset.
--
-- p_min_ntrp inclusive, p_max_ntrp exclusive, each ignored when null.
-- p_query null/blank = no search filter. Otherwise a row matches when its
-- folded name or location contains the folded query, OR its location ends
-- with ', <code>' for one of p_location_codes (country codes Dart derives
-- from localized country names, e.g. 'AZ' for "Azerbaijan").
-- p_sort: 'ntrp' = rating desc, 'wins' = win rate desc, anything else
-- ('match') = closest rating to mine first. id breaks every tie.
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

-- ── 3. Inbox ─────────────────────────────────────────────────────────────────
-- One row per person I've exchanged messages with, newest activity first.
-- Messages whose receiver_id is null (unregistered opponent) are skipped.
-- unread_count = messages from them to me that I haven't read.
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

-- ── 4. Indexes ───────────────────────────────────────────────────────────────
-- A thread page reads both directions of one pair, newest first.
CREATE INDEX IF NOT EXISTS messages_sender_receiver_created_idx
  ON public.messages (sender_id, receiver_id, created_at DESC);
CREATE INDEX IF NOT EXISTS messages_receiver_sender_created_idx
  ON public.messages (receiver_id, sender_id, created_at DESC);
-- Notification list: mine, newest first, limit 50.
CREATE INDEX IF NOT EXISTS notifications_user_created_idx
  ON public.notifications (user_id, created_at DESC);

-- ── 5. Permissions ───────────────────────────────────────────────────────────
REVOKE EXECUTE ON FUNCTION public.fold_tr(text) FROM anon, public;
REVOKE EXECUTE ON FUNCTION public.list_players(real, real, text, text[], text, int, int) FROM anon, public;
REVOKE EXECUTE ON FUNCTION public.my_conversations(int) FROM anon, public;
GRANT EXECUTE ON FUNCTION public.fold_tr(text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.list_players(real, real, text, text[], text, int, int) TO authenticated;
GRANT EXECUTE ON FUNCTION public.my_conversations(int) TO authenticated;

NOTIFY pgrst, 'reload schema';

-- ── Verification (run by hand after applying) ────────────────────────────────
-- auth.uid() is null in the SQL editor, so act as a real user inside a
-- transaction (replace <uuid> with a profiles.id):
--
-- BEGIN;
-- SET LOCAL ROLE authenticated;
-- SET LOCAL request.jwt.claims = '{"sub":"<uuid>","role":"authenticated"}';
--
-- SELECT public.fold_tr('İSTANBUL Çağlayan'), public.fold_tr('  Iğdır ');
--   -- expect: 'istanbul caglayan', 'igdir'
--
-- SELECT profile->>'name', profile->>'location', profile->>'ntrp_rating',
--        match_score, total_count
--   FROM public.list_players();                                   -- default page
-- SELECT profile->>'name', match_score, total_count
--   FROM public.list_players(p_sort => 'ntrp', p_limit => 5, p_offset => 5);
-- SELECT profile->>'name', profile->>'ntrp_rating', total_count
--   FROM public.list_players(p_min_ntrp => 3.0, p_max_ntrp => 4.0);
-- SELECT profile->>'name', profile->>'location', total_count
--   FROM public.list_players(p_query => 'istanbul');
-- SELECT profile->>'name', profile->>'location', total_count
--   FROM public.list_players(p_query => 'azerbaijan', p_location_codes => ARRAY['AZ']);
--
-- SELECT * FROM public.my_conversations();
-- SELECT * FROM public.my_conversations(5);
--
-- ROLLBACK;
--
-- Anon must be refused:
-- BEGIN; SET LOCAL ROLE anon; SELECT * FROM public.list_players(); ROLLBACK;
--   -- expect: permission denied for function list_players
