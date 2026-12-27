# Key Facts

Project configuration, credentials, and constants.

## Supabase Configuration

| Key | Value |
|-----|-------|
| `supabaseUrl` | (fill in) |
| `supabaseAnon` | (fill in) |
| Redirect URL | `io.supabase.rallly://login-callback/` |
| Plan | **Free** (checked in the dashboard 2026-12-12). Limits: 50,000 MAU, 5 GB egress/month, 500 MB database, **no automatic backups**, paused after 1 week of inactivity |

**Usage snapshot, 2026-12-12** (billing cycle 24 Nov – 24 Dec 2026, Settings → Billing → Usage): 3 MAU, 0.008 GB egress, 27.4 MB database (mostly fixed Postgres overhead), 0 storage / Realtime / Edge Function use.

**Scaling to ~1000 users:** egress is the first Free limit that would be hit. Today's rate (~4-5 MB per user per month) extrapolates to ~4-5 GB/month, and it grows faster than the user count because `warmCache` downloads every profile and `refreshLive` re-reads each user's whole message/match history every 10 s. Fix that first (paginated player list, incremental polling). Upgrade to Pro ($25/month, 250 GB egress, daily backups) mainly for backups once there are real users. Resend was the first limit to break (free plan: 100 emails/day); moved to **Pro** on 2026-12-15 (see Email below), so egress is now the first limit.

**Data API `max_rows` = 1000** (Settings → Data API). Any unbounded select is silently cut at 1000 rows. **Paging RPCs (applied 2026-12-12, `docs/migrations/2026-12-12_scalable_lists_applied.sql`):** `list_players(...)` (one page of finished profiles + `match_score` + `total_count`, sorts `match`/`ntrp`/`wins`, Turkish-folded search via `fold_tr`), `my_conversations(p_limit)` (inbox: last message + unread per counterpart). Both SECURITY INVOKER, `anon` revoked. The app pages players by 20 and chat threads by 50; notifications list capped at 50 with a separate unread count. Still unbounded: `matches` (ascending), only a problem past 1000 matches per user.

## Build Configuration

| Item | Value |
|------|-------|
| Flutter Project | `rallly_flutter/` |
| Min Android SDK | 21 |
| Target Android SDK | 34 |

## Firebase / Google Cloud

| Item | Value |
|------|-------|
| Project ID | `rallymatch` (owner: the Google account used for `firebase login` / `gcloud auth login`) |
| Android package | `com.kortagel.app` (changed from `com.rallymatch.app` on 2026-11-08 — that name was already taken on Google Play, see ADR-015) |
| Config files | `rallly_flutter/lib/firebase_options.dart`, `rallly_flutter/android/app/google-services.json` — **gitignored** (GitHub secret scanning flagged the keys in commit `489ab8f`). Regenerate with `flutterfire configure`; placeholder template at `lib/firebase_options.dart.example` |
| Keys console | https://console.cloud.google.com/apis/credentials?project=rallymatch (sign in as the owner account) |

### Web hosting (PWA)

| Item | Value |
|------|-------|
| Domain | **https://kortagel.com** (bought 2026-10-25) — custom domain on the default `rallymatch` site; `www.kortagel.com` redirects to the apex |
| Site | `rallymatch` → https://rallymatch.web.app (Spark/free plan, the project's default site). Keeps working after the domain is connected, but share/install from kortagel.com. A separate `macagel` site was planned but never created |
| Config | `rallly_flutter/firebase.json` → `hosting` (serves `build/web`, SPA rewrite to `index.html` for GoRouter, `no-cache` on `index.html` / service worker / bootstrap / manifest) + `rallly_flutter/.firebaserc` |
| Deploy | `flutter build web --release && firebase deploy --only hosting` (from `rallly_flutter/`) |

Before the web build works end to end: create a new **browser** API key restricted to `https://kortagel.com/*`, `https://www.kortagel.com/*` and `https://rallymatch.web.app/*` (see below), and in Supabase → Authentication → URL Configuration set **Site URL** to `https://kortagel.com` and add `https://kortagel.com/**` and `https://rallymatch.web.app/**` to Redirect URLs (keep `io.supabase.rallly://login-callback/`). `authRedirectUrl` uses the page's own origin, so no code change is needed per domain.

#### Connecting kortagel.com (one-time)

Custom domains and their SSL certificates are free on the Spark plan — no Blaze upgrade needed. Use **Hosting** (Build → Hosting), not **App Hosting**: App Hosting is for server-rendered apps and asks for Blaze; this static Flutter build doesn't need it.

1. Firebase Console → Hosting → site `rallymatch` → **Add custom domain** → `kortagel.com`. Firebase shows a TXT record (ownership) and A record(s) — add them at the registrar's DNS panel, deleting any existing A/AAAA/parking records for `@`.
2. Add custom domain again → `www.kortagel.com` → choose **Redirect to kortagel.com**; add the CNAME/A records it shows.
3. Wait for status "Connected" (DNS can take up to 24h; the SSL certificate is issued automatically afterwards). If the domain then shows Firebase's **"Site Not Found"** page while another domain on the same site works, run `firebase deploy --only hosting` again — the new domain only picks up content on the next release (hit on kortagel.com, 2026-10-26). The Hosting dashboard card lists only the first few domains; use "View all N domains" to find the rest.

