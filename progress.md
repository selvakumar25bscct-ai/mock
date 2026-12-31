# Project Progress & Model Handoff (`progress.md`)

This file tracks completed work, installed SDKs/tools, bug fixes, and next steps so any AI model or developer can continue seamlessly.

---

## 1. Environment & Installed SDKs

| Tool | Status | Location / Version |
| :--- | :--- | :--- |
| Flutter SDK | Installed | `C:\src\flutter\bin` (`Flutter 3.50.4`, stable, in User `PATH`) |
| Dart SDK | Installed | Bundled with Flutter (`Dart 3.14.4`) |
| Android SDK | Installed | `%LOCALAPPDATA%\Android\Sdk` (`platforms;android-36`, `build-tools;36.0.0`) |
| Java | Installed | `java 24.0.1` |
| Git | Installed | `C:\Program Files\Git\cmd\git.exe` |

---

## 2. Completed Work (Flutter & Dart Only)

- **Design System (`Source-Code/lib/theme/`):**
  - `app_tokens.dart`: Colors, spacing scale, corner radii.
  - `app_theme.dart`: Material 3 light & dark themes, typography, card/input/button/dialog/listTile themes.
- **Reusable UI Kit (`Source-Code/lib/widgets/`):**
  - `app_buttons.dart`: `AppPrimaryButton`, `AppSecondaryButton`.
  - `app_form_fields.dart`: `AppTextField`.
  - `app_dialogs.dart`: `AppConfirmDialog`.
  - `app_list_items.dart`: `AppListItem`.
  - `app_feedback.dart`: `AppLoadingView`, `AppErrorStateView`, `AppSnackbars`.
  - `reusable_cards.dart`: `MetricStatCard`, `EmptyStateView`, `AppSectionCard`.
- **Reusable Validators & Error Helpers (`Source-Code/lib/utils/`):**
  - `app_validators.dart`: `AppValidators` (`requiredText`, `phone`, `dateIso`, `positiveQuantity`, `combine`).
  - `app_error_helpers.dart`: `AppErrorHelpers` (`runSafely`, `friendlyMessage`, `AppResult`).
- **Routing & Back Navigation (`Source-Code/lib/routes/` & `app.dart`):**
  - `app_routes.dart`: `AppRoutes` constants (`/splash`, `/onboarding`, `/`, etc.) and `AppRouter.onGenerateRoute` extensible screen registry.
  - `app.dart`: Paw print splash -> onboarding -> dashboard flow, section history stack, `PopScope` back handling, and AppBar Back button.
- **Intro Screens (`Source-Code/lib/screens/`):**
  - `splash_screen.dart`: Animated paw-print (`Icons.pets`) splash screen.
  - `onboarding_screen.dart`: 3-step onboarding using `AppPrimaryButton`, `AppSecondaryButton`, and `AppTokens`.
- **Volunteer Management (`Source-Code/lib/`):**
  - `providers/strayspark_state.dart`: Added `updateVolunteer(int id, Volunteer volunteer)`.
  - `widgets/volunteer_form_dialog.dart`: Reusable `VolunteerFormDialog` for registration & editing with `AppValidators`.
  - `screens/volunteer_profile_screen.dart`: View profile, duty/visit counts, edit, and deactivate/reactivate via `AppConfirmDialog`.
  - `screens/management_screen.dart`: Wired volunteer list (`AppListItem`) to `AppRoutes.volunteerProfile` and `VolunteerFormDialog`.
- **App (`strayspark`):**
  - Local SQLite database (`database/strayspark_database.dart`), repositories (`repositories/`), state (`providers/strayspark_state.dart`), backup service (`services/strayspark_storage_service.dart`), and `screens/management_screen.dart`.

---

## 3. Bugs Found & Fixed

1. **Orphaned rainwater screen imports:** Removed stale `calculator_screen.dart`, `dashboard_screen.dart`, `guide_screen.dart`, and `history_screen.dart` left over from the earlier template, and updated `reusable_cards.dart` to be app-agnostic.
2. **Phone validator regex order:** Fixed `_phoneDigitsPattern` in `app_validators.dart` (`^\+?[0-9\s\-()]+$`) so short numeric inputs report the exact 7–15 digit length message instead of a generic format error.

---

## 4. Verification Status

- `flutter analyze` (`Source-Code/`): **PASS** (`No issues found!`)
- `flutter test` (`Source-Code/`): **PASS** (`19/19` tests passed)
- `flutter build apk --release --target-platform android-arm64`: **PASS** — `apk/strayspark-1.0.0.apk` (`17,261,170` bytes / `16.5 MB`)

---

## 5. Rules for Continuing (For Any Model)

1. **Tech Stack:** Use **Flutter and Dart only** inside `Source-Code/`. Do not add HTML, CSS, or JS files.
2. **Git Commits:** **NEVER** stage or commit automatically. Only commit when the user explicitly says `"commit"`.
3. **Resuming:** Read `progress.md` and run `flutter analyze` + `flutter test` inside `Source-Code/` before making new changes.
