-- Self-check for 2026-12-13_blocks.sql. Run it AFTER the migration, as its
-- own query in the Supabase SQL editor (never together with the migration).
--
-- It changes nothing: it always ends with an exception, so every row it
-- writes is rolled back. Read the error line the editor shows:
--   "OK: all block checks passed (rolled back)"   everything works
--   "FAIL: <what>"                                 tell us the message
--   any other error                                tell us the message
--
-- Setup: pick two test accounts with FINISHED profiles (they must show up in
-- list_players) and no block between them:
--
--   SELECT id, name, location FROM public.profiles
--    WHERE btrim(coalesce(name, '')) NOT IN ('', 'New Player')
--      AND btrim(coalesce(location, '')) <> ''
--    LIMIT 10;
--
-- Paste their ids into a_id / b_id below. A blocks B.
--
-- How it switches users: set_config('role', 'authenticated', true) plus
-- request.jwt.claims, transaction-local, the same thing PostgREST does for
-- an API call. 'Admin' below = the editor's own role (bypasses RLS) with a
-- user's claims, used only to reach the trigger directly.

DO $$
DECLARE
  a_id    uuid := '00000000-0000-0000-0000-000000000000';  -- <A> the blocker
  b_id    uuid := '00000000-0000-0000-0000-000000000000';  -- <B> the blocked
  admin   text := current_user;
  a_name  text;
  b_name  text;
  mid     uuid;   -- pending match B -> A, created before the block
  gid     uuid;   -- guest match by A, player2_id set later
  refused boolean;
  n       bigint;
