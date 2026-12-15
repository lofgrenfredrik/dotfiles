---
name: wt-clean
description: Open the wt-clean zsh function in a floating Rex pane to pick worktrees to remove.
disable-model-invocation: true
---

# Clean worktrees

The `wt-clean` function in `~/.zsh_functions` opens an `fzf` picker that only
the user can drive, so it runs in a floating Rex pane rather than in Copilot's
shell.

1. From the invoking directory, run
   the `wt-clean/open-wt-clean.sh` helper under `~/.agents/skills` directly,
   with no arguments. In the standalone command, use the literal absolute path
   with the home directory expanded, not `$HOME` or `~`, so it matches saved
   command approvals. Quote the path if needed. Use a long initial wait (600
   seconds): the helper opens a
   centered floating pane at 60% of the window, then blocks until the user
   closes the picker. If it is still running when the wait ends, wait for its
   completion notification rather than re-running it.
2. Tell the user to select worktrees with TAB and confirm with ENTER, or press
   ESC to cancel. Selecting a worktree also deletes its local branch, even if
   unmerged; remote branches are untouched.
3. When the helper finishes, report the removed worktrees as a Markdown table
   with columns Worktree path and Branch, followed by any deleted branches. If
   nothing was removed, say so. If the helper fails, report its error. If Rex
   times out, check the session before retrying to avoid a duplicate pane.
