---
name: grill
description: "Interrogate a plan, architecture, spec, or design decision in rounds before writing code. Use when the user asks to grill them, interview them, stress-test a design, or resolve ambiguous requirements before implementation."
user-invocable: true
---

# Grill

Resolve design ambiguities before writing code. Model the problem as a **design tree**: every settled decision unlocks the downstream decisions that depend on it.

## Rules

1. **Look up facts yourself.** Never ask the user about repo structure, existing code, configs, or tool behavior you can inspect directly. Spawn a read-only subagent for wide lookups so this thread stays clean.
2. **Ask only the current frontier.** The frontier is the set of decisions whose prerequisites are already settled. Hold downstream questions for later rounds instead of asking hypotheticals that depend on open answers.
3. **One round at a time.** Ask the whole current frontier in one message, numbered (`Q1`, `Q2`, ...). Give a concrete recommended default for each question, worded so "yes" accepts it.
4. **Challenge weak assumptions.** Flag hidden coupling, one-way doors, missing failure modes, and scope bloat. Offer concrete tradeoffs instead of open-ended "what do you think?" prompts.
5. **Do not implement yet.** Keep iterating rounds until the frontier is empty and the user confirms shared understanding.

## Round format

```text
Q1 - <Decision title>: <Concrete question and options>
Default: <Recommended answer and one-line reason>

Q2 - <Decision title>: <Concrete question and options>
Default: <Recommended answer and one-line reason>
```

## Done when

- Every branch of the design tree has been visited.
- Every environment fact was verified directly, not guessed.
- Open assumptions and non-goals are explicit and confirmed by the user.
