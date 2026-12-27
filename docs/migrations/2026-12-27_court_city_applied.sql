-- Court suggestions by city: lobbies.city, matches.city, court_suggestions().
--
-- Purpose: the court pickers become free text with suggestions taken from
-- courts already used in the caller's city. New lobby and match rows get a
-- `city` key set server-side; older rows get their city computed on the fly
-- inside court_suggestions() (matches are NOT backfilled, see below).
--
-- City key (public.city_key(text), IMMUTABLE) is derived from the canonical
-- profiles.location forms (see lib/data/locations.dart):
--   Türkiye          "<İlçe>, <İl>"     -> "<İl>, TR"
--   abroad           "<city>, <ISO2>"   -> "<city>, <ISO2>"
--   Northern Cyprus  "<city>, KKTC"     -> "<city>, KKTC"
-- Split on the LAST comma; head/tail trimmed; no comma or an empty part ->
-- NULL. Examples:
--   'Kadıköy, İstanbul'  -> 'İstanbul, TR'
--   'Merkez, Çanakkale'  -> 'Çanakkale, TR'
--   'Baku, AZ'           -> 'Baku, AZ'
--   'Girne, KKTC'        -> 'Girne, KKTC'
--   'Istanbul'           -> NULL      (no comma)
--   ''  / NULL / ', AZ'  -> NULL
-- So a Türkiye city key is province-level (all of İstanbul shares one list).
--
-- City of a row (one rule, used by the triggers AND by court_suggestions()):
--   lobby  = city_key(creator's location)
--   match  = COALESCE(<its lobby's city> when lobby_id is set,
--                     city_key(player1's location))
--            where <its lobby's city> = COALESCE(lobbies.city,
--                                                city_key(lobby creator's location))
--   A lobby request has player1 = the requester, who may live elsewhere; the
--   match is played at the lobby's court, so the lobby's city wins.
--   In court_suggestions() a stored city is used when present:
--   COALESCE(m.city, <lobby's city>, city_key(player1's location)), and the
--   same for lobbies: COALESCE(l.city, city_key(creator's location)).
--
-- Adds:
--   * public.city_key(loc text) RETURNS text           IMMUTABLE helper.
--   * lobbies.city, matches.city (text, nullable) + an index on each.
--   * Triggers that ALWAYS set city from the rule above, ignoring any value
--     the client sent (so nobody can file a court under another city):
--       lobby_set_city_trg  BEFORE INSERT OR UPDATE OF city ON lobbies
--       match_set_city_trg  BEFORE INSERT OR UPDATE OF city ON matches
--     UPDATE OF city is covered because creators / participants may UPDATE
--     their rows under RLS; an update that doesn't list `city` (status,
--     notes, results ...) doesn't fire them. A row is not re-derived when a
--     player later moves.
--   * RPC public.court_suggestions(p_limit int DEFAULT 30) RETURNS jsonb
--       -> {"city": <caller's city key or null>, "courts": [<text>, ...]}
--     Sources, all restricted to the caller's city:
--       (a) lobbies that are public OR created by the caller, any status
--           (a private lobby's court must not leak to others);
--       (b) matches where the caller is player1 or player2;
--       (c) other players' matches that are NOT lobby requests
--           (lobby_id IS NULL), and ONLY when that normalised court name
--           was used by >= 2 distinct player1_ids across those matches.
--           Privacy: matches are participants-only under RLS, and a typed
--           court name (a home, a private club) can identify a person, so a
--           name seen in one stranger's matches is never revealed, nor
--           counted towards ranking. Lobby requests are left out of (c)
--           because joinLobby copies the lobby's court into the match with
--           player1 = each requester: two requests to a PRIVATE lobby would
--           otherwise pass the >= 2 rule and leak its court citywide, and
--           requests would inflate every lobby court's count. Lobby courts
--           come from (a) only. (A lobby request whose lobby row was later
--           deleted has lobby_id SET NULL and counts as a plain match.)
--     Excluded: NULL, empty and 'Belirtilmedi' (the app's "no court").
--     Grouped by a normalised key (btrim, collapse any whitespace incl. tabs
--     and newlines, Turkish letters
--     folded to ASCII, lower-case); shown with the most-used original
--     spelling of the group; ordered by total uses desc, then name; at most
--     p_limit items (clamped to 1..100). Caller with no profile or a
--     location without a city key -> {"city": null, "courts": []}.
--     EXECUTE for authenticated only.
--
-- No backfill of matches, on purpose: an UPDATE of every matches row would
--   fire the n8n Database Webhooks on matches once per row. Old matches still
--   feed suggestions through the on-the-fly rule above.
-- Backfill of open/full lobbies (section 6, AFTER the main COMMIT, in its own
--   transaction, COMMENTED OUT so pasting the whole file never runs it):
--   only status IN ('open','full') AND city IS NULL (few rows).
--   This is the NORMAL path: when pre-apply check 4 is clean, uncomment
--   section 6 and run it as a separate step. If it is skipped, lobbies that
--   are open at apply time have city NULL and do not show in the Açık
--   Maçlar default (my-city) view until they expire; court_suggestions()
--   is not affected (it derives NULL cities itself).
--   Triggers on lobbies known from the repo migrations:
--     lobby_on_close_trg   AFTER UPDATE OF status   (2026-10-04_lobby_v2.sql)
--     lobby_set_city_trg   BEFORE INSERT OR UPDATE OF city (this file; it
--                          re-derives the same value, harmless)
--   An UPDATE that sets only `city` does not fire lobby_on_close_trg: that
--   trigger is scoped to UPDATE OF status. lobby_recount() updates lobbies
--   from a matches trigger; it is not a trigger on lobbies. The repo has no
--   webhook on lobbies, but the live DB may: run pre-apply check 4. If it
--   shows ANY other trigger on lobbies that fires on a plain UPDATE (no
--   "OF <cols>", or "OF" including city), e.g. a Database Webhook
--   (supabase_functions.http_request) or an updated_at trigger, do NOT run
--   section 6; decide with the owner (accept the Açık Maçlar gap above, or
--   pause that trigger/webhook for the backfill).
--
-- Status: APPLIED 2026-12-27 in the Supabase SQL editor (production, owner's
--   OK). Pre-apply: checks 1 and 2 clean (nothing existed, 9 columns);
--   check 3: 10 of 32 profiles have no city key (7 empty, 3 legacy free
--   text); check 4: only lobby_on_close_trg (AFTER UPDATE OF status).
--   Verified: lobbies.city and matches.city text nullable; both indexes;
--   lobby_set_city_trg and match_set_city_trg enabled (O); city_key
--   examples = İstanbul, TR | Baku, AZ | Girne, KKTC | NULL; RPC EXECUTE
--   authenticated = true, anon = false. Section 6 ran separately: the 7
--   open/full lobbies now have city = 'İstanbul, TR'.
--
-- MUST be applied before deploying any app/web build that calls
--   court_suggestions() or selects `city` (PostgREST returns 404 for an
--   unknown RPC and rejects unknown columns).
--
-- Additive and backward compatible: new nullable columns filled by the
--   server; old builds never send `city` and keep working. Idempotent: safe
--   to re-run (section 6 only touches rows still NULL).
--
-- RLS: nothing to change. lobbies/matches policies are row-scoped and don't
--   list columns. The trigger functions and the RPC are SECURITY DEFINER
--   (they read profiles / lobbies / other people's matches); the RPC returns
--   only the aggregated names described above, never ids or rows.
--
-- Cost: older rows (city NULL) are resolved with a join to profiles per
--   call, so court_suggestions() scans matches/lobbies with NULL city each
--   time. Fine at the current size; a later matches backfill done with the
--   webhooks paused would let the city indexes do all the work.
--
-- ── REQUIRED pre-apply checks ───────────────────────────────────────────────
--   -- 1. nothing named like this exists yet (expect 0 rows each)
--   SELECT table_name, column_name FROM information_schema.columns
--    WHERE table_schema = 'public' AND table_name IN ('lobbies', 'matches')
--      AND column_name = 'city';
--   SELECT proname FROM pg_proc
--    WHERE pronamespace = 'public'::regnamespace
--      AND proname IN ('city_key', 'court_suggestions',
--                      'lobby_set_city', 'match_set_city');
--   SELECT tgname FROM pg_trigger
--    WHERE tgname IN ('lobby_set_city_trg', 'match_set_city_trg');
--
--   -- 2. columns this file reads exist (expect 9 rows)
--   SELECT table_name, column_name FROM information_schema.columns
--    WHERE table_schema = 'public'
--      AND (table_name, column_name) IN (('lobbies', 'court'),
--          ('lobbies', 'creator_id'), ('lobbies', 'is_public'),
--          ('lobbies', 'status'), ('matches', 'court'),
--          ('matches', 'lobby_id'), ('matches', 'player1_id'),
--          ('matches', 'player2_id'), ('profiles', 'location'));
--
--   -- 3. coverage: profiles whose location yields no city key (same rule
--   --    as city_key(), inline because the function doesn't exist yet)
--   SELECT count(*) FILTER (WHERE location IS NULL OR location NOT LIKE '%,%'
--            OR trim(substring(location FROM '^(.*),')) = ''
--            OR trim(substring(location FROM ',([^,]*)$')) = '') AS no_city,
--          count(*) AS total
--     FROM public.profiles;
--
--   -- 4. every trigger on lobbies with its events and UPDATE columns.
--   --    Expected today: only lobby_on_close_trg (AFTER UPDATE OF status).
--   --    Any row with fires_on_update = true and update_cols NULL (= any
--   --    column) or containing city -> do NOT run section 6 (see header).
--   SELECT t.tgname,
--          t.tgenabled,
--          (t.tgtype & 16) <> 0 AS fires_on_update,
--          (SELECT array_agg(a.attname ORDER BY a.attnum)
--             FROM pg_attribute a
--            WHERE a.attrelid = t.tgrelid AND a.attnum = ANY (t.tgattr)) AS update_cols,
--          pg_get_triggerdef(t.oid) AS def
--     FROM pg_trigger t
--    WHERE t.tgrelid = 'public.lobbies'::regclass AND NOT t.tgisinternal
--    ORDER BY t.tgname;
--
-- ── Verify (after apply) ─────────────────────────────────────────────────────
--   -- columns (expect 2 rows: text, YES)
--   SELECT table_name, data_type, is_nullable FROM information_schema.columns
--    WHERE table_schema = 'public' AND table_name IN ('lobbies', 'matches')
--      AND column_name = 'city';
--   -- indexes (expect lobbies_city_idx, matches_city_idx)
--   SELECT indexname FROM pg_indexes
--    WHERE schemaname = 'public'
--      AND indexname IN ('lobbies_city_idx', 'matches_city_idx');
--   -- triggers bound and enabled (expect 2 rows, tgenabled = 'O',
--   -- def shows BEFORE INSERT OR UPDATE OF city)
--   SELECT tgrelid::regclass, tgname, tgenabled, pg_get_triggerdef(oid)
--     FROM pg_trigger
--    WHERE tgname IN ('lobby_set_city_trg', 'match_set_city_trg');
--   -- city_key examples (expect İstanbul, TR | Baku, AZ | Girne, KKTC | NULL)
--   SELECT public.city_key('Kadıköy, İstanbul'), public.city_key('Baku, AZ'),
--          public.city_key('Girne, KKTC'), public.city_key('Istanbul');
--   -- grants on the RPC (expect authenticated = true, anon = false)
--   SELECT has_function_privilege('authenticated',
--            'public.court_suggestions(integer)', 'EXECUTE') AS authenticated,
--          has_function_privilege('anon',
--            'public.court_suggestions(integer)', 'EXECUTE') AS anon;
--   -- city counts (matches: with_city = 0 right after apply, grows with
--   -- new rows; lobbies: open/full ones filled only if section 6 ran)
--   SELECT 'lobbies' AS tbl, count(*) FILTER (WHERE city IS NOT NULL) AS with_city,
--          count(*) FILTER (WHERE city IS NULL) AS without_city,
--          count(*) FILTER (WHERE city IS NULL AND status IN ('open', 'full'))
--            AS open_without_city
--     FROM public.lobbies
--   UNION ALL
--   SELECT 'matches', count(*) FILTER (WHERE city IS NOT NULL),
--          count(*) FILTER (WHERE city IS NULL), NULL
--     FROM public.matches;
--   -- RPC as an authenticated user (replace the uuid with a real profile id
--   -- that has a location; expect {"city": "...", "courts": [...]}, with
--   -- courts from old matches too)
--   BEGIN;
--   SELECT set_config('request.jwt.claims',
--     json_build_object('sub', '00000000-0000-0000-0000-000000000000',
--                       'role', 'authenticated')::text, true);
--   SET LOCAL ROLE authenticated;
--   SELECT public.court_suggestions();
--   SELECT public.court_suggestions(5);
--   ROLLBACK;
--   -- and as anon it must be refused (permission denied for function)
--   BEGIN; SET LOCAL ROLE anon; SELECT public.court_suggestions(); ROLLBACK;
--
-- Smoke test idea (in a transaction you ROLLBACK, or with test accounts):
--   As user A (location 'Kadıköy, İstanbul') insert a lobby sending
--   city = 'Baku, AZ' -> stored city = 'İstanbul, TR' (client value
--   ignored); UPDATE that lobby SET city = 'Baku, AZ' -> still
--   'İstanbul, TR'. A request to that lobby from user B (location
--   'Baku, AZ') -> match city = 'İstanbul, TR' (the lobby's, not B's). A plain
--   match request by B -> 'Baku, AZ'. Then for user C in İstanbul: A's
--   public lobby court is suggested, a court only in A's is_public = false
--   lobby is NOT (but A sees it); a court only in one stranger's matches is
--   NOT; after a second stranger (different player1) uses ' moda  kortu '
--   and the first used 'Moda Kortu' twice, ONE entry 'Moda Kortu' is
--   suggested. Two requests (from two different players) to A's
--   is_public = false lobby -> its court is still NOT suggested to C. An
--   old match row with city NULL still counts for its city.
--   'Belirtilmedi' never appears. A user whose location is 'Istanbul' (no
--   comma) gets {"city": null, "courts": []}.
--
-- ── Rollback (order matters) ─────────────────────────────────────────────────
--   Withdraw app builds that call court_suggestions() or select city
--   first, then:
--   1. DROP FUNCTION IF EXISTS public.court_suggestions(integer);
--      (reads the city columns; drop before them so no caller hits a
--      half-removed schema)
--   2. DROP TRIGGER IF EXISTS lobby_set_city_trg ON public.lobbies;
--      DROP TRIGGER IF EXISTS match_set_city_trg ON public.matches;
--      DROP FUNCTION IF EXISTS public.lobby_set_city();
--      DROP FUNCTION IF EXISTS public.match_set_city();
--      (must precede step 3: the trigger functions assign NEW.city, so every
--      lobby/match insert would fail once the column is gone)
--   3. DROP INDEX IF EXISTS public.lobbies_city_idx;
--      DROP INDEX IF EXISTS public.matches_city_idx;
--      ALTER TABLE public.lobbies DROP COLUMN IF EXISTS city;
--      ALTER TABLE public.matches DROP COLUMN IF EXISTS city;
--      (dropping a column fires no UPDATE trigger/webhook)
--   4. DROP FUNCTION IF EXISTS public.city_key(text);
--      (last: the trigger functions and the RPC call it)
--   5. NOTIFY pgrst, 'reload schema';

BEGIN;

-- ── 1. City key from a canonical profiles.location ───────────────────────────
CREATE OR REPLACE FUNCTION public.city_key(loc text) RETURNS text
LANGUAGE sql IMMUTABLE PARALLEL SAFE AS $$
  SELECT CASE
           WHEN h IS NULL OR t IS NULL OR h = '' OR t = '' THEN NULL
           WHEN t = 'KKTC' OR t ~ '^[A-Z]{2}$' THEN h || ', ' || t
           ELSE t || ', TR'
         END
    FROM (SELECT trim(substring(loc FROM '^(.*),'))      AS h,  -- before last comma
                 trim(substring(loc FROM ',([^,]*)$'))   AS t   -- after last comma
         ) s;
$$;

COMMENT ON FUNCTION public.city_key(text) IS
  'City key from profiles.location: "<İlçe>, <İl>" -> "<İl>, TR"; "<city>, <ISO2>" and "<city>, KKTC" unchanged; otherwise NULL';

-- ── 2. Columns + indexes ─────────────────────────────────────────────────────
ALTER TABLE public.lobbies ADD COLUMN IF NOT EXISTS city text;
ALTER TABLE public.matches ADD COLUMN IF NOT EXISTS city text;

COMMENT ON COLUMN public.lobbies.city IS
  'city_key() of the creator''s location; always set by lobby_set_city_trg (client values ignored)';
COMMENT ON COLUMN public.matches.city IS
  'lobby''s city for lobby requests, else city_key() of player1''s location; always set by match_set_city_trg (client values ignored)';

CREATE INDEX IF NOT EXISTS lobbies_city_idx ON public.lobbies (city);
CREATE INDEX IF NOT EXISTS matches_city_idx ON public.matches (city);

-- ── 3. Lobbies: city always from the creator ─────────────────────────────────
CREATE OR REPLACE FUNCTION public.lobby_set_city() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  NEW.city := (SELECT public.city_key(p.location)
                 FROM public.profiles p WHERE p.id = NEW.creator_id);
  RETURN NEW;
END $$;

DROP TRIGGER IF EXISTS lobby_set_city_trg ON public.lobbies;
CREATE TRIGGER lobby_set_city_trg
  BEFORE INSERT OR UPDATE OF city ON public.lobbies
  FOR EACH ROW EXECUTE FUNCTION public.lobby_set_city();

-- ── 4. Matches: city always from the lobby, else player1 ─────────────────────
CREATE OR REPLACE FUNCTION public.match_set_city() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  lobby_city text;
BEGIN
  IF NEW.lobby_id IS NOT NULL THEN
    SELECT COALESCE(l.city, public.city_key(p.location)) INTO lobby_city
      FROM public.lobbies l
      LEFT JOIN public.profiles p ON p.id = l.creator_id
     WHERE l.id = NEW.lobby_id;
  END IF;
  NEW.city := COALESCE(lobby_city,
                       (SELECT public.city_key(p.location)
                          FROM public.profiles p WHERE p.id = NEW.player1_id));
  RETURN NEW;
END $$;

DROP TRIGGER IF EXISTS match_set_city_trg ON public.matches;
CREATE TRIGGER match_set_city_trg
  BEFORE INSERT OR UPDATE OF city ON public.matches
  FOR EACH ROW EXECUTE FUNCTION public.match_set_city();

-- ── 5. Suggestions for the caller's city ─────────────────────────────────────
-- Rows with a NULL city (created before this migration) get it on the fly
-- with the same rule as the triggers.
CREATE OR REPLACE FUNCTION public.court_suggestions(p_limit integer DEFAULT 30)
RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public AS $$
DECLARE
  me      uuid := auth.uid();
  my_city text;
  lim     integer := greatest(1, least(coalesce(p_limit, 30), 100));
  courts  jsonb;
BEGIN
  SELECT public.city_key(p.location) INTO my_city
    FROM public.profiles p WHERE p.id = me;
  IF me IS NULL OR my_city IS NULL THEN
    RETURN jsonb_build_object('city', NULL, 'courts', '[]'::jsonb);
  END IF;

  WITH lob AS (
    -- every lobby with its effective city
    SELECT l.id, l.court, l.creator_id, l.is_public,
           COALESCE(l.city, public.city_key(cp.location)) AS city
      FROM public.lobbies l
      LEFT JOIN public.profiles cp ON cp.id = l.creator_id
  ), src AS (
    -- (a) lobbies: public or mine, any status
    SELECT btrim(regexp_replace(lob.court, '\s+', ' ', 'g')) AS name,
           'lobby'::text AS kind, lob.creator_id AS player
      FROM lob
     WHERE lob.city = my_city
       AND (lob.is_public = true OR lob.creator_id = me)
    UNION ALL
    -- (b) my matches (lobby requests included) / (c) other players' plain
    -- matches; other people's lobby requests are skipped (court comes from (a))
    SELECT btrim(regexp_replace(mm.court, '\s+', ' ', 'g')),
           CASE WHEN me IN (mm.player1_id, mm.player2_id) THEN 'mine' ELSE 'other' END,
           mm.player1_id
      FROM (SELECT m.court, m.player1_id, m.player2_id, m.lobby_id,
                   COALESCE(m.city, lob.city, public.city_key(pp.location)) AS city
              FROM public.matches m
              LEFT JOIN lob ON lob.id = m.lobby_id
              LEFT JOIN public.profiles pp ON pp.id = m.player1_id) mm
     WHERE mm.city = my_city
       AND (me IN (mm.player1_id, mm.player2_id) OR mm.lobby_id IS NULL)
  ), keyed AS (
    SELECT name, kind, player,
           lower(translate(name, 'İIıŞşĞğÜüÖöÇç', 'iiissgguuoocc')) AS k
      FROM src
     WHERE name IS NOT NULL AND name <> ''
  ), grp AS (
    SELECT k, count(DISTINCT player) FILTER (WHERE kind = 'other') AS other_players
      FROM keyed
     WHERE k <> 'belirtilmedi'
     GROUP BY k
  ), counted AS (
    -- other players' rows count only once the name passed the >= 2 rule
    SELECT c.k, c.name
      FROM keyed c JOIN grp g ON g.k = c.k
     WHERE c.kind <> 'other' OR g.other_players >= 2
  ), spellings AS (
    SELECT k, name, count(*) AS n FROM counted GROUP BY k, name
  ), ranked AS (
    SELECT (array_agg(name ORDER BY n DESC, name))[1] AS display,
           sum(n) AS total
      FROM spellings
     GROUP BY k
     ORDER BY total DESC, display
     LIMIT lim
  )
  SELECT coalesce(jsonb_agg(display ORDER BY total DESC, display), '[]'::jsonb)
    INTO courts
    FROM ranked;

  RETURN jsonb_build_object('city', my_city, 'courts', courts);
END $$;

REVOKE EXECUTE ON FUNCTION public.court_suggestions(integer) FROM public, anon;
GRANT EXECUTE ON FUNCTION public.court_suggestions(integer) TO authenticated;

COMMIT;

NOTIFY pgrst, 'reload schema';

-- ── 6. Backfill open/full lobbies (opt-in, own transaction) ──────────────────
-- COMMENTED OUT on purpose. Normal path: once pre-apply check 4 shows no
-- trigger on lobbies that fires on a plain UPDATE or an UPDATE OF city
-- (other than lobby_set_city_trg), uncomment and run these lines on their
-- own. Skipped -> lobbies open at apply time stay out of the Açık Maçlar
-- my-city view until they expire (see header).
-- lobby_set_city_trg (UPDATE OF city) re-derives the same value on write.
-- Matches are never backfilled (n8n webhooks).
--
-- BEGIN;
--
-- UPDATE public.lobbies l
--    SET city = public.city_key(p.location)
--   FROM public.profiles p
--  WHERE p.id = l.creator_id
--    AND l.status IN ('open', 'full')
--    AND l.city IS NULL;
--
-- COMMIT;
