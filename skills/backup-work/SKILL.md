---
name: backup-work
description: "Safely audit, stage, sign-off commit (-s --no-gpg-sign), and push current workspace changes to the remote branch when the user wants work backed up."
disable-model-invocation: true
user-invocable: true
---

# Backup work

Back up the current repository's working tree to its remote branch cleanly and without hanging on interactive prompts.

## 1. Check branch and authorization

1. Inspect `git branch --show-current`, remote default branch (`git symbolic-ref --short refs/remotes/origin/HEAD`), and `git status -u`.
2. Explicit invocation (`/backup-work`) authorizes staging, committing, and pushing on a non-default branch.
3. If `HEAD` is on the repository's default branch (`main`/`master` or `origin/HEAD`), stop and ask for confirmation before committing or pushing, unless the user explicitly named or authorized that default branch in the same turn.
4. If `HEAD` is detached, stop and ask which branch to create or push to.

## 2. Pre-flight hygiene

Run before staging anything:

- If the working tree is clean and there are no unpushed commits (`git status -sb`), report that nothing needs backing up and stop.
- Check untracked and modified files for hazards:
  - Secrets or credentials (`.env`, private keys, tokens, cookies). Never stage them; stop and report if present.
  - Stray local artifacts (`*.FCBak`, `result.json`, `.local/`, `local-scripts/`, `.venv/`, build caches). Do not stage scratch files; delete obvious stray artifacts or ensure they are covered by `.gitignore` when appropriate.
  - Oversized files (`> 50 MB`, as GitHub rejects `> 100 MB`). Warn and stop before committing anything near the limit.
- Never run destructive Git commands (`reset --hard`, `push --force`, `clean -fd`, or history rewrites on shared branches).

## 3. Commit and push

1. Stage intended changes explicitly (or `git add -A` once pre-flight confirms every tracked/untracked file belongs in the repo).
2. Commit with sign-off and without GPG passphrase prompts:
   ```shell
   git commit -s --no-gpg-sign -m "<concise imperative summary>"
   ```
   Keep the message short, imperative, and focused on intent rather than listing volatile counts or magic numbers.
3. Push to the tracking remote (`git push`, or `git push -u origin <branch>` if the branch has no upstream yet).
4. If the push is rejected (non-fast-forward / remote ahead), stop and report the divergence; never force-push.
5. Verify clean state with `git status -sb`.

## 4. Report

Reply in 1 to 2 lines with the branch name, commit SHA, remote ref pushed, and working-tree status.
