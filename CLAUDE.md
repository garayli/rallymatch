# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

RallyMatch is a tennis/racquet sport matchmaking app built in Flutter. The Flutter project lives in `rallly_flutter/`. There is also an HTML prototype at `rallly-v3_3.html` that serves as the visual design reference.

UI strings are localized into 12 languages (Turkish template + en, de, fr, es, pt, it, ru, ar, hi, zh, ja; see Localization below). The user picks the language (Profile → Dil / Language, or the globe button on the landing screen; prefs key `app_locale`, `localeNotifier` in `main.dart`); until they do, the first supported device language is used, else English. Arabic is right-to-left: use `EdgeInsetsDirectional` / `AlignmentDirectional` / `PositionedDirectional` for start/end spacing, never left/right, and keep numeric/email fields `TextDirection.ltr`. Skill levels appear as "Başlangıç" / "Orta" / "İleri" throughout.

## Commands

All commands run from inside `rallly_flutter/`:

```bash
flutter pub get                          # install dependencies
flutter run                             # run on connected device/emulator
flutter run -d chrome                   # run on Chrome (web)
flutter build apk --release             # build Android APK
flutter analyze                         # lint / static analysis
flutter test                            # run all tests
flutter test test/widget_test.dart      # run a single test file
```

**Firebase config is gitignored** (`lib/firebase_options.dart`, `android/app/google-services.json`) because GitHub secret scanning flags the API keys. On a fresh clone run `flutterfire configure` (or copy `lib/firebase_options.dart.example` and fill it in) before `flutter run`. The Android API key is restricted to the debug, upload and Play app-signing SHA-1s (Play's real one, `E3:54…`, added 2026-12-15 — read it from a Play-installed APK with `apksigner`, not from console text; see bugs.md 2026-12-15). If Play ever re-signs with a new key, add its SHA-1 or Play-installed builds get 403 on Firebase calls (steps in `docs/project_notes/key_facts.md` → Firebase / Google Cloud). The iOS and browser keys were deleted (2026-09-21) — create new, restricted ones when iOS/web are set up; until then `flutter run -d chrome` has no working Firebase key.

**Lessons (non-obvious):** `Firebase.initializeApp` in `main.dart` must tolerate `duplicate-app` — with `google-services.json` present Android creates `[DEFAULT]` natively, and an uncaught throw there means a blank screen. Each dev machine needs its own debug SHA-1 on the Android API key (403 `API_KEY_ANDROID_APP_BLOCKED` otherwise). Flutter isn't on PATH by default (`~/development/flutter/bin`). Widget tests use a test font, so they miss real-width overflow in long translations — check new UI at 360dp with real fonts (a `flutter run -d web-server` build in a 360x740 viewport shows signed-out screens too), and give flex to only one child per Row. Details in `docs/project_notes/bugs.md`.

**Clarity (mobile-only, opt-in, ADR-017):** `package:clarity_flutter` may only be imported in `lib/services/clarity_sdk_native.dart`. Its `xxh3` dependency has 64-bit literals dart2js can't compile, so any other import breaks `flutter build web`; everything else goes through `lib/services/clarity_sdk.dart` (conditional export, web gets a stub). `clarityProjectId` in `lib/config/clarity_config.dart` is set, so the feature is live on Android/iOS (an empty ID would turn it and its consent prompt off). Masking is app-wide: `ClarityMask` wraps `MaterialApp.router`'s `builder:` in `main.dart`, which covers every route, sheet and dialog — don't add per-screen masks, and only add `ClarityUnmask` deliberately. Consent is per person: the auth listener in `app_router.dart` resets Clarity consent on `signedOut` (`clarityService.onAuthStateChange`), so no sign-out path needs its own call.

**Web / PWA:** `flutter build web` → `build/web` (add `--no-web-resources-cdn` to self-host CanvasKit). On web Firebase is analytics-only: `main.dart` gives `initializeApp` a 4s timeout because when the SDK can't load from gstatic (ad blockers) it never completes and the app sticks on the splash; `analyticsService` then no-ops. "Add to home screen" = `InstallBanner` (`lib/widgets/install_banner.dart`) above the bottom nav, bridged to `window.rallyPwa` in `web/index.html` via `lib/services/pwa_install.dart` (stub on native). Supabase redirect URLs must include the web origin (`authRedirectUrl` in `supabase_config.dart`). Hosted on Firebase Hosting at **kortagel.com** (custom domain on the default site `rallymatch` in `firebase.json`, also reachable as rallymatch.web.app; visible name "Korta gel!"): `flutter build web --release && firebase deploy --only hosting` — setup steps in `docs/project_notes/key_facts.md` → Web hosting.

## Architecture

### Auth Flow (`lib/main.dart` + `lib/router/app_router.dart`)

The app uses **GoRouter** (`lib/router/app_router.dart`) for top-level routing. `_AppRouter` in `main.dart` handles the Supabase init check via a `_AppPage` enum + `switch` expression, then hands off to GoRouter.

```
landing → /auth/email → /auth/otp → /home (MainShell); /home's _ProfileGate sends users without a finished profile to /signup
```

GoRouter's `redirect()` enforces the auth guard — logged-in users are bounced from `/landing`/`/auth/*`/`/signup`; unauthenticated users from `/home` and below. `_GoRouterRefreshStream` listens to `supabase.auth.onAuthStateChange` and triggers redirects on logout.

Route data is passed via `extra`: e.g., `context.go('/auth/otp', extra: {'email': '...', 'isSignUp': true})`.

Secondary screens (PlayerProfile, Games, CreateGame, etc.) are still pushed via plain `Navigator.push` from within tab screens.

Supabase credentials live in `lib/config/supabase_config.dart` (`supabaseUrl` and `supabaseAnon`). Auth uses Email OTP with PKCE flow; the redirect URL is `io.supabase.rallly://login-callback/`.

### Navigation inside the app (`lib/screens/main_shell.dart`)

`MainShell` is a bottom-nav shell with 5 tabs using `IndexedStack` (state is preserved across tabs):
- Rakip Bul (players), Açık Maçlar (open lobbies, `OpenMatchesScreen`), Messages, Notifications, Profile

`IndexedStack` keeps all 5 screens alive — higher memory use, but no scroll-position loss on tab switch. Push taps and in-app links switch tabs through `pushService.openTab` (index; `openMatchesTab` = 1). Nav labels get a fifth of 360dp (72dp at 10sp): keep each language's label one short word and measure it in Plus Jakarta Sans, not the test font.

A custom `OnboardingOverlay` (not a third-party package) is shown once per tab. Seen-state is persisted in `SharedPreferences` using key `'onboarding_seen_v2'` — a list of tab *ids*, not nav positions (`_seenIds` in `main_shell.dart`: ids were indices before Açık Maçlar was inserted at 1 and got id '4'). A new tab gets a new id; never renumber the old ones.

### Data Layer

All data is currently **mock only** (`lib/services/mock_data.dart`).

**Never import `MockData` directly in screens.** All screens must use the `DataService` abstract interface (`lib/services/data_service.dart`) via the global `dataService` singleton. This is the single swap point when wiring real Supabase queries.

`DataService` exposes:
- `currentUserId` — `'me'` in mock; real user ID from Supabase auth
- `getPlayers()`, `getConversations()`, `getUpcomingSessions()`, `getNotifications()`
- `unreadNotifier` (`ValueNotifier<int>`) — reactive badge count used by MainShell
- `markAllRead()`, `markConversationRead(id)`, `getNotifPrefs()`, `saveNotifPrefs()`

**Live data:** There's no Supabase Realtime yet. `dataService.refreshLive()` re-reads conversations, sessions and notifications. It bumps `cacheVersion` only on a real change. `MainShell` polls it every 10s and an open `ConversationScreen` every 4s. Screens must read shared data from DataService and listen to `cacheVersion`, never keep a private copy. Writes go through DataService: `sendMessage()`, `sendMatchRequest()`, `respondToMatchRequest()`. Match cards open `showMatchDetailSheet()` (`lib/widgets/match_detail_sheet.dart`). Lobby "Katıl" = `joinLobby()`, a match request to the creator (ADR-012). Every "Maç İste" button must call `showMatchRequestSheet()` (`lib/widgets/match_request_sheet.dart`).

The sentinel value `'me'` appears as `senderId` in mock conversations. Replace with `supabase.auth.currentUser!.id` when wiring Supabase.

The models are in `lib/models/models.dart`:
- `Player` — NTRP rating, availability slots, preferred courts, gradient avatar colours, match compatibility %
- `MatchSession` — references a `Player` opponent, has `MatchStatus` and optional `MatchResult`
- `SetScore` / `MatchResult` — per-set scores, winner, and rating delta
- `Conversation` / `ChatMessage` — messaging thread; `unreadCount(currentUserId)` filters by sender
- `AppNotification` — typed notification with `NotifType` enum; `hasActions` is true only for matchRequest/resultConfirmed

When connecting to Supabase, replace `DataService` calls with real queries. Required DB tables: `profiles`, `matches`, `messages`, `reviews`, `notifications`, `lobbies`.

Nullable FK pattern: `matches.player2_id` and `messages.receiver_id` are nullable to support unregistered (guest) opponents. Guests are identified by `opponent_phone` for future retroactive account linking (ADR-005/006 in `docs/project_notes/decisions.md`).

### Localization (`lib/l10n/`)

UI strings live in `lib/l10n/app_tr.arb` (template) and one `app_<lang>.arb` per language (the non-tr/en ones are machine-translated — native review pending); use `context.l10n.key` (import `lib/l10n/l10n.dart`) — **never hardcode user-facing text**, and pass `context.localeName` to every `DateFormat`. After editing an ARB file run `flutter gen-l10n` (generated files are committed). Profile/lobby values written to Supabase (`'Başlangıç'`, `'Pzt'`, `'Sabah'`, `'Her seviye'`…) stay Turkish whatever the UI language — localize their *labels* with `lib/l10n/option_labels.dart`. `DataService` throws `DataException(DataError.x)`, shown via `dataErrorMessage()`. Known gap: notification text written to the DB (and by n8n) is Turkish only — see ADR-011.

**Locations (`lib/data/locations.dart`):** `profiles.location` is one text column in three canonical forms — Türkiye `"<İlçe>, <İl>"`, abroad `"<GeoNames city>, <ISO2>"` (e.g. `"Baku, AZ"`), Northern Cyprus `"<Turkish name>, KKTC"`. Always go through `parseLocation` / `displayLocation(value, context.languageCode)` / `locationCenter` — never split the string yourself. Abroad cities come from `assets/data/world_cities.tsv` (GeoNames cities15000, Türkiye excluded, loaded lazily with `rootBundle.load` — `loadString` hangs widget tests for files >50 KB) and country names from `lib/data/world_countries.dart` (CLDR); both are generated by `tool/gen_world_locations.py`. Adding a UI language means adding its CLDR column there too, or country names fall back to English.

### State Management

Plain `StatefulWidget` + `setState`. For cross-screen reactive state, use `ValueNotifier<T>` (ADR-003) — see `dataService.unreadNotifier` + `ValueListenableBuilder` in `MainShell`. Do **not** introduce `flutter_riverpod` unless explicitly asked.

### Theme (`lib/theme/app_theme.dart`)

All colours are in `RallyColors` (static consts). `RallyTheme.light` / `RallyTheme.dark` produce `ThemeData`.

Colour palette key (navy & gold, matching the club-crest app icon in `docs/brand/`):
- `accent` (#1E3A5F) — club navy, primary CTA
- `accent3` (#D9A441) / `gold` (#B8862B) — crest gold on dark / on light backgrounds
- `accent2` (#C8431A) — clay red, destructive/secondary
- Background: cream (`#F5F0E8` light) / navy-black (`#0A1220` dark)

Screens mostly read `CourtPalette.of(context)`: `club` (navy & gold) is the default; `clay` / `hard` / `grass` remain selectable under Profile → Kort Teması (saved in prefs key `court_theme`).

Typography: **InstrumentSerif** (local font, `assets/fonts/`) for display/headline styles; **Plus Jakarta Sans** (Google Fonts) for body text. The font files must be downloaded from Google Fonts and placed in `assets/fonts/`.

### Shared Widgets (`lib/widgets/shared_widgets.dart`)

- `PlayerAvatar` — gradient circle with initials (hex → Color; fallback to gray on invalid hex)
- `SkillBadge` — coloured pill for skill level
- `MatchScoreBadge` — large % compatibility display (InstrumentSerif)
- `PlayerCard` — list item with avatar, skill badge, match %, and "İste" button
- `RallyButton` — wraps `FilledButton` / `OutlinedButton` with loading state
- `NotifBadge` — red dot notification count badge
- `SectionHeader` — uppercase label + optional action link

## Engineering Standards

### Verification Before Done
- Never mark a task complete without proving it works.
- Diff behavior between main and your changes when relevant.
- Ask yourself: "Would a staff engineer approve this?"
- Run tests, check logs, demonstrate correctness.

### Demand Elegance (Balanced)
- For non-trivial changes: pause and ask "is there a more elegant way?"
- If a fix feels hacky: "Knowing everything I know now, implement the elegant solution."
- Skip this for simple, obvious fixes — don't over-engineer.
- Challenge your own work before presenting it.

### Supabase Column Checklist
- Before writing Flutter code that references new columns, run `apply_migration` first
- Verify columns exist with `mcp__claude_ai_Supabase__list_tables` (verbose=true) before testing inserts
- After any DDL change, always run `NOTIFY pgrst, 'reload schema'` so PostgREST picks up the new schema
- If code must be written before the migration: wrap new column keys in `if (condition) ...{ 'col': val }` conditional spread so they are never sent to a table that doesn't have them yet
- `matches.player1_id` FK targets `profiles.id`, not `auth.users` — the logged-in user must have a profile row

### Autonomous Bug Fixing
- When given a bug report: just fix it. Don't ask for hand-holding.
- Point at logs, errors, failing tests — then resolve them.
- Zero context switching required from the user.
- Go fix failing CI tests without being told how.

## Task Management

1. **Plan First**: Write plan to `tasks/todo.md` with checkable items.
2. **Verify Plan**: Check in before starting implementation.
3. **Track Progress**: Mark items complete as you go.
4. **Explain Changes**: High-level summary at each step.
5. **Document Results**: Add review section to `tasks/todo.md`.
6. **Capture Lessons**: Update CLAUDE.md with anything non-obvious learned.

## Project Memory System

### Memory-Aware Protocols

**Before proposing architectural changes:**
- Check `docs/project_notes/decisions.md` for existing ADRs
- Verify the proposed approach doesn't conflict with past choices

**When encountering errors or bugs:**
- Search `docs/project_notes/bugs.md` for similar issues
- Apply known solutions if found
- Document new bugs and solutions when resolved

**When looking up project configuration:**
- Check `docs/project_notes/key_facts.md` for credentials, ports, URLs
- Prefer documented facts over assumptions

---

## Agent Execution Protocol

When a task is given, all agents run conceptually in parallel — each produces output independently without waiting for others. Every agent focuses only on its own responsibility.

### Model routing (rule — ADR-016)

- **Orchestrator = Fable.** The main session runs on Fable (`.claude/settings.json` → `"model": "fable"`). If a session opens on another model (e.g. a user-level default in `~/.claude/settings.json` or the app's model picker), say so up front and switch with `/model fable`. It plans, splits work, briefs subagents, reviews their reports and writes the Synthesis. It does **not** write feature code itself — only docs, config and one-line fixes.
- **All other work = Opus or Sonnet, chosen by the orchestrator per task.** The `model:` line in each `.claude/agents/*.md` is only that agent's default. For every delegation the orchestrator decides Opus vs Sonnet and passes `model: "opus"` / `"sonnet"` when it differs from the default. Rule of thumb:
  - **Opus** — complex or risky work: auth, data layer / `DataService`, Supabase migrations + RLS, routing, multi-file refactors, a bug Sonnet failed to fix, and reviews where correctness matters.
  - **Sonnet** — routine, well-scoped work: small UI fixes, copy/l10n, single-file changes, research, writing and running tests.
  - Say which model each agent got and why in one line of the response.
- Use aliases (`sonnet`, `opus`, `fable`), never pinned version IDs, so agents follow the latest model.

### Agents

| Agent | Default model (orchestrator may override) | Responsibility |
|---|---|---|
| **Research** | Sonnet | Best practices, similar patterns, library trade-offs, feasibility |
| **Plan Reviewer** | Opus | Challenges complexity, enforces simplicity, flags over-engineering |
| **Developer** | Sonnet | Implements the validated plan following project conventions |
| **Code Reviewer** | Opus | Reviews output for correctness, null safety, convention compliance |
| **Tester** | Sonnet | Writes and runs `flutter analyze` + widget/unit tests |

### Output structure

Every response using the agent workflow must be structured as:

```
[Agent: Research]
...findings...

[Agent: Plan Reviewer]
...verdict and required changes...

[Agent: Developer]
...implementation summary...

[Agent: Code Reviewer]
...APPROVED or CHANGES REQUIRED...

[Agent: Tester]
...ALL TESTS PASS or FAILURES FOUND...
```

### Synthesis step

After all agents respond, a final **Synthesis** block combines results:
- What was built
- Any unresolved issues from review or testing
- Next recommended action

### When to skip agents

- **Research** — skip for tasks where the approach is already established in the codebase
- **Plan Reviewer** — skip for single-line fixes with no architectural impact
- **Tester** — skip for purely cosmetic changes (color swaps, label text)

Always include at minimum: Developer + Code Reviewer.

### Agent definitions

Live in `.claude/agents/` — one file per agent with its system prompt, allowed tools and `model:` (see Model routing above).

---

## pubspec.yaml Notes

Dependencies declared but **not yet actively used**:
- `flutter_riverpod` / `riverpod_annotation` / `riverpod_generator` — not used; ValueNotifier is the pattern
- `shimmer` — declared but no loading skeletons implemented yet

Dependencies that **are** used but easy to overlook:
- `go_router` — used in `lib/router/app_router.dart`
- `flutter_animate` — card fade/slide animations in match_screen
- `shared_preferences` — onboarding seen-state per tab
- `intl` — date/time formatting throughout
- `share_plus` — share results from result_card_screen
- `flutter_map` + `latlong2` — OpenStreetMap tiles in map_screen

## Version 2: UI/UX Overhaul Guidelines
   - **Current Issue:** The current UI feels cluttered, non-intuitive, and lacks smooth transitions.
   - **Goal:** Rebuild the presentation layer to be clean, user-friendly, and modern.
   - **Constraint:** Do NOT touch or break the underlying backend logic, API integration, or local state management unless explicitly requested. Keep presentation components decoupled from business logic.
