# Repository workflow

## Commit workflow

Use the single GitHub Copilot Agent Skill at
[`../.github/skills/commit/SKILL.md`](../.github/skills/commit/SKILL.md) for
`/commit`. OpenCode uses the same skill through `opencode.json` and
`setup/COMMIT_COMMAND.md`.

The audit is strictly read-only. It lists paths and Git state without displaying
file contents, diffs, remote URLs, credentials, or keylogger log contents. It
must present the complete report and ask exactly "Commit these files?" before
any write operation. Without a clear affirmative response, make no changes and
do not stage, commit, or push.

After confirmation, the existing workflow commits only already-staged changes,
updates `CHANGELOG.md` with the progression entry, creates the separate
`docs(changelog): record progression for <hash>` commit, and pushes both
commits to `origin`. Never force-push, expose secrets, or stage the user's
files.

The existing changelog helper remains at
`.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py`.
Do not access keylogger log contents; the Keylogger Report must explicitly say
that no log contents were read and no content-based comparison was performed.
