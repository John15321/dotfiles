#!/usr/bin/env bash
# Symlinks this dotfiles repo's contents into place.
# Run after cloning: ./setup.sh
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
CLAUDE_ONLY=false

if [ "$#" -gt 1 ] || { [ "$#" -eq 1 ] && [ "$1" != "--claude-only" ]; }; then
  echo "Usage: $0 [--claude-only]" >&2
  exit 2
fi
if [ "${1:-}" = "--claude-only" ]; then
  CLAUDE_ONLY=true
fi

# Remove broken symlinks that previously pointed inside this dotfiles repo
# (e.g. retired skills or moved paths), leaving unrelated links intact.
prune_stale_link() {
  local target="$1"
  if [ -L "$target" ] && [ ! -e "$target" ]; then
    case "$(readlink "$target")" in
      "$DOTFILES_DIR"/*)
        rm "$target"
        echo "Removed stale link $target"
        ;;
    esac
  fi
}

prune_stale_links_in() {
  local dir="$1"
  [ -d "$dir" ] || return 0
  local entry
  for entry in "$dir"/*; do
    [ -L "$entry" ] || continue
    prune_stale_link "$entry"
  done
}

link() {
  local src="$1" dest="$2"
  local backup_base="${3:-$dest.bak}" backup number=1
  backup="$backup_base"
  mkdir -p "$(dirname "$dest")"
  prune_stale_link "$dest"
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    echo "Already linked $dest -> $src"
    return
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    while [ -e "$backup" ] || [ -L "$backup" ]; do
      backup="$backup_base.$number"
      number=$((number + 1))
    done
    mkdir -p "$(dirname "$backup")"
    echo "Backing up existing $dest -> $backup"
    mv "$dest" "$backup"
  fi
  ln -sfn "$src" "$dest"
  echo "Linked $dest -> $src"
}

if [ "$CLAUDE_ONLY" = false ]; then
  prune_stale_links_in "$HOME/.copilot/skills"
  prune_stale_links_in "$HOME/.agents/skills"
  prune_stale_links_in "$HOME/.agents"
  prune_stale_link "$HOME/.copilot/instructions"

  link "$DOTFILES_DIR/nvim" "$HOME/.config/nvim"
  link "$DOTFILES_DIR/tmux/tmux.conf" "$HOME/.tmux.conf"
  link "$DOTFILES_DIR/instructions" "$HOME/.copilot/instructions"
  link "$DOTFILES_DIR/bin/enable-copilot-remote" "$HOME/.local/bin/enable-copilot-remote"
  link "$DOTFILES_DIR/instructions/global.instructions.md" "$HOME/.codex/AGENTS.md"
  link "$DOTFILES_DIR/instructions/global.instructions.md" "$HOME/.gemini/AGENTS.md"
fi

prune_stale_links_in "$CLAUDE_DIR/skills"
prune_stale_links_in "$CLAUDE_DIR/agents"
prune_stale_links_in "$CLAUDE_DIR/rules"

link "$DOTFILES_DIR/claude/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md"
link "$DOTFILES_DIR/instructions/global.instructions.md" "$CLAUDE_DIR/rules/global.instructions.md"

# Each skill is linked individually so machine-local skills remain untouched.
# ~/.agents/skills is shared by Codex and Antigravity via the Agent Skills standard.
for skill in "$DOTFILES_DIR"/skills/*/; do
  name="$(basename "$skill")"
  if [ "$CLAUDE_ONLY" = false ]; then
    link "${skill%/}" "$HOME/.agents/skills/$name" \
      "$HOME/.agents/backups/skills/$name.bak"
    link "${skill%/}" "$HOME/.copilot/skills/$name" \
      "$HOME/.copilot/backups/skills/$name.bak"
  fi
  link "${skill%/}" "$CLAUDE_DIR/skills/$name" \
    "$CLAUDE_DIR/backups/skills/$name.bak"
done

if [ "$CLAUDE_ONLY" = true ]; then
  echo "Done. Restart Claude Code to pick up the config."
else
  echo "Done. Restart nvim / Copilot CLI / Claude Code / Codex / Antigravity to pick up the config. New tmux servers will load the tmux config."
fi
