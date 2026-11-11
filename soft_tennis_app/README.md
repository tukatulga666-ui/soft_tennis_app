# Soft Tennis Tournament Manager

## Run locally

Install Flutter 3.47.7, then fetch packages:

```powershell
flutter pub get
```

For Chrome or the iOS simulator:

```powershell
flutter run -d chrome --dart-define-from-file=config/development.json
```

For an Android emulator:

```powershell
flutter run --dart-define-from-file=config/android-emulator.json
```

The JSON files contain only development API URLs. Override `API_BASE_URL` with
`--dart-define` or another non-secret JSON config for a different environment.
Never put credentials, signing keys, or other secrets in Dart defines or client
configuration.

The backend must be running and allow the web app's origin in `CORS_ORIGINS`.
Physical devices should use a reachable HTTPS API URL.

The backend's existing Prisma migration must already be applied before using
offline scoring. This app setup does not run migrations or seeds.
