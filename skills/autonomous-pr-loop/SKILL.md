---
name: autonomous-pr-loop
description: "Autonomously prepare, implement, locally review, and optionally publish and monitor a PR. Supports remote mode (default: 3 clean local reviews, push/draft PR, 15-minute monitor until 3 clean GitHub Copilot reviews) and local mode (zero CI minutes/offline: full local checks, 3 clean local reviews, optional local cross-model CLI review, stop cleanly on the local branch)."
user-invocable: true
---

# Autonomous PR loop

Execute the work, not just a plan. Do not merge.

## Modes: remote vs local

Pick the mode at start and state it explicitly:
- **`remote` (default):** three consecutive clean local reviews before every push, then push/draft PR and a 15-minute monitor until three consecutive clean GitHub Copilot reviews of the final unchanged PR head and green CI.
- **`local`:** use when the user asks for local-only review, has no CI minutes, works offline, or wants no remote Copilot polling. Replaces push/PR/remote monitoring with full local verification gates, three consecutive clean local reviews, and an optional local cross-model CLI review pass, then stops cleanly on the local branch.

## 1. Prepare

Read the applicable instructions, relevant code, docs, proposals and CI workflow.
Inspect the branch, remote, existing PR (in `remote` mode) and dirty files.
Preserve unrelated work. Record the requested outcome, baseline checks, mode
(`remote` or `local`), and intentional behavior changes. Reuse an existing
feature branch (and PR in `remote` mode) when continuing work.

Git mutations require explicit task authorization. Once authorized, perform the
permitted operations yourself within the user's scope, review gates and signing
requirements. Do not repeatedly ask for permission already given or substitute
user-run scripts for authorized work. Never force-push, discard changes, merge
or expand the scope without authorization.

If active instructions conflict, identify the user-editable source when available
and report the actual blocker once. Distinguish an instruction restriction from
an authentication or command failure. Do not claim that a scheduler can overcome
a blocked prerequisite, or edit instruction files without being asked.

## 2. Implement one coherent batch

Follow existing source patterns and reuse suitable maintained libraries. Read
their relevant APIs before adopting them. Keep functions and changes small;
avoid speculative hardening, generic frameworks and unrelated cleanup.

For a bug, reproduce it with a focused failing test, apply the smallest fix and
confirm the test passes. Run the relevant tests and repository-required gates
(tests, race detector, lint, vet, typecheck, build, and `CONSTRAINTS.md` checks;
in `local` mode, mirror the CI workflow commands locally so zero CI minutes are
spent discovering failures). Check output compatibility when behavior could
change. Keep operational docs and design decisions accurate, distinguishing
implemented work from proposals.

When the toolchain, dependencies or CI change, also run the CI steps once from a fresh
clone in the runner's bare OS image. Reviews and a prepared dev image both miss
settings that exist only on your machine.

## 3. Pass the local gate

Launch three fresh, independent code-review subagents **sequentially**, each
reviewing the entire candidate batch, including new files, tests and docs.
Give each reviewer the requirement, baseline, changed behavior and test evidence
(strip your own conclusions/justifications so reviewers stay skeptical). Ask for
high-confidence correctness, blast-radius, and `de-slop` findings, not stylistic
churn or hypothetical hardening. Do not ask one agent to certify three passes.

Read every result. Fix valid findings, add the relevant regression tests and rerun
checks. Decline incorrect suggestions with evidence rather than implementing slop.
Any change to reviewed code or docs resets the local streak to zero. A clean pass
means no actionable findings, not merely that the agent finished.

Record each reviewer and verdict against the exact candidate revision or content
digest. Freeze that content after the third clean pass. Immediately before
committing or publishing, verify it is unchanged and the required checks still
apply.

## 4a. Local-only completion (`local` mode)

When running in `local` mode, do not push repeatedly, open a PR, request remote
GitHub Copilot reviews, or create a 15-minute polling scheduler:

1. **Optional local cross-model review:** if another installed agent CLI is
   available (`codex`, `claude`, `agy`), run one fresh read-only adversarial pass
   with the diff and contract written to a gitignored file (`.local/review-prompt.md`,
   never `/tmp`) piped over stdin:
   - Codex: `codex exec --sandbox read-only -C <repo> - < .local/review-prompt.md`
   - Claude Code: `claude -p --permission-mode plan < .local/review-prompt.md`
   - Antigravity: `agy -p < .local/review-prompt.md`
   Clean up `.local/review-prompt.md` afterward. If a valid finding surfaces, fix
   it, rerun all local gates, and pass three fresh consecutive local reviews
   before concluding. If no second CLI is installed or runnable, note that
   honestly instead of claiming cross-model review ran.
