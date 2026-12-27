# Architectural Decision Records

Key architectural decisions and their rationale.

## Template

```markdown
## ADR-[Number]: [Decision Title]
**Date:** YYYY-MM-DD
**Status:** Proposed | Accepted | Deprecated | Superseded

### Context
[What situation prompted this decision]

### Decision
[What was decided]

### Consequences
- **Positive:** [Benefits]
- **Negative:** [Drawbacks]
```

---

## Decisions

## ADR-001: Figma MCP — View-only token, no write-back
**Date:** 2026-04-26
**Status:** Accepted

### Context
Figma MCP was connected to enable design-to-code workflow. Attempted to set up write-back (create files, upload assets) but Figma's free Starter plan does not allow API tokens with file-write scopes.

### Decision
Use Figma MCP in read-only mode. Primary tools: `get_design_context`, `get_screenshot`, `get_variable_defs`. Write-back tools (`create_new_file`, `upload_assets`, `generate_diagram`) are unavailable until plan is upgraded.

### Consequences
- **Positive:** Design-to-Flutter workflow works fine — read access is all that's needed for implementation.
- **Negative:** Cannot push generated diagrams or updated designs back to Figma from Claude.

---

## ADR-003: ValueNotifier for cross-screen reactive state (no Riverpod)
**Date:** 2026-04-26
**Status:** Accepted

### Context
`IndexedStack` keeps all tab screens alive but doesn't trigger rebuilds on sibling screens. Hardcoded badge counts (`count: 3`) didn't update when notification state changed elsewhere.

### Decision
Use `ValueNotifier<T>` on the `DataService` singleton for any state that must reactively update across multiple screens (e.g. `unreadNotifier`). Screens wrap with `ValueListenableBuilder`. No Riverpod introduced.

### Consequences
- **Positive:** Zero new dependencies, works with plain StatefulWidgets, updates any listener instantly regardless of widget tree position.
- **Negative:** Manual — each cross-screen reactive value needs its own notifier. Riverpod would handle this more elegantly at scale.

---

## ADR-004: Supabase messages.receiver_id is nullable
**Date:** 2026-04-26
**Status:** Accepted

### Context
The `messages` table FK `receiver_id → profiles.id` blocked all inserts because mock players don't have real Supabase profiles (profiles requires auth.users row).

### Decision
Made `receiver_id` nullable and kept FK as a nullable reference (migration: `make_receiver_id_nullable`). Flutter omits `receiver_id` until real player profiles exist. Authenticated sender's profile was inserted manually.

### Consequences
- **Positive:** Messages can be persisted to Supabase immediately even before full player onboarding.
- **Negative:** `receiver_id` will be null for all messages until real players sign up. Queries filtering by receiver won't work yet.
- **How to apply:** When real player onboarding is built, populate `receiver_id` and it will backfill correctly due to nullable FK.

---

## ADR-002: Secret scripts go in .gitignore
**Date:** 2026-04-26
**Status:** Accepted

### Context
`test_figma.ps1` was committed with a hardcoded Figma personal access token. GitHub's push protection blocked the push.

### Decision
- Local test/secret scripts (`test_figma.ps1`, `export_prototype_components.ps1`) are added to `.gitignore`.
- Secrets must use environment variables (`$env:FIGMA_TOKEN`), never hardcoded strings.
- Revoke and regenerate any token that was committed, even if the push was blocked.

### Consequences
- **Positive:** No secrets leak to remote; GitHub push protection satisfied.
- **Negative:** Test scripts must be re-configured locally after a fresh clone.

---

## ADR-005: matches.player2_id is nullable uuid with no FK enforcement during dev
**Date:** 2026-05-09
**Status:** Accepted

### Context
The `matches` table insert uses `player2_id` for the opponent, but mock player IDs are short strings (`'p1'`, `'p2'`), not UUIDs. A strict FK constraint `player2_id → profiles.id` would reject every insert until all players have real Supabase profiles — the same problem that occurred with `messages.receiver_id` (see ADR-004).

### Decision
`player2_id` is `uuid` but nullable, with a FK to `profiles.id`. For guest/mock opponents, `player2_id` is sent as `null`; opponent identity is stored in `opponent_name` (text) and `opponent_phone` (text) instead. Once real player onboarding is complete, `player2_id` can be populated retroactively by matching on phone number.

### Consequences
- **Positive:** Inserts succeed immediately in dev/testing; guest match results are stored with enough data to link later.
- **Negative:** No referential integrity on opponent until real profiles exist. Queries joining matches → profiles on `player2_id` return null for guest rows.
- **How to apply:** When real onboarding is built, populate `player2_id` by querying `profiles` by phone number at insert time.

---

## ADR-006: Phone number as unregistered opponent identifier
**Date:** 2026-05-15
**Status:** Accepted

### Context
Users need to log match results against opponents who don't use the app. A free-text name alone is not a reliable identifier. Phone number is unique and stable, and when the opponent eventually registers with the same number their historic match results can be retroactively linked.

