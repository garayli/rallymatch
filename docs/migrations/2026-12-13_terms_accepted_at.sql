-- When the user accepted the Terms of Use (Play UGC policy, ADR-019).
-- Run once in the Supabase SQL editor. Idempotent.
--
-- Why: Play requires users to accept the terms of use before they create
-- user-generated content (profile, lobby notes, chat). Signup's last step
-- writes now(); existing users with NULL get a one-time accept step in
-- ProfileGate before Home.
--
-- Nullable, no default: every existing insert/update keeps working, and
-- builds up to 1.0.0+10 never send it. The app only reads/writes the column
-- once `kTermsAcceptedColumn` in lib/services/data_service.dart is true
-- (flip it right after applying this). Flipping it also means updating the
-- tripwire test in test/terms_acceptance_test.dart, which pins it to false.
--
-- RLS: nothing to change. "Users can update own profile" / insert-own are
-- row-scoped and don't list columns. updateMyProfile() never sends it.
--
-- Rollback:
--   ALTER TABLE public.profiles DROP COLUMN IF EXISTS terms_accepted_at;
--   NOTIFY pgrst, 'reload schema';
-- (Set kTermsAcceptedColumn back to false first.)

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS terms_accepted_at timestamptz;

NOTIFY pgrst, 'reload schema';

-- Check (expect one row: timestamptz, YES):
SELECT data_type, is_nullable
FROM information_schema.columns
WHERE table_schema = 'public' AND table_name = 'profiles'
  AND column_name = 'terms_accepted_at';
