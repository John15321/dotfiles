---
name: retro-encode
description: "Conduct a post-session retrospective and encode recurring agent mistakes at the highest mechanical level (architecture, types/lint/CI, tests, then skills last)."
disable-model-invocation: true
user-invocable: true
---

# Retro Encode

Turn session friction and recurring agent mistakes into durable improvements so the same mistake cannot repeat.

## 1. Collect mistake classes

Inspect the current session (or specified session/PR), recent commits, reverts, review threads, and active steering files.

Group issues into concrete **mistake classes** (anything that occurred twice, or a high-severity single failure):
- Repeated review findings or user corrections.
- Missing or unwired automated checks (lint, vet, race detector, typecheck, infra scan).
- Navigation traps (files hard to locate, hidden coupling, stale docs).
- Tool waste or steering-file no-ops (rules that never fire or restate what tooling enforces).

## 2. Escalation ladder (fix at the highest level that works)

For each class, pick the highest layer that prevents recurrence:

1. **Architecture:** give state one owner, hide internals behind a narrow module boundary, replace hand-synced lists with one source of truth, delete bad examples agents copy.
2. **Types, lint, or CI:** make the invalid state unrepresentable in types, or add a deterministic lint/pre-commit/CI check whose error message names the replacement. If legacy violations exist, ratchet on changed files only.
3. **Behavior test:** add a regression test at the real seam that fails if the bug returns.
4. **Skill or `AGENTS.md` edit (last resort):** only for genuine judgment calls no tool can enforce. Keep changes short, positive (state what to do), and placed behind progressive disclosure rather than bloating always-on global rules.

## 3. Verify and prune

- For every new check or test, prove it fails on the real past mistake before counting it done.
- Delete any prose rule that a new or existing mechanical check now enforces.
- Remove stale or no-op lines from steering files while editing them.

## 4. Report

List each mistake class ranked by severity:
- **Evidence:** exact commit, thread, or session failure.
- **Layer chosen:** architecture / type-lint-CI / test / skill-doc, and why a higher layer could not enforce it.
- **Change:** file or check added/pruned (or concrete recommendation if editing was not authorized).
