---
name: commit
description: >-
  Run the repository's read-only audit and, only after explicit user
  confirmation, commit already-staged changes, update CHANGELOG.md with the
  progression entry, create its separate changelog commit, and push to origin.
argument-hint: "[optional context]"
user-invocable: true
disable-model-invocation: true
---

# Commit Progression Changelog Builder

Use this skill for the repository `/commit` workflow. It preserves the existing
two-commit progression and changelog helper while requiring a read-only audit
and explicit confirmation before any write, staging, commit, or push.

## Safety rules

- The audit is strictly read-only. Do not write, stage, commit, or push during it.
- Never stage, modify, commit, or push anything before the user explicitly
  answers yes to the exact confirmation question at the end of the audit.
- Never stage user changes automatically. After confirmation, commit only files
  that were already staged by the user; stage `CHANGELOG.md` only for its
  separate changelog commit.
- Never expose credentials, tokens, secret values, environment values, or
  keylogger contents. Mask remote URLs; report only whether `origin` is
  configured. Do not open or process keylogger `.log` files.
- Never use destructive Git commands or force-push.
- Report missing paths, failed checks, and unresolved merge-conflict markers
  accurately. Do not describe a failed check as passing.
- If staged changes include likely secrets or sensitive data, stop and report
  the affected paths only; do not print their contents or commit them.
- Preserve `scripts/update_changelog.py` and the existing separate changelog
  commit and push behavior.

## Step 1: Read-only repository audit

Run the following checks without changing the worktree:

1. List file paths (not file contents) recursively under `Source-Code/`, `apk/`,
   `assets/`, and `setup/`. Exclude every `.dart_tool/`, `build/`, and `.idea/`
   directory, every `*.iml` file, and `android/local.properties`. Include
   untracked, non-ignored files where the listing tool permits it. Do not open
   log files or print their contents.
2. Verify these paths and report `PASS` or `MISSING`:
   - `.github/skills/commit/SKILL.md`
   - `.agents/skills/commit-progression-changelog-builder/SKILL.md` (legacy
     location; report missing after migration)
   - `setup/.agents/skills/commit-progression-changelog-builder/SKILL.md`
   - `setup/AGENTS.md`
   - `setup/COMMIT_COMMAND.md`
   - `setup/keylogger/Windows/logs/.gitkeep`
   - `opencode.json`
   - `Source-Code/pubspec.yaml`
3. Check installation and basic configuration for Flutter, Git, Python, ADB,
   and OpenCode. Report one `PASS` or `MISSING` result for each tool:
   - Flutter: executable available and `Source-Code/pubspec.yaml` exists.
   - Git: executable available, this is a worktree with a current branch, and
     `origin` is configured.
   - Python: `python` executable available.
   - ADB: `adb` executable available. Do not query connected devices.
   - OpenCode: `opencode` executable available and `opencode.json` declares the
     repository skill directory and `/commit` command.
   - When available, report only executable versions. Do not print executable
     paths.
   - Do not print executable paths, environment variables, device serials,
     credentials, or remote URL contents.
4. Report Git state using read-only commands:
   - Current branch (`git branch --show-current`)
   - Whether `origin` is configured; do not print its URL
   - Staged paths (`git diff --cached --name-only`)
   - Unstaged paths (`git diff --name-only`)
   - Untracked paths (`git ls-files --others --exclude-standard`)
   - Overall status (`git status --short`)
5. Check the relevant skill/configuration files for unresolved merge-conflict
   markers. Report only the affected file paths and status, not matching lines.
6. Present a complete audit report with the requested directory file lists,
   tool/configuration checks, Git state, `PASS`/`MISSING` results, and issues
   requiring attention. List names and status only; never include file
   contents, diffs, log contents, secret values, or remote URLs.

Then ask exactly:

Commit these files?

Stop and wait. Do not proceed unless the user clearly answers yes. A declined,
unclear, or absent response is not confirmation.

## Step 2: Confirm staged changes

After explicit confirmation, run `git diff --cached --name-only`. If no files
are staged, stop and ask the user to stage the intended files. Do not stage
them. If `CHANGELOG.md` is already staged, stop and ask the user to adjust the
staging; do not unstage it. Inspect staged changes only as needed to summarize
them and check for secrets; never reproduce sensitive values in the report. Do
not read keylogger logs.

## Step 3: Resolve hashes and prepare the progression

Resolve the prior commit and, if `HEAD` is a changelog-only commit, the prior
changelog commit. Review the staged change summary without exposing secret
values. Prepare a plain-English, 3–4 line progression summary.

For the Keylogger Report, do not inspect or process any keylogger log. Use a
privacy-preserving 3-line report stating that log contents were not accessed
and no content-based comparison was performed.

Ask:

What commit message would you like to use for this commit?

Wait for the user's response before committing.

## Step 4: Create the primary commit

Confirm that `CHANGELOG.md` is not staged. Commit only the user's already-staged
changes with their chosen message. Do not add any other user files. Record the
new 7-character commit hash and the current `YYYY-MM-DD HH:MM:SS IST` timestamp.

## Step 5: Update and commit the changelog separately

Use the existing
`.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py`
helper to prepend the progression entry to `CHANGELOG.md`. Provide the summary
and privacy-preserving Keylogger Report explicitly with `--summary` and
`--keylog-comparison`; do not rely on the helper's default log handling. Do not
pass `--auto-commit` or `--auto-push`.

The entry belongs immediately below the `---` divider under `# Changelog` and
must preserve the existing format:

```markdown
## [<new_commit>] - <YYYY-MM-DD HH:MM:SS IST>

- **Progression**: `<old_commit>` --> `<new_commit>`
- **Old Commit Hash**: `<old_commit>`
- **New Commit Hash**: `<new_commit>`
- **Timestamp (IST)**: `<YYYY-MM-DD HH:MM:SS IST>`
- **Commit Message**: `<user_commit_message>`

### Progression Summary
<3–4 plain-English lines>

### Keylogger Report
<3 privacy-preserving lines; no log content was accessed>

---
```

If there is a prior changelog commit, include it between the old and new commit
hashes. Stage only `CHANGELOG.md`, commit it separately as
`docs(changelog): record progression for <new_commit>`, then push the two
commits to `origin` using the existing workflow. If a command fails, stop and
report the failure; do not silently retry with a different or destructive
operation.

Report the primary commit hash, changelog commit hash, push result, and the
added changelog section without exposing sensitive data.
