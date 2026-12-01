# Sky Weather Supabase setup

The Flutter client is configured to read `SUPABASE_URL` and either
`SUPABASE_PUBLISHABLE_KEY` (current name) or `SUPABASE_ANON_KEY` (legacy public
key name) from the root `.env`. Both are public client credentials; never put a
service-role or secret key in the app. The local `.env` is ignored by Git and
was not copied into this documentation.

## Apply the database migrations

You confirmed that migrations 1–3 have already been run in the Supabase
project; this workspace has not independently queried that cloud state. The
following incremental migration is new and must be run in the dashboard SQL
Editor before Daily Forecast Digest can be saved. Run only this new migration,
not the earlier three:

4. `migrations/20261129000000_add_daily_digest_preference.sql`

The first creates profiles, preferences, favorites, history, alerts, device
tokens, owner-scoped RLS, profile-picture storage, and the auth user trigger.
The second normalizes nullable favorite countries so duplicate city rows are
prevented even when country was missing. It intentionally stops for manual
review if it finds duplicate legacy rows. The third ensures only a trusted
backend can create or edit alert content; clients may read their own alerts and
mark them read. Do not rerun a migration that has already succeeded; inspect
the SQL Editor result first.

## Authentication and email redirects

Enable Email under **Authentication → Providers**. Configure the project's
site URL and allow the redirect URL `skyweather://reset-password` under
**Authentication → URL Configuration**. Set up SMTP before relying on email
delivery in production. Android and iOS URL scheme declarations are present in
the platform projects. Test signup, email confirmation, password recovery,
session persistence, and row/storage isolation with test accounts after the
migrations are applied.

## Profile pictures

The initial migration creates the private `profile-pictures` bucket with a
5 MiB limit and JPEG, PNG, and WebP MIME restrictions. Object paths are scoped
to the authenticated user's UUID, for example `<user-id>/profile.jpg`.
The profile row stores the storage path; the client requests a temporary signed
URL for display.

## Weather data and limits

Current weather, geocoding, forecasts, and air quality use Open-Meteo APIs.
OpenStreetMap supplies the map tiles and is credited on the map screen. No
weather radar tile provider is configured, so the map explicitly reports that
weather overlays are unavailable. Open-Meteo does not supply official severe
weather alerts for all regions; the client does not manufacture alerts. An
authorized server or Edge Function must ingest trustworthy alerts. Push
notifications also need FCM/APNs setup and trusted server-side delivery.

## Verify locally and against Supabase

Run `flutter pub get`, `dart format lib test`, `flutter analyze`, and `flutter test`.
Local tests do not prove cloud operations. After the SQL runs and email
redirects are configured, exercise signup, login, logout, recovery, profile and
picture updates, preferences, favorites, and cross-user data isolation against
the actual project.
