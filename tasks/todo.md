# RallyMatch — Full Test Pass & Store-Readiness Plan

Status snapshot that shaped this plan (2026-09-13):
- `DataService` already writes real Supabase data for: notifications, `markAllRead`, `confirmResult`/`disputeResult`, match requests insert (per bugs.md 2026-05-09), and match result logging (per bugs.md 2026-05-15).
- `DataService.getPlayers()`, `getConversations()`, `getUpcomingSessions()` still return static `MockData` — this is *why* a second real login sees the first user's identity/lists (per your n8n testing issue).
- Android release build still uses the **debug signing config** and the **template applicationId** (`io.supabase.rallly.rallly`) — not store-submittable as-is.
- n8n workflow `result-confirmation-workflow.json` depends on real `matches` rows with `result_status='pending_confirmation'`, which only exist once two real accounts play out a full request → log result → confirm flow.

---

## Phase 0 — Device & environment (done)
- [x] Finish adb pairing on S25 Ultra: accept the "Allow USB debugging" popup, confirm `adb devices` shows `device` (not `unauthorized`)
- [x] `flutter run` on the physical device once authorized; confirm app launches and hot reload works

## Phase 1 — Close the mock/real gap (blocks real multi-user testing)

Investigation findings (2026-09-13):
- Confirmed via `mcp__supabase__list_tables`: `profiles` has all `Player.fromJson` columns except `match_score` (no such column — it's a client-only compatibility %). RLS: `profiles` SELECT is `qual: true` (public), so reading other users' profiles works.
- `matches` RLS: "Match participants can view" (`player1_id OR player2_id`) already covers both sides; a narrower duplicate "view own matches" (`player1_id` only) is redundant but harmless (permissive OR). Not touching RLS in this phase — flagged for Phase 5.
- `messages` RLS: SELECT allowed for `sender_id OR receiver_id` match — fine once `receiver_id` is actually populated.
- `match_screen.dart`'s `_RequestSheetState._sendRequest()` only calls `dataService.sendMatchRequest(...)` — no separate direct insert exists. Just need to implement the stub for real; no duplicate-logic risk.
- `dataService.currentUserId` is hardcoded to return the `'me'` sentinel always — this is a real bug for the real-data path: `messages_screen.dart` uses it in `Conversation.unreadCount()` and message-authorship checks, which will misbehave once real UUIDs flow through. Fixing this is required infrastructure for this phase, not optional.
- `log_result_screen.dart` already defines `isUuid()` to distinguish real registered opponents (uuid) from mock/guest ones — reusing this (extracted to a shared util) rather than re-inventing it in `data_service.dart`.
- Decisions confirmed with user: (a) `matchScore` computed client-side from NTRP-rating closeness to current user (`100 - |diff|*40`, clamped 0–100), no schema change; (b) `messages_screen.dart`'s `_send()` will be fixed to set `receiver_id` on insert, since `getConversations()` can't reliably group the user's own outgoing messages without it.

Plan-reviewer agent caught 5 issues before implementation (all applied): re-export trick dropped in favor of a plain new import in the test file; `.or('a.eq.x,b.eq.x')` PostgREST syntax used instead of chained `.eq()` (which is AND, not OR — would've silently returned empty results); `warmCache()` wrapped in try/catch so the MainShell loading gate can never hang; `IndexedStack` gate combines `_prefsLoaded && _cacheLoaded`; added `ValueNotifier<int> cacheVersion` (ADR-008) since `IndexedStack` keeps tabs mounted and a bare cache refresh doesn't trigger their rebuild otherwise.

Implemented:
- [x] New `lib/utils/uuid.dart` — extracted `isUuid()`/`_uuidRe` out of `log_result_screen.dart`; `data_service.dart` and `messages_screen.dart` both import it directly; `test/widget_test.dart` import updated to `package:rallly/utils/uuid.dart`
- [x] `data_service.dart`: fixed `currentUserId` → `supabase.auth.currentUser?.id ?? 'me'`
- [x] `data_service.dart`: added `warmCache()` + `cacheVersion` (`ValueNotifier<int>`) to `DataService`; `_refreshPlayers()` / `_refreshConversations()` / `_refreshUpcomingSessions()` implemented in `MockDataService`, run via `Future.wait` from `warmCache()`
- [x] `getPlayers()`: queries `profiles` excluding self; `match_score` computed via NTRP-closeness formula (ADR-009) and injected into each row before `Player.fromJson`
- [x] `getConversations()`: queries `messages` via `.or('sender_id.eq.$uid,receiver_id.eq.$uid')`, groups by counterpart id, batch-fetches counterpart profiles, builds `Conversation` list
- [x] `getUpcomingSessions()`: queries `matches` via `.or('player1_id.eq.$uid,player2_id.eq.$uid')`, no server-side status filter, batch-fetches opponent profiles, falls back to a guest placeholder `Player` when `player2_id` is null
- [x] `sendMatchRequest()`: real insert into `matches` (`status: 'pending'`), then refreshes the upcoming-sessions cache
- [x] `main_shell.dart`: `IndexedStack` gated behind `dataService.warmCache()` in `initState`, combined with the existing `_prefsLoaded` check
- [x] `messages_screen.dart`: `_send()` now sets `receiver_id: widget.conversation.other.id` (guarded by `isUuid`); stale "Mock mode" comment replaced
- [x] `match_screen.dart`, `messages_screen.dart`, `games_screen.dart`, `profile_screen.dart`, `schedule_screen.dart`: wrapped in `ValueListenableBuilder<int>` on `dataService.cacheVersion` so live cache refreshes actually rebuild these `IndexedStack`-resident screens
- [x] Deleted now-fully-unused `lib/services/mock_data.dart` (its only remaining consumer was `data_service.dart`, just removed); updated `README.md`'s stale "Replacing mock data" section accordingly
- [x] Added ADR-008 (cache-warm-once pattern) and ADR-009 (match-score formula) to `docs/project_notes/decisions.md`
- [x] `flutter analyze` clean (20 pre-existing info/warning-level lints unrelated to this change; zero errors)
- [x] `flutter test`: 9 passed / 5 failed — all 5 failures are the pre-existing English-string-vs-Turkish-UI mismatch (`skillLabel` x3, "You won this match!", "Submit Result"), confirmed unrelated to Phase 1
- [x] Code review pass (code-reviewer agent) — found 1 real bug (fixed: `_playerFromRow` fed a possibly-null `ntrp_rating` straight into `Player.fromJson`'s non-nullable cast — now injects the null-safe value back into the row) and 1 cleanup (fixed: `cacheVersion` was bumped up to 3x per `warmCache()` call — now bumped once, in a `finally`, plus once explicitly in `sendMatchRequest()`)
- [x] Fixed 2 real regressions surfaced by the first test run (not caught by review, caught by actually running tests): `log_result_screen.dart`'s `initState` crashed on `dataService.getPlayers().first` when the cache is legitimately empty (pre-`warmCache()`, or zero registered players) — now null-safe; updated one widget test whose premise (a permanent non-empty mock player list) no longer holds now that there's no static fallback
- [ ] Manual smoke test on the S25 Ultra — **unblocked 2026-10-31** (kortagel.com verified on Resend, Custom SMTP back on; a new-email signup worked end to end). Was blocked: login/signup fails for every email except `leyla.garayli@gmail.com`. Root cause (found via `mcp__supabase__query_logs`, not visible in the Flutter app itself): Resend email provider is on the free/testing tier and rejects sending to any other recipient (550 error) until a domain is verified at resend.com/domains. This blocks Phase 2 entirely (needs two distinct real accounts). See `docs/project_notes/bugs.md` "OTP emails only deliver to the project owner's own address". Added a `debugPrint('OTP SEND AUTH ERROR: ...')` in `auth_screen.dart`'s `AuthException` catch branch so this class of failure surfaces in Flutter logs directly next time, instead of requiring a trip to Supabase's server-side auth logs.
- [x] Domain verified on Resend and Supabase's SMTP sender set to `noreply@kortagel.com` (2026-10-31). Still to do: retry the smoke test (login as `leyla.garayli@gmail.com`, confirm Match tab shows the other real profile with a live compatibility %, send a request, confirm it appears in Schedule/Profile without an app restart)

## Phase 2 — Two-real-account n8n test (the thing that failed last time)
- [x] Create two real Supabase auth accounts (distinct emails) with `profiles` rows — 3 exist: Leyla G. (leyla.garayli@gmail.com), Test User Uma (uma.matsui@gmail.com), Test User Leila (leila.rhcp21@gmail.com)
- [x] Log in as User A on one device/session, User B on another — phone (S25 Ultra) as Leyla G., Chrome web session as Test User Uma. Blocked for a while on Resend's free-tier restriction (only sends to the account owner's own address) — unblocked by disabling Custom SMTP to fall back to Supabase's built-in mailer, which has a strict rate limit but isn't restricted by recipient. Also found the default "Magic Link"/"Confirm signup" email templates only show a clickable link, not the {{ .Token }} code the app's OTP-entry screen expects — added {{ .Token }} to both templates in the dashboard.
- [ ] Confirm Match screen now shows *different* discovery lists per account (validates Phase 1 fix)
- [ ] A sends match request → B receives it as a request, not as their own profile
- [ ] Log a match result → `matches.result_status = 'pending_confirmation'`
- [ ] Confirm n8n webhook fires (check n8n execution log) and honors `RESULT_CONFIRM_WAIT_HOURS`
- [ ] B confirms result via in-app notification action → verify `confirmResult()` updates `result_status='confirmed'` and notification `is_read=true`
- [ ] Repeat with a dispute path (`disputeResult()`)
- [ ] Confirm `RESULT_WEBHOOK_SECRET` mismatch is actually rejected (negative test)

### 2026-09-27 — Two-account test found critical bugs (see `bugs.md`)
Setup: phone = leyla.garayli@gmail.com, Chrome = leila.rhcp@gmail.com.
- Match requests reached neither side (no notification).
- Messages "disappeared" for the sender and never arrived live on the other side.

Fixed:
- [x] The "Maç İste" buttons in PlayerProfile, Conversation and Map were fake (snackbar only). All four entry points now use the real sheet: `lib/widgets/match_request_sheet.dart` → `showMatchRequestSheet()`.
- [x] Notifications were never loaded after login. `warmCache()` now loads them too.
- [x] No live refresh anywhere. Added `DataService.refreshLive()`: MainShell polls it every 10s in the foreground and an open chat every 4s. `cacheVersion` is bumped only when the data actually changed.
- [x] `NotificationsScreen` reloads silently on every `cacheVersion` change.
- [x] Kabul/Reddet was local-only. It now goes through `respondToMatchRequest()`, which updates `matches.status` and rewrites the notification.
- [x] Added `DataService.sendMessage()`. Insert errors are no longer swallowed: the bubble shows `error_outline`, and tapping it retries.
- [x] `ConversationScreen` reads its thread from the cache, so a sent message no longer "disappears" on leave/reopen.
- [x] Conversation fetches carry a sequence number, so an old poll can't overwrite newer data. The inbox is sorted by latest message.
- [x] `flutter analyze` on the changed files: 0 issues. `flutter test`: 12 pass / 5 fail. The 5 failures are the known English-string tests, unrelated to this change.

Verified in the Supabase Dashboard SQL Editor on 2026-09-27 (no migration needed):
- [x] The notifications INSERT policy is live: "Requester can notify opponent of match request", `with_check` `type = 'matchRequest'::notif_type AND action_id …`.
- [x] `matches` UPDATE policy "Match participants can update": `auth.uid() = player1_id OR auth.uid() = player2_id`. Kabul/Reddet can update the match.
- [x] `notifications.type` is the `notif_type` enum. It includes `matchConfirmed` and `matchDeclined`, and "Users can update own notifications" (`auth.uid() = user_id`) exists, so the notification rewrite after Kabul/Reddet works.
- [ ] Two-device retest: A sends from the Match tab, profile and chat → a notification reaches B within ≤10s. Messages flow both ways within ~4s while the chat is open, and each side's inbox shows the thread.

Known follow-ups (not fixed in this pass):
- [x] The requester isn't notified when a request is accepted or declined; they only see the status change in Schedule. The notifications insert policy only allows `matchRequest`. **Fixed 2026-10-31**: `docs/migrations/2026-10-31_notify_requester.sql` (player2 of the match may insert matchConfirmed/matchDeclined for player1).
- [x] `resultPending` notifications come back with their buttons after confirm/dispute. **Fixed 2026-12-12** (`fix/four-test-plan-bugs`): confirm/dispute rewrite the notification to `resultConfirmed` / `resultDisputed` (both already in the `notif_type` enum). Checked live: the push trigger is AFTER INSERT only and the n8n triggers are on `matches`, so the rewrite neither re-pushes nor touches n8n.
- [x] `markConversationRead` only tracks read state locally, in memory. New messages in a thread that was already opened don't show as unread, and `messages.is_read` is never written. **Done 2026-10-31**: `markConversationRead` writes `messages.is_read`; unread is computed from it; Messages tab badge from `unreadMessagesNotifier`.
- [ ] Replace polling with Supabase Realtime. Checked 2026-09-27: `profiles`, `matches`, `messages` and `reviews` are already in the `supabase_realtime` publication; `notifications` is **not**. Adding it: `alter publication supabase_realtime add table notifications;`. Don't run it before the decision to switch to Realtime.
- [x] `messages` already has a "Receiver can mark as read" UPDATE policy (`auth.uid() = receiver_id`), so writing `is_read` needs no migration, only app code. **Done 2026-10-31**: `markConversationRead` writes `messages.is_read`; unread is computed from it; Messages tab badge from `unreadMessagesNotifier`.

## Phase 3 — Full manual QA pass (all 21 screens)
Use two real accounts from Phase 2 throughout, not mock/'me'.
- [ ] Landing → Auth (email OTP) → OTP entry → Signup (4-step, new user only) → Home
- [ ] MainShell tab persistence: switch tabs, confirm scroll/filter state survives (IndexedStack)
- [ ] Onboarding overlay: fresh install shows it once per tab, `onboarding_seen` persists across restart
- [ ] Match tab: filters, player cards, "İste" request flow, open lobby cards, compatibility %
- [ ] PlayerProfile: viewing another real user's profile (not self)
- [ ] Schedule: upcoming sessions reflect real confirmed/pending matches
- [ ] Messages: inbox + conversation screen with a real second account, unread counts, mark-read
- [ ] Notifications: badge count (`unreadNotifier`) updates live across tabs, mark all read, action buttons (matchRequest/resultConfirmed)
- [ ] Games / CreateGame / DoublesOrganise / OpenLobby: creation + join flow with two accounts
- [ ] Map: OpenStreetMap tiles load, location permission prompt behaves correctly
- [ ] LogResult / ResultCard: registered opponent path AND guest/unregistered opponent path (phone-based, ADR-006)
- [ ] Reputation / Achievements: values reflect real match history, not hardcoded mock numbers
- [ ] NotificationPreferences: toggle persists across navigation and app restart (regression check per bugs.md)
- [ ] Dark mode: spot-check every screen above in both `RallyTheme.light` and `.dark`
- [ ] Rotate/resize: at least one tablet or split-screen check if Play Store listing will claim tablet support

## Phase 4 — Regression sweep against known bug log entries
Re-verify these don't regress (see `docs/project_notes/bugs.md`):
- [ ] Player name/avatar tap → profile, everywhere
- [ ] Bottom sheet buttons not hidden by system nav bar (test specifically on a Samsung device — matches the original A56 bug)
- [ ] No duplicate "Send Request" allowed per player
- [ ] Achievements grid — no text overflow
- [ ] "Mark all read" updates every badge instance app-wide

## Phase 5 — Store readiness (Android first)
- [x] Replaced `applicationId` in `android/app/build.gradle.kts`: `io.supabase.rallly.rallly` → `com.rallymatch.app` (chosen 2026-09-13; permanent once uploaded to Play Store). Left `namespace` unchanged (still `io.supabase.rallly.rallly`) — it only affects internal R-class generation, not the Play Store identity, and changing it would require moving `MainActivity.kt`'s package/directory for zero user-facing benefit.
- [x] Generated a real upload keystore (`android/app/upload-keystore.jks`, RSA 2048, 10000-day validity) and wired `signingConfigs.release` in `build.gradle.kts` to load credentials from `android/key.properties` (both already covered by `.gitignore` — confirmed via `git status`, neither is tracked). Falls back to the debug key only when `key.properties` is absent, so a fresh checkout without it still builds. Verified with `apksigner verify --print-certs`: the built release APK's signer DN matches the new keystore, not the debug cert.
  - **CRITICAL — user must back up `android/app/upload-keystore.jks` and its password (in `android/key.properties`) somewhere outside this machine/repo** (password manager, encrypted cloud storage). If lost, the app can never be updated on the Play Store under this listing again — Google cannot recover or reset it.
- [x] `flutter build apk --release` succeeds end-to-end (53.2MB, cold build after `flutter clean` ~1015s) — first attempt hit a corrupted/stale build cache (`shared_preferences_android` resource merge failure, `XMLStreamException`/`AAPT: failed to read PNG signature`) likely from earlier abrupt `pkill -9`-killed `flutter run` sessions during device troubleshooting; `flutter clean` resolved it, unrelated to the signing/applicationId change itself
- [ ] Bump `pubspec.yaml` version (`+N`) with every upload
- [ ] App icons: confirm `flutter_launcher_icons` or manual `mipmap` assets are the real RallyMatch icon, not the Flutter default
- [ ] Verify permissions declared in `AndroidManifest.xml` match actual usage (location for Map, camera/gallery for `image_picker`) — remove anything unused, add rationale strings where Android requires them
- [ ] Privacy policy URL (required by Play Console) — needed since app handles user profiles, location, messaging
- [ ] Data safety form in Play Console — must accurately reflect: profiles, messages, location, match history collected
- [ ] `flutter build apk --release` and `flutter build appbundle --release` — install the real release build (not debug) on the S25 Ultra and re-smoke-test Phase 3's golden paths
- [ ] Confirm Supabase RLS policies are production-safe (no overly permissive `true` policies left over from dev) — cross-check against `mcp__supabase__get_advisors`
- [ ] Remove/guard any dev-only affordances (e.g. debug prints, test accounts, seeded mock fallbacks) from the release build
- [x] (done, confirmed 2026-11-22) **FIRST PLAY UPLOAD — add Google's app-signing SHA-1 to the Android API key.** Play re-signs every build it distributes (internal testing included) with its own certificate, and the Android key (restricted 2026-09-21) only allows the debug + upload SHA-1s. Until Play's SHA-1 is added, Firebase calls from Play-installed builds are rejected with 403. Steps + exact `gcloud` command: `docs/project_notes/key_facts.md` → "Firebase / Google Cloud".
- [x] 2026-11-08: ID verification done; `flutter analyze` clean, `flutter test` 60/60, release AAB built and signed with the upload key (`rallly_flutter/build/app/outputs/bundle/release/app-release.aab`, 1.0.0+1)
- [ ] **Play upload checklist (do in this order, don't skip):**
  - [x] App created in Play Console as `com.kortagel.app` (2026-11-08; `com.rallymatch.app` was already taken). Code switched to the new ID; `com.kortagel.app` registered in Firebase (confirmed 2026-11-22)
  - [x] Upload the rebuilt AAB to **Internal testing**
  - [x] (2026-11-22 `6D:37…` was the wrong cert; real Play SHA-1 `E3:54…DA:03` added 2026-12-15) Copy Play's **App signing key certificate** SHA-1 (Play Console → App integrity) → add to the Android API key (`gcloud` command in `key_facts.md`) — else Firebase 403 on Play-installed builds
  - [x] (2026-11-22 `09:AA…` was the wrong cert; real SHA-256 `CE:66…90:45` added + deployed 2026-12-15, live file shows 4) Add Play's SHA-256 to `web/.well-known/assetlinks.json`, then `flutter build web --release && firebase deploy --only hosting`
  - [x] (2026-11-22, user) **Release smoke test on a real phone, installed from the Play testing track** (not sideloaded): sign-in OTP, profile, match request, messages, push notification, Firebase events arriving
  - [ ] Data safety form (data-deletion URL `https://kortagel.com/delete-account/`), privacy policy URL, content rating, target audience, store listings (TR + EN)
  - [x] Closed testing — Alpha track created, email list "Internal" (21 testers) attached; sent for review 2026-11-22
  - [ ] **14-day closed test** (personal account: ≥12 testers opted in continuously for 14 days; the clock starts once the review passes and testers join via the opt-in link). Next build must bump the `+N` in `pubspec.yaml` version. Keep a short "feedback → change" log here — the production-access application asks for it
    - [ ] Review approved → share opt-in link (testers must use the same Gmail as on the list)
    - [ ] Verify support@kortagel.com actually receives mail (used in privacy/delete-account pages and as the Play feedback address)
    - [ ] Tester feedback round 1 → plan, fix, upload to the Alpha track
    - [x] Day 14+: Play Console → Dashboard → Apply for production (applied 2026-12-14; testers: friends, family, colleagues on the "Internal" list; recruiting "neither easy nor difficult"; feedback via WhatsApp and in person; expected installs 0–10K)
    - Closed-test feedback log (feedback → change):
      - Typed text invisible in dark mode → fixed (PR #22)
      - Start screen too wordy, long slogan, hard-to-read fonts, long button label, Terms not tappable → PR #47 (1.0.0 (8)); Terms link in (11)
      - 8-digit code, mail in Junk → 6 digits (PR #41); DMARC is a DNS step (bugs.md 2026-12-06)
      - "I already have an account" sign-in showed the wrong warning → auth error mapping (PR #31)
      - Free-text location, unclear format → il/ilçe dropdown (cc9471c)
      - Kurtköy shown at Beşiktaş on the map → PR #27
      - First name alone keeps "Devam Et" disabled → surname rule explained on the step (PR #24); surname still required
      - Developer's own name shown in the signup name hint → generic example (1d6b776)
      - [ ] Weekday letters "not aesthetic" → no fix on record yet
  - [ ] Before Production: remove hardcoded demo data (profile stats, reputation, landing "2.400+"), fix the fake doubles submit; personal account → 12 testers × 14 days closed test first
  - [ ] **Terms of Service page** (`web/terms/`, TR + EN, contact `support@kortagel.com`; have it legally reviewed) → deploy hosting → add the URL to Play Console → Trader status → "Terms of Service link" (left blank on 2026-11-08; trader status was declared "Yes")
  - [ ] **Report + Block users** (profiles and chat; DB table + filtering) — Play UGC policy; the content-rating questionnaire was answered "No" to block/report on 2026-11-08, so re-run the questionnaire after shipping it
  - [ ] Privacy policy: add a line about the guest opponent's phone number (`opponent_phone`) and Firebase approximate location (IP-derived)
  - [ ] Advertising ID: the merged manifest declares `AD_ID` (Firebase Analytics); declared "Yes / Analytics" in Play, or remove the permission in the next build and answer "No"
  - [ ] Gmail filter so `support@kortagel.com` forwards never go to Spam (first forwarded mail landed in Spam)
- [x] iOS and browser API keys deleted 2026-09-21 (unrestricted, exposed in git history). When iOS or web is set up later, create new keys restricted from day one — see `key_facts.md` → "Firebase / Google Cloud"

## Phase 5b — Internationalization (i18n) before store upload

Investigation findings (2026-10-03):
- No localization infrastructure exists: no `l10n.yaml`, no `flutter_localizations`, no `supportedLocales` / `localizationsDelegates`, no `lib/l10n/`. Only `intl: ^0.19.0` is declared.
- ~75 literal `Text('...')` call sites in `lib/`, plus more strings in `label:` / `hintText:` / `SnackBar` / data layer (not yet counted).
- `DateFormat(...)` is used in ~15 places (schedule, match, profile, messages, notifications, my_results, reputation screens) without an explicit locale; several chain `.toUpperCase()` (Turkish `i/İ` risk).
- Skill labels (`Başlangıç` / `Orta` / `İleri`) appear as raw strings in 8 places — should become an enum-to-label mapping in the UI layer.
- iOS `Info.plist` has `CFBundleDevelopmentRegion` but no `CFBundleLocalizations`.

Decisions / approach:
- Use Flutter's official `gen-l10n` + ARB (no new packages, no Riverpod; consistent with ADR-003).
- Template language = Turkish (`app_tr.arb`, current UI language); second language = English (`app_en.arb`) — **confirm target languages with user**.
- Follow device locale first; in-app language picker (`ValueNotifier<Locale>` + `SharedPreferences`) deferred to a later iteration.
- Never put translated strings in `DataService` / models — return enums/codes, translate in the UI layer. Presentation-only change; no backend/API logic touched (Version 2 constraint).

Implemented (2026-10-03):
- [x] `flutter_localizations` + `generate: true` in `pubspec.yaml`; `intl` bumped `^0.19.0` → `^0.20.2` (required by `flutter_localizations`); `l10n.yaml` (`arb-dir: lib/l10n`, template `app_tr.arb`, `untranslated-messages-file: build/l10n_untranslated.json`)
- [x] `lib/l10n/app_tr.arb` + `app_en.arb` (403 keys each, ICU plurals/placeholders), `lib/l10n/l10n.dart` (`context.l10n`, `context.localeName`), generated code committed
- [x] `main.dart`: delegates, `supportedLocales`, `onGenerateTitle`, `initializeDateFormatting()`, locale resolution (device language → fallback `tr`)
- [x] Skill/sport/day/time/court-theme labels → `lib/l10n/option_labels.dart`. **Stored values stay Turkish** (`'Başlangıç'`, `'Pzt'`, `'Sabah'`, `'Her seviye'`, `'Belirtilmedi'`); only labels are localized. `SkillBadge` localizes its own label.
- [x] Data layer: `StateError('<Turkish>')` → `DataException(DataError.x)`; UI maps via `lib/l10n/data_error_message.dart`
- [x] All screens/widgets migrated (main_shell, landing, auth, signup, match, messages, notifications, notification prefs, profile, edit profile, player profile, map, games, schedule, create game, doubles organise, open lobby, log result, result card, reputation, achievements, my results, match request sheet, onboarding overlay, shared widgets, profile completeness)
- [x] Every `DateFormat` now takes `context.localeName`; hand-built date label in `match_request_sheet.dart` replaced; 12/24h handled per locale in `schedule_screen.dart`
- [x] Android: `androidResources.localeFilters` (tr, en), `res/xml/locales_config.xml`, `android:localeConfig` in the manifest. iOS: `CFBundleLocalizations` + `tr.lproj`/`en.lproj` `InfoPlist.strings` (permission texts)
- [x] Tests: `flutter test` → 32 passed, 0 failed. Fixed the 5 pre-existing English-vs-Turkish failures; added ARB key-parity test, option-label test, and a 360x740 layout test per supported locale (also caught a real overflow in `_CourtHero`, fixed with `maxLines`/ellipsis)
- [x] `flutter analyze`: 0 errors; 13 issues (was 19 before this work — all pre-existing lints)
- [x] ADR-011 in `docs/project_notes/decisions.md`; Localization section in `CLAUDE.md`

Copy fixes made while migrating (the old Turkish copy was wrong/English): notifications filter chips `Sıralama`/`Mesaj` → `Maçlar`/`Diğer` (they filter match vs. other notifications); `MATCH` badge → `EŞLEŞME`; `🎾 N% match` tag → `🎾 %N eşleşme`; `'$n of $m'` in Achievements → `{n} / {m}`; share text was English-only.

Still open:
- [ ] **Notification text is Turkish-only for English users**: title/body are written to the DB by the app (`data_service.dart`) and by n8n, then shown verbatim. Proper fix = store `type` + params and render in the client (needs a `notifications` schema change + n8n update). Also the guest placeholder name `'Misafir Oyuncu'`.
- [ ] **Android build not verified here** (no Android SDK in this environment) — run `flutter build apk --release` on the dev machine to confirm the `localeFilters` / `localeConfig` changes
- [ ] iOS: when the Xcode project is created, add `tr.lproj/en.lproj/InfoPlist.strings` to the Runner target and set Localizations (Turkish, English) in project info
- [ ] Manual pass on a device with the language set to English and to Turkish (real fonts — the layout test uses fallback glyph widths); also check Android 13+ per-app language
- [ ] Store listings per language (title, description, screenshots, release notes) + privacy policy/terms in both languages
- [ ] Optional later: in-app language picker (`ValueNotifier<Locale>` + `SharedPreferences`)

Found while migrating (not i18n, not fixed):
- `MyResultsScreen` crashes with `RangeError` when fewer than 5 players are cached (`my_results_screen.dart:18`, hardcoded mock results index `players[...]`); it is reachable from Profile → Sonuçlarım / Skor Talepleri
- `DoublesOrganiseScreen._submit` only shows a "request sent" SnackBar after a fake delay — nothing is written (reachable via Maç Oluştur → Maç Başlat)
- `ResultCardScreen` always shows the initials/colors `LG` / purple for "you"; Profile stats (18 wins, 4.8★…), Reputation reviews, Achievements and Landing stats (2.400+ players) are hardcoded demo data — review before store submission (Play/App Store reject misleading content)

## Phase 6 — Final sign-off
- [ ] `flutter analyze` clean
- [ ] `flutter test` clean
- [ ] i18n (Phase 5b) complete and verified in every supported language
- [ ] Full Phase 3 QA pass repeated once more on the actual release build artifact
- [ ] Update `docs/project_notes/bugs.md` / `decisions.md` with anything new discovered during this pass

---

## 2026-10-03 — Device-test bug batch (see bugs.md "Device-Test Batch")
- [x] Tümünü gör → GamesScreen; Geçmiş sekmesi + Sonuçlarım real data (RangeError)
- [x] Match cards tappable (shared `showMatchDetailSheet`); incoming vs sent pending labels
- [x] Lobby join writes a request + notifies creator; own lobby blocked
- [x] Avatar initials, back button in Bildirimler, nearby-players tile moved
- [x] Profile persistence: signup no longer swallows save errors, `_ProfileGate` on /home
- [x] Doubles/singles organise screen really sends the request
- [x] Hardcoded stats removed (profile, landing)
- [x] `flutter analyze`: 0 errors; `flutter test`: 44 pass
- [ ] Device retest (two accounts): lobby join → creator gets notification ≤10s; fresh signup → kill app → login lands on Home with the same profile
- [ ] Reputation / Achievements still demo data — decide hide vs wire before store review

## Review (fill in after execution)
_To be completed once phases are executed — summary of what passed, what broke, and what's still open before store submission._

---

## 2026-10-04 — Lobby v2: format, request cap, roster, close, remove, messaging (PLAN — awaiting approval)

### Rules (agreed with user)
- Lobby has a **format**: `singles` (organiser + 1) or `doubles` (organiser + 3). Chosen when creating the lobby.
- **Request cap = 10 *pending* requests per lobby** (accepted/declined ones don't count). 10 pending → accept 1 → 9 pending → exactly 1 more person can ask; the next one is blocked until the organiser answers another.
- **Roster capacity** = accepted players: 1 (singles) / 3 (doubles). When reached the lobby is `full` (cards say so, no new requests) and reopens if the organiser removes someone.
- Organiser can **close** a lobby at any time (stops new requests; pending ones are auto-declined + notified; already accepted players keep their match).
- Organiser sees **who is accepted** (and pending) per lobby, can **message** both pending and accepted people, and can **remove** an accepted person later (match cancelled, spot freed, person notified).

### Card text (joiner side) — proposal
| State | Button | Small line |
|---|---|---|
| can join | Katıl | – |
| I asked, pending | İstek gönderildi | – |
| I'm accepted | Katıldın | – |
| 10 pending (I'm not one of them) | Şimdilik dolu | "Organizatör yanıtlayınca yer açılır" |
| roster full (I'm not in) | Kadro dolu | – |
| organiser closed (I was declined/removed or never asked) | card disappears from the list |
| I was declined / removed | Katıl again only if lobby still open & has room |
Organiser card: format chip + `1/3 kabul · 4 bekleyen` ; tap → management sheet.

### DB (needs migration — Supabase MCP not authorised in this session; SQL file will be written to `docs/migrations/`)
- [x] (SQL written, **user runs it**) `lobbies`: `format` (singles|doubles, default singles), `pending_count`, `accepted_count` (counters so *every* user can read "full" despite `matches` RLS), status check gains `closed` (already has open/full/cancelled)
- [ ] `matches.lobby_id` FK → `lobbies(id)`
- [ ] SECURITY DEFINER trigger on `matches` (insert/update/delete): keeps counters, sets `lobbies.status` open↔full, raises named errors on insert when lobby closed / full / pending ≥ 10 (server-side → no race when two people tap the last slot)
- [ ] On lobby close: pending matches → cancelled
- [ ] RLS: lobbies SELECT for status open+full; notifications INSERT policy extended to `cancellation` (organiser → removed player) and a lobby-closed notice
- [ ] `NOTIFY pgrst, 'reload schema'` + verify with `list_tables`

### App
- [x] `OpenLobbyScreen`: Tekli/Çiftli selector
- [x] `DataService`: `lobbies` moved into the shared cache (`refreshLive`, `cacheVersion`) instead of one-shot load in `match_screen`; `joinLobby` sends `lobby_id` and maps server errors → `DataError.lobbyQueueFull / lobbyFull / lobbyClosed`; new `getLobbyParticipants`, `respondToLobbyRequest(matchId)`, `removeFromLobby`, `closeLobby`
- [x] Pure function `lobbyCardState(lobby, mySessions, uid)` (unit-tested) replaces the inline logic in `_LobbyCardState`
- [x] `LobbyManageSheet` (organiser): pending list (Kabul / Reddet / Mesaj), accepted list (Mesaj / Çıkar), Lobiyi kapat
- [ ] Messaging: "Mesaj" opens the existing 1:1 conversation with that player (works before any message exists); joiner also gets a "Mesaj" entry on their lobby card sheet
- [x] l10n (TR + EN) for all new strings; `flutter gen-l10n`
- [ ] Tests: card-state function, cap/full rules; SQL rules exercised with two real accounts after migration
- [x] ADR-013 + key_facts `lobbies`/`matches` update; supersede the ADR-012 "lobby stays open" consequence

### Open questions
1. Doubles = organiser + 3 accepted (4 players total) — OK?
2. "Close" keeps already-accepted matches and auto-declines pending ones — OK?
3. Migration: authorise Supabase MCP (I apply + verify), or I write the SQL and you run it in the SQL editor?

### Status 2026-10-04
- Done: SQL file, app code, l10n, 7 new unit tests (`test/lobby_state_test.dart`); `flutter analyze` 0 errors, `flutter test` 51 pass.
- Not done: migration not run by me; two-account device test of the whole flow; joiner-side "message organiser" entry point (organiser → player only, replies work both ways).

---

## 2026-10-31 — In-app "Delete account" (Play policy) (PLAN — awaiting approval)

Why: Play requires apps with in-app sign-up to offer in-app deletion **and** a public web link. Web link is live (`kortagel.com/delete-account/`, email-based stopgap); in-app path is missing. Needed before production, not before the first internal-testing upload.

### Decisions needed
1. **Matches the user played**: (A, recommended) delete every `matches` row where the user is player1/player2 — simplest, cleanest privacy; opponent's history loses those games. (B) keep rows and anonymise — needs a tombstone profile or nullable `player1_id`, more schema work. Privacy page says "may be anonymised", so A is allowed by the text.
2. **Immediate deletion** after typed confirmation (recommended) vs a 30-day grace period (needs a job; not worth it for v1).
3. **Migration**: user runs the SQL (as before) vs authorise Supabase MCP so I apply + verify.

### Step 0 — introspect (no changes; user runs in SQL editor, pastes result)
- [ ] List every FK pointing at `auth.users` / `public.profiles` with its ON DELETE action, plus columns of `notifications`, `reviews`, `matches`, `messages`, `lobbies` (the original tables were created outside `docs/migrations/`, so their FKs aren't recorded). Result decides the delete order and whether anything blocks (NO ACTION FKs).

### Backend (`docs/migrations/2026-11-xx_delete_account.sql`, idempotent)
- [ ] `public.delete_my_account()` — `SECURITY DEFINER`, `SET search_path = public`, raises `not_signed_in` when `auth.uid()` is null. One transaction, in order:
  1. Close the user's open lobbies; cancel their pending/upcoming matches and notify the other player (reuse the lobby-v2 close logic so counters stay right).
  2. Delete `notifications` (user_id = me), `messages` (sender or receiver = me), `reviews` (either side), `push_tokens`, then matches per decision 1.
  3. Delete the `lobbies` they created, the `profiles` row, then `auth.users` row (`DELETE FROM auth.users WHERE id = auth.uid()`).
- [ ] `REVOKE ALL … FROM public, anon; GRANT EXECUTE … TO authenticated;` then `NOTIFY pgrst, 'reload schema'` (CLAUDE.md checklist).
- [ ] Verify with a throwaway account: row counts for that uuid are 0 in every table afterwards; other players' lobbies/counters unaffected.

### App (presentation + one DataService method; no change to other flows)
- [ ] `DataService.deleteAccount()` → `rpc('delete_my_account')`; errors map to `DataException` (add `DataError.deleteAccountFailed`), shown via `dataErrorMessage()`.
- [ ] Profile screen: red "Hesabı sil / Delete account" row under Sign out → confirmation dialog explaining what is lost, user must type the confirm word (localised) → loading state → success.
- [ ] On success: `pushService.unregister()` first (needs the session), clear DataService caches, `analytics.setUserId(null)` + `account_deleted` event, `supabase.auth.signOut()` (GoRouter redirect returns to landing).
- [ ] l10n TR + EN (title, warning, confirm word/hint, button, success, error); `flutter gen-l10n`.
- [ ] Tests: widget test for the dialog (button disabled until the word matches); ARB parity test already covers keys; `flutter analyze` 0 errors.

### Docs / store
- [ ] `delete-account/` page: add the in-app route ("Profil → Hesabı sil") and keep the email option for people who no longer have the app; privacy page "Retention" wording matches decision 1.
- [ ] ADR-014 in `decisions.md`; key_facts: function name + what it deletes.
- [ ] Play Console → Data safety: "users can request deletion" = yes, URL `https://kortagel.com/delete-account/`.

### Verification before done
- [ ] Two real devices/accounts: delete account B while A has a pending request + open lobby with B → A sees a sensible state, no crash, counters correct.
- [ ] Re-signup with the same email works (fresh profile, no leftovers).
- [ ] Sign-in with the deleted account's OTP creates a new account, not an error loop.

### Status 2026-10-31 (delete account)
- Done: Step 0 introspection (result in ADR-014), `docs/migrations/2026-10-31_delete_account.sql`, `DataService.deleteAccount()`, `DeleteAccountDialog` + Profile row, l10n TR/EN, `account_deleted` analytics event, widget test (`test/delete_account_dialog_test.dart`), ADR-014, key_facts, web page mentions the in-app path. `flutter analyze` 0 issues, `flutter test` all pass.
- Changed vs plan: no `pushService.unregister()` — the RPC cascades `push_tokens`, and unregister would need the session the RPC just destroyed.
- Not done: **user runs the migration**; two-account device test (verification checklist above); deploy hosting for the updated page; Data safety answer in Play Console.

### Status 2026-10-31 (delete account)
- Done: Step 0 introspection (result in ADR-014), `docs/migrations/2026-10-31_delete_account.sql`, `DataService.deleteAccount()`, `DeleteAccountDialog` + Profile row, l10n TR/EN, `account_deleted` analytics event, widget test (`test/delete_account_dialog_test.dart`), ADR-014, key_facts, web page mentions the in-app path. `flutter analyze` 0 issues, `flutter test` all pass.
- Changed vs plan: no `pushService.unregister()`; the RPC cascades `push_tokens`, and unregister would need the session the RPC just destroyed.
- Not done: **user runs the migration**; two-account device test (checklist above); deploy hosting for the updated page; Data safety answer in Play Console.
- 2026-10-31: migration run; two-device test (phone B deleted, emulator A watching) passed, re-signup OK.

---

## Location picker: il → ilçe dropdowns (2026-11-25)

Approved by user. The location was free text ("Kurtköy" vs "Kurtkoy, Istanbul"), so search missed spelling variants.

- [x] Static data `lib/data/tr_locations.dart`: 81 il → ilçe lists (official names, Turkish letters), no network
- [x] Reusable `LocationPicker` widget (il + searchable ilçe), default il İstanbul
- [x] Writes the existing `profiles.location` text as `"<İlçe>, <İl>"`. No schema change, display/search unchanged
- [x] Signup step 1 + Edit profile use the picker; legacy free-text values preselect if they parse, otherwise empty → must pick
- [x] l10n strings (TR + EN), `flutter gen-l10n`
- [x] Tests: parsing legacy values, required-field gating, picker selection
- [x] No mahalle level (privacy, list length)

Review: Developer (Opus) + Code Reviewer (Opus). Reviewer found dark-mode value text near-invisible (`cp.text` on dark field) → fixed with theme text style; also added mounted checks, `useSafeArea`, and a "pick the district, not the neighbourhood" hint on empty ilçe search. `flutter test` 78/78; analyze only pre-existing-kind `deprecated_member_use` infos (Flutter 3.50). Data: snrylmz/il-ilce-json, 81 il / 973 ilçe verified. Non-metropolitan centres stored as "Merkez, <İl>". Legacy free-text values stay until the user edits the profile.

---

## Map: user position from profile location (2026-11-27)

- [x] "You" marker, my_location button and initial centre now come from `profiles.location` via `userMapCenter()` (`lib/data/tr_district_coords.dart`, GeoNames CC BY 4.0, attribution shown on the map). No marker and a disabled button when the location is unknown.
- [ ] Known gap: player and court pins on the map are still placeholder coordinates around Beşiktaş until profiles carry coordinates, so users outside Istanbul see no pins near them.
- [x] Legacy free-text locations backfilled in production on 2026-11-29. Survey showed 20 distinct values over 25 rows; 10 rows rewritten, canonical/parseable locations went from 4 to 14. Exact statement: `docs/migrations/2026-11-29_backfill_profile_location_applied.sql`; old values kept in `profiles_location_backup_20261129` (drop by 2026-12-31).
- [ ] Known gap, now small: 11 rows still have a location `parseTrLocation()` can't read — 5 empty, 2 "Baku", "cyprus kyrenia", "istanbul" (bare il), "Ata mah Ankara", "Kardelen mah Ankara". Those players get no "you" marker and a map centred on the Istanbul fallback. The two Ankara mahalle values need the player to re-pick; "Baku" and "cyprus kyrenia" are outside Turkey, which `tr_district_coords.dart` doesn't cover at all.
- [ ] `isProfileComplete()` only checks that location is non-empty, yet 5 rows have an empty location — worth finding out how those rows got past the signup wizard.
- [x] Generic rule-engine backfill deleted unrun — the survey showed 25 rows, so an explicit map was the right size. Method written up as ADR-018 in `docs/project_notes/decisions.md`.

**Verified on the Android emulator (2026-11-27):** signed-in profile in Pendik → "Me" marker lands in Pendik (Çamçeşme), map centres there, attribution expands to "© OpenStreetMap contributors / © GeoNames (CC BY 4.0)". `flutter analyze` clean, 84/84 tests pass.

---

## Language setting + locations abroad (2026-12-06)

Request: add an in-app language setting; users abroad must land in the right place on the map (the Cyprus user's stored location is `"cyprus kyrenia"`, which `parseTrLocation()` can't read → no "you" marker, map on the İstanbul fallback; same for 2× `"Baku"`).

### A. Language setting
- [x] `LocaleNotifier` (ValueNotifier<Locale?>, null = follow device) in `main.dart`, persisted in prefs key `app_locale`, loaded before `runApp` like `courtThemeNotifier`
- [x] `MaterialApp.router(locale: …)` driven by it; existing `localeResolutionCallback` stays for the "System" case
- [x] Profile → settings row "Dil / Language" → bottom sheet: Sistem dili · Türkçe · English (same style as the court-theme picker)
- [x] l10n keys TR + EN, `flutter gen-l10n`
- [x] ADR-011 updated ("No in-app language picker yet" → picker exists)

### B. Locations worldwide (user, 2026-12-06: "usable by people of any language, from anywhere in the world, before the store release")
- [x] Picker gets a **Country** field first (default Türkiye). Türkiye → existing il/ilçe fields, unchanged. Any other country → one searchable **City** field.
- [x] City data: GeoNames `cities15000` (CC BY 4.0, already attributed on the map) as a lazily loaded asset, Turkey excluded (il/ilçe covers it). Country names TR + EN from CLDR as a generated Dart map.
- [x] Stored value stays `"<city>, <country key>"` in `profiles.location` (no schema change): abroad = `"<GeoNames name>, <ISO2>"` e.g. `"Baku, AZ"`; KKTC (user's choice) is its own entry with Turkish names, e.g. `"Girne, KKTC"` (Lefkoşa, Girne, Gazimağusa, Güzelyurt, İskele, Lefke). Display localizes only the country part (ADR-011).
- [x] Map: "you" marker + centre from the city's coordinates; parsing/display shared with Turkey's
- [x] Unsupported device languages fall back to **English** (was Turkish) — a German phone should not open in Turkish
- [x] Data fix (**applied 2026-12-06**, 3 rows; old 2026-11-29 backup dropped) (ADR-018, run by the user in the Supabase SQL editor): survey first, then `"cyprus kyrenia"` → `"Girne, KKTC"`, `"Baku"` → `"Baku, AZ"`, backup + rollback. File: `docs/migrations/2026-12-06_backfill_abroad_locations_applied.sql`
- [x] Tests: parsing/coords/display for abroad + KKTC values, picker country switch, locale switch, ARB key parity

Out of scope: real coordinates for other players' pins / courts (still placeholders around Beşiktaş), any geocoding service.

Review: Developer (Opus), Code Reviewer (Opus) → APPROVED with 3 low findings (double-tap/errors on first City load, exact-name-before-asciiname, player search not folding İ/ı) — all fixed. Tester (Sonnet) added 13 edge-case tests. `flutter analyze` clean, `flutter test` 205/205. City asset: 32,718 cities / 243 countries, 1.08 MB (≈467 KB gzipped). Emulator check (Android, 2026-12-06): language switch EN→TR is instant and survives an app restart; Pendik user's marker unchanged; picker Türkiye → KKTC clears the city and disables Kaydet, KKTC lists its 6 cities, "kibris" finds Kıbrıs + KKTC. Found and fixed there: GeoNames stores many big cities under English names ("Munich", "Vienna", "Rome"), so "münchen"/"wien"/"münih" found nothing → search aliases for cities ≥250k (asset now 1.33 MB); header "İL / İLÇE" → "KONUM". Final: analyze clean, 208/208 tests. Nothing was saved to the production profile during the check, so the abroad map marker was verified by tests only.

---

## 12 languages, no "System language" option (2026-12-06, same PR)

User: drop "System language"; the user picks the language. Ship the 10–12 most used languages (e.g. Arabic). Chosen: tr, en, de, ru, ar, es, fr, pt, it, zh (Simplified), ja, hi. First launch: device language if it's one of these, else English; language button on the landing screen; Profile list has only the 12 languages.

- [x] Language sheet: no System entry; current language checked; saved choice in `app_locale` (an old saved "system"/null just keeps device resolution until the user picks)
- [x] Landing screen: language button before sign-up
- [x] ARB files for de, ru, ar, es, fr, pt, it, zh, ja, hi (machine-translated — native-speaker review recommended before store release), `flutter gen-l10n`
- [x] Arabic RTL: audit left/right-only paddings, alignments, icons; Directionality-aware variants
- [x] Country names for all 12 languages (CLDR) in `world_countries.dart`
- [x] Android `locales_config.xml` + `localeFilters`, iOS `CFBundleLocalizations`
- [x] Tests: every locale renders key screens at 360x740 without overflow (existing widget_test loop), ARB parity
- [x] Docs: ADR-011, CLAUDE.md

Review: infra Developer (Opus); 10 ARBs translated by 5 parallel Sonnet agents (492 keys each, placeholders/plurals checked by script); RTL pass + overflow fixes (Sonnet). Code Reviewer (Opus) twice → CHANGES REQUIRED both times, all fixed: section-header/landing flex caps, day labels sliced by character (broken in ar/zh/hi → `dayNarrowLabel`), de/ar "afternoon" meant "noon". Emulator (Android): 12-language sheet without System; Arabic flips correctly; fixed there: wordmark showed "!Korta gel" in RTL, Latin names ellipsized on the wrong side (→ `textDirectionOf`), "Karte" link floated mid-row. Final: analyze clean, 357/357 tests.
Open: native-speaker review of the 10 machine translations before store listings in those languages; iOS `<lang>.lproj/InfoPlist.strings` are English copies and not in an Xcode project yet; non-Latin scripts render in the system fallback font (Plus Jakarta Sans / Instrument Serif are Latin-only).
Final check (user asked for a reviewer pass + emulator recheck): Opus Code Reviewer approved the last layout fixes. Emulator: Arabic/English Match-tab headers correct (map link at the end). The map player card could not be reached (OSM tiles not loading on the emulator, pins are placeholders 20 km away) — covered by review + tests only. Landing screen checked signed-out in a local web build at 360x740 with real fonts: found the main CTA overflowing by 14px in en/de/es (test font had hidden it) → `RallyButton` label wraps to 2 lines; top bar sign-in capped at 140dp so the language button stays the only flex child. Reviewed (Opus, approved), de/es/ar rechecked in the browser. 370/370 tests; new `landing_overflow_test.dart` loads Roboto from the Flutter SDK so widths are closer to real fonts.

---

# Scalable lists: 5000+ players, 2000+ messages (2026-12-12)

Why: the Data API's `max_rows` is **1000** (checked in the dashboard). `_refreshPlayers` and `_refreshConversations` run unbounded selects, so past 1000 rows:
- players: ~80% invisible at 5000, random order (default sort "Mesafe" is a no-op);
- messages: ordered **ascending**, so a user with >1000 messages gets the oldest 1000 and never sees new ones.
Each poll also re-downloads everything (inbox every 10 s, open chat every 4 s) → egress far above Free's 5 GB and close to Pro's 250 GB. Out of scope (separate follow-ups): Realtime, Pro plan, Resend plan, load test, renaming "Mesafe", smarter tie-breaks.

Branch: `feat/scalable-lists` from `main`. Both phases touch `data_service.dart`, so they run one after the other (Developer on Opus: data layer + migrations). Plan Reviewer (Opus): CHANGES REQUIRED → folded in below.

## Phase 0 — Migration (`docs/migrations/2026-12-12_scalable_lists_applied.sql`)
- [x] `list_players(p_min_ntrp real, p_max_ntrp real, p_query text, p_location_codes text[], p_sort text, p_limit int, p_offset int)`
  - `security invoker`, `search_path = public`; `revoke execute … from anon`
  - excludes `auth.uid()` and unfinished profiles (same rule as `isProfileComplete`)
  - my NTRP from my own row (fallback 3.0); returns `match_score = clamp(100 - |diff|*40, 0, 100)` and `total_count` (`count(*) over()`)
  - skill = NTRP range passed from Dart (thresholds stay in `Player.skillLabel` only)
  - search: name/location folded the `foldTr` way — `translate` the uppercase Turkish letters (`İIÇĞÖŞÜ`) **before** `lower()`, then fold `çğıöşü`; match with `strpos` (no LIKE escaping issues). OR `location` ends with `', ' || code` for `p_location_codes`, which Dart computes from localized country names (keeps today's "Azerbaijan" → "Baku, AZ" search)
  - sort `match` (default): `abs(diff), id`; `ntrp`: `ntrp_rating desc, id`; `wins`: `win_rate desc, id`
- [x] `my_conversations(p_limit int default 200)`: one row per counterpart — last message (id, text, sender, created_at, is_read) + my unread count; newest first; `security invoker`, revoke anon
- [x] Indexes: `messages (sender_id, receiver_id, created_at desc)`, `messages (receiver_id, sender_id, created_at desc)`, `notifications (user_id, created_at desc)`
- [x] Confirm the `profiles` and `messages` SELECT policies allow the RPCs' reads
- [x] Apply (dashboard SQL editor, **user approves first**), then `NOTIFY pgrst, 'reload schema'`; check both RPCs against the 25 real profiles
- Applied 2026-12-12 in the production SQL editor ("Success. No rows returned"). Checked as a real user (transaction, read-only): fold_tr OK; page 1 sorted by closest NTRP (4.5→100, 3.5→60), total 19; ntrp sort desc; Orta range [3.0, 4.5) = 4 players; "istanbul" and "İSTANBUL" both 12; "azerbaijan"+AZ → 2 "Baku, AZ"; caller excluded; all 21 profile keys incl. sports/skill_level/available_days/time_prefs; my_conversations newest first; anon → permission denied.

## Phase A — Player list
- [ ] `DataService`: replace `getPlayers()` with `fetchPlayers({skill, query, sort, offset, limit = 20})` → `PlayerPage(players, total)`, plus `getPlayer(id)`. Removing `getPlayers()` makes the compiler list all 7 callers
- [ ] `warmCache` no longer downloads all profiles
- [ ] Match tab: infinite scroll; search debounced 300 ms; paging state **survives `cacheVersion` rebuilds** and resets only on filter/sort/query change; append pages deduped by `id`; an empty page keeps the previous `total` and stops paging; header shows `total`; card animation delay only on the first page
- [ ] Opponent pickers (`log_result_screen`, `doubles_organise_screen`): search field + first page
- [ ] `lobby_link_screen` organiser → `getPlayer(creatorId)`; `map_screen` → first page (it only fills fixed spots); notifications "nearby players" tile → `total`

## Phase B — Messages and notifications
- [x] `Conversation` keeps its shape: add `final int unread` (default 0), `unreadCount(uid)` returns it, `messages` holds only the last message for inbox rows. The `messages: const []` call sites keep compiling
- [x] Thread cache per counterpart: `getThread(otherId)` / `refreshThread(otherId)` = latest 50; older pages by `(created_at, id)` cursor; refresh **merges by id** into what's loaded (older pages don't vanish); bumps `cacheVersion` only on a real change
- [x] `ConversationScreen`: reads `getThread(otherId)`, not the inbox (works for a new thread or one outside the top 200); its 4 s poll calls `refreshThread` only (MainShell's 10 s poll covers the inbox); pending-bubble logic stays
- [x] `markConversationRead` zeroes `unread` in the inbox entry and the thread, then `_countUnreadMessages`
- [x] `refreshLive` (10 s): `my_conversations` + upcoming sessions + lobbies + notifications; `_liveSignature` uses last-message id + unread
- [x] `sendMessage` refreshes the thread + inbox
- [x] Notifications: list `limit(50)`; unread badge from a separate count query (`is_read = false`), not the capped list
- Not in scope (written down): `matches` is also ascending + unbounded; only hurts a user with >1000 matches

## Verification
- [x] `flutter analyze`, `flutter test`; unit tests for the `PlayerPage` / `Conversation` mapping, pagination state (reset on filter, dedupe, stop at `total`, empty page) and thread merge
- [x] Real app (web build 360×740 + emulator) with page size temporarily 5 so 25 profiles span 5 pages; a chat with >50 messages loads older ones; unread badges still correct
- [x] Code Reviewer (Opus) on the final diff before the PR; Tester before any deploy

Review: Plan Reviewer (Opus) → CHANGES REQUIRED, folded into the plan. Migration written by Developer (Opus), applied + verified in production (see Phase 0). Phase A and Phase B by Developer (Opus). Code Reviewer (Opus): CHANGES REQUIRED (2 medium: a gap in a thread after 50+ new messages arrived while the chat was closed; older-loading switched off if the list was scrolled before the first fetch; 3 low: mark-read during build, 200-uuid inFilter URL, user switch mid-fetch) → all fixed → APPROVED. Final: analyze clean, 411/411 tests.
Real app (local web build 360x740, signed in as a real user, page sizes temporarily 5, OTP boxes temporarily 8 because Supabase still sends 8 digits — all reverted): header "19 players" = SQL total; closest NTRP first; scrolling loads pages and stops at the end; "azerbaijan" → the 2 Baku players with ONE request for 10 typed letters (debounce); inbox via my_conversations; chat loads latest 5, scrolling up loads older pages (lte cursor) and the 4 s refresh keeps them.
Open: (1) if a thread's first page doesn't fill the screen nothing can scroll, so older pages never load — only reachable with tiny page sizes (50 bubbles always overflow), seen only with the temporary size 5; (2) unread badge after read/send not exercised live (no unread messages; did not message a real user) — covered by unit tests; (3) reviewer's accepted edge case: full-page replace while a chat is open at its oldest message keeps older-loading off until reopen; (4) out of scope as planned: Realtime, `matches` still unbounded ascending, Pro/Resend plans, load test.

---

# Landing screen cleanup (2026-12-12)

User feedback: too much text, slogan too long, fonts hard to read, Terms not tappable, button labels too long. Decisions (user): no Terms page yet → link only the Privacy Policy; copy as proposed.
- [x] Copy (12 languages): headline "Rakibini bul.", subtitle "Seviyene uygun tenis oyuncularıyla eşleş." (dropped the court-booking claim the app doesn't do), buttons "Başla" / "Giriş yap"; removed the duplicate top-bar "Giriş Yap"
- [x] Readability: headline letterSpacing -2 → -0.5 (46px), subtitle 17px w500 at 0.88 white, consent 13px in textSecondary (6.7:1 on the card)
- [x] Consent line "Devam ederek Gizlilik Politikası'nı okuduğunu kabul edersin." — link is a wrapping TextSpan, whole 48dp line tappable, opens `$appOrigin/privacy`, floating SnackBar if launching fails
- [x] Tests: 6 languages × text scale 1.0/1.3/1.5 at 360dp, tap + failed-launch tests

Review: Developer (Sonnet). Code Reviewer (Opus): CHANGES REQUIRED (WidgetSpan link couldn't wrap at large text, launch errors dropped) → fixed → APPROVED; its two low notes (tap area only on the link text, whole sentence announced as a link) fixed by the orchestrator. Final: analyze clean, 430/430. Real fonts (release web build, 360x740, signed out): tr, en, de, ar (RTL) clean; tapping the link opens kortagel.com (popup, blocked only by the test browser).
Open: a real Terms of Use page (then link both); native review of the non-tr/en strings.

---

# "Maç Başlat" redesign (2026-12-12)

User report: after picking a player the list stays open (long with many players), date/time/court get pushed down; the screen needs a redesign; the court should not be a carousel (dropdown); indoor/outdoor must be clear. Past-time booking is already fixed in 1.0.0 (9) (in review) — test REQ-03/LOB-02.
Decisions (user): indoor/outdoor = a separate choice stored on the match; court = simple dropdown of the existing `courtOptions`; scope = only "Maç Başlat" (`doubles_organise_screen.dart`, singles; doubles path kept consistent). Lobby form and request sheet unchanged.

- [x] Migration `docs/migrations/2026-12-12_match_court_type_applied.sql` (**applied 2026-12-13**, verified; `kMatchCourtTypeColumn = true`): `matches.court_type text null check (court_type in ('outdoor','indoor','any'))`; nullable so old builds and other creators keep working; NOTIFY pgrst. **User approves before applying to production.**
- [ ] Data: `DataService.sendMatchRequest(..., courtType)` writes `court_type` (conditional spread until the column exists); `MatchSession` reads it; the opponent's request notification mentions it if notification text includes the court (Turkish, ADR-011)
- [ ] Screen: sections Rakip → Tarih & Saat → Kort (dropdown) → Kort tipi (Açık / Kapalı / Fark etmez, segmented) → send. Player picker collapses to the chosen card + "Değiştir" (already written) with the Code Review fixes: reset the search on select (doubles partner list stuck on the opponent query), ≥48dp "Değiştir", `@visibleForTesting`, tests not mutating shared lists
- [ ] Show court type where a match's court is shown (match detail sheet; schedule/match cards if they show the court)
- [ ] l10n: new strings in all 12 ARBs (court type label + 3 options)
- [ ] Tests + Code Review + real app at 360dp (tr/de/ar) + PR

---

## 2026-12-13 — Play UGC blockers: Terms acceptance, Block, Report

Play UGC policy (support.google.com/googleplay/android-developer/answer/9876937) says apps with public profiles + 1:1 chat **must** have: terms of use accepted before creating UGC, in-app report of users and content, in-app block of users, and action on reports. Production needs all three PRs; done in this order, one PR each. No Supabase MCP in this session → each PR ships `docs/migrations/2026-12-13_*.sql` (ending with `NOTIFY pgrst, 'reload schema'` + a `SET LOCAL ROLE authenticated` check block like 12-12), which the user runs **before** the build that uses it. Every new table cascades on account deletion (ADR-014). New ADR-019 "UGC moderation: blocks enforced in the DB, reports reviewed by hand". Plan reviewed by Plan Reviewer (Opus): approved with changes, applied below.

### PR 1 — Terms of Use + acceptance
- [x] `web/terms/index.html` (TR + EN, same style as `web/privacy/`): eligibility (must match the Play target age group), prohibited content/behaviour (harassment, hate, sexual content, spam, impersonation, fake results), report/block, we may remove content or suspend accounts, contact support@kortagel.com. **Draft — needs legal review before production.**
- [ ] (SQL written, **user runs it**, then flip `kTermsAcceptedColumn` + tripwire test) Migration: `profiles.terms_accepted_at timestamptz` (nullable). Applied before merge; signup sends the key only once it exists. Profile edit (`updateMyProfile`) never writes it.
- [x] Shared terms-checkbox widget (Terms + Privacy links). Signup last step: required; `_finish()` writes `terms_accepted_at = now()`
- [x] Existing users: `_ProfileGate._check()` → 3 states (`ok` / `needsProfile` / `needsTerms`); `needsTerms` renders the checkbox inline in the gate + sign-out link. No new route. Keeps fail-open on error.
- [x] Profile → "Terms & Privacy" placeholder row opens the real pages; landing consent line links Terms too
- [x] ARB keys in all 12 languages; `flutter gen-l10n`
- [ ] Deploy hosting together with PR 3 (page mentions report/block); user adds the Terms URL in Play Console

### PR 2 — Block
- [x] (Applied 2026-12-13, blocks_verify OK, `kBlocksTable` on) Migration `blocks(blocker_id, blocked_id, created_at, pk(blocker_id, blocked_id))`, both FKs → `profiles(id) on delete cascade`, index on `blocked_id`. RLS: select/delete own; insert `blocker_id = auth.uid() and blocked_id <> auth.uid()`; no update.
- [ ] `my_block_ids() returns setof uuid` (both directions for `auth.uid()`), `stable security definer set search_path = public`, revoke from public/anon, grant to authenticated. **No two-argument helper** (would reveal who blocked whom).
- [ ] Writes: trigger `guard_block()` (security definer, search_path), `BEFORE INSERT OR UPDATE OF` the participant columns, on `messages` (sender_id + receiver_id) and `matches` (player1_id + player2_id, any status — covers match request, lobby join and Log Result, and re-pointing a guest match) raising `'user_blocked'`; status-only updates don't fire it; null ids (guests) never match. Self-check: `docs/migrations/2026-12-13_blocks_verify.sql`.
- [ ] Notifications: `AS RESTRICTIVE` INSERT policy (no block either way between `auth.uid()` and `user_id`). Not a trigger, so `lobby_on_close` and service-role inserts keep working.
- [ ] Reads: `list_players` and `my_conversations` exclude `my_block_ids()`. Profiles stay public; old notifications and lobby rosters unchanged.
- [x] DataService: `blockUser` (insert, then best-effort cancel pending matches between the pair, clear the thread cache, refresh conversations/players, `cacheVersion++`), `unblockUser`, `getBlockedUsers`; `'blocked'` → `DataError.blocked`
- [x] UI: "Block" in player profile header menu and chat app-bar menu (confirm dialog). Blocker's open chat shows "You blocked X · Unblock" instead of the input; blocked side only sees the generic send error. "Blocked users" list (Profile → Privacy, bottom sheet) with Unblock.
- Deferred: hiding lobbies created by blocked users; filtering already-received notifications.

### PR 3 — Report
- [x] (Applied 2026-12-13, reports_verify OK, `kReportsTable` on) Migration `reports(id, reporter_id default auth.uid() → set null on delete, reported_id → set null on delete, message_id → set null, message_text snapshot, lobby_id nullable, reason check in ('harassment','hate','sexual','spam','fake_profile','other'), details ≤500, status default 'open', created_at)`. RLS insert only: `reporter_id = auth.uid()`, `reported_id <> auth.uid()`, `message_id` null or a message the reporter received from `reported_id`. No client select.
- [x] DataService: `reportUser(id, reason, {details, messageId, messageText, lobbyId})` (validation in `reportInsertFields`; insert without `.select()`)
- [x] UI: "Report" next to Block (profile + chat menus), long-press a received message → "Report message", "Report" on the lobby invite screen, the only place lobby notes show (lobby notes are UGC, reports the creator; shown once the organiser profile loaded). Report sheet = reason chips + optional text; after sending, offer "Also block?"
- [x] Moderation process in `key_facts.md`: check `reports` in the Supabase dashboard daily, act within 24h (remove content / delete account), set `status`. Email via DB webhook → n8n optional, not part of the PR.
- [ ] Play: re-run the content-rating questionnaire (Yes to report/block); privacy policy lines for reports/blocks

### Verification (each PR)
- [ ] `flutter analyze`, `flutter test` (widget tests for the terms gate, block menu, report sheet), 360dp real-font check, Arabic RTL
- [ ] Two-account device test: block → hidden from each other's list/inbox, message/request/Log Result refused server-side; report row appears
- [ ] Code Reviewer (Opus) on every PR diff; Tester before deploy

## 2026-12-27 — Full-name length limit (PR #67) and old "lobi" notifications (PR #68)

### Full name ≤ 50 characters
- [x] `kNameMaxLength = 50` + `LengthLimitingTextInputFormatter` in the shared `nameInputFormatters` (`lib/utils/name_input.dart`), so signup and Edit profile both get it
- [x] Widget test in `test/signup_name_test.dart` (105 chars → 50, prefix kept)
- [x] Code Reviewer APPROVED; Tester before deploy: analyze clean, 804 tests pass
- [x] Merged (PR #67, `a42136e`); web deployed and live bundle hash checked
- [ ] Play: in **1.0.0 (13)**, built after (12) is approved and published
- [ ] Optional: DB-side limit (`CHECK (char_length(name) <= 50)` on `profiles.name`) — not done. Survey 2026-12-27: 0 of 32 profiles over 50 (longest 16), so it would apply cleanly
- Note: a saved name over 50 isn't cut on open, but the first edit (even one deletion) truncates it to 50 — the formatter truncates any edit that leaves it over the limit (PR #67's description said deleting works; that was wrong). Harmless today: no such names

### Old "lobi" notifications
- [x] Every old "lobi" text found in git history (trigger "Lobi Kapandı", app "Lobiden Çıkarıldın", join request "… lobine katılmak istiyor")
- [x] Read-only survey in production: 10 join-request rows, 8 of them already accepted (title changed, body kept) → rule widened to all four titles
- [x] Applied with backup (`notifications_lobi_backup_20261227`), verified 0 left (PR #68, `81bde4b`)
- [ ] Re-run the script once (12) is at 100% (builds ≤ (11) still write the old text)
- [ ] Drop the backup table by 2027-01-31
- [ ] Not checked: n8n workflow texts and the Play store listing description

### Review
Both changes are small and done. The only surprise was that answering a request keeps its body, so a fix keyed on the request's type/title would have missed most rows — lesson logged in `bugs.md` (2026-12-27). No ADR: a 50-character input limit and a data clean-up under the existing "no lobi" decision.
