---
name: constraints
description: "Establish or audit a repository's mechanical quality bar in CONSTRAINTS.md and replace enforceable prose rules with types, lints, tests, or CI checks. Use when setting up project quality gates, stopping agents from weakening checks, or pruning bloated AGENTS.md and docs prose."
user-invocable: true
---

# Constraints

Move quality judgment out of chat prose and into mechanical checks that outlive the session and block silent regressions.

## 1. Detect before asking

Inspect the repository first without asking what you can read:
- Language/build files: `go.mod`, `pyproject.toml`, `Cargo.toml`, `*.tf`/`*.tofu`, `Makefile`, `package.json`.
- Existing linters, formatters, pre-commit hooks, and CI workflows (`.github/workflows/`, `.gitlab-ci.yml`).
- Existing `CONSTRAINTS.md`, `AGENTS.md`, `CLAUDE.md`, or coding-standards docs.

Summarize what is already enforced in 2 to 4 lines before asking anything.

## 2. Non-negotiable floor

Every project gets this baseline with zero extra setup:
- No new suppression comments (`//nolint`, `# noqa`, `# type: ignore`, `@ts-ignore`, `eslint-disable`, bare `#[allow(...)]`) without an inline reason; in Rust prefer `#[expect(..., reason = "...")]` so stale suppressions warn.
- No unimplemented stubs (`panic("todo")`, `raise NotImplementedError`, empty `catch`/`except: pass`).
- No skipped or deleted tests without a reason in the commit message.
- No hardcoded secrets, tokens, or credentials in source or infra state.
- Never weaken `CONSTRAINTS.md`, linters, or thresholds to make a failing change pass.

## 3. Write or update `CONSTRAINTS.md`

If interactive and dimensions are unclear, ask at most 4 short questions with defaults (which dimensions beyond the floor, block vs warn, measure-and-ratchet vs target numbers, max local gate runtime). In non-interactive runs, apply the floor and flag remaining dimensions for a human.

Every row in `CONSTRAINTS.md` must name the exact command that produces the verdict. A threshold without a command is an aspiration, not a constraint. The same goes for a check that no build target, hook or CI job calls: wire it in, and attach slow ones to the step that produces what they check.

Stack defaults (pick only what matches the repo):

| Stack | Checks |
| :--- | :--- |
| **Go** | `go test -race ./...`, `go vet ./...`, `golangci-lint run`, `deadcode ./...` |
| **Rust** | `cargo fmt --all -- --check`, `cargo clippy --workspace --all-targets --all-features -- -D warnings`, `cargo nextest run --workspace` + `cargo test --doc`, `cargo deny check` (v2 `deny.toml`), `cargo machete`, `cargo llvm-cov nextest` (coverage), `cargo miri test` (if `unsafe`). Declare lint policy in `Cargo.toml` (`[lints]` / `[workspace.lints]`) rather than scattered attributes or CLI flags. |
| **Python (`uv`)** | `uv run ruff check .`, `uv run ruff format --check .`, `uv run mypy .` (or `ty`), `uv run pytest` |
| **OpenTofu / Infra** | `tofu fmt -check -recursive`, `tofu validate`, `trivy config .` (or `tfsec .`) |
| **Cross-stack** | `gitleaks dir . --redact --no-banner`, `osv-scanner scan source -r .` |

Use **ratchets** ("measure current baseline and do not regress") rather than invented targets. Record any temporary exception with rule, path, reason, owner, and expiry date.

Add one pointer line to the repo's `AGENTS.md` / `CLAUDE.md`:
`Read CONSTRAINTS.md before writing code. Do not weaken it to make a change pass.`

## 4. Enforce first, delete dead prose

When auditing existing agent instructions or docs:
1. Classify every claim as: (a) restates code/config/existing linter, (b) mechanically enforceable, or (c) irreducible judgment call.
2. Delete category (a) immediately.
3. Convert category (b) into types, linter rules (whose message names the replacement), CI jobs, or tests. Verify each new check fails on a real violation, then delete the replaced prose completely so no duplicate remains.
4. Keep only concise category (c) judgment calls and safety/policy guardrails. Push task-specific guidance into on-demand skills rather than always-on root files.