### Decision
Unregistered opponents are identified by phone number (minimum 10 digits, digits-only). Name is optional. Both are stored in `matches.opponent_phone` and `matches.opponent_name`. `player2_id` is null for these rows. Phone is not yet stored in `profiles`; linking is future work.

### Consequences
- **Positive:** Consistent unique key for future retroactive linking. Simple UX — just enter a number.
- **Negative:** Relies on phone being unique per person (not enforced at DB level). No real-time validation that the number belongs to any real person.
- **How to apply:** Future signup flow should collect phone → store in `profiles.phone` → on match insert, query profiles by phone to auto-populate `player2_id`.

---

## ADR-007: Onboarding overlay — custom implementation over third-party package
**Date:** 2026-05-15
**Status:** Accepted

### Context
New users needed per-tab guidance on what each page does. Options considered: third-party packages (`showcaseview`, `tutorial_coach_mark`), a full-screen intro carousel, and a custom `Stack`-based overlay card.

### Decision
Custom `Stack`-based overlay rendered inside `Scaffold.body`, managed in `MainShell`. No third-party onboarding package introduced. Seen-state stored in `shared_preferences` (already a transitive dep, promoted to direct). Overlay is a semi-transparent backdrop + centered card (icon + title + bullets + dismiss button). `BottomNavigationBar` lives in `Scaffold.bottomNavigationBar` so it is never obscured.

### Consequences
- **Positive:** Zero new UI dependencies; fits existing `flutter_animate` + `StatefulWidget + setState` patterns; fully controllable styling.
- **Negative:** Overlay points at the page as a whole, not at specific UI elements. If per-element coach marks are needed later, a package like `showcaseview` would require adding `GlobalKey`s to target widgets.
- **How to apply:** To reset onboarding in development, clear the `onboarding_seen` SharedPreferences key. To add a new tab, append an entry to `kTabOnboardingContent` in `onboarding_overlay.dart` and increase `List.filled(5, ...)` to the new count.

---

## ADR-008: Cache-warm-once in MainShell instead of async DataService interface
**Date:** 2026-09-13
**Status:** Accepted

### Context
`getPlayers()`, `getConversations()`, and `getUpcomingSessions()` needed to move from static `MockData` to real Supabase queries, which are inherently async. But the abstract `DataService` interface declares them synchronous (`List<T>`, not `Future<List<T>>`), and they're called directly inside `build()` — sometimes multiple times per build — across 10 screen files. Converting all of them to `Future<List<T>>` would mean adding FutureBuilder/initState-load boilerplate to all 10 files.

### Decision
Kept the three getters synchronous. Added `Future<void> warmCache()` to `DataService`, which fetches all three lists once and populates internal cache fields on `MockDataService` (which, despite its name, is the one real Supabase-backed implementation — see the Data Layer section of CLAUDE.md). `MainShell` — the sole entry point into the tabbed app post-login, since all secondary screens are reached via `Navigator.push` from within its tabs — calls `warmCache()` in `initState` and gates building the tab `IndexedStack` behind it (same `_prefsLoaded`-style boolean pattern already used for the onboarding overlay), so every tab's very first build already has real data with zero per-screen signature changes.
Because `IndexedStack` keeps all 4 tabs mounted for the life of the session, a later cache refresh (e.g. after `sendMatchRequest`) doesn't trigger a rebuild on its own. Added `ValueNotifier<int> cacheVersion` to `DataService`, bumped at the end of every internal refresh; `match_screen.dart`, `messages_screen.dart`, `games_screen.dart`, `profile_screen.dart`, and `schedule_screen.dart` wrap their body in `ValueListenableBuilder<int>` on it (mirroring the existing `unreadNotifier` pattern in `MainShell`'s bottom nav, per ADR-003).

### Consequences
- **Positive:** Zero interface-breaking changes to the 10 screen call sites; reuses an established codebase pattern (ADR-003) instead of introducing a new one; `warmCache()` swallows its own errors so the loading gate can never hang indefinitely on a network failure.
- **Negative:** Data is only as fresh as the last `warmCache()`/refresh call — there's no pull-to-refresh or realtime subscription yet. A screen that isn't wrapped in the `cacheVersion` listener (e.g. `doubles_organise_screen.dart`, which only reads `getPlayers()`) won't reflect a mid-session player-list change, but nothing currently mutates that list mid-session so this is a non-issue for now.
- **How to apply:** Any new screen that reads `getPlayers()`/`getConversations()`/`getUpcomingSessions()` and needs to reflect a cache refresh made elsewhere (not just its own initial render) should wrap its body in `ValueListenableBuilder<int>(valueListenable: dataService.cacheVersion, ...)`.

---

## ADR-009: Player.matchScore computed client-side from NTRP-rating closeness
**Date:** 2026-09-13
**Status:** Accepted

### Context
`Player.matchScore` (the compatibility % shown on `PlayerCard`/`MatchScoreBadge`) was a hardcoded per-mock-player value. The `profiles` table has no `match_score` column, and no real compatibility-matching algorithm has been designed yet.

### Decision
Compute it client-side in `MockDataService._playerFromRow()`: `100 - |other.ntrp_rating - me.ntrp_rating| * 40`, clamped to 0–100, injected into the row map before `Player.fromJson()` — no schema change, no `copyWith` added to the `Player` model.

