# Claude Personal Preferences

## Code Editing Rules

- When editing code, always make complete edits in a single tool call to avoid linter stripping unused imports. Never split related changes (e.g., imports and their usage) across multiple edit operations.
- If the Edit tool fails, reread the file and retry with corrected content. Do NOT fall back to sed, awk, or Python scripts to edit files. If still stuck after one retry, ask the user how to proceed.

## Git Rules

- You may run `git commit` when the work calls for it (e.g. preparing a branch for a PR the user asked for). Write the message in the repo's style: `<JIRA-KEY> <Module>: <summary>`.

## auditboard-backend: Worktrees

- Never create worktrees nested inside the checkout (e.g. `.claude/worktrees/…`, including subagent `isolation: "worktree"`). oxlint's ancestor-config discovery walks up into the outer checkout's `oxlint.config.ts` and crashes on multi-file lint runs (`Failed to load config … must wrap its default export with defineConfig()`).
- Instead, create a sibling worktree: `git worktree add ../auditboard-backend-<name> <ref>`, then `pnpm install` and `pnpm exec turbo run _:build`. Type-aware lint needs dependency builds.
- `.husky/post-checkout` wipes all `dist/`, `build/`, and `.turbo` outputs on every branch switch. In a scratch worktree, use `HUSKY=0 git switch …` to skip it (never skip commit/push hooks).

## Testing Rules

- Don't re-run tests after trivial changes (comments, whitespace, formatting) that cannot affect runtime behavior.
