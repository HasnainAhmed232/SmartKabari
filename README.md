# SmartKabari

SmartKabari is an Android Flutter app for transparent scrap pickups: reference
prices, real weighed records, and a cash receipt. This repository is the shared
foundation built by Sajid for the FOC/BSCS/F23-B semester project.

- **Stack:** Flutter, Riverpod, go_router, Supabase (Postgres, Auth, Realtime).
- **Package:** `smartkabari`
- **Android application id:** `com.smartkabari.mobile`
- **Minimum Android SDK:** 24 (release APK builds against SDK 36)

## Screenshots

| Login | Customer home (light) | Customer home (dark) |
|---|---|---|
| ![Login](docs/screenshots/01-login.png) | ![Home light](docs/screenshots/02-home-light.png) | ![Home dark](docs/screenshots/03-home-dark.png) |

All three were captured from the installed release APK on an API 34 emulator,
signed in against the live Supabase project.

## What is implemented

Part A (foundation and control) is implemented:

- Kraft Ledger design system: light/dark tokens, type scale, themed widgets,
  procedural paper grain, and a debug-only gallery at `/dev/gallery`.
- Pure domain models, repository interfaces, Supabase repositories, error
  mapping, and deterministic test fakes.
- Supabase migrations `0001`–`0011`: profiles, materials/prices, bookings,
  transactions, RPCs, RLS, grants, realtime, hardening, catalogue alignment, and
  the `list_open_jobs` fix, plus an idempotent `seed.sql` and
  `supabase/tests/security_audit.sql`.
- Email/password auth, collector approval gate, role-aware route redirects,
  customer/collector shells, and placeholder routes for B/C screens.
- Customer home with reference rates, active pickup, pull-to-refresh, and
  non-blocking price errors.
- Booking detail with live table stream, timeline, item ledger, server totals,
  counterpart contact after assignment, cancel, confirm, and receipt entry.
- Unit/widget tests for money, weight, pricing, status mapping, validators,
  routing, auth errors/controller, home, and booking actions.

Catalogue, material detail, estimate, request, pickups list, receipt, profile,
and collector feature screens are intentionally placeholders owned by B and C.

## Repository layout

```text
lib/core/            theme, widgets, router, errors, formatting, DI, config
lib/domain/          enums, models, inputs, repository contracts
lib/data/supabase/   the only Supabase-aware implementations
lib/features/        A-owned screens plus B/C placeholder screens
supabase/            migrations, seed, and security audit
test/                unit tests, widget tests, and hand-written fakes
docs/                master spec, Part A/B/C work packages, screenshots
```

## Setup

1. Install Flutter stable and the Android toolchain.
2. Copy `config/dev.example.json` to git-ignored `config/dev.json` and fill in
   the Supabase project URL and publishable key. Never commit that file.
3. Apply the database objects in filename order:
   `supabase/migrations/0001_*.sql` through `0011_fix_list_open_jobs.sql`, then
   `supabase/seed.sql`. Use `supabase db push` or the Supabase SQL editor.
4. Run the app:

```bash
flutter pub get
flutter run --dart-define-from-file=config/dev.json
```

`.env` is only for CLI or direct database access and is git-ignored; the app
itself reads only `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` from
`config/dev.json`.

Create accounts through the app. Collector accounts start `pending`; approve
one in SQL with:

```sql
update public.profiles
set account_status = 'active'
where id = '<collector-uuid>' and role = 'collector';
```

## Live demo project

The Supabase project is deployed and migrated through `0011`; the seed produced
8 active materials, all with current prices (hard plastic 3500, glass 200,
e-waste 15000 paisa/kg).

Demo accounts exist in the live project (emails only; passwords are never
committed to Git):

- `demo.customer@example.com`
- `demo.other@example.com`
- `demo.collector@example.com` (approved and active)

Email confirmation is enabled on the live project, so new sign-ups must confirm
their email before they receive a session. The three demo accounts above are
already confirmed; the app shows "Confirm your email, then sign in." instead of
pretending sign-up succeeded.

## Verification

Run locally:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

Current result: formatting clean, `flutter analyze` reports no issues, and
**54 tests pass**.

The live database security audit (`supabase/tests/security_audit.sql`) passes
all seven checks:

1. RLS is enabled on every public table.
2. No non-SELECT table grants exist for `anon`/`authenticated`.
3. No `anon` function execution grants exist.
4. No RLS-enabled table is missing a policy.
5. `material_current_prices` keeps `security_invoker=true`.
6. The seed reports 8 active and 8 priced materials.
7. Every price is inside the allowed range.

The cross-user API matrix was exercised against the live project: customer,
other-customer, and collector profiles; catalogue rates; cross-user booking
visibility; booking creation; duplicate accept (`BOOKING_ALREADY_TAKEN`);
start; wrong item sets; weighing 58,200 paisa; exactly one confirm/transaction;
direct table `PATCH` denied; anonymous access denied; counterpart contact only
after assignment; and cancellation. A `list_open_jobs` ambiguity found during
that run is fixed forward in `0011_fix_list_open_jobs.sql` and re-tested.

## Release build

```bash
flutter clean
flutter pub get
flutter analyze
flutter test
flutter build apk --release --dart-define-from-file=config/dev.json
```

Verified release artifact (2026-12-10):

- Path: `build/app/outputs/flutter-apk/app-release.apk`
- Size: 54,334,527 bytes (51.8 MB)
- Package: `com.smartkabari.mobile`, versionCode 1, versionName 0.1.0
- minSdk 24, targetSdk 36, launchable activity
  `com.smartkabari.smartkabari.MainActivity`
- Manifest permission: `android.permission.INTERNET`
- Installed with `adb install -r` on an API 34 x86_64 emulator; the app launched,
  signed in as the demo customer, and rendered live rates and the home shell in
  both light and dark themes with no fatal logs.
- The debug-only `/dev/gallery` route is guarded by `kDebugMode`, so it is not
  reachable in this release build.

## Known limitations

- B and C feature screens are placeholders, so the full two-role loop and the
  A7 integration pass (merge B1/C1/B2/C2/C3, realtime cross-emulator check,
  full failure-code sweep) cannot complete until their branches exist and
  merge. The `v1.0.0` tag and GitHub APK attachment wait for that pass.
- `phosphor_flutter` 2.1.0 no longer compiles on Flutter 3.50 because
  `IconData` is final. The UI uses Material vector icons with the same semantic
  names; this is a recorded deviation from master §8.3.
- `supabase/seed.sql` follows Part A Step 7 exactly: newspaper 3000, cardboard
  2200, PET 6000, hard plastic 3500, aluminium 32000, iron/steel 9000, glass
  200, e-waste 15000 paisa/kg. Master §6.12 lists different glass/hard-plastic
  prices and copper instead of e-waste; Part A's owner checklist is treated as
  authoritative for the seed.
- Email confirmation is on in the live project, contrary to master §12.1. The
  app handles this honestly, but a dashboard change is needed for open sign-up.

## Team and course

- Sajidullah Khan (4995-FOC/BSCS/F23-B) - foundation, database, auth, routing,
  booking detail/confirm, integration, release.
- Nouman - customer catalogue, estimate, request, pickups, receipt, profile.
- Hasnain - collector jobs, accept/start, weigh, earnings, profile.

Course: BS Computer Science, FOC/BSCS/F23-B, 7th Semester.