### Consequences
- **Positive:** Real, varying compatibility numbers immediately instead of a placeholder 0; no migration needed.
- **Negative:** This is a stand-in, not a real matching algorithm — it ignores location, availability overlap, playstyle, etc. Whoever designs the real compatibility algorithm later should replace this formula in one place (`_playerFromRow`).
- **How to apply:** Do not read anything into the specific constant (40) or shape of this formula — it was chosen to produce a plausible-looking spread of scores, not from any matchmaking research.

---

## ADR-010: Android applicationId + real upload signing config
**Date:** 2026-09-13
**Status:** Accepted

### Context
The Android release build shipped with the Flutter template placeholder `applicationId` (`io.supabase.rallly.rallly`) and signed release builds with the debug key — both must be fixed before any Play Store upload, and `applicationId` cannot be changed after the first upload.

### Decision
Set `applicationId = "com.rallymatch.app"` in `android/app/build.gradle.kts`. Left `namespace` unchanged (`io.supabase.rallly.rallly`) since it only drives internal R-class generation, not the Play Store listing identity — changing it would require moving `MainActivity.kt`'s package/directory for no user-facing benefit. Generated a real upload keystore (`android/app/upload-keystore.jks`) and wired `signingConfigs.release` to load `keyAlias`/`keyPassword`/`storeFile`/`storePassword` from `android/key.properties` (both gitignored). `signingConfig` falls back to the debug key only when `key.properties` doesn't exist, so a fresh checkout without the keystore still builds (just not release-signed).

### Consequences
- **Positive:** Release builds are now properly signed (verified via `apksigner verify --print-certs` — signer DN matches the new keystore, not the debug cert); `applicationId` is locked in before any store upload.
- **Negative:** The keystore and its password exist only on the machine that generated them (not yet backed up elsewhere as of this writing) — if lost, this Play Store listing can never be updated again. `namespace` and `applicationId` now permanently differ, which is harmless but can look odd to someone unfamiliar with the distinction.
- **How to apply:** Before any release build/store upload, confirm `android/app/upload-keystore.jks` still exists and its password (in `android/key.properties`) is backed up outside this machine. Never regenerate the keystore to "fix" a missing one — a new keystore is a different signing identity and Google Play will reject it as an update to the existing app.

## ADR-011: Internationalization with gen-l10n (ARB), canonical Turkish values in the data layer
**Date:** 2026-10-03
**Status:** Accepted

### Context
All UI strings were hardcoded Turkish literals spread across ~30 files, and `DateFormat` calls had no locale. The app is going to the stores with Turkish and English. Several Turkish strings are not display text at all — they are values written to Supabase and used as logic keys (`profiles.skill_level` = `'Başlangıç'`, `available_days` = `'Pzt'`, `time_prefs` = `'Sabah'`, `lobbies.skill_level` = `'Her seviye'`, `matches.court` = `'Belirtilmedi'`).