Cloudflare DNS (registrar for kortagel.com): A `@` → `199.36.158.100`, TXT `@` → `hosting-site=rallymatch`, CNAME `www` → `rallymatch.web.app`, all **DNS only** (grey cloud) — the orange proxy breaks Firebase verification and certificate minting. Ignore Cloudflare's "Proxying is required" banner.
4. Do the Supabase URL + browser-key steps above, then `flutter build web --release && firebase deploy --only hosting`.

`web/index.html` hardcodes `https://kortagel.com/` in `canonical`, `og:url` and `og:image` (link previews need an absolute image URL); the result-share text (`shareText` in the ARB files) ends with `kortagel.com`.

### API key restrictions

Firebase client keys aren't real secrets, but they must be restricted so a key copied from git history is useless elsewhere. The project had three auto-created keys, all with a Firebase-only API allowlist. State as of 2026-09-21:

| Key | State |
|-----|-------|
| Android | active — restricted to package `com.kortagel.app` + the debug, upload and Play app-signing SHA-1s. Since 2026-11-08 this is the key auto-created by Firebase for the new app (name ends `…aGgE`, Firebase-only API allowlist); the old key (`…RjlA`, package `com.rallymatch.app`) is obsolete and can be deleted once the Play build is verified |
| iOS | **deleted 2026-09-21** (was unrestricted and exposed in commit `489ab8f`). No iOS Xcode project existed. |
| Browser | **deleted 2026-09-21** (same reason). No web domain existed; `flutter run -d chrome` has no working Firebase key until a new one is created. |

Deleted keys can be restored for ~30 days with `gcloud services api-keys undelete`. When iOS or web is set up, create a **new** key restricted from day one (iOS bundle ID / HTTP referrers), via `flutterfire configure` or the Console, and never reuse the deleted ones (they are in git history).

Key IDs and fingerprint values are deliberately not recorded here. Look up key IDs with `gcloud services api-keys list --project=rallymatch --format="table(displayName,uid)"`, and see what the Android key allows with `gcloud services api-keys describe <KEY_ID> --project=rallymatch --format="yaml(restrictions.androidKeyRestrictions)"`.

