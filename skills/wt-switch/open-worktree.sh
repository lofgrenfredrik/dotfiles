#!/bin/bash

fail() {
    printf 'wt-switch: %s\n' "$*" >&2
    exit 1
}

[[ $# == 1 || ( $# == 4 && "$2" == --review ) ]] ||
    fail 'Supply a branch name, optionally followed by --review <head-oid> <prompt>.'
branch=$1
validated=$(git check-ref-format --branch "$branch") || exit 1
[[ "$validated" == "$branch" && "$branch" != @ ]] || fail 'Supply a literal branch name.'
review_head=${3:-}
if [[ $# == 4 ]]; then
    [[ "$branch" =~ ^pr-review-[1-9][0-9]*$ &&
        "$review_head" =~ ^([0-9a-f]{40}|[0-9a-f]{64})$ && -n "$4" ]] ||
        fail 'Review mode requires a pr-review-<number> branch, full commit ID, and prompt.'
fi

for tool in jq rex wt; do
    command -v "$tool" >/dev/null || fail "Command not found: $tool"
done
copilot=$(command -v copilot) || fail 'Command not found: copilot'
[[ "$copilot" == /* ]] || fail 'Copilot must resolve to an absolute executable path.'
[[ -n "${REX_BLOCK:-}" ]] || fail 'Run this skill from a Rex terminal.'
identity=$(rex whoami --json) || exit 1
session=$(jq -er --arg block "$REX_BLOCK" 'select(.block_id == $block) | .session_id | strings | select(length > 0)' <<< "$identity") ||
    fail 'Cannot resolve the invoking Rex session.'
git rev-parse --git-dir >/dev/null || exit 1

options=()
launch=("$copilot")
if [[ -n "$review_head" ]]; then
    git cat-file -e "$review_head^{commit}" || exit 1
    options+=(--no-hooks)
    launch=(/usr/bin/env COPILOT_ALLOW_ALL=false "$copilot" --no-custom-instructions --interactive "$4")
fi
if git show-ref --verify --quiet "refs/heads/$branch"; then
    if [[ -n "$review_head" ]]; then
        existing_head=$(git rev-parse --verify "refs/heads/$branch") || exit 1
        [[ "$existing_head" == "$review_head" ]] ||
            fail "Branch $branch is not at PR head $review_head. Left it unchanged."
    fi
else
    status=$?
    [[ $status == 1 ]] || fail "Cannot check local branch: $branch"
    options+=(--create)
    if [[ -n "$review_head" ]]; then
        options+=(--base "$review_head")
    fi
fi

result=$(wt switch --no-cd --format json "${options[@]}" "$branch")
status=$?
if [[ $status != 0 ]]; then
    [[ -z "$result" ]] || printf '%s\n' "$result" >&2
    fail 'Worktrunk could not prepare the worktree.'
fi
path=$(jq -er --arg branch "$branch" 'select(.branch == $branch) | .path | strings | select(startswith("/"))' <<< "$result") ||
    fail 'Worktrunk did not return an absolute path for the requested branch.'
printf 'Worktree: %s\n' "$path"
if [[ -n "$review_head" ]]; then
    actual_branch=$(git -C "$path" symbolic-ref --quiet HEAD) || exit 1
    actual_head=$(git -C "$path" rev-parse --verify HEAD) || exit 1
    [[ "$actual_branch" == "refs/heads/$branch" && "$actual_head" == "$review_head" ]] ||
        fail 'The review worktree is not at the requested branch and commit.'
    changes=$(git -C "$path" status --porcelain --untracked-files=all --ignore-submodules=none) || exit 1
    [[ -z "$changes" ]] || fail 'The review worktree has local changes. Left them untouched.'
fi
rex window new --session "$session" --cwd "$path" --shell=none --json "$branch" -- "${launch[@]}" ||
    fail 'Rex did not confirm the new tab. Check the session before retrying.'
