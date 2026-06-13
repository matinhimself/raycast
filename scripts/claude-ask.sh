#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title Claude Ask
# @raycast.mode fullOutput
# @raycast.packageName Claude

# @raycast.icon 💬
# @raycast.argument1 { "type": "text", "placeholder": "Ask Claude anything", "optional": false }
# @raycast.description Ask Claude a question and see the answer in Raycast.

set -euo pipefail
source "$(dirname "$0")/_lib.sh"

QUESTION="$1"

printf '%s' "$QUESTION" | run_claude "Answer the user's question directly and concisely. Use plain text only — no markdown headings or code fences unless code is the answer."
