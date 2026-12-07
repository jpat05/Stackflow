# Stackflow

Flutter client for the Atrium library API. Domain entities stay independent of
the OpenAPI JSON format; `data/models` parse and serialize Atrium DTOs and map
responses into those entities.

## Build modes

Fake repositories are the default, intended for UI development and widget
tests:

```sh
flutter run
```

Use the Atrium repositories with the live backend:

```sh
flutter run \
  --dart-define=STACKFLOW_USE_FAKE_REPOSITORIES=false \
  --dart-define=ATRIUM_BASE_URL=http://localhost:8080
```

`ATRIUM_BASE_URL` defaults to `http://localhost:8080`. The remote build uses
Dio and stores the bearer token and expiry using `flutter_secure_storage`.
Android backups are disabled to avoid restoring encrypted credentials without
their device key.

Remote loan creation, detail, return, and renewal use the Atrium routes. The
loan list loads paged history, and staff member selection uses the
librarian/admin-only `GET /members` endpoint rather than the admin-only
`GET /users` route.

## Tests

Run unit and widget tests with:

```sh
flutter test
```

Live endpoint tests are opt-in. The health endpoint test runs when enabled;
the authenticated read test additionally requires a seeded account:

```sh
ATRIUM_TEST_EMAIL=reader@example.com \
ATRIUM_TEST_PASSWORD='your-test-password' \
flutter test \
  --dart-define=ATRIUM_INTEGRATION_TESTS=true \
  --dart-define=ATRIUM_BASE_URL=http://localhost:8080 \
  test/integration/atrium_endpoints_test.dart
```

The authenticated endpoint test reads `/me`, `/books`, book details/copies
when available, `/loans`, `/settings`, and `/members` for staff accounts, then
logs out. It does not create or modify catalog, loan, user, or settings data.

## API configuration

The client uses `http://localhost:8080` by default. Override the base URL at
launch time with:

```sh
flutter run --dart-define=ATRIUM_BASE_URL=http://<host>:8080
```

A secure-storage service is available for bearer token and expiry persistence;
fake sign-in remains active for now. Android backups are disabled to avoid
restoring encrypted credentials without their device key.