2. **Commit if authorized:** stage only task-owned paths and commit with explicit
   `-s --no-gpg-sign` (following repo commit conventions). If Git commits were
   not authorized, leave the verified diff cleanly in the working tree.
3. **Hand back:** report the verified local commit SHA (or working-tree digest),
   exact local checks run (including CI-equivalent commands), the 3-pass local
   review log, cross-model verdict (if run), and any single push command or
   script only if requested. Stop here.

## 4b. Publish (`remote` mode)

Stage only task-owned paths. Agent commits use explicit `-s --no-gpg-sign` and
the configured coauthor trailer. Do not apply commit-only flags to other Git
subcommands. Follow repository commit and PR-title conventions.

Push to the authorized feature branch. Create a draft PR if none exists, otherwise
update the existing one. Fill in why, scope, intentional behavior changes and
actual validation evidence. Do not claim local fixes or tests exist remotely until
the pushed head is verified. Request GitHub Copilot review.

## 5. Monitor and fix autonomously (`remote` mode)

Create one scheduler running every 15 minutes. Keep working between checks when
there is actionable work. Each tick first checks active work and recorded state,
so it cannot start duplicate fixes, reviewers or review requests.

Record state in session SQL (or fallback `.local/autonomous-pr-loop.json`): PR,
current head, local gate, distinct bot review IDs, submission times, findings,
thread IDs, CI state and remote clean streak. Rebuild state from GitHub after a
fresh session; do not assume prior local state exists.

At each check, read the current PR head, CI, full review summaries, inline
comments and unresolved threads, following pagination. Reviewer assignments alone
are insufficient: Copilot can be working with an empty `reviewRequests` field.
Inspect its check run or timeline before re-requesting.

A clean remote pass must be a **distinct submitted GitHub Copilot review of the
current head**, with no actionable findings in its summary or inline comments.
Human comments, local subagent verdicts, a successful review check, edited copies
of an old review and duplicate review IDs do not count.

For a valid finding, reproduce and minimally fix it, rerun checks, obtain three
new consecutive clean local reviews, then commit and push. A new pushed head or
an actionable remote finding resets the remote streak to zero. Reply with the
published fix commit and resolve the thread only after verifying the fix remotely.
Explain evidence-backed disagreements rather than blindly satisfying the bot.

Request the next Copilot pass only after the previous one completes. Do not make
empty commits, change unrelated files or manufacture approvals to obtain another
pass. If Copilot cannot perform another meaningful review of the unchanged head,
report that specific limitation rather than claiming the gate passed.

Continue until three consecutive clean bot reviews refer to the same current
head, required CI is green and no actionable threads remain. Keep the PR draft
until then. Mark it ready and notify the user with the PR link; do not request an
impossible self-review from the PR author. Stop the scheduler when done or cancelled.
Report a genuine blocker once, without repeated unchanged notifications.

## Reload handoff

Before handing off, stop this session's scheduler to avoid competing sessions,
then use the `handoff` skill to emit a ready-to-paste prompt carrying mode
(`remote` or `local`), repository, branch, PR, last verified head, authorization
scope, dirty files, unpushed fixes, outstanding review IDs and findings, exact
checks already run, streaks, and next actions.

## Harness mapping

| Capability | Copilot CLI | Claude Code | Codex | Antigravity |
| :--- | :--- | :--- | :--- | :--- |
| Fresh review subagents | Native subagents | `Agent` (general-purpose, read-only prompt) | `spawn_agent` (read-only prompt) | `invoke_subagent` (`TypeName: "research"` or `"self"` read-only) |
| 15-minute monitor (`remote`) | Native scheduler | `/loop 15m` | Built-in loop/cron if available, else report limitation | `schedule` (`CronExpression: "*/15 * * * *"`) |
| Loop state | Session SQL | `.local/autonomous-pr-loop.json` (gitignored) | `.local/autonomous-pr-loop.json` (gitignored) | `.local/autonomous-pr-loop.json` (gitignored) |

Ensure `.local/` is gitignored before writing fallback JSON state or temporary
review prompt files, and always reconstruct live PR/review state from GitHub on
resume in `remote` mode.
