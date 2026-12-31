---
name: explain-skills
description: "Scour installed skills (dotfiles, global, and workspace-local) and present a concise refresher explaining what each skill does, its mechanism, and when to invoke it."
disable-model-invocation: true
user-invocable: true
---

# Explain Skills

Give the user a live, accurate refresher on their installed skills by reading the actual `SKILL.md` files on disk rather than relying on memory or stale docs.

## 1. Discover and deduplicate installed skills

Scan these directories when present, skipping `.trash`, `.system`, and `backups`:
- Workspace (if inside a project): `.agents/skills/*/SKILL.md`, `.claude/skills/*/SKILL.md`, `.github/skills/*/SKILL.md`
- User global: `~/.agents/skills/*/SKILL.md`, `~/.claude/skills/*/SKILL.md`, `~/.copilot/skills/*/SKILL.md`, `~/.codex/skills/*/SKILL.md`

Resolve each `SKILL.md` path (`realpath`) to deduplicate skills symlinked across multiple harnesses, and record which harnesses link each skill.

## 2. Read each skill

For every unique `SKILL.md`, inspect:
- Frontmatter: `name`, `description`, and whether `disable-model-invocation: true` is set (also check `agents/openai.yaml` for Codex `allow_implicit_invocation: false`).
- Body: core workflow, gates, or checks (the actual mechanism, not just the description string).
- Sibling assets: note any `scripts/` or `references/` bundled with the skill.

Skip `explain-skills` itself unless the user asks for a complete inventory. If the user passed a topic or filter (e.g. "review", "debugging", "CAD"), narrow the output to matching skills.

## 3. Present the refresher

Group by source (`Shared dotfiles`, `Workspace`, `Machine-local / other`). For each group, output a compact table or tight list covering:
- **Skill**: name and invocation mode (`auto` vs `explicit-only`)
- **Mechanism**: what it actually runs or enforces (gates, subagents, loops, commands)
- **When to use**: concrete trigger situation
- **Harnesses**: where it is linked (flag any missing or broken symlink)

Keep each entry to 1 or 2 tight lines. End with one short note only if a broken symlink, harness mismatch, or duplicate skill name was found.
