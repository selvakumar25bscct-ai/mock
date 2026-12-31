---
name: commit-progression-changelog-builder
description: >-
  Use when the user invokes /commit or asks to audit the repository, commit
  staged changes, or update CHANGELOG.md. Runs a read-only template and Git
  audit, asks "Commit these files?", prompts for a commit message, commits
  staged changes, prepends a progression entry (with 3-4 line Progression
  Summary and 3-4 line Keylogger Report) to CHANGELOG.md, creates a separate
  commit for CHANGELOG.md, and pushes both commits to origin.
---

# Commit Progression Changelog Builder

Portable project-template skill for `/commit` and the two-commit Git progression workflow:
1. **Read-only audit (`STEP 1`)**: Audits template files, dev tools, agent configuration, and Git status, then asks `"Commit these files?"` and waits for explicit user confirmation.
2. **Primary commit (`<new_commit>`)**: Commits the user's already-staged changes with their chosen commit message.
3. **Automatic changelog commit (`<new_changelog_commit>`)**: Prepends a 3–4 line Progression Summary and a 3–4 line Keylogger Report to `CHANGELOG.md` and commits it separately.
4. **Push to remote**: Pushes both commits to the configured Git remote (`origin`).

Commit chain across runs:
`<old_commit_a> --> <old_changelog_commit_a> --> <new_commit> --> <new_changelog_commit>`

---

## Safety Rules

- **Never automatically stage or commit files.**
- **Never execute destructive Git commands** (such as `git reset --hard`, `git push --force`, or `git clean -fd`).
- **Never expose API keys, credentials, or secrets** (sanitize or omit any credentials in remote URLs or environment output).
- **Report missing files and errors accurately** (mark missing items as `MISSING` and note any unresolved merge conflict markers).
- **Wait for explicit user confirmation** after the audit (`"Commit these files?"`) before performing any commit or write operation.
- **Preserve existing changelog generation and commit functionality** (including `scripts/update_changelog.py`).

---

## Step-by-Step Workflow

### Step 1: Audit the Template and Prepare a Baseline Commit (Read-Only)
Before any write, stage, commit, or push operation, run a read-only audit:

1. **Verify these exact files** (report `PASS` or `MISSING`):
   - `setup/.agents/skills/commit-progression-changelog-builder/SKILL.md` *(also note if the active root skill is `.agents/skills/commit-progression-changelog-builder/SKILL.md`)*
   - `setup/AGENTS.md`
   - `setup/COMMIT_COMMAND.md`
   - `opencode.json`
   - `setup/keylogger/Windows/logs/.gitkeep`
2. **Audit Git** (read-only):
   - Current branch (`git branch --show-current`)
   - Remote origin (`git remote -v` — mask any embedded credentials)
   - Staged files (`git diff --cached --name-only`)
   - Unstaged modifications (`git diff --name-only`)
   - Untracked files (`git ls-files --others --exclude-standard`)
   - Uncommitted changes (`git status --short`)
3. **Check development tools & agent configuration** (read-only):
   - Availability of `git`, `python`, and project tooling (e.g., `flutter` if present).
   - Antigravity skill discovery (`.agents/skills/commit-progression-changelog-builder/SKILL.md`) and `opencode.json`.
4. **Display the complete audit report** covering:
   - Repository structure
   - Development tools status
   - Agent configuration status
   - Git status
   - `PASS` / `MISSING` summary
   - Issues requiring attention
5. **Ask for explicit confirmation**:
   Ask exactly:
   `"Commit these files?"`
   **Stop and wait** for the user's explicit affirmative confirmation before proceeding to Step 2.

### Step 2: Pre-Flight Gate Check (Staged Files)
Run:
```bash
git diff --cached --name-only
```
If nothing is staged, **stop immediately** and ask the user to stage files with `git add` first. Do not stage files automatically unless instructed.

### Step 3: Resolve Previous Hashes & Analyze Changes
1. Resolve `<old_commit_a>` and `<old_changelog_commit_a>` from `HEAD` (and `HEAD~1` if `HEAD` is a `docs(changelog):` commit).
2. Inspect `git diff --cached --stat` and `git diff --cached`.
3. Inspect the newest `.log` file in `setup/keylogger/Windows/logs/` (reconstructing backspaces and line breaks) and compare it against the staged changes.

### Step 4: Prompt for Commit Message (Required)
List the staged files briefly and ask:
*"What commit message would you like to use for this commit?"*
Wait for the user's reply before committing.

### Step 5: Create Primary Commit (`<new_commit>`)
1. Ensure `CHANGELOG.md` is unstaged (`git reset HEAD CHANGELOG.md`) so it stays in its own commit.
2. Commit staged files: `git commit -m "<user_commit_message>"`
3. Capture `NEW_HASH` (`git rev-parse --short=7 HEAD`) and current IST timestamp (`YYYY-MM-DD HH:MM:SS IST`).

### Step 6: Prepend Progression Section to `CHANGELOG.md`
Prepend immediately below the `---` divider under `# Changelog`:

```markdown
## [<new_commit>] - <YYYY-MM-DD HH:MM:SS IST>

- **Progression**: `<old_commit_a>` --> `<new_commit>`
- **Old Commit Hash**: `<old_commit_a>`
- **New Commit Hash**: `<new_commit>`
- **Timestamp (IST)**: `<YYYY-MM-DD HH:MM:SS IST>`
- **Commit Message**: `<user_commit_message>`

### Progression Summary
<3 to 4 simple, plain-English lines summarizing what changed.>

### Keylogger Report
<3 to 4 simple, plain-English lines comparing the latest .log file in setup/keylogger/Windows/logs/ with the commit.>

---
```

*(If a prior changelog commit `<old_changelog_commit_a>` exists, format Progression as `` `<old_commit_a>` --> `<old_changelog_commit_a>` --> `<new_commit>` ``.)*

You can also run the bundled helper script:
```bash
python .agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py \
  --changelog CHANGELOG.md \
  --from-git \
  --summary "<3-4 line summary>" \
  --keylog-comparison "<3-4 line keylogger report>" \
  --auto-commit \
  --auto-push
```

### Step 7: Create Separate Changelog Commit (`<new_changelog_commit>`)
```bash
git add CHANGELOG.md
git commit -m "docs(changelog): record progression for <new_commit>"
```

### Step 8: Push to Remote
```bash
git push -u origin HEAD
```
Report the new commit hash, changelog commit hash, push status, and added `CHANGELOG.md` section to the user.