SHA-1 fingerprints the Android key allows, and where each comes from (`keytool` is in `C:\Program Files\Android\Android Studio\jbr\bin\` and is not on PATH):

| Certificate | How to get its SHA-1 |
|-------------|----------------------|
| Debug (this PC) | `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android` |
| Upload | `keytool -list -v -keystore rallly_flutter/android/upload-keystore.jks -alias upload` (password is in `rallly_flutter/android/key.properties`). **Regenerated on the MacBook 2026-10-11** (the Windows keystore was lost); the new SHA-1 was added to the Android key the same day. Backed up in Google Drive. |
| **Play app signing** | Play's real app-signing SHA-1 is `E3:54:EC:…:4F:DA:03` (SHA-256 `CE:66:83:…:90:45`), read with `apksigner verify --print-certs` from the base.apk of a Play-installed copy (`adb shell pm path com.kortagel.app` → `adb pull`). ✅ on the Android key since 2026-12-15. The `6D:37:A8:…:63:F7` recorded on 2026-11-22 is **not** Play's signing cert (origin unknown, kept on the key for now): until 2026-12-15 every Play install got 403 from Firebase Installations, so no FCM token, no push and no analytics — see bugs.md 2026-12-15. Always check against a Play-installed APK, not the console text |

A different PC has a different debug keystore, so its debug builds are blocked until that machine's SHA-1 is added too. The MacBook's (M1 Pro) debug SHA-1 was added on 2026-10-03 via Cloud Console. On macOS, `keytool` is at `/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/keytool`.

#### ✅ Re-done 2026-12-15: Play's real app-signing SHA-1 added (2026-11-22 attempt used the wrong cert; steps kept for a re-sign)

Repeat only if Play's app-signing key changes (e.g. a key upgrade/re-sign). Google Play re-signs every build it distributes (internal-testing track included) with its own certificate, so if that key changes, Play-installed builds carry a SHA-1 the Android key does not allow. Firebase calls from those builds fail with `403 Requests from this Android client application … are blocked`, while sideloaded builds signed with the debug/upload key keep working — so it stays invisible until testers install from Play.

1. Get the SHA-1 Play really signs with from a **Play-installed** copy, not from console text (the 2026-11-22 value copied from the console was wrong): `adb shell pm path com.kortagel.app` → `adb pull <base.apk>` → `apksigner verify --print-certs base.apk` (SHA-1 for the key, SHA-256 for `assetlinks.json`). Play Console → App integrity → Play app signing → *App signing key certificate* should show the same value.
2. Add it to the Android key. Pass every fingerprint currently on the key (the update sets the whole list; lowercase hex, no colons). Today that is four: debug, upload, Play (`E3:54…`) and the stale `6D:37…`, which can be dropped once confirmed unused:

   ```bash
   KEY_ID=$(gcloud services api-keys list --project=rallymatch --filter="displayName:Android" --format="value(uid)")
   gcloud services api-keys update "$KEY_ID" --project=rallymatch \
     --allowed-application=sha1_fingerprint=<DEBUG_SHA1>,package_name=com.kortagel.app \
     --allowed-application=sha1_fingerprint=<UPLOAD_SHA1>,package_name=com.kortagel.app \
     --allowed-application=sha1_fingerprint=<PLAY_SHA1>,package_name=com.kortagel.app \
     --allowed-application=sha1_fingerprint=<STALE_6D37_SHA1>,package_name=com.kortagel.app
   ```

   Or in the Console: Credentials → Android key → Application restrictions → Add an item.
3. Install from the Play track, restart the app and confirm: no `403` from `Firebase-Installations` in `adb logcat`, and a fresh `push_tokens` row for that account. Then update the table above.

## Account deletion

Profile -> "Hesabi sil" (`delete_account_dialog.dart`) -> `dataService.deleteAccount()` -> RPC `delete_my_account` (ADR-014). Setup: run `docs/migrations/2026-10-31_delete_account.sql` in the Supabase SQL editor; until then the button fails with "Hesap silinemedi". Web request page (email-based, for people without the app): `https://kortagel.com/delete-account/`, used as the "Data deletion" URL in Play Console -> App content -> Data safety.

Test with a throwaway Gmail `+` alias account, never a real one. Afterwards `select count(*) from matches where player1_id = '<uuid>' or player2_id = '<uuid>'` (and messages, notifications, reviews, push_tokens, profiles) must all be 0.

## Moderation (reports) — ADR-020

In-app "Report" (profile and chat ⋮ menu, long-press a received message, lobby invite screen) inserts a row into `reports` (`docs/migrations/2026-12-13_reports.sql`; app flag `kReportsTable`). Clients can only insert, so reports are read in the dashboard only. Play expects us to act on them, so:

- **Daily:** Supabase → Table editor → `reports`, filter `status = open`, newest first. `message_text` is a server-side copy of the reported message (kept even if the message or account is deleted later); `lobby_id` points at the reported lobby; `reported_id` → `profiles`.
- **Act within 24h:** depending on the case, delete the content (the `messages` row, or clear `lobbies.notes` / close the lobby), or remove the account. To remove it, run the normal delete flow as that user in the SQL editor (same cleanup and notifications as in-app deletion):
  ```sql
  BEGIN;
  SELECT set_config('request.jwt.claims', json_build_object('sub', '<reported uuid>', 'role', 'authenticated')::text, true);
  SELECT public.delete_my_account();
  COMMIT;
  ```
  Repeat offenders from new accounts: also block the email in Authentication. A report the reporter only needs protection from: suggest they block (the app offers it right after reporting).
- **Then set `status`** to `actioned` or `dismissed`.
- Optional, not built: email on new report via a Database Webhook on `reports` INSERT → n8n → email.

## Profile location backfill (one-off)

**Done 2026-11-29.** Legacy `profiles.location` free text that `parseTrLocation()` can't read left those players without a map marker. Applied: `docs/migrations/2026-11-29_backfill_profile_location_applied.sql` — an explicit 10-row map (the whole table was only 25 rows, 20 distinct values, so every change was listed rather than derived). Canonical locations went 4 → 14 rows. Old values are in `profiles_location_backup_20261129` with the value written next to them; the rollback is in the file's header. **Dropped 2026-12-06.** Still unreadable, by design: 5 empty, "Baku" ×2, "cyprus kyrenia", bare "istanbul", "Ata mah Ankara", "Kardelen mah Ankara". The method (survey first, explicit map when the data is small enough to read) is ADR-018 in `decisions.md`; the generic rule engine written first was deleted unrun.

**Abroad locations, 2026-12-06:** the app now reads `"<city>, <ISO2>"` and `"<city>, KKTC"` (see CLAUDE.md → Locations). `docs/migrations/2026-12-06_backfill_abroad_locations_applied.sql` rewrote `"cyprus kyrenia"` → `"Girne, KKTC"` and `"Baku"` ×2 → `"Baku, AZ"` (backup `profiles_location_backup_20261206`, drop by 2027-01-31). **Applied 2026-12-06** (3 rows); file renamed `*_applied.sql`.

## Email (Resend + Supabase SMTP)

Login/signup codes are sent by Supabase Auth through Resend. Set up 2026-10-31.

| Item | Value |
|------|-------|
| Resend domain | `kortagel.com`, region **eu-west-1** (Ireland). **Pro since 2026-12-15** ($20/month, renews on the 15th): 50,000 emails/month, no daily limit, extra $0.90/1,000. Was Free (100/day, 3,000/month) until then |
| DNS (Cloudflare) | Resend's records: TXT `resend._domainkey` (DKIM), CNAMEs `send` and `rsend` (sending, **DNS only** — a proxied CNAME breaks verification), TXT `_dmarc` = `v=DMARC1; p=none; rua=mailto:support@kortagel.com` (added 2026-12-06 — it had been missing since setup, see bugs.md → "Login code lands in Junk"). Reports go to support@ → the owner's Gmail; after ~2 clean weeks move to `p=quarantine`. Receiving: Cloudflare Email Routing is on (MX `route1-3.mx.cloudflare.net`); rule `support@kortagel.com` → the owner's Gmail (active), catch-all disabled. `support@` is the contact address on the privacy policy and `/delete-account/` page. `noreply@` has no inbox |
| Supabase → Authentication → Emails → SMTP | Custom SMTP **on**: host `smtp.resend.com`, port `465`, user `resend`, password = a Resend API key with Sending access to kortagel.com (stored only in Supabase), sender `noreply@kortagel.com`, name `Korta gel!` |
| Rate limit | Authentication → Rate Limits → "Rate limit for sending emails": keep it well above the default (e.g. ~100/hour) or a launch day hits it |
| Templates | **Confirm sign up** (new users) and **Magic link or OTP** (existing users) must contain `{{ .Token }}`: the app's OTP screen only takes a typed code. Keep them link-free (no `{{ .ConfirmationURL }}`) — a supabase.co link in a kortagel.com mail hurts deliverability |
| OTP length | Supabase → Authentication → Sign In / Providers → Email → **Email OTP length** must equal `_codeLength` in `auth_screen.dart`. App builds up to 1.0.0 (6) expect **8**; from 1.0.0 (7) the app expects **6**. **Set to 6 on 2026-12-12** (right after 1.0.0 (7) went live on Alpha, 20:57); builds up to (6) can no longer sign in. The web build (kortagel.com) was **not** redeployed in the same sitting and kept asking for 8 digits for about an hour, so web sign-in was broken until it was redeployed from main `5175043` on 2026-12-12 ~22:00 (checked: live `main.dart.js` says "6 haneli kod"). Whenever the OTP length changes, deploy web in the same sitting — step 4 below. Expiry (`Email OTP expiration`) is 3600 s |

**Changing the OTP length (8 → 6, rollout order).** The setting is server-wide and each build hard-codes its box count, so whichever side changes first breaks the other until both match. Order:
1. Before sending the build with the new length for review, turn on Play Console → Publishing overview → **Managed publishing**, so the approved release waits for a click instead of going live on its own (turning it on mid-review doesn't hold that release).
2. Upload 1.0.0 (7) (6 boxes) to the same track(s) as the 8-box builds and let it pass review. Nothing changes for users yet.
3. Click **Publish** on the release, and once Play Console shows it as available on the track, set Email OTP length to **6** and Save. From then on every new code is 6 digits; 8-digit codes sent earlier still verify on old builds until they expire, but the new build needs a fresh code (Resend). Between Publish and the flip nobody is locked out (old builds and the 8-digit setting still match); after the flip, sign-in only works on the new build — acceptable on the closed Alpha track, say it in the tester notes.
4. Sign in once on the new build with a `+` alias to confirm. Testers still on 1.0.0 (6) or older see 8 boxes but get 6-digit codes — they must update (tell them in the release notes / tester group). Web (kortagel.com) has the same screen: `flutter build web --release && firebase deploy --only hosting` in the same sitting as the flip; an open tab or installed PWA may keep the cached 8-box build until it reloads.

Test a new signup without a new inbox: a Gmail `+` alias (`name+test1@gmail.com`) is a different user in Supabase but lands in the same inbox. Delivery problems show in Resend → Emails and Supabase → Logs → Auth, not in the app (it only shows a generic error).

## Lobby invite links

`https://kortagel.com/l/<lobbyId>` (`lobbyLink()` in `lib/config/app_links.dart`) is shared from the lobby card (share button beside Join) and the organiser's manage sheet ("Davet linkini paylaş"). Route `AppRoutes.lobby` → `LobbyLinkScreen`.

- **Signed out** it is a public preview (RLS lets anon read public open/full lobbies) with "Kaydol ve katıl". The link is kept in `_pendingLobbyLink` (`app_router.dart`) through OTP and the signup wizard; the redirect sends the player back to it instead of /home.
- **Signed in** it shows the same Join / Manage / state button as the Match-tab card. Past, closed, private or unknown lobbies show "Bu lobi artık açık değil".
- **Web** uses path URLs (`usePathUrlStrategy()` in `main.dart`); Firebase Hosting rewrites every path to `index.html`.
- **Android App Links**: intent filter for `https://kortagel.com/l/` in `AndroidManifest.xml`, verified against `web/.well-known/assetlinks.json` (served by Hosting — `firebase.json` no longer ignores dot-folders). It must list the SHA-256 of every certificate that signs an installed build:

| Certificate | In assetlinks.json |
|-------------|--------------------|
| Debug (dev MacBook) | ✅ `71:9F:2E:…:40:B7` |
| Upload key | ✅ added 2026-10-31, deployed 2026-11-22. Keystore lives at `android/app/upload-keystore.jks`; `key.properties` must say `storeFile=app/upload-keystore.jks` (resolved from `android/`) |
| Play app signing | ✅ `CE:66:83:…:90:45` added and deployed 2026-12-15 (phone: `kortagel.com: verified`). The `09:AA:8B:…:63:AA` added 2026-11-22 is not Play's signing cert (same mix-up as the SHA-1 above), so until then app links opened in the browser on Play installs |

After changing `assetlinks.json`: `flutter build web --release && firebase deploy --only hosting`, check `https://kortagel.com/.well-known/assetlinks.json` returns the JSON, then on a device `adb shell pm verify-app-links --re-verify com.kortagel.app` and `adb shell pm get-app-links com.kortagel.app` → `kortagel.com: verified`. Until then Android opens the links in the browser (the web app), not the app.

WhatsApp link previews show the generic Kortagel card from `web/index.html`: the site is static, so per-lobby previews would need a server function.

## Push notifications (FCM, Android)

A push goes out for every new row in `notifications` (match requests, accept/decline, results — written by the app or n8n) and in `messages`.

```
app (push_service.dart) ── register_push_token RPC ──▶ push_tokens
notifications / messages INSERT ── Database Webhook ──▶ edge function `push` ── FCM HTTP v1 ──▶ device
```

- **App**: `PushService.register()` runs when MainShell has loaded (signed in, profile saved): asks for permission (Android 13+), saves the token through `register_push_token`. Sign-out calls `unregister()` first. A tapped push opens Messages or Bildirimler (`tab` in the FCM data → `shellTabForPush`). With the app open Android shows nothing; `onMessage` refreshes the data instead. Status-bar icon `res/drawable/ic_notification.xml`, colour `ic_launcher_background`.
- **DB**: `docs/migrations/2026-10-31_push_tokens.sql` — table with RLS and no policies; the app only goes through the two SECURITY DEFINER RPCs (a phone that switches accounts moves its token to the new player).
- **Edge function**: `supabase/functions/push/index.ts`. JWT verification **off**; it checks the `x-push-secret` header instead. Removes tokens FCM reports as gone. One notification per chat partner (Android `tag`).

### One-time setup
1. Supabase → SQL editor: run `docs/migrations/2026-10-31_push_tokens.sql` and `docs/migrations/2026-10-31_notify_requester.sql` (without the second, accept/decline notices to the requester are refused by RLS — no row, no push).
2. Firebase console → Project settings → Service accounts → **Generate new private key** (JSON). It's a password-level secret: never commit or paste it anywhere but step 4.
3. Supabase → Edge Functions → **Deploy a new function → Via editor**: name `push`, paste `supabase/functions/push/index.ts`, deploy. In the function's settings turn **Verify JWT off**.
4. Edge Functions → **Secrets**: `FIREBASE_SERVICE_ACCOUNT` = the whole JSON file content; `PUSH_WEBHOOK_SECRET` = a random string (`openssl rand -hex 24`).
5. Database → **Webhooks** → create two: table `notifications`, event **Insert**, type **Supabase Edge Functions** → `push`, POST; add HTTP header `x-push-secret` = the same random string. Same again for table `messages`.
6. Install a build with `firebase_messaging`, open it, allow notifications. `select * from push_tokens` should show the device.

Debug: Edge Functions → `push` → Logs/Invocations (each call returns `sent` / `removed` / `failed` or why it skipped); Database → Webhooks shows delivery status.

### Not covered yet
- The in-app notification preferences (`NotificationPreferencesScreen`) live only in memory, so the function can't honour them — every notification row is pushed.
- No web push and no iOS (no app); no banner while the app is in the foreground.

## Analytics (Firebase) — funnel events

All events go through `lib/services/analytics_service.dart` (fire-and-forget, errors swallowed; no-op when Firebase didn't start). `setUserId` is the Supabase user uuid, set on every auth state change in `app_router.dart` — never an email or phone. Screen views come from `FirebaseAnalyticsObserver` on the router.

| Event | Params | Logged in |
|-------|--------|-----------|
| `otp_requested` | `flow` = signup / login | `auth_screen.dart` after `signInWithOtp` succeeds |
| `otp_verified` | `flow` | `auth_screen.dart` after `verifyOTP` succeeds. The gap from `otp_requested` is the email-delivery drop-off |
| `sign_up` | `method` = email_otp | `signup_screen.dart` after the profile upsert |
| `login` | `method` = email_otp | `auth_screen.dart`, an account with a complete profile — from either button ("Get started" skips the wizard for returning players, so it never logs `sign_up`) |
| `match_requested` | `format`, `opponent_type` = registered / guest | `DataService.sendMatchRequest` |
| `match_request_responded` | `response` = accepted / declined | `DataService.respondToMatchRequest` |
| `lobby_created` | `sport`, `format`, `skill_level` | `open_lobby_screen.dart` |
| `lobby_joined` | `sport`, `source` = list / link | `DataService.joinLobby` |
| `result_submitted` | `opponent_type`, `outcome` = win / loss | `log_result_screen.dart` |
| `result_confirmed` / `result_disputed` | — | `DataService.confirmResult` / `disputeResult`. `result_confirmed` = a played match (North Star) |
| `message_sent` | — | `DataService.sendMessage` |
| `share` | `content_type` = result_card / lobby, `status` = success / dismissed / unavailable / copied | `result_card_screen.dart`, `lobby_actions.dart` |
| `push_permission` | `status` = authorized / denied / … | `push_service.dart`, answer to the Android 13+ prompt |
| `push_opened` | `tab` = alerts / messages | `push_service.dart`, a push was tapped |
| `lobby_link_opened` | `signed_in` = yes / no | `lobby_link_screen.dart`. Invite loop: `share` (lobby) → `lobby_link_opened` → `sign_up` → `lobby_joined` (source = link) |

Param values are canonical (Turkish data values, ADR-011), never localized labels. Add new events as a typed method on `AnalyticsService`, not as a raw `logEvent` call in a screen.

## Microsoft Clarity (session recording, Android/iOS only) — ADR-017

- Release log (Closed testing - Alpha, targets 178 countries incl. Türkiye):
  - **1.0.0 (2)**: versionCode 2, first build with Clarity; sent for review 2026-11-22.
  - **1.0.0 (3)**: went live on Alpha 2026-11-23.
  - **1.0.0 (4)**: il/ilçe location picker, release notes en-US + tr-TR; sent for review 2026-11-25.
  - **1.0.0 (5)**: map centres on the profile's district, hides unfinished "New Player" profiles, localized auth errors, surname required in Edit profile, "Merkez" shown as the province, Clarity consent per person + app-wide masking; sent for review 2026-11-29.
  - **1.0.0 (6)**: 12 UI languages (picker in Profile + landing, Arabic RTL), worldwide location picker (country → city, KKTC) with correct map position abroad, small-screen layout fixes; release notes en-US + tr-TR in `docs/release_notes/1.0.0-6.txt`; sent for review 2026-12-06.
  - **1.0.0 (7)**: 6-digit sign-in code (was 8) + server-side paging of players/inbox/chat/notifications (PR #44); release notes en-US + tr-TR in `docs/release_notes/1.0.0-7.txt`. The 2026-12-06 build was never uploaded; rebuilt from main `182327f` and sent for review on the Alpha track 2026-12-12 (full rollout). Managed publishing is now **off**, so it goes live as soon as review passes. Approved and available to Alpha testers 2026-12-12 20:57; Supabase Email OTP length switched 8 → 6 the same evening. Verified on a phone with (7): a 6-digit code arrived and sign-in worked.
  - **1.0.0 (8)**: landing screen cleanup (PR #47: short copy in 12 languages, readable type, tappable Privacy Policy link, duplicate sign-in button removed); release notes en-US + tr-TR in `docs/release_notes/1.0.0-8.txt`; built from main `5175043` + version bump, sent for review on the Alpha track 2026-12-12 (full rollout, managed publishing off); approved and available to testers 2026-12-12 22:12.
  - **1.0.0 (9)**: PR #50 fixes (inbox Turkish search, past-time block on "Maç Başlat"/lobby and at send in the match request sheet, Log Result starts without an opponent, result notification rewritten after confirm/dispute); release notes en-US + tr-TR in `docs/release_notes/1.0.0-9.txt`; built from main `ab998f5` + version bump, sent for review on the Alpha track 2026-12-12; web (kortagel.com) deployed from the same commit the same evening. Approved and published 2026-12-13.
  - **1.0.0 (10)**: "Maç Başlat" redesign (PR #53: collapsing player picker, court dropdown, court type Açık/Kapalı/Fark etmez stored in `matches.court_type`); release notes en-US + tr-TR in `docs/release_notes/1.0.0-10.txt`; built from main `bf762dd` + version bump, sent for review on the Alpha track 2026-12-13; web deployed from the same commit.
  - **1.0.0 (11)**: Play UGC requirements (PR #56 Terms of Use acceptance, PR #58 block + report, ADR-019/020; migrations terms_accepted_at, blocks, reports applied 2026-12-13 and verified); privacy policy gained block/report lines (13 Dec 2026); release notes en-US + tr-TR in `docs/release_notes/1.0.0-11.txt`; built from main `be93cd9` + version bump, sent for review on the Alpha track 2026-12-13 (100%, managed publishing off) together with a new content-rating questionnaire (Social; block + report = Yes, chat moderation = No; Germany USK 16+ → 12+, others unchanged); web (kortagel.com, privacy + terms pages) deployed from the release branch the same evening. Production access applied for 2026-12-14 00:00 (Dashboard → Apply for production; Google says usually ≤7 days, answer by email to the account owner). Answers summarised in `tasks/todo.md` → closed-test feedback log.
  - **Production 1.0.0 (11)**: production access granted 2026-12-15. Same bundle as Alpha (11), promoted from the library; sent for review 2026-12-15 with **managed publishing on** (approved release waits for a manual Publish); **approved and published the same day (2026-12-15)** — first public release. Countries: all 178 listed + "rest of world". Full rollout (Play allows no staged rollout on a first production release; use staged rollout from the next update). Release notes en-US + tr-TR in `docs/release_notes/1.0.0-11-production.txt`. Before sending: Play signing fingerprints fixed (bugs.md 2026-12-15, PR #60) and a partial smoke test recorded in `docs/test-senaryolari.md`.
  - **1.0.0 (12)**: Açık Maçlar tab, own vs others, filter/sort, no "lobi" (PR #61); legal pages without "lobi" (PR #62); open-match roster = players needed 1–3 (PR #63, ADR-021); typed court names with city suggestions, "did you mean", city filter (PR #64, ADR-022); "Maç Başlat" opponent picker in a bottom sheet (PR #65). Migrations no_lobi_wording, lobby_players_needed and court_city applied 2026-12-26/27 before any build that needs them. Release notes en-US + tr-TR in `docs/release_notes/1.0.0-12.txt`; built from main `d44b80b` + version bump; web (kortagel.com) deployed from the same code 2026-12-27 (live bundle hash checked). Uploaded to Production and sent for review 2026-12-27 as a **staged rollout at 20%** (4 of 18 active installs) with **managed publishing on** — once approved it waits for a manual Publish, then raise the rollout to 100% in Production → Releases. Bundle signed by the upload key (SHA-1 `1C:B2:…:91:71`).
  - **Web only, 2026-12-27**: full name capped at 50 characters on signup and Edit profile (PR #67). kortagel.com deployed from main `a42136e` the same evening (live `main.dart.js` hash matches the local build). Not on Play yet: it goes into **1.0.0 (13)**, to be built once (12) is approved and published.
  - **Old "lobi" notifications reworded, 2026-12-27**: `docs/migrations/2026-12-27_reword_old_lobi_notifications_applied.sql` (10 join-request rows, backup `notifications_lobi_backup_20261227`, drop by 2027-01-31). Builds ≤ (11) still write "… lobine katılmak istiyor": **re-run the script once (12) is at 100%** and most installs have updated.
  - The privacy policy with the Clarity text was deployed before the first of these.
- Uploading: every new upload needs a higher `+N` in `pubspec.yaml`; Play rejects a bundle whose code is already used, and a draft that still includes the previous bundle fails with a "shadowed by higher version code" error until the old one is removed from it. The Play upload field can't be driven from the in-app browser (the page blocks fetching local files), so the `.aab` is dragged in by hand.
- Play developer profile (privacy): account declared **non-trader** on 2026-11-25 (as a trader, EU DSA rules show the legal name, address and phone publicly). Public developer email is `support@kortagel.com`. Keep personal names and numbers out of public fields (the developer name, the profile phone, the privacy policy, which names the data controller only as "L. Garaylı"). If the app ever earns money (paid features, ads, in-app purchases), the account has to be switched back to trader.

- Code: `lib/services/clarity_service.dart`, `lib/config/clarity_config.dart` (`clarityProjectId`, empty = feature off), consent dialog `lib/widgets/clarity_consent_dialog.dart`, switch in `lib/screens/privacy_settings_screen.dart`. Pref key `clarity_consent`.
- Project **Korta gel** (type Android app, created 2026-11-22), Project ID `zhrf8ym7ju`, Masking set to **Strict**. Dashboard: clarity.microsoft.com/projects/view/zhrf8ym7ju
- Setup steps if the project ever has to be recreated: clarity.microsoft.com → New project → type **Android app** → Settings → copy the Project ID into `clarityProjectId` → set Masking to **Strict** → ship a build. Sessions appear 30 min – 2 h after capture. Check on a debug device: say "İzin ver", use the app, then look for the live session; filter logs on `[Clarity]`.
- Data safety form: on 2026-11-22 *App activity → App interactions* was added (collected, required, purpose Analytics, not shared); *Approximate location* and *Device or other IDs* already had Analytics. Saved in Play Console; Publishing overview (2026-11-22) listed only the release as a pending change, so the form was not waiting for review. Original plan for Clarity, all marked **optional** and **not shared** (Microsoft acts as our processor): *App activity → App interactions*, *Device or other IDs*, *Approximate location* (derived from IP). Purpose: Analytics. Data is encrypted in transit. Re-check the wording in the console before submitting.
- Privacy policy `web/privacy/index.html` mentions Clarity in the data list and the provider list (TR + EN). Keep it in sync if the masking or consent behaviour changes.

## External Resources

| Resource | URL |
|----------|-----|
| InstrumentSerif Font | Google Fonts |
| Plus Jakarta Sans | Google Fonts |

## Figma MCP

| Key | Value |
|-----|-------|
| Account | leyla.garayli@gmail.com |
| Team | Lei La's team (Starter plan) |
| Seat | View (read-only) |
| Token scope | Read only — write-back unavailable on free plan |
| Token storage | Environment variable `$env:FIGMA_TOKEN` in local scripts only — never commit |

## Connected Devices

| Device | ID |
|--------|----|
| SM A566B (Android 16) | `R5CY41DEJZZ` |

---

## NTRP rating (`profiles.ntrp_rating`) — how it is set and changed

Checked 2026-12-12 against the repo's Dart and SQL only (live Supabase triggers were **not** inspected).

- **Set at signup from the self-reported level** via `ntrpBySkillLevel` in `lib/config/profile_options.dart`: Başlangıç **2.0**, Orta Seviye **3.5**, İleri Seviye **4.5**, Uzman **5.5**. So in practice NTRP is one of four values, not a continuous scale.
- **3.0 is only a fallback**: the DB column default (`supabase_schema.sql`) and the client's "no value" fallback (`_playerFromRow`, `_fetchMyNtrp`, guest players). A finished profile never has it unless the level map says so.
- **The only thing that changes it is Edit profile**: `DataService.updateMyProfile()` (`data_service.dart`, `if (levelChanged) 'ntrp_rating': ntrpBySkillLevel[...]`) resets it to the new level's map value, and **only when the level actually changed**. Editing the bio keeps the value.
- **Match results do NOT change it.** `log_result_screen.dart` writes a fixed `rating_delta` (+12 winner / -8 loser) to the `matches` row; it is only displayed as "points" and is never added to `ntrp_rating`. No automatic rating update (Elo-style) exists in the repo. `wins` / `win_rate` / `matches_played` have no update logic in the repo's SQL either — unverified whether a live trigger maintains them.
- **Skill label** (`Player.skillLabel`, `models.dart`): >= 4.5 İleri Seviye, >= 3.0 Orta Seviye, else Başlangıç. Uzman (5.5) has no label of its own.
- **Match compatibility %** (`_playerFromRow`, ADR in `decisions.md`): `100 - |their NTRP - mine| * 40`, clamped 0-100. Because NTRP has ~4 values, many players tie on the same score.

---

## Supabase Table Schemas

### `matches`
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid | PK, default `gen_random_uuid()` |
| `player1_id` | uuid | Requester — FK → `profiles.id` (NOT auth.users) |
| `player2_id` | uuid | Opponent — nullable (mock IDs not UUIDs, see ADR-005) |
| `date_time` | timestamptz | NOT NULL |
| `court` | text | NOT NULL |
| `status` | enum | `'pending'` \| `'confirmed'` \| `'completed'` \| `'cancelled'` |
| `format` | enum | `'singles'` \| `'doubles'` |
| `winner_id` | uuid | nullable FK → `profiles.id` — set on match completion |
| `sets` | jsonb | nullable — set scores |
| `rating_delta` | real | nullable |
| `opponent_name` | text | nullable — unregistered opponent display name |
| `opponent_phone` | text | nullable — unregistered opponent phone (min 10 digits) |
| `lobby_id` | uuid | nullable FK → `lobbies.id` — set when the row is a lobby join request (lobby v2) |
| `court_type` | text | nullable, CHECK `outdoor` / `indoor` / `any` — set by "Maç Başlat" (2026-12-13, `2026-12-12_match_court_type_applied.sql`); NULL = not asked (older rows, lobby joins, request sheet). App writes it while `kMatchCourtTypeColumn` is true |
| `city` | text | nullable city key ("İstanbul, TR", "Baku, AZ", "Girne, KKTC"). Set by trigger `match_set_city_trg` (lobby's city for lobby requests, else player1's); never sent by the app. Added by `2026-12-27_court_city_applied.sql` — applied 2026-12-27 (ADR-022) |
| `created_at` | timestamptz | auto |
| `updated_at` | timestamptz | auto |

### `lobbies`
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid | PK, default `gen_random_uuid()` |
| `creator_id` | uuid | FK → `auth.users`, NOT NULL |
| `sport` | text | `'Tenis'` \| `'Padel'` \| `'Badminton'` \| `'Squash'` |
| `skill_level` | text | `'Her seviye'` \| `'Başlangıç'` \| `'Orta Seviye'` \| `'İleri Seviye'` |
| `date_time` | timestamptz | NOT NULL |
| `court` | text | NOT NULL |
| `notes` | text | nullable |
| `is_public` | bool | NOT NULL, default true |
| `status` | text | `'open'` \| `'full'` \| `'closed'` \| `'cancelled'`, default `'open'` (closed/full via lobby v2 migration) |
| `format` | text | `'singles'` \| `'doubles'`, default singles (lobby v2) |
| `players_needed` | smallint | nullable, CHECK 1–3: roster size chosen by the organiser; NULL → `format` rule (doubles 3 / singles 1). Added by `2026-12-27_lobby_players_needed_applied.sql` — applied 2026-12-27 (ADR-021) |
| `pending_count`, `accepted_count` | int | trigger-maintained, never written by the app (lobby v2) |
| `city` | text | nullable city key, `city_key(creator's location)`. Set by trigger `lobby_set_city_trg` (client value ignored); NULL on older rows (the 7 open/full lobbies at apply time were backfilled). Added by `2026-12-27_court_city_applied.sql` — applied 2026-12-27 (ADR-022) |
| `created_at` | timestamptz | auto |
RLS: anyone can SELECT where `is_public=true AND status IN ('open','full')` (creator sees all own); only `creator_id=auth.uid()` can INSERT/UPDATE.

**Court suggestions (applied 2026-12-27, ADR-022):** `city_key(loc)` (IMMUTABLE) maps `profiles.location` to a city key: `"<İlçe>, <İl>"` -> `"<İl>, TR"`, `"<city>, <ISO2>"` / `"<city>, KKTC"` unchanged, else NULL. `court_suggestions(p_limit int DEFAULT 30)` (SECURITY DEFINER, `authenticated` only) returns `{city, courts}` for the caller's city: public/own lobbies, own matches, and other players' matches only when >= 2 different players used the name; `'Belirtilmedi'` excluded. Rows with NULL city are resolved on the fly. File: `docs/migrations/2026-12-27_court_city_applied.sql` (applied 2026-12-27, incl. the open-lobby backfill).

### `messages`
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid | PK |
| `sender_id` | uuid | FK → `profiles.id` |
| `receiver_id` | uuid | Nullable FK → `profiles.id` (see ADR-004) |
| `text` | text | |
| `timestamp` | timestamptz | |
| `is_read` | bool | default false |

---

---

## Key Dependencies (non-obvious)

| Package | Version | Purpose |
|---------|---------|---------|
| `shared_preferences` | ^2.2.0 | Persists per-tab onboarding seen-state (`onboarding_seen` key, `List<String>` of tab indices) |
| `flutter_animate` | ^4.5.0 | Fade/slide animations on cards and overlays |
| `flutter_map` | ^6.0.1 | Map screen (OpenStreetMap tiles) |

---

## Notes

- Update this file when configuration changes
- Never commit actual credentials to version control

## Local Android build (macOS)
- Android Studio's bundled JDK is **25**, which Gradle 8.14 here can't use (build fails with just `25.0.3`). Use JDK 21: `flutter config --jdk-dir <jdk21 home>` (installed at `~/development/jdk21` on the dev Mac) and `flutter config --android-sdk ~/Library/Android/sdk`, then `flutter doctor --android-licenses`.
- Flutter lives at `~/development/flutter/bin` and isn't on PATH by default.
- A build also needs the gitignored `android/app/google-services.json` and a real `lib/firebase_options.dart` (the `.example` placeholders `YOUR_API_KEY` fail at startup).
- `flutter run -d web-server --web-port 8099` serves the web build; a stale server on 8080 once showed old code — check `lsof -iTCP:<port>` when "nothing changed".
