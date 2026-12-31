---
name: de-slop
description: "Clean-code standards and behavior-preserving refactoring/de-slop workflow. Use when writing, reviewing, simplifying, shrinking, restructuring, or de-slopping code, or when replacing hand-written code with maintained libraries."
user-invocable: true
---

# De-slop

Write and refactor code for an experienced engineer who knows several languages but not this one. Code is read far more often than written; when a rule makes a specific piece harder to read, the reader wins.

## Part 1: Clean code standards

Apply when writing, reviewing, or reshaping code:

- **Names:** reveal intent from the problem domain. Types are nouns (`Invoice`, `PaymentValidator`); functions are verbs (`send_invoice`). Use full, searchable names (`ecosystem`, not `typ`; `fileErr`, not `e`). Avoid empty names (`data`, `info`, `manager`, `helper`, `util`, `misc`, `tmp`), encodings, and shadowed variables. Name length grows with scope. Use one word per concept across the codebase (do not mix `fetch`, `get`, and `retrieve`).
- **Functions and control flow:** small, one abstraction level, ordered top-down (public entry point first, helpers below in call order). Keep argument lists short (group related fields into a type; split boolean flag args into two functions). Separate commands from queries; avoid hidden side effects. Use guard clauses and early returns. Prefer plain loops and standard library helpers over clever closures, recursive closures, hand-rolled worker pools, or channel tricks. Do not over-fragment one clear algorithm across tiny single-call jumps.
- **Comments:** rename or restructure instead of explaining *what* the code does. Keep comments only for *why* (intent, non-obvious consequences, external constraints, legal headers). Delete commented-out code. Prefer toolchain-verified docs (e.g. Rust doctests).
- **Boundaries and data:** objects hide state and expose behavior; plain data structs expose data without behavior. Follow the Law of Demeter (no `a.b().c().d()` chains). Wrap third-party APIs at boundaries. No `util`/`common`/`misc` packages, and no interface until a second implementation exists.
- **Error handling:** keep error paths idiomatic (`Result`, error returns, exceptions) and separate from main logic. Never swallow errors silently; attach actionable context. Avoid returning `null`/`None` as a lazy default.
- **Tests and simplicity:** write fast, independent, repeatable behavior tests at public seams (arrange, act, assert). Follow KISS and YAGNI. Remove real knowledge duplication (DRY) without merging coincidental lookalikes. Delete dead code (`deadcode`, `unused` lint) and test-only exports.
- **Smells to catch:** rigidity, fragility, feature envy, data clumps, primitive obsession, repeated switches, shotgun surgery, speculative generality, magic numbers, and clean-code theatre (renaming/extracting without making the reader better off).

## Part 2: Behavior-preserving de-slop workflow

Use when cleaning up, shrinking, or restructuring an existing codebase:

### 1. Establish the baseline
Read docs, ADRs, and production files first. Confirm tests, vet, and lint are green and note the exact gate command (including env vars like `GIT_CONFIG_GLOBAL=/dev/null`). Locate dead code and record baseline lines with `scripts/count-code-lines.py <base-rev>`.

### 2. Build the regression net first
Keep existing test assertions intact; update a test only when a signature or feature intentionally changes, moving tests alongside their code.

Copy `scripts/compare-binaries.sh` for CLIs/binaries and run the base build against the working tree across every subcommand, output format, real input, error path, and `--help` (normalizing only nondeterministic timestamps/IDs). Keep a written list of intended diffs; any unintended diff is a regression. For risky rewrites of pure logic (parsers, version comparators), run a throwaway differential test over large generated input sets expecting zero mismatches.

### 3. Refactor one package at a time
Run the full gate and comparison harness after each package/module. Prefer shared option structs over duplicated flags, one helper over repeated loops, `cmp.Or` / match tables over nested conditionals, and named regex groups.

### 4. Restructure by domain, not feature history
- Hold shared types in one small vocabulary package with zero internal imports.
- Give each external data source its own package owning fetch, parse, and match.
- Make outputs depend only on the vocabulary package, never on source internals.
- Give each package a short doc/README (intent and logic) and record structural choices in the project ADR/decision log.

### 5. Hand code to maintained libraries carefully
Before replacing hand-written code with a library, verify:
- Exact semantic match (e.g. `golang.org/x/mod/semver` rejects Gentoo `-r1` as pre-release).
- Maintenance status, dependency weight, and minimum toolchain version.
- What the library does *not* handle (pagination, concurrency, validation) so you keep only that part.
- Read the library's source on the paths you call (watch for uncancellable retry sleeps, string-only errors, zero-value config overrides, or swallowed write errors). Document intentional behavior changes (timeouts, retries, error wording).

### 6. Reject defensive bloat
Fix real bugs only. Decline, with a one-line reason, speculative hardening against operator mistakes or trusted servers (extra locking, tamper-proofing, crash atomicity, arbitrary size limits, or credential plumbing in a project that handles no credentials). Re-measure code lines after each review round and question any growth.

### 7. Verify and deliver
Run `doubt-review` or `autonomous-pr-loop` before publishing. Include a before/after line-count table from `scripts/count-code-lines.py` (production vs tests), intentional behavior changes, and actual harness/test evidence in the PR or summary.

### 8. Replace a whole implementation in steps
Build the new version next to the old one, compare all outputs by content and explain every difference. Then switch all callers and archive the old version. Delete it only after a release and with the owner's consent, leaving a pointer to its last commit.

## Bundled scripts

- `scripts/count-code-lines.py [--ext .go] [--comment //] REV...`: counts non-blank, non-comment lines split into production vs tests across git revisions.
- `scripts/compare-binaries.sh <base-rev>`: builds base vs working tree, runs both on identical cases, and reports `SAME`/`DIFF` per case.
