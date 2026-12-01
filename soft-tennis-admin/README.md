# Soft Tennis Admin

`soft-tennis-admin` is a separate Flutter application for Soft Tennis system administrators. It contains its own copy of the current Flutter client code, with an admin-only entry flow, and connects to the existing `soft-tennis-backend`. The existing `soft_tennis_app` remains unchanged.

Admin duties, workflows, and status values are documented in [ADMIN_SCOPE.md](ADMIN_SCOPE.md).

## Run

From this directory:

```powershell
flutter pub get
flutter run --dart-define=API_BASE_URL=http://localhost:3001
```

Set `API_BASE_URL` to the reachable backend URL for the target device. The default is `http://localhost:3001`.
For an Android emulator or a physical device, `localhost` refers to that device;
use the backend host's reachable LAN address or deployment URL instead. The
backend must allow the admin web origin in its CORS configuration.

## Test

```powershell
flutter test
```

## Release notes

- The Android and web app names/icons use the existing Soft Tennis branding.
- Android permits cleartext HTTP only in debug builds. Release builds should use
  an HTTPS backend.
- `com.example.soft_tennis_admin` remains a development application ID. Choose
  the production domain, app identifiers, and release signing credentials
  before publishing. Do not distribute a release built with the scaffold's
  debug signing configuration.
- iOS builds/signing and real-device/API integration checks require the target
  environment and were not validated on Windows.
