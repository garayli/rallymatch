-- Self-check for 2026-12-13_reports.sql. Run it AFTER the migration, as its
-- own query in the Supabase SQL editor (never together with the migration).
--
-- It changes nothing: it always ends with an exception, so every row it
-- writes is rolled back. Read the error line the editor shows:
--   "OK: all report checks passed (rolled back)"   everything works
--   "FAIL: <what>"                                  tell us the message
--   any other error                                 tell us the message
--
-- Setup: pick two test accounts with no block between them:
--
--   SELECT id, name FROM public.profiles LIMIT 10;
--
-- Paste their ids into a_id / b_id below. A reports B.
--
-- How it switches users: set_config('role', 'authenticated', true) plus
-- request.jwt.claims, transaction-local, the same thing PostgREST does for
-- an API call. 'Admin' below = the editor's own role (bypasses RLS), used to
-- read back what the users can't.

DO $$
DECLARE
  a_id    uuid := '00000000-0000-0000-0000-000000000000';  -- <A> the reporter
  b_id    uuid := '00000000-0000-0000-0000-000000000000';  -- <B> the reported
  admin   text := current_user;
  b_msg   uuid;   -- message B -> A (A may report it)
  a_msg   uuid;   -- message A -> B (A may not report it as B's)
  refused boolean;
  n       bigint;
  snap    text;
  st      text;
BEGIN
  -- ── Preconditions (as admin) ──────────────────────────────────────────────
  IF a_id = b_id THEN
    RAISE EXCEPTION 'FAIL: set a_id and b_id to two different profiles.id values';
  END IF;
  SELECT count(*) INTO n FROM public.profiles WHERE id IN (a_id, b_id);
  IF n <> 2 THEN
    RAISE EXCEPTION 'FAIL: a_id or b_id is not a profiles.id';
  END IF;
  IF to_regclass('public.blocks') IS NOT NULL THEN
    EXECUTE 'SELECT count(*) FROM public.blocks
              WHERE (blocker_id = $1 AND blocked_id = $2)
                 OR (blocker_id = $2 AND blocked_id = $1)'
      INTO n USING a_id, b_id;
    IF n <> 0 THEN
      RAISE EXCEPTION 'FAIL: pick two users with no block between them';
    END IF;
  END IF;
  SELECT count(*) INTO n FROM pg_policies
   WHERE schemaname = 'public' AND tablename = 'reports';
  IF n <> 1 THEN
    RAISE EXCEPTION 'FAIL: reports should have exactly one policy (insert), found %', n;
  END IF;
  SELECT count(*) INTO n FROM pg_trigger WHERE tgname = 'reports_snapshot_trg';
  IF n <> 1 THEN RAISE EXCEPTION 'FAIL: reports_snapshot_trg missing'; END IF;

  -- ── As B: a message B -> A ────────────────────────────────────────────────
  PERFORM set_config('role', 'authenticated', true);
  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', b_id, 'role', 'authenticated')::text, true);
  INSERT INTO public.messages (sender_id, receiver_id, text)
    VALUES (b_id, a_id, 'report test: the real text')
    RETURNING id INTO b_msg;

  -- ── As A ──────────────────────────────────────────────────────────────────
  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', a_id, 'role', 'authenticated')::text, true);
  INSERT INTO public.messages (sender_id, receiver_id, text)
    VALUES (a_id, b_id, 'report test: my own message')
    RETURNING id INTO a_msg;

  -- A plain report of B (reporter_id from the default), no RETURNING.
  INSERT INTO public.reports (reported_id, reason, details)
    VALUES (b_id, 'spam', 'report test');

  -- Reporting a message A received from B, with a forged snapshot.
  INSERT INTO public.reports (reporter_id, reported_id, message_id, message_text, reason)
    VALUES (a_id, b_id, b_msg, 'forged words', 'harassment');

  -- Snapshot text without a message: the trigger must drop it.
  INSERT INTO public.reports (reported_id, message_text, reason)
    VALUES (b_id, 'forged, no message', 'spam');

  -- A can't read reports back (no SELECT grant at all).
  refused := false;
  BEGIN
    SELECT count(*) INTO n FROM public.reports;
  EXCEPTION WHEN insufficient_privilege THEN refused := true;
  END;
  IF NOT refused THEN RAISE EXCEPTION 'FAIL: a user can read reports'; END IF;

  -- Not myself.
  refused := false;
  BEGIN
    INSERT INTO public.reports (reported_id, reason) VALUES (a_id, 'other');
  EXCEPTION WHEN insufficient_privilege THEN refused := true;
  END;
  IF NOT refused THEN RAISE EXCEPTION 'FAIL: self-report allowed'; END IF;

  -- Not as someone else.
  refused := false;
  BEGIN
    INSERT INTO public.reports (reporter_id, reported_id, reason)
      VALUES (b_id, b_id, 'other');  -- only the reporter rule can refuse this
  EXCEPTION WHEN insufficient_privilege THEN refused := true;
  END;
  IF NOT refused THEN RAISE EXCEPTION 'FAIL: report in someone else''s name allowed'; END IF;

  -- Someone must be reported.
  refused := false;
  BEGIN
    INSERT INTO public.reports (reported_id, reason) VALUES (NULL, 'other');
  EXCEPTION WHEN insufficient_privilege THEN refused := true;
  END;
  IF NOT refused THEN RAISE EXCEPTION 'FAIL: report without reported_id allowed'; END IF;

  -- My own message can't be reported as B's.
  refused := false;
  BEGIN
    INSERT INTO public.reports (reported_id, message_id, reason)
      VALUES (b_id, a_msg, 'harassment');
  EXCEPTION WHEN insufficient_privilege THEN refused := true;
  END;
  IF NOT refused THEN RAISE EXCEPTION 'FAIL: reporting a message I sent allowed'; END IF;

  -- The client can't set status (column grant).
  refused := false;
  BEGIN
    INSERT INTO public.reports (reported_id, reason, status)
      VALUES (b_id, 'other', 'dismissed');
  EXCEPTION WHEN insufficient_privilege THEN refused := true;
  END;
  IF NOT refused THEN RAISE EXCEPTION 'FAIL: client can set status'; END IF;

  -- Unknown reason.
  refused := false;
  BEGIN
    INSERT INTO public.reports (reported_id, reason) VALUES (b_id, 'bogus');
  EXCEPTION WHEN check_violation THEN refused := true;
  END;
  IF NOT refused THEN RAISE EXCEPTION 'FAIL: unknown reason allowed'; END IF;

  -- Details over 500 characters.
  refused := false;
  BEGIN
    INSERT INTO public.reports (reported_id, reason, details)
      VALUES (b_id, 'other', repeat('x', 501));
  EXCEPTION WHEN check_violation THEN refused := true;
  END;
  IF NOT refused THEN RAISE EXCEPTION 'FAIL: details over 500 characters allowed'; END IF;

  -- ── As B: can't change or remove the report about them ────────────────────
  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', b_id, 'role', 'authenticated')::text, true);
  refused := false;
  BEGIN
    DELETE FROM public.reports WHERE reported_id = b_id;
  EXCEPTION WHEN insufficient_privilege THEN refused := true;
  END;
  IF NOT refused THEN RAISE EXCEPTION 'FAIL: a user can delete reports'; END IF;
  refused := false;
  BEGIN
    UPDATE public.reports SET status = 'dismissed' WHERE reported_id = b_id;
  EXCEPTION WHEN insufficient_privilege THEN refused := true;
  END;
  IF NOT refused THEN RAISE EXCEPTION 'FAIL: a user can update reports'; END IF;

  -- ── Anon: nothing ─────────────────────────────────────────────────────────
  PERFORM set_config('role', 'anon', true);
  PERFORM set_config('request.jwt.claims',
    json_build_object('role', 'anon')::text, true);
  refused := false;
  BEGIN
    INSERT INTO public.reports (reported_id, reason) VALUES (b_id, 'spam');
  EXCEPTION WHEN insufficient_privilege THEN refused := true;
  END;
  IF NOT refused THEN RAISE EXCEPTION 'FAIL: anon can insert reports'; END IF;

  -- ── Admin: what landed ────────────────────────────────────────────────────
  PERFORM set_config('role', admin, true);
  SELECT count(*) INTO n FROM public.reports
   WHERE reporter_id = a_id AND reported_id = b_id
     AND created_at >= now();  -- now() = this transaction's start
  IF n <> 3 THEN RAISE EXCEPTION 'FAIL: expected 3 new reports by A, found %', n; END IF;
  SELECT message_text, status INTO snap, st FROM public.reports
   WHERE message_id = b_msg AND reporter_id = a_id;
  IF snap IS DISTINCT FROM 'report test: the real text' THEN
    RAISE EXCEPTION 'FAIL: message snapshot is %, not the real message text', snap;
  END IF;
  IF st <> 'open' THEN RAISE EXCEPTION 'FAIL: new report status is %, not open', st; END IF;
  SELECT count(*) INTO n FROM public.reports
   WHERE reporter_id = a_id AND message_id IS NULL AND message_text IS NOT NULL
     AND created_at >= now();
  IF n <> 0 THEN RAISE EXCEPTION 'FAIL: snapshot text without a message'; END IF;

  -- The snapshot survives the message being deleted (account deletion).
  DELETE FROM public.messages WHERE id = b_msg;
  SELECT count(*) INTO n FROM public.reports
   WHERE reporter_id = a_id AND message_id IS NULL
     AND message_text = 'report test: the real text';
  IF n <> 1 THEN RAISE EXCEPTION 'FAIL: snapshot lost when the message was deleted'; END IF;

  RAISE EXCEPTION 'OK: all report checks passed (rolled back)';
END $$;
