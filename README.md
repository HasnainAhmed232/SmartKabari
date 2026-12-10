# SmartKabari

SmartKabari is an Android Flutter app for transparent scrap pickups: reference
prices, real weighed records, and a cash receipt. This repository is the shared
foundation built by Sajid for the FOC/BSCS/F23-B semester project.

- **Stack:** Flutter, Riverpod, go_router, Supabase (Postgres, Auth, Realtime).
- **Package:** `smartkabari`
- **Android application id:** `com.smartkabari.mobile`
- **Minimum Android SDK:** 24

## What is implemented

Part A (foundation and control) is implemented:

- Kraft Ledger design system: light/dark tokens, type scale, themed widgets,
  procedural paper grain, and a debug-only gallery at `/dev/gallery`.
- Pure domain models, repository interfaces, Supabase repositories, error
  mapping, and deterministic test fakes.
- Supabase migrations for profiles, materials/prices, bookings, transactions,
  RPCs, RLS, grants, realtime, plus `0009_part_a_hardening.sql`,
  `seed.sql`, and `supabase/tests/security_audit.sql`.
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
docs/                master spec and Part A/B/C work packages
```

## Setup

1. Install Flutter stable and the Android toolchain.
2. Copy `config/dev.example.json` to git-ignored `config/dev.json` and fill in
   the Supabase project URL and publishable key. Never commit that file.
3. Create the database objects in filename order:
   `supabase/migrations/0001_*.sql` through `0009_part_a_hardening.sql`, then
   `supabase/seed.sql`. Use `supabase db push` or the Supabase SQL editor.
4. Run the app:

```bash
flutter pub get
flutter run --dart-define-from-file=config/dev.json
```

Create accounts through the app. Collector accounts start `pending`; approve
one in SQL with:

```sql
update public.profiles
set account_status = 'active'
where id = '<collector-uuid>' and role = 'collector';
```

No demo auth users or fake bookings are seeded. Do not put emails or passwords
for real demo accounts in Git; use the viva/demo notes instead.

## Test and analyze

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

At the time of writing: `flutter analyze` reports no issues and the test suite
passes 54 tests.

## Release build

```bash
flutter clean
flutter pub get
flutter analyze
flutter test
flutter build apk --release --dart-define-from-file=config/dev.json
```

A release APK was built on 2026-12-10:

- Path: `build/app/outputs/flutter-apk/app-release.apk`
- Size: 54,334,499 bytes (51.8 MB)
- Package: `com.smartkabari.mobile`, versionCode 1, versionName 0.1.0
- minSdk 24, compiled and target SDK 36

The APK manifest and package identity were verified with `aapt dump badging`.
It has **not** been installed on a phone or emulator, because this machine has
no connected device and no Android Virtual Device. The debug-only
`/dev/gallery` route is guarded by `kDebugMode` and is absent from release
builds.

## Database status and limitations

- The database had not been deployed from this machine: the Supabase CLI,
  Docker, and `psql` were unavailable. Migrations and seed are written and
  committed, but the security audit and cross-user matrix must be run against
  the linked project before claiming they pass.
- B and C feature screens are placeholders, so the full two-role loop and the
  A7 integration pass cannot complete until their branches merge.
- `phosphor_flutter` 2.1.0 (the pinned version) no longer compiles on Flutter
  3.50 because `IconData` is final. The UI uses Material vector icons with the
  same semantic names; this is a recorded deviation from master §8.3.
- `supabase/seed.sql` follows Part A Step 7 exactly: newspaper 3000, cardboard
  2200, PET 6000, hard plastic 3500, aluminium 32000, iron/steel 9000, glass
  200, e-waste 15000 paisa/kg. Master §6.12 lists a different glass/hard-plastic
  price and copper instead of e-waste; Part A's owner checklist is treated as
  authoritative for the seed.
- No APK is attached to a GitHub release and no `v1.0.0` tag is created until
  install verification and the B/C integration pass are complete.

## Team and course

- Sajidullah Khan (4995-FOC/BSCS/F23-B) - foundation, database, auth, routing,
  booking detail/confirm, integration, release.
- Nouman - customer catalogue, estimate, request, pickups, receipt, profile.
- Hasnain - collector jobs, accept/start, weigh, earnings, profile.

Course: BS Computer Science, FOC/BSCS/F23-B, 7th Semester.
