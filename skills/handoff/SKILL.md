---
name: handoff
description: "Produce a ready-to-paste prompt for a fresh AI session or another harness (Codex, Copilot, Claude, Antigravity) carrying all verified state, permissions, and exact next actions."
disable-model-invocation: true
user-invocable: true
---

# Handoff

Transfer active work cleanly to a fresh session or another harness so the user can copy one block, paste it into the next AI, and hit Enter without adding any framing.

## 1. Stop active loops first

Cancel any active session-scoped timers, schedulers, or PR monitors so the old and new sessions cannot race or open duplicate fixes/reviews. Mention that cancellation in one short line above the prompt block if anything was stopped.

## 2. Emit one ready-to-paste prompt block

Output a single fenced Markdown code block directly in chat (do not create stray markdown files in the repo or `/tmp`; only write `.local/handoff.md` if the user explicitly asks for a file and `.local/` is gitignored).

Write the entire block **directly to the next agent in second-person imperative** ("Continue work on...", "First load...", "Re-verify...", "Start immediately with...") so zero human editing is required.

Include every applicable section inside that single prompt block, referencing specs, PRs, commits, and diffs by path, SHA, or URL instead of duplicating them:

```markdown
Continue work on <short goal>.

Handoff timestamp: <YYYY-MM-DD HH:MM TZ>. Live git, CI, and PR state may have moved on; verify before acting.

## Load first
- Load skills: <harness-neutral skill names, e.g. autonomous-pr-loop (local mode), diagnose, de-slop>
- Read: <key file paths, spec/ADR paths, or PR URL>

## Target and authorization
- Repo: <absolute path>
- Branch: <branch> (last verified HEAD: <sha>)
- PR: <URL or none>
- Authorized actions: <exact scope granted by the user, e.g. commit on feature branch with -s --no-gpg-sign; explicitly list what is NOT authorized such as push/merge/infra apply>

## State (published vs local)
- Published remotely: <pushed SHA / PR state, or "nothing pushed">
- Local / dirty: <unpushed commits, modified/untracked files, local artifacts>
- Active gates / streaks: <local review streak, remote review IDs/streak, or N/A>

## Verified evidence
- <exact command> -> <pass/fail> on <SHA or working tree>
(Never claim earlier checks cover subsequent edits.)

## Decisions and dead ends
- <settled choices not to re-litigate, and failed approaches not to repeat>

## Open items and blockers
- <unresolved review thread IDs/findings, known bugs, or decisions waiting on the user>

## Do next
1. Re-verify live git status, HEAD, and (if applicable) PR/CI state.
2. <concrete next action>
3. <following action and stop condition>
```

## 3. Redact and verify

- Replace secrets, tokens, or private identifiers with `<REDACTED>`.
- Verify every path, branch, SHA, dirty file, and command verdict against current workspace state before emitting the block.
- If the user passed a focus hint (e.g. "next session will only write tests"), tailor `## Do next` to that focus.