BEGIN
  -- ── Preconditions (as admin) ──────────────────────────────────────────────
  IF a_id = b_id THEN
    RAISE EXCEPTION 'FAIL: set a_id and b_id to two different profiles.id values';
  END IF;
  SELECT name INTO a_name FROM public.profiles WHERE id = a_id;
  SELECT name INTO b_name FROM public.profiles WHERE id = b_id;
  IF a_name IS NULL OR b_name IS NULL THEN
    RAISE EXCEPTION 'FAIL: a_id or b_id is not a profiles.id';
  END IF;
  IF EXISTS (SELECT 1 FROM public.blocks
              WHERE (blocker_id = a_id AND blocked_id = b_id)
                 OR (blocker_id = b_id AND blocked_id = a_id)) THEN
    RAISE EXCEPTION 'FAIL: pick two users with no block between them';
  END IF;
  SELECT count(*) INTO n FROM pg_policies
   WHERE schemaname = 'public' AND tablename = 'notifications'
     AND policyname = 'No notifications across a block'
     AND permissive = 'RESTRICTIVE' AND cmd = 'INSERT';
  IF n <> 1 THEN RAISE EXCEPTION 'FAIL: restrictive notifications policy missing'; END IF;
  SELECT count(*) INTO n FROM pg_trigger
   WHERE tgname IN ('guard_block_messages_trg', 'guard_block_matches_trg');
  IF n <> 2 THEN RAISE EXCEPTION 'FAIL: guard_block triggers missing'; END IF;

  -- ── Before the block ──────────────────────────────────────────────────────
  -- As A: B is in A's player list.
  PERFORM set_config('role', 'authenticated', true);
  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', a_id, 'role', 'authenticated')::text, true);
  SELECT count(*) INTO n FROM public.list_players(p_query => b_name, p_limit => 100)
   WHERE profile->>'id' = b_id::text;
  IF n <> 1 THEN
    RAISE EXCEPTION 'FAIL: B not in A''s list before the block (is B''s profile finished?)';
  END IF;

  -- As B: a pending match request B -> A.
  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', b_id, 'role', 'authenticated')::text, true);
  INSERT INTO public.matches (player1_id, player2_id, date_time, court, format, status)
    VALUES (b_id, a_id, now() + interval '1 day', 'block test', 'singles', 'pending')
    RETURNING id INTO mid;

  -- As A: control. The existing "Opponent can notify requester of response"
  -- policy lets A (player2) tell B (player1) about that match, so after the
  -- block only the restrictive policy can refuse the same insert.
  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', a_id, 'role', 'authenticated')::text, true);
  BEGIN
    INSERT INTO public.notifications (user_id, type, title, body, action_id)
      VALUES (b_id, 'matchDeclined', 'block test', 'control', mid::text);
  EXCEPTION WHEN insufficient_privilege THEN
    RAISE EXCEPTION 'FAIL: control notification refused before the block (permissive policy differs; the notification check below would prove nothing)';
  END;

  -- ── A blocks B ────────────────────────────────────────────────────────────
  INSERT INTO public.blocks (blocker_id, blocked_id) VALUES (a_id, b_id);

  -- ── As A (the blocker) ────────────────────────────────────────────────────
  IF NOT EXISTS (SELECT 1 FROM public.my_block_ids() AS x(id) WHERE x.id = b_id) THEN
    RAISE EXCEPTION 'FAIL: my_block_ids() for A lacks B';
  END IF;
  SELECT count(*) INTO n FROM public.list_players(p_query => b_name, p_limit => 100)
   WHERE profile->>'id' = b_id::text;
  IF n <> 0 THEN RAISE EXCEPTION 'FAIL: B still in A''s player list'; END IF;
  SELECT count(*) INTO n FROM public.my_conversations() WHERE other_id = b_id;
  IF n <> 0 THEN RAISE EXCEPTION 'FAIL: B still in A''s inbox'; END IF;

  refused := false;
  BEGIN
    INSERT INTO public.notifications (user_id, type, title, body, action_id)
      VALUES (b_id, 'matchDeclined', 'block test', 'after block', mid::text);
  EXCEPTION WHEN insufficient_privilege THEN refused := true;
  END;
  IF NOT refused THEN RAISE EXCEPTION 'FAIL: notification A -> B allowed across the block'; END IF;

  refused := false;
  BEGIN
    INSERT INTO public.messages (sender_id, receiver_id, text)
      VALUES (a_id, b_id, 'block test');
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM <> 'user_blocked' THEN RAISE; END IF;
    refused := true;
  END;
  IF NOT refused THEN RAISE EXCEPTION 'FAIL: message A -> B allowed'; END IF;

  refused := false;
  BEGIN
    INSERT INTO public.matches (player1_id, player2_id, date_time, court, format, status)
      VALUES (a_id, b_id, now() + interval '1 day', 'block test', 'singles', 'pending');
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM <> 'user_blocked' THEN RAISE; END IF;
    refused := true;
  END;
  IF NOT refused THEN RAISE EXCEPTION 'FAIL: match A -> B allowed'; END IF;

  refused := false;
  BEGIN
    INSERT INTO public.blocks (blocker_id, blocked_id) VALUES (a_id, a_id);
  EXCEPTION WHEN insufficient_privilege OR check_violation THEN refused := true;
  END;
  IF NOT refused THEN RAISE EXCEPTION 'FAIL: self-block allowed'; END IF;

  -- ── As B (the blocked side) ───────────────────────────────────────────────
  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', b_id, 'role', 'authenticated')::text, true);
  SELECT count(*) INTO n FROM public.blocks;
  IF n <> 0 THEN RAISE EXCEPTION 'FAIL: B can read A''s block row'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.my_block_ids() AS x(id) WHERE x.id = a_id) THEN
    RAISE EXCEPTION 'FAIL: my_block_ids() for B lacks A';
  END IF;
  SELECT count(*) INTO n FROM public.list_players(p_query => a_name, p_limit => 100)
   WHERE profile->>'id' = a_id::text;
  IF n <> 0 THEN RAISE EXCEPTION 'FAIL: A still in B''s player list'; END IF;
  DELETE FROM public.blocks WHERE blocker_id = a_id;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 0 THEN RAISE EXCEPTION 'FAIL: B deleted A''s block'; END IF;

  refused := false;
  BEGIN
    INSERT INTO public.messages (sender_id, receiver_id, text)
      VALUES (b_id, a_id, 'block test');
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM <> 'user_blocked' THEN RAISE; END IF;
    refused := true;
  END;
  IF NOT refused THEN RAISE EXCEPTION 'FAIL: message B -> A allowed'; END IF;

  refused := false;
  BEGIN
    INSERT INTO public.matches (player1_id, player2_id, date_time, court, format, status)
      VALUES (b_id, a_id, now() + interval '1 day', 'block test', 'singles', 'pending');
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM <> 'user_blocked' THEN RAISE; END IF;
    refused := true;
  END;
  IF NOT refused THEN RAISE EXCEPTION 'FAIL: match B -> A allowed'; END IF;

  -- ── Updates (admin role with A's claims: RLS out of the way, trigger only) ─
  PERFORM set_config('role', admin, true);
  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', a_id, 'role', 'authenticated')::text, true);

  -- A guest match, then pointing it at the blocked player: refused.
  INSERT INTO public.matches (player1_id, player2_id, date_time, court, format, status)
    VALUES (a_id, NULL, now() + interval '1 day', 'block test', 'singles', 'pending')
    RETURNING id INTO gid;
  refused := false;
  BEGIN
    UPDATE public.matches SET player2_id = b_id WHERE id = gid;
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM <> 'user_blocked' THEN RAISE; END IF;
    refused := true;
  END;
  IF NOT refused THEN RAISE EXCEPTION 'FAIL: UPDATE player2_id to the blocked player allowed'; END IF;

  -- A status-only update between the pair must still work (decline/cancel).
  UPDATE public.matches SET status = 'cancelled' WHERE id = mid;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 1 THEN RAISE EXCEPTION 'FAIL: status-only update of the B -> A match failed'; END IF;

  RAISE EXCEPTION 'OK: all block checks passed (rolled back)';
END $$;
