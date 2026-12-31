# dotfiles

Personal configuration, synced across machines.

## Contents

- `nvim/`: AstroNvim user config (symlinked to `~/.config/nvim`)
- `tmux/tmux.conf`: tmux config (symlinked to `~/.tmux.conf`)
- `instructions/global.instructions.md`: shared global agent rules linked to Copilot CLI (`~/.copilot/instructions/`), Claude Code (`~/.claude/rules/global.instructions.md`), Codex (`~/.codex/AGENTS.md`), and Antigravity (`~/.gemini/AGENTS.md`)
- `instructions/copilot-remote.instructions.md`: Copilot-only note on steering this machine's Copilot from GitHub Mobile
- `bin/enable-copilot-remote`: starts a detached Copilot CLI with remote access for GitHub Mobile (linked to `~/.local/bin`); `attach`, `status`, `stop` subcommands
- `claude/CLAUDE.md`: Claude Code adapter linked to `~/.claude/CLAUDE.md`
- `skills/`: canonical Agent Skills shared across all four harnesses, linked individually into `~/.agents/skills/` (Codex and Antigravity), `~/.copilot/skills/` (Copilot CLI), and `~/.claude/skills/` (Claude Code)

## Shared skills

| Skill | Invocation | Purpose |
| :--- | :--- | :--- |
| [grill](skills/grill/SKILL.md) | Model + user | Design-tree interrogation in rounds before coding |
| [explain-to-me](skills/explain-to-me/SKILL.md) | Model + user | Senior-engineer briefing on a concept, subsystem, research finding, or agent-built change |
| [diagnose](skills/diagnose/SKILL.md) | Model + user | Tight red feedback loop, minimization, ranked hypotheses, root-cause fix |
| [tdd](skills/tdd/SKILL.md) | Model + user | Vertical red-green slices testing observable behavior at public seams |
| [de-slop](skills/de-slop/SKILL.md) | Model + user | Clean-code standards plus behavior-preserving refactoring, regression harnesses, and library handoffs |
| [doubt-review](skills/doubt-review/SKILL.md) | Model + user | Fresh-context adversarial Spec/Blast-Radius vs Standards review with execution proofs |
| [constraints](skills/constraints/SKILL.md) | Model + user | Mechanical quality bar (`CONSTRAINTS.md`), ratchets, and pruning dead prose |
| [autonomous-pr-loop](skills/autonomous-pr-loop/SKILL.md) | Model + user | Autonomous review loop in `remote` mode (3 local + 3 Copilot PR passes) or `local` mode (zero CI minutes, local + optional cross-model CLI review) |
| [3d-work](skills/3d-work/SKILL.md) | Model + user | Front-door 3D modeling, CAD, FDM printing, rendering, slicing, and 3D-platform publishing workflow |
| [autonomous-cad-loop](skills/autonomous-cad-loop/SKILL.md) | Model + user | Parametric CAD and 3D-print iteration with specialist reviews and physical gates |
| [token-burner](skills/token-burner/SKILL.md) | Explicit only | Find and reproduce defects without a backlog, then verify minimal fixes with local tests and independent reviews |
| [retro-encode](skills/retro-encode/SKILL.md) | Explicit only | Post-session retro encoding recurring mistakes at the highest mechanical layer |
| [handoff](skills/handoff/SKILL.md) | Explicit only | Ready-to-paste prompt for a fresh session or another harness carrying verified state and next steps |
| [pickup](skills/pickup/SKILL.md) | Explicit only | Resume work in a fresh session or harness from a handoff brief, local file, or live git/PR state with drift verification |
| [backup-work](skills/backup-work/SKILL.md) | Explicit only | Audit hygiene, sign-off commit (`-s --no-gpg-sign`), and push workspace changes to the remote branch |
| [explain-skills](skills/explain-skills/SKILL.md) | Explicit only | Live refresher scanning installed skills across harnesses and summarizing their mechanisms |

Explicit-only skills set `disable-model-invocation: true` in `SKILL.md` and
`policy.allow_implicit_invocation: false` in `agents/openai.yaml` (for Codex).

## Setup on a new machine

```shell
git clone https://github.com/John15321/dotfiles.git ~/dotfiles
~/dotfiles/setup.sh
```

Run `./setup.sh --claude-only` to link only Claude Code configuration.
`CLAUDE_CONFIG_DIR` is honored when set; otherwise Claude uses `~/.claude`.

`setup.sh` prunes broken symlinks that previously pointed into this repo, backs
up conflicting non-matching destinations (`.bak`, `.bak.1`, ...), and links each
skill individually so unrelated machine-local skills stay untouched.

## Updating

Edit files directly through the symlinks (e.g. `~/.config/nvim` or `~/.agents/skills/<name>`), then:

```shell
cd ~/dotfiles
git add -A
git commit -s -m "Update config"
git push
```
