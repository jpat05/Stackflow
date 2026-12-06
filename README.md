# stackflow

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## API configuration

The client uses `http://localhost:8080` by default. Override the base URL at
launch time with:

```sh
flutter run --dart-define=ATRIUM_BASE_URL=http://<host>:8080
```

A secure-storage service is available for bearer token and expiry persistence;
fake sign-in remains active for now. Android backups are disabled to avoid
restoring encrypted credentials without their device key.
