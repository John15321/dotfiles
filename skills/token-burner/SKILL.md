---
name: token-burner
description: "Use on explicit request to spend spare coding-agent capacity on open-ended local repository maintenance. Find, reproduce, fix and review concrete defects without a supplied backlog and without causing regressions. For a known bug use diagnose."
disable-model-invocation: true
user-invocable: true
---

# Token Burner

Start in the current project with no task list required. Choose the next investigation yourself. Never cause regressions in existing system behavior: preserve working behavior, and skip or revert any edit whose blast radius you cannot verify. Optimize for verified user benefit per change. A useful run can end with zero edits.

## Establish the baseline

- Resolve the project from the request and working directory. If several projects are equally plausible, ask which one. Read its instructions, README, relevant design decisions and CI before inspecting implementation. Recheck any prior handoff against the current files.
- Record the branch, revision, staged, unstaged and untracked work. Preserve concurrent edits. Capture the starting behavior and run the project's local checks before changing it. Separate existing failures from new ones. If a check fails, investigate that failure first when feasible.
- Use [autonomous-pr-loop](../autonomous-pr-loop/SKILL.md) in **local** mode for each fix. Follow [de-slop](../de-slop/SKILL.md). Invocation requests local investigation and minimal edits subject to active permissions. Respect read-only requests and default-branch rules. It grants no Git operations, remote CI, publication, credential access, paid services or persistent jobs. If edits are blocked, keep investigating with read-only evidence.

## Keep choosing useful work

Trace a real input through the system to an observable result. Start with the highest-impact path you can check independently. Keep a short session list of paths checked, counterexamples, rejected hypotheses and next probes. Change the input or the question between passes.

1. Look for lost, duplicated or misattributed data, wrong totals and broken core workflows. Reconcile source keys and per-group values with exports. Matching grand totals can hide rows assigned to the wrong group.
2. Exercise user-visible boundaries. Compare views of the same record, direct links with interactive navigation, fresh sessions with restored state, and documented examples with actual output. Try missing versus zero, duplicate labels, rounding boundaries, empty inputs and error recovery where relevant.
3. Check recent changes and under-tested behavior. Fix misleading instructions or visible typos when the intended wording is clear. Leave subjective rewrites, speculative features, dependency churn and broad refactors out.

For example, a committee absent from a district and one that ran but received zero votes can display the same number. Check the source registration list, reproduce both states in the UI and verify that correcting the label preserves totals. A discrepancy in an unused source file alone does not establish a product bug.

## Prove one defect at a time

- State the exact input, expected result and its independent basis, observed result, affected users or records and severity. Distinguish real data from fixtures. Try to disprove the finding against documented exceptions. Defer ambiguous product decisions and continue elsewhere.
- Reproduce on the current baseline. For behavioral changes, first run a focused regression test that fails for the expected reason. If automation is impractical, capture a repeatable before/after observation. For a typo, verify the source and rendered wording. Never weaken assertions or accept regenerated snapshots without explaining every difference.
- Make the smallest root-cause fix. Rerun the same probe and a neighboring case that must stay unchanged. Compare affected outputs against the baseline, including counts and keys for data changes. Explain every changed result. Preserve raw inputs.
- Run the local checks and three consecutive independent clean reviews required by autonomous-pr-loop against the exact batch. Include new files. Recheck the combined result after later fixes. A changed batch restarts review. If any check or existing behavior regresses, repair it or undo only your own isolated change after checking for concurrent edits. Never reset the tree. If verification or independent review is unavailable, mark the batch unverified, avoid stacking edits on it and continue read-only.

## Continue and stop

After each verified batch, pick the next distinct probe without waiting for approval of routine choices. Respect the user's time, scope and usage limits. Reserve enough capacity for verification and handoff. If quota is hidden, say so once and use progress to decide when to stop. Never invent remaining usage.

Stop on user request, approaching budget, a blocker affecting all useful work, or exhaustion of distinct evidence-backed probes. Do not repeat scans to consume tokens. Report each confirmed issue briefly with a concrete before/after example, impact, changed paths and check results. Separate deferred findings from completed fixes. Include unresolved failures, review status and the next useful probe. Keep the handoff in chat unless the user or project requests a file. On resume, recheck the revision and diff before trusting earlier results.
