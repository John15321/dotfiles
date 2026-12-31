---
name: pickup
description: "Resume work cleanly in a fresh AI session or another harness by ingesting a handoff brief (pasted, local file, or reconstructed from live git/PR state), reconciling drift against workspace reality, and continuing from the verified stopping point."
disable-model-invocation: true
user-invocable: true
---

# Pickup

Reconstruct active work in a fresh session or different harness without trusting stale summaries, then continue cleanly from verified workspace reality.

## 1. Locate the handoff source

Resolve the starting context in this order (stop at the first match, unless the user explicitly points to another):

1. **Inline or explicit source:** a handoff prompt pasted alongside `/pickup`, or a specific file path, PR URL, issue URL, or focus hint provided by the user.
2. **Local handoff artifact:** check gitignored local files (`.local/handoff.md`, newest `.local/handoff-*.md`, `.local/pickup.md`). Always check the file's timestamp and report it so an old brief is never mistaken for current state.
3. **Cold workspace reconstruction:** if no handoff exists, rebuild state from live repository truth:
   - Git state: `git branch --show-current`, `git status -sb`, `git log --oneline -n 10`, `git diff --stat`, `git stash list`, `git worktree list`.
   - Remote/PR state (when `gh` is available and authenticated): open PR, checks, and unresolved review threads for the current branch.
   - Repo guidance: `README.md`, `CONSTRAINTS.md`, and any active design doc or ADR referenced by recent commits.

## 2. Reconcile against live workspace reality

Treat every handoff brief as a point-in-time snapshot, never as proof of current state. Before editing anything:

1. Verify repo path, active branch, `HEAD` SHA, dirty/untracked files, stashes, and worktrees against what the brief claims.
2. When a PR, CI run, or remote branch is referenced, fetch live status rather than relying on the brief's timestamped snapshot.
3. Check for drift: branch mismatch, moved `HEAD`, unexpected dirty edits, missing files, merged/closed PR, or stale verification claims (test results from an earlier SHA never cover subsequent edits).
4. Load every skill named in `## Load first` and read the cited files, specs, or PR context before planning edits.
5. Honor recorded decisions and rejected dead ends from the brief unless new live evidence contradicts them.

## 3. Enforce authorization boundaries

- When the user pastes a handoff block directly in the current turn, follow its explicit authorization scope while still obeying default-branch (`main`/`master`/`origin/HEAD`) and state-changing infra confirmation rules.
- When resuming from a saved local file or a cold workspace, treat destructive or external permissions (commit, push, PR actions, infra apply) as **not granted** until the user confirms them in this session.
- Never silently delete, overwrite, or commit unexpected dirty changes discovered during reconciliation.

## 4. Brief check and resume

Output a tight pickup summary (at most 5 bullets):
- **Source:** inline brief, local file (with timestamp), or cold git/PR reconstruction.
- **State match / drift:** exact branch, `HEAD` SHA, dirty files, and any discrepancy versus the brief.
- **Loaded context:** skills loaded and key files/PRs read.
- **Next step:** concrete action and stop condition.

Then:
- **Proceed immediately** into the first concrete step when the brief matches live state, intent is unambiguous, and the action is within current authorization.
- **Stop and ask one focused question** when drift invalidates the plan, cold reconstruction leaves intent unclear, or the next step requires missing authorization (such as default-branch Git actions or external mutations).

If resuming from a transient `.local/handoff.md` file whose contents have been verified and superseded by new progress, note that it is consumed so later sessions do not re-read a stale handoff.