### Decision
- Use Flutter's official `gen-l10n`: `lib/l10n/app_tr.arb` is the template, `app_en.arb` the translation, config in `l10n.yaml`, generated code committed under `lib/l10n/`. Screens use `context.l10n.<key>` (extension in `lib/l10n/l10n.dart`) and `context.localeName` for every `DateFormat`. No new package; `intl` bumped to `^0.20.2` as `flutter_localizations` requires.
- **Stored values stay Turkish and never change with the UI language.** `lib/l10n/option_labels.dart` maps each canonical value to a localized label (`skillLevelLabel`, `dayLabel`, `timeLabel`, `sportLabel`, `availabilitySlotLabel`, `courtDisplay`); unknown values fall back to the raw string.
- The data layer holds no user-facing text. `DataService` throws `DataException(DataError.x)`; the UI converts it with `dataErrorMessage(l10n, e)`.
- Locale follows the device; unsupported languages fall back to `tr`. No in-app language picker yet. **Amended 2026-12-06:** in-app picker under Profile → Dil / Language (System / one entry per `AppLocalizations.supportedLocales`, names from each ARB's `languageName`), saved in prefs `app_locale`; with "System", the first supported language in the device list wins, otherwise **English** (a German phone no longer opens in Turkish). **Amended again 2026-12-06:** no "System language" entry — the user picks from 12 languages (tr, en, de, fr, es, pt, it, ru, ar, hi, zh, ja), also from a globe button on the landing screen; with nothing saved the device language is used if supported, else English. The 10 new ARBs are machine-translated and need native-speaker review before the store listing in those languages. Arabic is RTL (directional insets/alignments). Country names come from CLDR for all 12 (`tool/gen_world_locations.py`). Adding a language: ARB + Android `locales_config.xml`/`localeFilters` + iOS `CFBundleLocalizations`/`<lang>.lproj` + its CLDR column.
- Android: `androidResources.localeFilters` + `res/xml/locales_config.xml` (per-app language on Android 13+). iOS: `CFBundleLocalizations` + `InfoPlist.strings`.
- `test/widget_test.dart` checks that both ARB files have identical keys and renders key screens at 360x740 in every supported locale.

### Consequences
- **Positive:** Adding a language = one ARB file + one entry in the Android locale lists. A missing translation fails a test.
- **Negative:** Text written to the DB by the app or by n8n is stored in one language and shown as-is to the recipient: notification title/body (`data_service.dart` `_notifyMatchRequest`, `_notifyRequesterOfResponse`, `respondToMatchRequest`; the n8n result-confirmation workflow) and the guest placeholder name `'Misafir Oyuncu'`. These are still Turkish for English users. Real fix: store `type` + params (name, court) and render in the client — needs a `notifications` schema change, so deliberately not done here.
- **How to apply:** Never put a literal user-facing string in a widget or in `DataService`; add a key to both ARB files, run `flutter gen-l10n`. Never localize a value you write to Supabase — localize only its label.

---

## ADR-012: Profile gate on /home; lobby join as a match request
**Date:** 2026-10-03
**Status:** Accepted

### Context
Device testing showed (1) profiles "not saving": signup swallowed a failed save and entered the app anyway, and "Başla" on an existing account re-ran the wizard; (2) the lobby "Katıl" button only showed a snackbar. A join table plus a new notification type would have needed a migration.

### Decision
- `/home` is wrapped in `_ProfileGate` (`router/app_router.dart`). It calls `dataService.hasCompletedProfile()` → `isProfileComplete()` (`utils/profile_check.dart`): a row with a real name and a location. The auth trigger's `'New Player'` placeholder doesn't count. Incomplete → `/signup`. OTP verification always goes to `/home`; the gate decides. `SignupScreen` stays on the wizard when the save fails.
- Joining a lobby = `dataService.joinLobby()`, which inserts a `matches` row (player1 = joiner, player2 = lobby creator, lobby's date/court, `pending`) and sends the standard `matchRequest` notification. It reuses existing RLS policies and the Kabul/Reddet flow. Own lobby → `DataError.ownLobby`; duplicate (same pair, slot, court, not cancelled) → `DataError.alreadyRequested`.
- `MatchSession.isRequester` records which side the user is. Set scores, `rating_delta` and the pending state are from player1's view; `wonBy()`, `setsForMe()`, `ratingDeltaForMe()` translate them. `log_result_screen` writes `winner_id` only when player1 wins, so an empty winner means player2 won.

### Consequences
- **Positive:** No migration; every entry path is covered by one gate; request cards can say "Sana gelen istek" vs "Yanıt bekleniyor".
- **Negative:** A lobby stays open after its creator accepts (no `lobby_id` on `matches`, and only the creator can update `lobbies`). The sport isn't stored on the match. A doubles partner can't be stored (no column).
- **How to apply:** Never call a screen's completion callback from `finally` after a write that can fail. If lobbies need capacity/closing, add `matches.lobby_id` + a lobby-update policy first.

---

## ADR-014: In-app account deletion (`delete_my_account`)
**Date:** 2026-10-31
**Status:** Accepted. Migration applied: `delete_my_account` confirmed present in production 2026-12-12

### Context
Google Play requires an in-app way to delete the account plus a public deletion URL (`kortagel.com/delete-account/`). The schema (checked with an introspection query) already cascades most user data from `auth.users`.

### Decision
- One SECURITY DEFINER RPC, `delete_my_account()` (`docs/migrations/2026-10-31_delete_account.sql`), deletes the caller: closes their open lobbies (existing `lobby_on_close_trg` cancels and notifies requesters), notifies opponents of upcoming pending/confirmed matches, deletes received messages, **deletes every match the player played or logged** (option A: no anonymising), then `DELETE FROM auth.users`, which cascades to `profiles`, `lobbies`, `notifications`, `push_tokens`, `reviews` (both directions) and sent `messages`.
- Why the explicit steps: `messages.receiver_id` is SET NULL (would leave orphan chats) and `matches.winner_id` / `result_logged_by` are NO ACTION (would block the profile delete).
- Client: `DataService.deleteAccount()` calls the RPC, then a local `signOut`; `DeleteAccountDialog` requires typing a confirm word (`ONAYLA` / `DELETE`, no dotted i). No push unregister: the token row cascades.

### Consequences
- **Positive:** one transaction, no leftovers, reuses the lobby triggers.
- **Negative:** opponents lose the deleted player's games and the reviews that player wrote; their stored `wins/losses/ntrp` on `profiles` are untouched. The cancellation notice text is Turkish only (ADR-011 gap).
- **How to apply:** a new table that references `profiles`/`auth.users` must either cascade or be added to this function; re-run the introspection query when adding one.

---

## ADR-019: UGC moderation: blocks enforced in the DB, reports reviewed by hand
**Date:** 2026-12-13
**Status:** Accepted. Blocks: `docs/migrations/2026-12-13_blocks.sql` applied 2026-12-13, `blocks_verify.sql` OK, `kBlocksTable = true`. Reports: ADR-020 (`docs/migrations/2026-12-13_reports.sql` applied 2026-12-13, `reports_verify.sql` OK, `kReportsTable = true`). Shipped in 1.0.0 (11).

### Context
Google Play's UGC policy requires apps with public profiles and 1:1 chat to let users block others, report users and content, and act on reports. A block that only hides things in the UI does nothing against an old build or a direct API call, and the blocked person must not be told they were blocked.

### Decision
- **Blocks live in the DB and are enforced there.** `blocks(blocker_id, blocked_id)` cascades with either profile (ADR-014). RLS: you see, add and delete only your own rows; no update.
- **Writes are refused by a trigger, not by RLS.** `guard_block()` runs BEFORE INSERT and BEFORE UPDATE OF the participant columns on `messages` (sender_id, receiver_id) and `matches` (player1_id, player2_id, any status, so match requests, lobby joins and Log Result are all covered). It raises `user_blocked` if a block exists either way between `auth.uid()` and either participant. Checking both columns stops a direct API call from putting the blocker in the other slot, and the UPDATE OF part stops a guest match from being re-pointed at the blocker later. Status-only updates (accept, decline, cancel, lobby close) don't fire it. Rewriting the permissive insert policies instead would have meant re-stating every existing rule. A trigger adds one rule on its own and gives a distinct error the app maps to `DataError.blocked`. Null ids (guests, ADR-004/005) never match, and calls with no `auth.uid()` skip it. `docs/migrations/2026-12-13_blocks_verify.sql` is a self-checking DO block (always rolls back) that proves each rule.
- **Notifications use a RESTRICTIVE insert policy**, not a trigger. It is ANDed with the existing policies and only applies to client inserts. SECURITY DEFINER functions (`lobby_on_close`, `delete_my_account`) and the service role (n8n) bypass RLS and keep working.
- **`my_block_ids()` takes no arguments.** It returns everyone I blocked plus everyone who blocked me, for `auth.uid()` only, as bare ids. A `(a, b)` helper would let anyone ask whether X blocked Y. `list_players` and `my_conversations` leave those ids out. The client only reads its own block rows (`isBlockedByMe`), so the UI can show "You blocked X · Unblock" to the blocker. The blocked side only gets a neutral "This player isn't available."
- **Reports (PR 3)** go into a `reports` table that clients can insert into but not read. Someone checks them by hand in the Supabase dashboard (daily, act within 24h). No automated moderation.

### Consequences
- **Positive:** a block holds for every client and build. One trigger function covers three write paths. Lobby/account-deletion triggers and n8n are unaffected.
- **Negative / deliberately not filtered:** profiles stay publicly readable (a blocked user can still open the blocker's profile by id, but can't message them or send requests). Notifications received before the block stay. Lobby rosters are unchanged. Lobbies created by a blocked user still show up (deferred). The blocked side can work out that they were blocked by calling `my_block_ids()` directly or noticing that the blocker disappeared from their lists. That is inherent to hiding both directions.
- **How to apply:** a new table where one user writes to another (e.g. reviews targeting a player) should get the same `guard_block` trigger. Any new list of other players should leave out `my_block_ids()`.

---

## ADR-020: Reports: insert-only table, snapshot copied by the DB, reviewed by hand
**Date:** 2026-12-13
**Status:** Accepted. `docs/migrations/2026-12-13_reports.sql` applied 2026-12-13; self-check `2026-12-13_reports_verify.sql` OK; `kReportsTable = true`. Shipped in 1.0.0 (11).

### Context
Play's UGC policy requires reporting of users and content plus timely action. We have no moderation team or tooling, and the reported person must not learn who reported them.

### Decision
- **`reports` is insert-only for clients.** One RLS policy (INSERT: `reporter_id = auth.uid()`, `reported_id` set and not me, `message_id` null or a message I received from `reported_id`). No SELECT/UPDATE/DELETE policy or grant, so the app inserts without `.select()`. INSERT is granted per column, so clients can't set `id`, `status` or `created_at`. Anon gets nothing.
- **The message snapshot comes from the DB.** A BEFORE INSERT trigger (`reports_snapshot_message`, security invoker) overwrites `message_text` with the real message text (NULL without `message_id`), so a report can't invent what someone said, and the evidence survives the message being deleted.
- **Ids are ON DELETE SET NULL**, not cascade: account deletion (ADR-014) never fails on a report, and the moderator keeps the row.
- **Reasons are a fixed list** (`harassment, hate, sexual, spam, fake_profile, other`, `kReportReasons`), details ≤ 500 chars. Entry points: the profile/chat ⋮ menu, long-press a received message, the lobby invite screen (lobby notes are the creator's text). After a report the app offers "Also block?" when blocks are on.
- **Review is manual**: daily in the Supabase dashboard, act within 24h, set `status` (process in `key_facts.md` → Moderation). Email alerts via DB webhook → n8n are optional and not part of this.

### Consequences
- **Positive:** nothing to build or host for moderation; reports can't be read, edited or forged by clients.
- **Negative:** a reporter gets no status updates. No rate limit (one user can file many reports; spot them by `reporter_id`). Snapshots of deleted accounts' messages stay in `reports`; the privacy policy has to say reports are kept for moderation. Lobbies are reportable only from the invite screen (the Match-tab card shows no notes).

---

## ADR-021: Open match roster = players_needed (amends ADR-013)
**Date:** 2026-12-27
**Status:** Accepted

### Context
The open-match form asked Tekler/Çiftler, which fixed the roster at 1 or 3. Padel is always played as doubles, so asking "Tekler" for it made no sense, and nobody could look for exactly 2 players.

### Decision
- The form asks "KAÇ OYUNCU ARIYORSUN? (SEN HARİÇ)" with 1 / 2 / 3. The default follows the sport (Padel 3; Tenis, Badminton, Squash 1), resets when the sport changes, and the user can override it.
- New nullable `lobbies.players_needed smallint` (CHECK 1–3). Server cap = `COALESCE(players_needed, doubles 3 / singles 1)` in `lobby_guard_match()` and `lobby_recount()`. Migration: `docs/migrations/2026-12-27_lobby_players_needed_applied.sql`.
- The app also writes `format` (n > 1 → 'doubles'). Cards, invite page and Yönet sheet show "{n} oyuncu aranıyor"; the Açık Maçlar filter is "Aranan oyuncu" Tümü / 1 / 2 / 3. `joinLobby` still writes `format: 'singles'` on the join *match* row (unchanged).

### Consequences
- **Positive:** the roster matches the sport; old builds' lobbies (NULL) keep the format rule.
- **Negative:** old builds show a 2-player lobby as "Çiftler · x/3" (server full/open status is still right).
- **Migration before deploy:** apply it before any app/web build that writes `players_needed` (PostgREST rejects the unknown column).
- **No edit after create:** the app never changes `players_needed` later; there is no recount trigger on `lobbies` UPDATE (same as `format`).


## ADR-022: Typed courts + city suggestions
**Date:** 2026-12-27
**Status:** Accepted

### Context
The three court pickers (open match form, "Maç Başlat", match request sheet) offered six hard-coded İstanbul courts. A player in Çanakkale, or abroad, could not name their own court, and everybody else saw İstanbul courts.

### Decision
- **Typed field.** All three pickers use one `CourtField` (`lib/widgets/court_field.dart`): required, max 60 chars, with autocomplete suggestions. Matching ignores case, spacing and Turkish letters, and typing a name that matches a suggestion adopts that suggestion's spelling. The `'Belirtilmedi'` sentinel is unchanged.
- **Suggestions are per city**, from RPC `court_suggestions()` -> `{city, courts}`: courts of public lobbies and of the user's own lobbies, the user's own matches, and other people's matches only when **>= 2 different players** used the name **and the match is not from a lobby** (`lobby_id` NULL). A typed court can be a home or a private club: one stranger's match is never revealed, and lobby courts come only from public (or the caller's own) lobbies, so a private lobby's court cannot leak through its join-request matches. The old six courts (`court_options.dart`) are added only for İstanbul.
- **City key:** Türkiye `"<İl>, TR"` (province level, so all of İstanbul shares one list), abroad `"<city>, <ISO2>"`, Northern Cyprus `"<city>, KKTC"`. It is derived **on the server** from `profiles.location` by `city_key()`; there is no Dart copy of the rule (the app only displays keys via `displayCityKey`).
- **City is server-owned.** New nullable `lobbies.city` and `matches.city` (+ indexes). BEFORE INSERT / UPDATE OF city triggers always overwrite it (lobby = creator's city; match = its lobby's city, else player1's), so the app never sends `city` and a client cannot file a court under another city. Backfill of open/full lobbies (section 6 of the migration, commented out / opt-in) covers lobbies only; matches are not backfilled (it would fire the n8n webhooks once per row), the RPC derives old rows' city on the fly.
- **Açık Maçlar filter:** a city row, "Şehrim (<city>)" (default) / "Tümü". Lobbies without a city show only under "Tümü". City-only empty state: "<city> için açık maç yok." + "Tüm şehirleri göster". Under "Tümü" others' cards show "court · city".
- **Fresh list after a save:** `DataService.refreshCourtSuggestions()` (non-blocking, keeps the last list on failure) runs after a successful open-match create and after `sendMatchRequest` (the request sheet and "Maç Başlat"), so a court just used is suggested next time without an app restart.
- **"Did you mean" (client-side only):** when the typed name has no exact/contains suggestion but is within a small edit distance of one (folded keys, min 4 chars, distance 1, or 2 when both keys are longer than 8 chars, never when the digit sequences differ: "Kort 1" vs "Kort 2"), a tappable prompt under the field offers that suggestion (`courtDidYouMean`). Tap adopts the existing spelling; ignoring keeps what was typed.
- Out of scope: `map_screen`'s own marker list.

### Consequences
- **Migration needed, app degrades gracefully:** `docs/migrations/2026-12-27_court_city_applied.sql` (applied 2026-12-27) is required for suggestions and the city filter. Without it the RPC fails (returns empty suggestions, no city row, every lobby shows) and typing still works. Apply it before any build that selects `city`.
- **Old builds:** old Play builds keep sending one of the six courts and still get a city from the trigger.
- **Run the lobby backfill:** it is opt-in, but it is the normal path whenever the migration's trigger pre-check is clean. Skipping it leaves lobbies that are open at apply time with a NULL city, so they vanish from the default "my city" view (they show only under "Tümü") until they expire.
- **City frozen at creation:** a row is not re-derived when the player moves; NULL-city rows (before the migration, or a location with no city) show only under "Tümü".
- **Province-level TR key:** a big province (İstanbul) is one list; a user whose location has no comma gets no city and no suggestions.
- **Cost:** `court_suggestions()` joins `profiles` for every row with a NULL city on each call; fine at the current size, a matches backfill with webhooks paused would remove it. The app caches the result per user (`warmCache` reloads it).
- **No uniqueness of courts:** spellings are only merged by suggestion; different typings of the same court can still coexist.

---

<!-- Add new ADRs above this line -->
---

## ADR-013: Lobby v2 — format, 10-pending cap, roster, close (DB-enforced)
**Date:** 2026-10-04
**Status:** Accepted (supersedes the "lobby stays open" consequence of ADR-012)

### Context
Lobbies had no format, no limit on requests, no way to see/remove accepted players or to close. Other users can't read someone else's `matches` (RLS), so "is this lobby full?" can't be derived on the client.

### Decision
- `lobbies.format` (singles/doubles), `pending_count`, `accepted_count`, status `open|full|closed|cancelled`; `matches.lobby_id`. Migration: `docs/migrations/2026-10-04_lobby_v2.sql`.
- Rules live in DB triggers (row-locked, so no race): max **10 pending** requests, roster 1 (singles) / 3 (doubles); counters and open↔full are recomputed on every `matches` change; closing declines pending requests and notifies.
- Client: `Lobby` model, `lobbyCardState()` (`utils/lobby_state.dart`, unit-tested), lobbies cached in `DataService` (`getLobbies`, polled by `refreshLive`), organiser `showLobbyManageSheet()`; server errors `lobby_queue_full|lobby_full|lobby_closed` map to `DataError`.
- The cap counts *pending* only: accepting one frees a slot for exactly one more request.
- **Amended by ADR-021:** the roster is the organiser's `players_needed` (1–3); the singles 1 / doubles 3 rule is now only the fallback.

### Consequences
- **Positive:** every card is correct for every viewer; two people can't take the last slot.
- **Negative:** code needs the migration applied first (`lobbies.format` insert fails otherwise). Requests made before the migration have no `lobby_id` and don't count toward a lobby.
- **How to apply:** any new way of changing `matches.status` for lobby rows must go through the trigger-protected columns; never write the counters from the app.

## ADR-015: Android applicationId changed to com.kortagel.app
**Date:** 2026-11-08
**Status:** Accepted (supersedes the `applicationId` value in ADR-010)

### Context
At first Play Console app creation, `com.rallymatch.app` was reported as already in use (the developer account had no apps, so another account owns the name). `applicationId` is permanent once an app is created in Play.

### Decision
Use `com.kortagel.app` (reverse domain of kortagel.com, which we own). Changed in `android/app/build.gradle.kts`, `web/.well-known/assetlinks.json`, the Firebase Android app registration (`google-services.json`, `firebase_options.dart`) and the Android API key restriction. `namespace` is unchanged.

### Consequences
- The old Firebase Android app and any API-key entries for `com.rallymatch.app` are obsolete and can be removed once the new build is verified.
- Debug installs of the old package id stay on test phones as a separate app until uninstalled.

## ADR-016: Model routing — Fable orchestrates, Sonnet and Opus write code
**Date:** 2026-11-22
**Status:** Accepted — amended 2026-11-25: the per-agent models below are now **defaults**; the orchestrator picks Opus or Sonnet for each delegated task (see Decision).

### Context
Work is split across the agents in `.claude/agents/` (CLAUDE.md → Agent Execution Protocol). All of them were pinned to one old Sonnet version, and the main session's model was whatever each machine had selected.

### Decision
- The main session is the **orchestrator** and runs on **Fable** — project default in `.claude/settings.json` (`"model": "fable"`). It plans, delegates, reviews and synthesizes; it does not write feature code itself (docs, config and one-line fixes are fine).
- **All other work is done by Sonnet and Opus** through the subagents, and **the orchestrator decides which model each task gets** (amended 2026-11-25). The agent files' `model:` lines are defaults only:
  - `developer` → Sonnet; `code-reviewer`, `plan-reviewer` → Opus; `tester`, `researcher` → Sonnet.
  - The orchestrator overrides per task: Opus for complex or risky work (auth, `DataService` / data layer, Supabase migrations and RLS, routing, multi-file refactors, a bug Sonnet failed to fix); Sonnet for routine, well-scoped work (small UI fixes, copy/l10n, single-file changes), including a review of a trivial diff.
  - It states the model chosen for each agent, with a one-line reason.
- Agent files use model **aliases** (`sonnet`, `opus`, `fable`), not version IDs.

### Consequences
- Agent `model:` lines in `.claude/agents/*.md` hold the defaults above; changing a default means updating this ADR and CLAUDE.md → "Model routing". Per-task overrides need no doc change.
- A machine-level `/model` choice still overrides the project default for that session; switch back with `/model fable`.
- Opus/Fable runs cost more than Sonnet — keep routine edits on Sonnet.

## ADR-017: Microsoft Clarity session recording, mobile only, opt-in
**Date:** 2026-11-22
**Status:** Accepted

### Context
We want to see where players get stuck, beyond the GA4 funnel numbers. Clarity records screens, so it is personal data processed on Microsoft servers outside Turkey (KVKK m.5/m.9 → explicit consent) and must be declared in the privacy policy and the Play Data safety form. The web build is a Flutter canvas, so Clarity's DOM recorder would show nothing useful there; the `clarity_flutter` SDK supports Android and iOS only.

### Decision
- Mobile only: `ClarityService.available` is false on web and while `clarityProjectId` (`lib/config/clarity_config.dart`) is empty.
- Opt-in, default off. A one-time dialog (`askClarityConsentIfNeeded`) appears in `MainShell` after the Match-tab tour; the answer is stored in prefs key `clarity_consent`. `Clarity.initialize` runs only after a yes. Profile → Privacy & Security has the switch to withdraw (`consent(false,false)` + `pause()`). Withdrawing stops recording even if the screen is gone by then. Consent belongs to the person, not the device: the auth listener in `app_router.dart` resets Clarity consent on `signedOut` (also on a cold start with no usable saved session) via `clarityService.reset()` (pause, remove the pref, consent back to `null`). That covers tapped sign-out, account deletion, a token revoked elsewhere and a failed refresh, so the next user who logs in is asked again (updated 2026-11-29).
- No custom user id or tags, so recordings are not linked to the Supabase account (unlike the GA4 user id).
- Masking is app-wide (2026-11-29): one `ClarityMask` in `MaterialApp.router`'s `builder:` (`main.dart`) covers every route plus all bottom sheets and dialogs, which render in the Navigator's overlay inside that child. This replaced the earlier per-screen masks (auth, signup, edit-profile, messages, guest fields), which left most screens and every sheet/dialog unmasked. No `ClarityUnmask` anywhere; add one only deliberately. In the Clarity dashboard also set masking to Strict.

### Consequences
- Web has no session recording; GA4 remains the only web analytics.
- The privacy policy (`web/privacy/index.html`, TR + EN, updated 2026-11-22) and the Play Data safety form must keep matching this.
- iOS needs no extra code, but the SDK has not been run on an iOS build yet.

---

## ADR-018: Backfilling legacy data — survey first, then an explicit map

**Date:** 2026-11-29 · **Status:** Accepted · First applied to `profiles.location`.

### Context
`profiles.location` held free text written before `LocationPicker` existed
("Pendik", "Ankara Çankaya", "Tarabya", "Kurtköy"). `parseTrLocation()` returns
null for those, so after the map started deriving the player's position from
their location (see the Map section in `key_facts.md`), those players got no
"you" marker and a map centred on the İstanbul fallback.

The first attempt was a generic rule engine in SQL: the 81 il / 973 ilçe list
embedded as `VALUES`, a fold mirroring `foldTr()`, and four resolution rules
applied to whatever the column happened to contain. It was written and
reviewed, then thrown away unrun — the survey showed the whole table was 25
rows with 20 distinct values.

### Decision
For a one-off data fix, **run the read-only survey before writing any
migration logic**, and let its size pick the approach:

- **Small enough to read in full** (roughly up to a few dozen distinct values):
  write an explicit `VALUES` map of old → new. Every change is visible in the
  statement itself, so the user can approve the actual rows rather than a rule
  that derives them.
- **Too large to read**: only then build a rule engine, and split it into a
  safe pass and a guessing pass so the guesses can be reviewed or skipped.

Rules that look safe in the abstract are not safe in the data. The rule "a bare
ilçe name that is unique across Turkey" resolves "Pendik" correctly but would
move a player who wrote "Bahçelievler" from Ankara to İstanbul. The survey is
what makes that visible.

Mechanics, in both cases:
- Survey returns **only the values and their counts** — never ids, names or
  e-mails.
- Backup and UPDATE are **one statement**, the backup fed by `RETURNING`, so no
  row can be changed without being captured. Backup keeps the old *and* the
  written value, so the rollback can restore only rows still holding exactly
  what the script wrote.
- Backup table: FK to `profiles` with `ON DELETE CASCADE` (so ADR-014 account
  deletion reaches it), RLS on with no policies, `REVOKE` from `anon` and
  `authenticated`, and a dated deadline to drop it.
- Keep the statement that actually ran in `docs/migrations/*_applied.sql`.

### Consequences
- A backfill needs a round trip (survey, agree, write) instead of one migration
  file, which is the point.
- Values that cannot be resolved with certainty are left untouched by default.
  Mahalle → ilçe mappings ("Kurtköy" → Pendik) are hand-approved per value
  after the survey, never derived.
- `docs/migrations/2026-11-29_backfill_profile_location_applied.sql` is the
  worked example.
