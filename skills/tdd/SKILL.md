---
name: tdd
description: "Test-driven development with vertical red-green-refactor slices testing observable behavior at public seams. Use when building features or fixing bugs test-first, or when asked for TDD or regression tests."
user-invocable: true
---

# Test-Driven Development

Drive implementation with tight red-green cycles that produce tests worth maintaining.

## 1. Pick seams before writing tests

A **seam** is a public boundary where you observe behavior without reaching into internals (public package API, CLI subcommand, HTTP/RPC handler, wire/file format boundary, OpenTofu module interface).

For multi-file features, list the proposed seams first with one line each on what they catch and what they miss, and confirm them before writing bulk tests.

## 2. Work in vertical slices

Never write all tests up front and all implementation after (horizontal slicing locks in imagined internal shapes).

Run one vertical slice at a time:
1. **Red:** write one small test for one observable behavior at the seam. Run it and verify it fails for the expected reason.
2. **Green:** write the smallest production change that makes the test pass. Do not add speculative options or code for future tests.
3. **Repeat:** pick the next slice based on what the last slice revealed.

Save broader structural refactoring for after the slices pass (or use `de-slop`), keeping tests green throughout.

## 3. Anti-patterns to reject

- **Implementation-coupled tests:** mocking internal collaborators, testing private helpers, or asserting internal call order. A test must survive internal refactors and fail only when observable behavior breaks.
- **Tautological assertions:** recomputing expected output using the same formula or helper as production code. Derive expected values from independent literals, worked examples, fixtures, or specs.
- **Mock drift:** hand-invented boundary fakes that return shapes or errors the real dependency never produces. Ground boundary doubles in recorded fixtures, schemas, or contract tests.
- **Unverified red:** trusting a test you never saw fail on the missing/broken behavior.

## 4. Stack conventions

- **Go:** table-driven tests with `t.Run`, `go test -race ./...`, golden files or `testing.F` fuzzing for parsers/formatters, differential tests when replacing pure logic.
- **Rust:** `cargo nextest run` for fast isolated unit/integration runs plus `cargo test --doc` for executable doctests; place black-box seam tests in `tests/`; use `proptest` or `cargo fuzz` for parsers/invariants and `cargo miri test` when touching `unsafe`.
- **Python:** `uv run pytest`, small explicit fixtures, no monkeypatching internals when dependency injection at the boundary works.
- **OpenTofu / infra:** `tofu validate` and `tofu test` for module contracts and variable validation; static checks (`trivy` / `tfsec`) in the gate.
- **CLIs / binaries:** black-box invocation on fixture inputs comparing exit code, stdout, stderr, and generated files.
