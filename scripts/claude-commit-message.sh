#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title Claude Commit Message
# @raycast.mode fullOutput
# @raycast.packageName Claude

# @raycast.icon 📝
# @raycast.argument1 { "type": "text", "placeholder": "Repo alias or path (optional, default: clipboard diff)", "optional": true }
# @raycast.description Generate a conventional commit message from a git diff. Pass an alias from repos.conf or a path.

set -euo pipefail
source "$(dirname "$0")/_lib.sh"

REPO_ARG="${1:-}"

if [ -n "$REPO_ARG" ]; then
    REPO_PATH="$(resolve_repo "$REPO_ARG")"
    if [ ! -d "$REPO_PATH" ]; then
        echo "Not a directory: $REPO_PATH (resolved from '$REPO_ARG'). Check scripts/repos.conf or pass a valid path." >&2
        exit 1
    fi
    DIFF="$(git -C "$REPO_PATH" diff --staged)"
    if [ -z "$DIFF" ]; then
        DIFF="$(git -C "$REPO_PATH" diff)"
    fi
    if [ -z "$DIFF" ]; then
        echo "No changes found in $REPO_PATH (checked staged and unstaged)." >&2
        exit 1
    fi
else
    DIFF="$(pbpaste)"
fi

printf '%s' "$DIFF" | run_claude "You are given a git diff. Write a single concise commit message in Conventional Commits format (type(scope): subject). Subject line max 72 chars, imperative mood, no trailing period. Add a short body only if the change is non-obvious. Output ONLY the commit message — no preamble, no code fences, no explanation."
