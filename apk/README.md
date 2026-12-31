# StraySpark Release APK

## Release APK

| File | Size | Architecture |
|------|------|--------------|
| `strayspark-release.apk` | 51.9 MB | ARM64 (arm64-v8a) |

## Installation

1. Copy `strayspark-release.apk` to your Android device.
2. Enable "Install from Unknown Sources" in your device settings.
3. Open the APK file to install StraySpark.

## App Features

StraySpark is a local-first Flutter mobile application for coordinating stray animal feeding volunteers, feeding points, schedules, supplies, duties, and visit history with SQLite persistence and JSON backup/restore.

### User Roles

- **Administrator** — Full access: all CRUD operations, backup/restore, user management
- **Coordinator** — Manage volunteers, feeding points, schedules, supplies, and assign duties
- **Volunteer** — View feeding points, view assigned duties, mark duties as completed

### Key Screens

- **Dashboard** — Overview cards: volunteers, feeding points, today's schedules, pending/completed duties, low supplies
- **Volunteers** — Register, view, edit, deactivate/reactivate volunteers
- **Feeding Points** — Add/view/edit/deactivate feeding points with name, address, and description
- **Schedules** — Create weekly feeding schedules with date/time pickers (no past dates)
- **Duties** — Create duties from schedules, assign volunteers, mark as completed
- **Supplies** — Track food/water/containers/other supplies with quantity and low-stock indicators
- **History** — View all feeding activities with feeding point, volunteer, date, and status

### Security

- Role-based access control restricts actions based on user role
- No dangerous Android permissions required (offline-first, local SQLite storage)
- `usesCleartextTraffic="false"` and `allowBackup="false"` for data protection
- Input validation with length limits on all text fields

## Build Information

- Built with Flutter 3.50.4
- Target platform: Android arm64
- Build mode: Release
- Minimum SDK: Android 21 (Android 5.0)

## Backup & Restore

The app supports JSON backup and restore via the Backup button in the app bar (Administrator only). Backups include all data: users, volunteers, feeding points, supplies, schedules, duties, and visit history.
