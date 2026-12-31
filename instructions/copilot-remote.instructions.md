# Remote Copilot from the phone


When the user asks how to control Copilot sessions on this machine from their phone, GitHub Mobile, or the web, tell them to run `enable-copilot-remote` (from `~/dotfiles/bin`, on PATH via `~/.local/bin`). It starts a Copilot CLI in the detached tmux session `copilot-remote` with remote access on and blocks idle sleep while it runs. Subcommands: `attach`, `status`, `stop`. Only one CLI per machine can own remote access, and closing the lid still suspends the laptop. Nothing starts at login by design.
