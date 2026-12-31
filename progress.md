# Project Progress & Model Handoff (`progress.md`)

This file tracks completed work, installed SDKs/tools, bug fixes, and exact next steps so any AI model or developer can seamlessly continue from the current state.

---

## 1. Environment & Installed SDKs

| Tool | Status | Location / Version |
| :--- | :--- | :--- |
| Flutter SDK | Installed | `C:\src\flutter\bin` (`Flutter 3.50.4`, stable, added to User `PATH`) |
| Dart SDK | Installed | Bundled with Flutter (`Dart 3.14.4`) |
| Android SDK | Installed | `%LOCALAPPDATA%\Android\Sdk` (`platforms;android-36`, `build-tools;36.0.0`) |
| Java | Installed | `java 24.0.1` |
| Git | Installed | `C:\Program Files\Git\cmd\git.exe` |

---

## 2. Completed Work (Flutter & Dart Only)

- **Reusable Core & Models:**
  - `Source-Code/lib/core/rainwater_constants.dart`: `RoofMaterial` enum (runoff coefficients), `MeasurementUnit` (`metric` / `imperial`), and `RainwaterConstants`.
  - `Source-Code/lib/models/rainwater_calculation.dart`: Immutable `RainwaterCalculation` model with `toJson()` and safe `tryFromJson()`.
- **Reusable Services & State:**
  - `Source-Code/lib/services/rainwater_calculator_service.dart`: Pure `RainwaterCalculatorService.calculate()` and `formatVolume()`.
  - `Source-Code/lib/services/history_storage_service.dart`: Offline-first `SharedPreferences` storage (`rainwater_history_v1`).
  - `Source-Code/lib/providers/rainwater_state.dart`: `ChangeNotifier` managing history, active unit system, and `ThemeMode`.
- **Reusable UI & Screens:**
  - `Source-Code/lib/widgets/reusable_cards.dart`: `MetricStatCard`, `EmptyStateView`, `CalculationResultCard`.
  - `Source-Code/lib/screens/dashboard_screen.dart`: Live yield summary, theme toggle, latest plan card.
  - `Source-Code/lib/screens/calculator_screen.dart`: Validated form, unit toggle, roof surface chips, preview, and save-to-history.
  - `Source-Code/lib/screens/history_screen.dart`: Saved plans list, delete item, clear-all confirmation, empty state.
  - `Source-Code/lib/screens/guide_screen.dart`: Formula card, runoff table, maintenance checklist.
  - `Source-Code/lib/app.dart`: Wired `RainwaterState` with `ListenableBuilder` across all 4 tabs.

---

## 3. Bugs Found & Fixed

1. **`clamp()` range crash on small harvests (`< 1000 L`):**
   - *Cause:* `(dailyDemandLiters * 30).clamp(1000.0, netHarvestable)` throws `ArgumentError` when `netHarvestable < 1000.0`.
   - *Fix:* Added an early return in `RainwaterCalculatorService._recommendTankSize` returning `RainwaterConstants.standardTankSizesLiters.first` (`1000`) when `netHarvestable <= 1000.0`.
2. **Off-screen tap failure in widget test:**
   - *Cause:* `Save Plan` button was below the default 800×600 test viewport fold.
   - *Fix:* Added `await tester.ensureVisible(find.text('Save Plan'))` before `tester.tap(...)` in `Source-Code/test/widget_test.dart`.

---

## 4. Verification Status

- `flutter analyze` (`Source-Code/`): **PASS** (`No issues found!`)
- `flutter test` (`Source-Code/`): **PASS** (`4/4` tests passed)
- `flutter build apk --release`: **In progress / pending final output copy to `apk/rainwater_calculator-1.0.0.apk`**

---

## 5. Rules for Continuing (For Any Model)

1. **Tech Stack:** Use **Flutter and Dart only** inside `Source-Code/`. Do not add HTML, CSS, or JS files.
2. **Git Commits:** **NEVER** stage or commit automatically. Only commit when the user explicitly says `"commit"` (and follow `.agents/skills/commit-progression-changelog-builder/SKILL.md`).
3. **Resuming:** Read this `progress.md` and run `flutter analyze` + `flutter test` inside `Source-Code/` before making new changes.
