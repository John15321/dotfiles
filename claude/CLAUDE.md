# Claude Code

Shared global instructions load from `rules/global.instructions.md`.
Rules referring to Copilot's own actions also apply to Claude Code, including
Git permission rules and `-s --no-gpg-sign` for agent-created commits.
GitHub Copilot reviews remain separate remote reviews, not local Claude reviews.

Use the shared skills linked into `~/.claude/skills/` through Claude Code's
native skill mechanism. For `autonomous-pr-loop`:
- Spawn three fresh general-purpose subagents sequentially with read-only review
  instructions (or a specialized code-review agent if available).
- Use `/loop 15m` for the single 15-minute PR monitor; keep the session open and
  cancel the schedule when work completes, blocks, cancels, or hands off.
- Store fallback state in `.local/autonomous-pr-loop.json` (ensure `.local/` is
  gitignored) and reconstruct live review status from GitHub on resume.
