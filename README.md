# stackflow

A new Flutter project.

## Backend connection

The app talks to the Atrium API through Dio. The API address is **not
hardcoded**: it is read from the `ATRIUM_API_BASE_URL` build environment
variable.

```sh
flutter run --dart-define=ATRIUM_API_BASE_URL=http://localhost:8080
```

Or keep the value in a file:

```json
{ "ATRIUM_API_BASE_URL": "http://localhost:8080" }
```

```sh
flutter run --dart-define-from-file=env.json
```

On the Android emulator, use `http://10.0.2.2:8080` to reach the host machine.

Only endpoints that Atrium currently implements are wired:

- `POST /auth/login`, `POST /auth/register`, `POST /auth/logout`, `GET /me`
- `GET /books`, `GET /books/{id}`, `GET /books/{bookID}/copies`, `GET /copies/{id}`
- `POST /loans`, `GET /loans/{id}`, `POST /loans/{id}/return`
- `GET /settings`, `PUT /settings`
- `GET /users` (administrator-only, used for the loan member picker)

Registration calls `POST /auth/register` and then signs the new account in with
`POST /auth/login`, because Atrium registration does not issue a session. Loan
listing is not exposed by the backend yet, so that repository method reports it
explicitly instead of faking data. The bearer token is kept in memory for the
current app session.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

