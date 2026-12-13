-- Reporting users and content (Play UGC policy, ADR-019 / ADR-020).
-- Run once in the Supabase SQL editor. Idempotent: safe to re-run.
--
-- Why: Play requires apps with public profiles and 1:1 messaging to let a
-- user report other users and their content, and to act on those reports.
-- Reports are reviewed by hand in the Supabase dashboard (process in
-- docs/project_notes/key_facts.md -> Moderation (reports)). No automated
-- moderation.
--
-- Adds:
--   * reports   one row per report. Clients can INSERT, nothing else: no
--     SELECT / UPDATE / DELETE policy, so a reporter can't read back their
--     own reports and the reported person never learns about them. The app
--     therefore inserts WITHOUT .select() (no RETURNING row needed).
--     Columns:
--       reporter_id  defaults to auth.uid(); must be auth.uid().
--       reported_id  the player being reported; required, never yourself.
--       message_id   optional: a message the reporter RECEIVED from
--                    reported_id ("Report message" in the chat).
--       message_text snapshot of that message, so the evidence survives the
--                    message being deleted (account deletion deletes it).
--                    Filled in by the reports_snapshot_trg trigger from the
--                    real message; whatever the client sends is replaced, so
--                    a report can't put words in someone's mouth. NULL when
--                    there is no message_id.
--       lobby_id     optional: the lobby whose notes/court were reported
--                    (the reported player is its creator).
--       reason       one of harassment, hate, sexual, spam, fake_profile,
--                    other (kReportReasons in lib/services/data_service.dart).
--       details      optional free text, at most 500 characters.
--       status       open -> actioned / dismissed, set by the moderator in
--                    the dashboard. Clients can't set it (column grants).
--   All profile/message/lobby ids are ON DELETE SET NULL: deleting an
--   account (delete_my_account, ADR-014) never fails on a report, and the
--   report row with its snapshot stays for the moderator.
--
-- App flag: kReportsTable in lib/services/data_service.dart stays false until
-- this has run (every Report entry point is hidden and no reports insert is
-- sent). Flip it right after, together with the tripwire test in
-- test/report_user_test.dart.
--
-- Rollback (set kReportsTable back to false first):
--   DROP TABLE IF EXISTS public.reports;   -- also drops its trigger and policy
--   DROP FUNCTION IF EXISTS public.reports_snapshot_message();
--   NOTIFY pgrst, 'reload schema';

-- ── 1. Table ─────────────────────────────────────────────────────────────────
-- messages.id and lobbies.id are uuid (key_facts.md -> Supabase Table Schemas).
CREATE TABLE IF NOT EXISTS public.reports (
  id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  reporter_id  uuid DEFAULT auth.uid()
               REFERENCES public.profiles(id) ON DELETE SET NULL,
  reported_id  uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  message_id   uuid REFERENCES public.messages(id) ON DELETE SET NULL,
  message_text text CHECK (char_length(message_text) <= 2000),
  lobby_id     uuid REFERENCES public.lobbies(id) ON DELETE SET NULL,
  reason       text NOT NULL CHECK (reason IN
                 ('harassment', 'hate', 'sexual', 'spam', 'fake_profile', 'other')),
  details      text CHECK (char_length(details) <= 500),
  status       text NOT NULL DEFAULT 'open'
               CHECK (status IN ('open', 'actioned', 'dismissed')),
  created_at   timestamptz NOT NULL DEFAULT now()
);
-- The moderator's view: open reports, newest first.
CREATE INDEX IF NOT EXISTS reports_status_created_idx
  ON public.reports (status, created_at DESC);
-- "All reports about X" when deciding whether to act.
CREATE INDEX IF NOT EXISTS reports_reported_id_idx ON public.reports (reported_id);

-- ── 2. Trustworthy message snapshot ──────────────────────────────────────────
-- SECURITY INVOKER on purpose: it reads the message under the reporter's own
-- RLS, and the insert policy below only accepts messages the reporter
-- received anyway. Runs before the policy check, which then sees the copied
-- text.
CREATE OR REPLACE FUNCTION public.reports_snapshot_message() RETURNS trigger
LANGUAGE plpgsql SET search_path = public AS $$
BEGIN
  IF NEW.message_id IS NULL THEN
    NEW.message_text := NULL;
  ELSE
    SELECT left(m.text, 2000) INTO NEW.message_text
      FROM public.messages m
     WHERE m.id = NEW.message_id;
  END IF;
  RETURN NEW;
END $$;

DROP TRIGGER IF EXISTS reports_snapshot_trg ON public.reports;
CREATE TRIGGER reports_snapshot_trg
  BEFORE INSERT ON public.reports
  FOR EACH ROW EXECUTE FUNCTION public.reports_snapshot_message();

-- ── 3. RLS: insert only ──────────────────────────────────────────────────────
ALTER TABLE public.reports ENABLE ROW LEVEL SECURITY;

-- Column-level INSERT grant: clients can't choose id, status or created_at.
-- No SELECT grant, so the insert must not ask for the row back.
REVOKE ALL ON public.reports FROM anon, authenticated;
GRANT INSERT (reporter_id, reported_id, message_id, message_text, lobby_id, reason, details)
  ON public.reports TO authenticated;

DROP POLICY IF EXISTS "Users report others as themselves" ON public.reports;
CREATE POLICY "Users report others as themselves" ON public.reports
  FOR INSERT TO authenticated
  WITH CHECK (
    reporter_id = auth.uid()
    AND reported_id IS NOT NULL
    AND reported_id <> auth.uid()
    AND (
      message_id IS NULL
      OR EXISTS (
        SELECT 1 FROM public.messages m
         WHERE m.id = reports.message_id
           AND m.receiver_id = auth.uid()
           AND m.sender_id = reports.reported_id
      )
    )
  );

NOTIFY pgrst, 'reload schema';

-- ── Verification ─────────────────────────────────────────────────────────────
-- After this has run, open 2026-12-13_reports_verify.sql, paste two test user
-- ids into it and run it as a separate query. It is one self-checking DO
-- block that always rolls back; its result line is "OK: all report checks
-- passed (rolled back)" or "FAIL: <what>". Kept in its own file because it
-- ends with an exception on purpose and must never run with this migration.
