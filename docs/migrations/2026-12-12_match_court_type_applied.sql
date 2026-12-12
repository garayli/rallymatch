-- Court type on a match: outdoor / indoor / either ("Maç Başlat" redesign).
-- Run once in the Supabase SQL editor. Idempotent. **Applied 2026-12-13** in the
-- production SQL editor (user-approved); verified: text, nullable, no default,
-- CHECK constraint present, existing rows NULL.
--
-- Why: the "Maç Başlat" screen now asks for the court type (Açık / Kapalı /
-- Fark etmez) separately from the court. It is stored on the match so both
-- players see it in the match detail sheet and the schedule cards.
--
-- Values: 'outdoor' | 'indoor' | 'any' (= Fark etmez). NULL = not asked: rows
-- written before this column, lobby join requests, older app builds. Nullable
-- with no default, so every existing insert keeps working unchanged.
--
-- The app sends court_type because `kMatchCourtTypeColumn` in
-- lib/services/data_service.dart is true (flipped right after applying).
--
-- RLS / triggers: nothing to change. The matches policies are row-scoped
-- (player1/player2) and don't list columns. lobby_guard_match_trg (BEFORE
-- INSERT OR UPDATE OF status) and lobby_recount_match_trg (AFTER INSERT OR
-- UPDATE OF status, lobby_id OR DELETE) don't read court_type, and an
-- UPDATE of only court_type doesn't fire them. The n8n webhooks on matches
-- INSERT/UPDATE get one more (nullable) field in the row payload; existing
-- fields are unchanged, so they keep working.
--
-- Rollback:
--   ALTER TABLE public.matches DROP COLUMN IF EXISTS court_type;
--   NOTIFY pgrst, 'reload schema';
-- (Set kMatchCourtTypeColumn back to false first, or requests with a court
-- type will fail.)

ALTER TABLE public.matches
  ADD COLUMN IF NOT EXISTS court_type text
  CHECK (court_type IN ('outdoor', 'indoor', 'any'));

COMMENT ON COLUMN public.matches.court_type IS
  'outdoor | indoor | any (no preference); NULL = not asked (older rows, lobby joins)';

NOTIFY pgrst, 'reload schema';
