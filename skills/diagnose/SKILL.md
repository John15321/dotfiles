---
name: diagnose
description: "Root-cause diagnosis loop for hard bugs, failing tests, flakes, and performance regressions. Use when asked to diagnose, debug, or investigate something broken, failing, flaky, or slow."
user-invocable: true
---

# Diagnose

Disciplined root-cause loop. Do not hypothesize or patch code before a red feedback loop exists.

Redact secrets (`<REDACTED>`) in every command, log excerpt, and captured artifact. Pass credentials through environment variables rather than inline arguments.

## 1. Build a tight red feedback loop

Construct one command that fails on the exact symptom the user reported and passes once fixed. Prefer in roughly this order:

1. Focused failing test (`go test -run ... -race`, `cargo nextest run <filter>`, `uv run pytest -k ...`, `tofu test`).
2. CLI or HTTP repro script against a fixture input, diffing stdout/exit code.
3. Replay of a captured payload, trace, or log through the failing code path in isolation.
4. Bisection harness (`git bisect run <script>`) when the regression sits between two known revisions.
5. Differential harness (old vs new version or config on the same inputs) or stress/fuzz loop for flaky bugs (raise reproduction rate via concurrency, repeated runs, or tightened timing until reliable).

Treat the loop as a product: strip unrelated setup so it runs in seconds, assert the exact failure rather than "does not crash", and pin time/RNG/filesystem state.

**Stop condition:** If you cannot build an agent-runnable red loop, stop and say what you tried. Ask for environment access, a redacted artifact (log, trace, core dump), or permission to instrument. Do not guess.

## 2. Reproduce and minimize

Run the loop and confirm it shows the exact user-reported symptom, not an adjacent error.

Shrink the repro one input, flag, or step at a time, re-running after each cut, until removing any remaining piece makes it pass. Every surviving element must be load-bearing.

## 3. Hypothesize

Write 3 to 5 ranked, falsifiable hypotheses before testing any of them.

Format: `If <X> is the cause, then <change/probe Y> will produce <observable Z>.`

Discard any hypothesis without a concrete prediction. In interactive sessions, show the ranked list before probing so the user can re-rank or rule out known non-causes; in autonomous runs, proceed directly.

## 4. Instrument and verify

Test one prediction at a time.

- Prefer a debugger, REPL, or targeted trace (`delve`, `pdb`, `rust-lldb`/`rust-gdb`, `cargo miri test` for Rust UB, `strace`, `perf`, `samply`, `go tool pprof`) over broad logging.
- Tag every temporary debug log with a unique prefix (`[DEBUG-<short-id>]`) so cleanup is one grep.
- **Performance regressions:** establish a baseline first and verify what actually limits the number (CPU, I/O, lock contention, cold cache, benchmark noise) before changing code.
- If two fixes built on the same premise fail the same gate, stop, write down the premise explicitly, and test the premise directly.

## 5. Fix the root cause and lock it in

Trace the failure to the first point where an invariant broke and fix it there. Add a defensive guard only when the handled state is genuinely legitimate.

Write a regression test at a real public seam (not a shallow internal mock) before or alongside the fix:
1. Run the test and confirm it fails on the unfixed code.
2. Apply the minimal fix.
3. Confirm the regression test passes and re-run the original un-minimized Phase 1 loop.
4. If no testable seam exists, report that architectural gap explicitly.

## 6. Cleanup

Before finishing:
- Re-run the original un-minimized repro loop and confirm green.
- Grep and remove all `[DEBUG-...]` logs and throwaway scripts/files.
- State the proven root cause in the final reply and commit/PR description.
