---
name: doubt-review
description: "Fresh-context adversarial and two-axis code or design review (Spec & Blast Radius vs Standards) with execution-backed safety proofs. Use before merging non-trivial changes, when stress-testing a diff or plan, or when asked for an adversarial review or blast-radius check."
user-invocable: true
---

# Doubt Review

Catch blind spots that accumulate during an authoring session by isolating the artifact from the author's reasoning, splitting review axes, and proving the load-bearing safety claim by execution.

Skip for trivial mechanical edits (formatting, renames, one-line obvious fixes).

## 1. Pin scope and strip author reasoning

Resolve the exact review unit before spawning reviewers:
- For code: `git diff --merge-base <base>` plus untracked files (`git ls-files --others --exclude-standard`) and `git log <base>..HEAD --oneline`. Fail fast if the base ref is invalid or the diff is empty.
- For a plan, migration, or infra change: the concrete proposal/diff plus the contract or constraints it must satisfy.

**Strip your reasoning and conclusions.** Hand reviewers only the **artifact** and the **contract** (requirements, issue/spec, relevant callers, tests). Passing your own justification biases reviewers toward agreement.

## 2. Run two fresh-context read-only reviewers in parallel

Spawn two independent, fresh-context read-only subagents so neither axis masks the other. Do not merge or rerank their findings across axes.

### Axis A: Spec, Adversarial & Blast Radius
Brief:
- Assume the author is overconfident. Do not praise or summarize; report concrete issues or state that none were found after thorough inspection.
- Check against the contract: missing or partial requirements, unasked scope creep, wrong edge-case behavior.
- Trace beyond grep: wire/JSON/CLI format changes, state/migration ordering, concurrency/races, teardown/cleanup, pinned library quirks, downstream callers, and infra blast radius.
- Identify the **one or two load-bearing facts** the change's safety depends on.

### Axis B: Standards & Maintainability
Brief:
- Check repo standards (`AGENTS.md`, `CONSTRAINTS.md`, `CONTRIBUTING.md`) and `de-slop` smells (duplicated logic, feature envy, data clumps, primitive obsession, speculative generality, defensive bloat, unnecessary comments).
- Skip anything compilers, linters, or CI already enforce.
- Distinguish hard standard violations from judgment-call smells. Repo standards override generic heuristics.

If the environment lacks subagents, state that fresh-context isolation is unavailable and run both axes explicitly in separate passes, marking the review as degraded.

## 3. Prove the load-bearing safety fact

Rate each safety claim by the highest evidence level reached:
1. Asserted in prose (insufficient for high-risk changes).
2. Cited exact `file:line` or library source.
3. Walked failure path step by step showing it cannot trigger.
4. Executed a real test or small script calling the actual code/library that fails loudly if the assumption is wrong.
5. Reproduced in the running system.

For concurrency, migrations, wire formats, parsers, or infra changes, push the key safety fact to level 4 instead of relying on prose. If unproven, label it **unproven**.

## 4. Optional cross-model second opinion

For high-stakes changes (security, auth, data migrations, irreversible infra, subtle concurrency), offer a cross-model pass when another CLI is installed (`codex`, `claude`, `agy`).

Write the isolated adversarial prompt (artifact + contract only, no author reasoning) to a gitignored file (e.g. `.local/doubt-prompt.md`, never `/tmp`) and pipe via stdin in read-only mode so shell metacharacters stay inert:
- Codex: `codex exec --sandbox read-only -C <repo> - < .local/doubt-prompt.md`
- Claude Code: `claude -p --permission-mode plan < .local/doubt-prompt.md`
- Antigravity: `agy -p < .local/doubt-prompt.md`

Verify the binary exists first; if unavailable or failing, report it honestly rather than silently skipping. Clean up the prompt file afterward.

## 5. Report

Output three short sections:
- `## Spec & Blast Radius` (findings with `file:line` + the load-bearing safety fact, its evidence level 1 to 5, and proof output or `unproven`)
- `## Standards` (hard violations vs judgment calls)
- **Summary:** one line per axis (finding count + worst item). Do not collapse both axes into one verdict.
