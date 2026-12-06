# Work Log

Track completed work, tickets, and milestones.

## Template

```markdown
## YYYY-MM-DD
**Task:** [Brief description]
**Details:** [What was done]
```

---

## Entries

## 2026-05-09
**Task:** Open Lobby — Supabase insert + Match tab discovery UI
**Details:** `OpenLobbyScreen._submit()` now inserts into `lobbies` (sport, skill_level, date_time, court, notes, is_public, status='open', creator_id). Match screen loads open lobbies on init via `_loadLobbies()` and shows a horizontal `_LobbyCard` scroll section between filter chips and player list. Section is hidden when there are no open lobbies. "Lobi Oluştur" shortcut in section header navigates to `OpenLobbyScreen` and refreshes on return. Lobbies table RLS: anyone can select public+open rows; only creator can insert/update.

## 2026-05-09
**Task:** Fix "Bottom Overflowed by 3.0 pixels" on Match screen lobby cards
**Details:** Replaced `Spacer()` with `SizedBox(height: 8)` in `_LobbyCard`. `Spacer` inside a height-constrained horizontal ListView cross-axis causes overflow when content nearly fills the boundary.

## 2026-05-09
**Task:** Fix match request not writing to Supabase
**Details:** `_RequestSheetState._sendRequest()` now calls `supabase.from('matches').insert(...)`. Actual DB columns are `player1_id`, `player2_id` (nullable), `date_time`, `court`, `status`, `format`. Column name mismatch from original assumption caused inserts to fail. RLS policies added; `player2_id` made nullable (mock IDs are not UUIDs).

## 2026-05-15
**Task:** Log match result against unregistered opponent + Supabase persistence
**Details:** `LogResultScreen` gained a "Kayıtsız Oyuncu" chip at the end of the opponent selector. When selected, phone (required, ≥10 digits) and name (optional) fields appear. `_submit()` is now async and inserts into `matches` with `status='completed'`, `player1_id`, optional `player2_id`, `winner_id`, `sets` (jsonb), `rating_delta`, and conditionally `opponent_name`/`opponent_phone` via Dart spread `if (_guestMode) ...{}`. DB migration added two new text columns to `matches`; RLS insert policy already existed. Added `userId == null` guard before insert. Root cause of original failure: migration was never run.

## 2026-05-15
**Task:** Per-tab onboarding overlay for new users
**Details:** Added a first-time overlay to each of the 5 main tab screens. New file `lib/widgets/onboarding_overlay.dart` contains `TabOnboardingContent` data class, `kTabOnboardingContent` list (icon + title + 3 Turkish bullets per tab), `OnboardingOverlay` StatelessWidget (semi-transparent backdrop + card + `_BulletRow` helpers + "Anladım!" dismiss button, fade-in via `flutter_animate`). `MainShell` gained `initState`, `_loadSeenState()`, and `_dismissOverlay()` using `shared_preferences` to persist seen-state per tab. `IndexedStack` wrapped in `Stack`; overlay only rendered after prefs load (`_prefsLoaded` guard prevents cold-start flash). Bottom nav stays outside `Scaffold.body` — never covered. Added `shared_preferences: ^2.2.0` to pubspec.yaml.

## 2026-12-06
**Task:** 12 UI languages + worldwide locations (PR #37, merged)
**Details:** Language picker (Profile + landing globe button, no "System" entry; device language until chosen, else English) for tr, en, de, fr, es, pt, it, ru, ar, hi, zh, ja; Arabic RTL. Location picker gained Country → City (GeoNames cities15000, KKTC as own entry), stored `"<city>, <ISO2>"` / `"<city>, KKTC"`, map marker works abroad. Reviewed by Opus Code Reviewer in every round; checked on the Android emulator and a 360dp real-font web build.
**Open:** (1) ~~run the abroad-location backfill~~ applied 2026-12-06, 3 rows; old 2026-11-29 backup dropped; (2) native-speaker review of the 10 machine-translated ARBs before store listings in those languages; (3) city search is Latin-script only — "دبي"/"Москва" find nothing (non-Latin GeoNames aliases would fix it; declined for now); (4) iOS `<lang>.lproj/InfoPlist.strings` are English copies (old name "Rallly") and not in an Xcode project; (5) app fonts are Latin-only, non-Latin scripts use the system fallback; (6) map player card in RTL verified by review/tests only (emulator tiles didn't load).

<!-- Add new entries above this line -->