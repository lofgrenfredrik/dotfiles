---
name: wt-switch
description: Open Copilot in a new Rex tab for a Git branch, creating the worktree if needed.
disable-model-invocation: true
---

# Open a worktree

1. Use the branch name supplied with `/wt-switch <branch>`. If omitted, ask for it.
2. From the invoking directory, call the `wt-switch/open-worktree.sh` helper under `~/.agents/skills` directly with the branch name as one literal argument. In the standalone command, use the literal absolute path with the home directory expanded, not `$HOME` or `~`, so it matches saved command approvals. Quote the path if needed.
3. Report the worktree path and new Rex tab. If the helper fails, report its error and any worktree it created. If Rex reports a timeout, check the tab layout before retrying.
