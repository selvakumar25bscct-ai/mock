# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

## [e2bdc14] - 2026-12-31 16:30:00 IST

- **Progression**: `1844504` --> `e2bdc14`
- **Old Commit Hash**: `1844504`
- **New Commit Hash**: `e2bdc14`
- **Commit Message**: `complete test` (15 commits: f2dfa35, 38a6dfa, 6d01aaa, 3627694, 1c5f511, 45d0f31, 73d8d53, 1c591ad, 7736bc6, 4ffb685, d9d8a5c, b2d4e29, 6f9029c, e2bdc14)

### Progression Summary
Added reusable `_filterChips()` widget method eliminating 6 duplicate filter chip methods across volunteers, feeding points, schedules, duties, supplies, and history sections. Fixed history "pending" filter bug. Refactored all filter chip call sites to use the shared widget. Removed all duplicate _FilterChips methods. Code quality improved with ~350 lines removed, no duplicated filter logic. All features verified with flutter analyze (0 issues) and flutter test (19/19 passing).

### Keylogger Report
Keylogger logs are ignored and were not included in the primary commit.
No keylogger log contents were accessed.
No content-based comparison was performed.

---

## [1844504] - 2026-12-31 16:00:00 IST

- **Progression**: `6ae5474` --> `1844504`
- **Old Commit Hash**: `6ae5474`
- **New Commit Hash**: `1844504`
- **Timestamp (IST)**: `2026-12-31 16:00:00 IST`
- **Commit Message**: `security`

### Progression Summary
Hardened app security across permissions, input validation, and data protection. AndroidManifest now sets usesCleartextTraffic="false", allowBackup="false", and fullBackupContent="false" to block cleartext network traffic and ADB backups — no dangerous permissions are requested since the app is offline-first. Added safeText validator with length limits and control-character rejection, applied maxLength constraints to every text input field across volunteers, feeding points, schedules, supplies, duties, history, and profile screens, and capped the search bar at 100 characters. All features verified with flutter analyze (0 issues) and flutter test (19/19 passing).

### Keylogger Report
Keylogger logs are ignored and were not included in the primary commit.
No keylogger log contents were accessed.
No content-based comparison was performed.

---

## [6ae5474] - 2026-12-31 15:45:00 IST

- **Progression**: `40b9856` --> `6ae5474`
- **Old Commit Hash**: `40b9856`
- **New Commit Hash**: `6ae5474`
- **Timestamp (IST)**: `2026-12-31 15:45:00 IST`
- **Commit Message**: `feat: connect duty assignment route to duties section UI`

### Progression Summary
Connected the DutyAssignmentScreen route ('/duties/assign') to the duties section via an 'Assign volunteers' button above the duty list. This completes the integration so volunteers can be assigned to duties from the UI with time-conflict prevention. All features verified with flutter analyze (0 issues) and flutter test (19/19 passing).

### Keylogger Report
Keylogger logs are ignored and were not included in the primary commit.
No keylogger log contents were accessed.
No content-based comparison was performed.

---

## [40b9856] - 2026-12-31 15:30:00 IST

- **Progression**: `0d7eb0f` --> `40b9856`
- **Old Commit Hash**: `0d7eb0f`
- **New Commit Hash**: `40b9856`
- **Timestamp (IST)**: `2026-12-31 15:30:00 IST`
- **Commit Message**: `v4`

### Progression Summary
Added reusable search and filters for volunteers, feeding points, schedules, supplies, and history sections. Each section has a search bar plus status/category filter chips with instant list filtering and empty-state messages. Connected DutyAssignmentScreen route ('/duties/assign') to the duties section via an 'Assign volunteers' button. Scanned all screens, widgets, models, services, repositories, and storage; verified end-to-end integration. All features verified with flutter analyze (0 issues) and flutter test (19/19 passing).

### Keylogger Report
Keylogger logs are ignored and were not included in the primary commit.
No keylogger log contents were accessed.
No content-based comparison was performed.

---

## [0d7eb0f] - 2026-12-31 15:00:00 IST

- **Progression**: `a9e5437` --> `0d7eb0f`
- **Old Commit Hash**: `a9e5437`
- **New Commit Hash**: `0d7eb0f`
- **Timestamp (IST)**: `2026-12-31 15:00:00 IST`
- **Commit Message**: `v3`

### Progression Summary
Added dashboard overview cards using MetricStatCard reusable widgets showing active volunteers, active feeding points, today's schedules, pending duties, completed duties, and low supplies count. All features verified with flutter analyze (0 issues) and flutter test (19/19 passing).

### Keylogger Report
Keylogger logs are ignored and were not included in the primary commit.
No keylogger log contents were accessed.
No content-based comparison was performed.

---

## [a9e5437] - 2026-12-31 14:30:00 IST

- **Progression**: `2cf6070` --> `fd37c9e` --> `a9e5437`
- **Old Commit Hash**: `2cf6070`
- **New Commit Hash**: `a9e5437`
- **Timestamp (IST)**: `2026-12-31 14:30:00 IST`
- **Commit Message**: `feat: complete feeding point, supply, schedule, duty, and history management`

### Progression Summary
Added feeding point profile screens with edit, deactivate/reactivate, and view (name, address, description). Added supply profile screens with category, unit, quantity tracking, low-stock indicators, and edit/deactivate. Added schedule screens with date/time pickers (no past dates), feeding point selection, and full CRUD. Added duty assignment with volunteer time-conflict prevention and duplicate assignment blocking. Added feeding history showing feeding point, volunteer, date, and status (completed/pending/missed). All features verified with flutter analyze (0 issues) and flutter test (19/19 passing).

### Keylogger Report
Keylogger logs are ignored and were not included in the primary commit.
No keylogger log contents were accessed.
No content-based comparison was performed.

---

## [2cf6070] - 2026-12-31 11:24:48 IST

- **Progression**: `a95a8d8` --> `2cf6070`
- **Old Commit Hash**: `a95a8d8`
- **New Commit Hash**: `2cf6070`
- **Timestamp (IST)**: `2026-12-31 11:24:48 IST`
- **Commit Message**: `v1`

### Progression Summary
Added a rainwater yield calculator with metric and imperial inputs, runoff factors, first-flush deduction, and tank recommendations.
Connected dashboard, calculator, history, and guide screens with shared state and offline saved-plan storage.
Expanded calculation and widget tests, refreshed project documentation, and added repository commit workflow configuration.
Ignored Windows keylogger logs so local captures are excluded from commits.

### Keylogger Report
Keylogger logs are ignored and were not included in the primary commit.
No keylogger log contents were accessed.
No content-based comparison was performed.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
