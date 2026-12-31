---
name: explain-to-me
description: "Write a senior-engineer technical briefing explaining a concept, subsystem, research finding, or agent-built change: mechanism, data/control flow, why it is designed that way, tradeoffs, and failure modes. Use when asked to explain, walk through, or help the user understand something built or researched."
user-invocable: true
---

# Explain to me

Deliver a concise, high-signal technical briefing so a senior engineer walks away with an accurate mental model and can review, debug, or modify the subject confidently. Read-only: do not edit files unless asked separately.

## 1. Gather primary evidence first

Never guess from memory or code alone when primary records exist. For large codebases or deep topics, run read-only exploration in subagents to keep this thread clean:

- **How it works (code / agent changes):** inspect the actual diff, entry points, core data structures, state transitions, and call paths. Cite exact `file:line` locations.
- **Why it is built that way:** read git history (`git log`, commit bodies), PR discussions, ADRs, or specs. Separate what the record explicitly states from your own inferences, and say plainly what the record does not answer.
- **External concepts / research:** ground claims in primary sources (specs, RFCs, official docs, library source) and cite only sources actually read.

## 2. Structure the briefing

Scale length to the question; give the compressed version first and stop when the content stops.

1. **Mental model (2 to 3 sentences):** what the thing is, what problem it solves, and the boundary it sits on.
2. **Mechanism (inputs -> runtime flow -> outputs):** walk through the concrete data shapes and execution path, not a flat list of functions or files. For 3+ moving parts, include a clean Mermaid diagram (or short sequence of diagrams adding one component at a time; pin explicit `color:` on any styled classDef).
3. **Why and tradeoffs:** key design decisions, invariants it relies on, alternatives not taken, and where it breaks or hits limits (edge cases, performance/failure modes).
4. **Evidence and gaps:** distinguish verified facts (measured, cited `file:line`, or run output) from inferences and unknowns. For agent-built work, explicitly note what was tested vs unverified.

## 3. Style rules

- Assume shared CS/systems fundamentals; skip beginner definitions and build on them.
- No lectures, quizzes, pacing theater, or framing labels ("the key takeaway", "at its core", "TL;DR").
- Use exact names and one term per concept. Follow `# General Behavior` and `# Writing Style` in global instructions.
- Close cleanly without a recap; optionally note 2 or 3 specific angles worth zooming into next (e.g. a deeper trace, failure path, or history check).
