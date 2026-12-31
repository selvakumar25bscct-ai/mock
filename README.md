# StraySpark

> **Platform:** Android (Flutter & Dart only — no HTML, CSS, or JS)  
> **Package:** `strayspark` (`com.example.strayspark`)  
> **Release APK:** `apk/strayspark-1.0.0.apk`

---

## Overview

StraySpark is a local-first Flutter mobile application for coordinating stray animal feeding volunteers, feeding points, schedules, supplies, duties, and visit history with SQLite (`sqflite`) persistence and JSON backup/restore.

---

## Design System & Reusable UI Kit (`Source-Code/lib/`)

- **Design Tokens (`theme/app_tokens.dart`):** Ocean Teal (`#0D7A85`), Mint (`#2EC4B6`), and Coral (`#FF7F50`) palette, light/dark backgrounds, spacing scale (`4, 8, 12, 16, 24, 32 dp`), and corner radii (`12, 18, 24 dp`).
- **Material 3 Theme (`theme/app_theme.dart`):** Unified light & dark `ThemeData` with typography hierarchy, `CardThemeData`, `InputDecorationTheme`, `FilledButtonThemeData`, `OutlinedButtonThemeData`, `DialogThemeData`, and `ListTileThemeData`.
- **Reusable Widgets (`widgets/`):**
  - `app_buttons.dart`: `AppPrimaryButton`, `AppSecondaryButton`
  - `app_form_fields.dart`: `AppTextField`
  - `app_dialogs.dart`: `AppConfirmDialog`
  - `app_list_items.dart`: `AppListItem`
  - `app_feedback.dart`: `AppLoadingView`, `AppErrorStateView`, `AppSnackbars`
  - `volunteer_form_dialog.dart`: `VolunteerFormDialog` (register/edit volunteer with `AppValidators`)
  - `reusable_cards.dart`: `MetricStatCard`, `EmptyStateView`, `AppSectionCard`
  - `backup_menu_button.dart`: JSON export/restore menu
- **Reusable Validators & Error Helpers (`utils/`):**
  - `app_validators.dart`: `AppValidators` (`requiredText`, `phone`, `dateIso`, `positiveQuantity`, `combine`)
  - `app_error_helpers.dart`: `AppErrorHelpers.runSafely`, `AppErrorHelpers.friendlyMessage`, `AppResult`
- **Routing & Back Navigation (`routes/` & `app.dart`):**
  - `app_routes.dart`: `AppRoutes` named constants (`/splash`, `/onboarding`, `/`, `/volunteers/profile`, etc.) and `AppRouter.onGenerateRoute` extensible route registry with placeholder fallback for upcoming screens.
  - `app.dart`: Paw print splash -> 3-step onboarding -> dashboard flow, section history stack, `PopScope` back navigation, and contextual AppBar Back button.
- **Screens (`screens/`):**
  - `splash_screen.dart`: Animated paw-print (`Icons.pets`) splash screen.
  - `onboarding_screen.dart`: 3-step onboarding built with `AppPrimaryButton`, `AppSecondaryButton`, and `AppTokens`.
  - `volunteer_profile_screen.dart`: View volunteer profile, duty/visit stats, edit details, and deactivate/reactivate with confirmation.
  - `management_screen.dart`: Main local-first coordination workspace.

---

## Prerequisites & Setup

- **Flutter SDK:** `3.50.4` (`C:\src\flutter\bin`, added to User `PATH`)
- **Dart SDK:** `3.14.4` (bundled with Flutter)
- **Android SDK:** `platforms;android-36` & `build-tools;36.0.0` in `%LOCALAPPDATA%\Android\Sdk`
- **Java:** JDK 24 (`java.exe`)

---

## Build & Verification Commands

Run from `Source-Code/`:

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --release --target-platform android-arm64
```

---

## Progress & Handoff

See [progress.md](progress.md) for the live build log, bug fixes, tool status, and model-handoff instructions.
