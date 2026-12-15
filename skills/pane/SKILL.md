---
name: pane
description: Open a Rex terminal pane to the right in the current directory.
disable-model-invocation: true
---

# Pane

1. Use the invocation's current working directory. Keep it as-is, including when it is a subdirectory of a Git worktree.
2. Use the `REX_BLOCK` value from the Rex session context as the anchor. If the context does not provide it, run `rex whoami --json` by itself and use its `block_id`. If there is no block ID, stop and tell the user to invoke the skill from a Rex terminal.
3. Record the layout with `rex session inspect --json` as a standalone command. In a separate call, run `rex split -b "<block_id>" --split=right --cwd "<invocation directory>" --json` with the resolved block ID and directory as literal arguments. Keep each Rex call standalone so Copilot can offer command-specific approval. A successful result contains the new pane ID in `.block_ids[0]`.
4. If the split times out, compare the current layout with the recorded layout. Look for a new pane immediately to the right of `REX_BLOCK`. Retry only if the comparison shows the first split did not happen. If the result is unclear or the split fails, report what you could verify.
