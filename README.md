# RainWater Calculator

> **Platform:** Android (Flutter & Dart only — no HTML, CSS, or JS)  
> **Package ID:** `com.example.rainwater_calculator`  
> **Latest Release:** `v1.0.0` — `apk/rainwater_calculator-1.0.0.apk`

---

## Overview

RainWater Calculator is an offline-first Flutter mobile application for estimating roof rainwater harvesting potential, first-flush diversion volume, recommended storage tank size, and days of household water supply.

---

## Features

- **Dashboard (`Home`):** Live summary of saved harvestable yield, latest recommended tank size, quick-start calculation button, and light/dark/system theme switcher.
- **Interactive Calculator (`Calculate`):** Supports Metric (`m²`, `mm`, `L`) and Imperial (`sq ft`, `in`, `gal`) units, 5 roof surface types with runoff coefficients, optional daily demand input, form validation, live preview, and local saving.
- **Saved History (`History`):** Offline persistence via `shared_preferences`, individual plan deletion, and clear-all confirmation dialog.
- **Harvesting Guide (`Guide`):** Reference formula, roof runoff coefficient breakdown, and maintenance checklist.

---

## Reusable Dart Architecture (`Source-Code/lib/`)

```text
Source-Code/lib/
├── core/
│   └── rainwater_constants.dart        # RoofMaterial, MeasurementUnit, conversion & tank constants
├── models/
│   └── rainwater_calculation.dart      # Immutable calculation record with JSON serialization
├── providers/
│   └── rainwater_state.dart            # ChangeNotifier state for history, units, and theme mode
├── services/
│   ├── rainwater_calculator_service.dart # Pure calculation engine & volume formatter
│   └── history_storage_service.dart    # Offline SharedPreferences persistence
├── widgets/
│   └── reusable_cards.dart             # MetricStatCard, EmptyStateView, CalculationResultCard
├── screens/
│   ├── dashboard_screen.dart
│   ├── calculator_screen.dart
│   ├── history_screen.dart
│   └── guide_screen.dart
├── theme/
│   └── app_theme.dart                  # Material 3 light & dark themes
├── app.dart
└── main.dart
```

---

## Prerequisites & Setup

- **Flutter SDK:** `3.50.4` (installed at `C:\src\flutter\bin`, added to User `PATH`)
- **Dart SDK:** `3.14.4` (bundled with Flutter)
- **Android SDK:** `platforms;android-36` & `build-tools;36.0.0` in `%LOCALAPPDATA%\Android\Sdk`
- **Java:** JDK 24 (`java.exe`)

---

## Build & Verification Commands

Run all commands from `Source-Code/`:

```powershell
# Install dependencies
flutter pub get

# Static analysis
flutter analyze

# Unit & widget tests
flutter test

# Build release APK
flutter build apk --release
```

The release APK is copied to `apk/rainwater_calculator-1.0.0.apk`.

---

## Progress & Handoff

See [progress.md](progress.md) for the full step-by-step build log, bug fixes, tool status, and model-handoff instructions.
