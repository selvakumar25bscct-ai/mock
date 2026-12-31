Use the single repository `/commit` skill in `.github/skills/commit/SKILL.md`.

Follow it exactly:

1. Perform the complete read-only audit and show the requested file lists,
   tool/configuration statuses, and Git state.
2. Ask exactly "Commit these files?" and wait for a clear affirmative reply.
3. Before that confirmation, do not modify, stage, commit, or push anything.
4. After confirmation, commit only the user's already-staged changes, update
   `CHANGELOG.md` with the progression entry, commit the changelog separately,
   and push both commits as described by the skill.

Never expose credentials, secret values, or keylogger log contents.
