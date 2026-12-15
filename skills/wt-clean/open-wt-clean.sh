#!/bin/bash

fail() {
    printf 'wt-clean: %s\n' "$*" >&2
    exit 1
}

[[ $# -le 1 ]] || fail 'Supply at most one repository directory.'
dir=${1:-$PWD}
[[ -d "$dir" ]] || fail "Not a directory: $dir"
repo=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) || fail "Not inside a Git repository: $dir"

command -v jq >/dev/null || fail 'Command not found: jq'
command -v rex >/dev/null || fail 'Command not found: rex'
[[ -n "${REX_BLOCK:-}" ]] || fail 'Run this skill from a Rex terminal.'

identity=$(rex whoami --json) || exit 1
session=$(jq -er '.session_id | strings | select(length > 0)' <<< "$identity") ||
    fail 'Cannot resolve the Rex session.'
window=$(jq -er '.window_id | strings | select(length > 0)' <<< "$identity") ||
    fail 'Cannot resolve the Rex window.'

snapshot() {
    git -C "$repo" worktree list --porcelain | awk '
      /^worktree / { wt = substr($0, 10) }
      /^branch /   { br = substr($0, 8); sub(/^refs\/heads\//, "", br) }
      /^$/ { if (wt != "") print wt "\t" (br != "" ? br : "(detached)"); wt = ""; br = "" }
      END  { if (wt != "") print wt "\t" (br != "" ? br : "(detached)") }
    ' | sort
}

branches() {
    git -C "$repo" for-each-ref --format='%(refname:short)' refs/heads | sort
}

before_worktrees=$(snapshot) || fail 'Cannot list worktrees.'
before_branches=$(branches) || fail 'Cannot list branches.'

args=$(jq -n --arg w "$window" --arg cwd "$repo" '{
  window_id: $w, bounds: [0.2, 0.2, 0.6, 0.6], focus: true,
  layout: {block: {flavor: "com.superlogical.terminal.shell", label: "wt-clean",
    options: {shell: "zsh", interactive: true, cwd: $cwd, command: ["wt-clean"]}}}}') || exit 1

result=$(rex api call -s "$session" session.new_layer "$args") ||
    fail 'Rex did not confirm the floating pane. Check the session before retrying.'
block=$(jq -er '.block_ids[0] | strings' <<< "$result") || fail 'Rex returned no pane ID.'

printf 'Waiting for the wt-clean pane to close...\n'
rex wait --for 30m "$block" >/dev/null 2>&1
if rex api call -s "$session" session.view '{}' | grep -qF "\"$block\""; then
    fail 'The wt-clean pane is still open after 30 minutes. Re-run once it closes.'
fi

after_worktrees=$(snapshot) || fail 'Cannot list worktrees after cleanup.'
after_branches=$(branches) || fail 'Cannot list branches after cleanup.'

removed_worktrees=$(comm -23 <(printf '%s\n' "$before_worktrees") <(printf '%s\n' "$after_worktrees") | sed '/^$/d')
removed_branches=$(comm -23 <(printf '%s\n' "$before_branches") <(printf '%s\n' "$after_branches") | sed '/^$/d')

printf 'Removed worktrees:\n'
if [[ -n "$removed_worktrees" ]]; then
    while IFS=$'\t' read -r path branch; do
        printf '  %s\t%s\n' "${path/#$HOME/~}" "$branch"
    done <<< "$removed_worktrees"
else
    printf '  (none)\n'
fi
printf 'Deleted branches:\n'
printf '%s\n' "${removed_branches:-(none)}" | sed 's/^/  /'
