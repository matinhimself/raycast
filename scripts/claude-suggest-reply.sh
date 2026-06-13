#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title Claude Suggest Reply
# @raycast.mode fullOutput
# @raycast.packageName Claude

# @raycast.icon 💌
# @raycast.argument1 { "type": "text", "placeholder": "Message (or leave empty for clipboard)", "optional": true }
# @raycast.argument2 { "type": "text", "placeholder": "Tone / hint (optional)", "optional": true }
# @raycast.description Suggest a reply to a message. Optionally pass a tone hint (e.g. friendly, formal, decline).

set -euo pipefail
source "$(dirname "$0")/_lib.sh"

INPUT="$(get_input "${1:-}")"
HINT="${2:-}"

INSTRUCTION="You are given a message. Suggest a thoughtful, natural-sounding reply in the same language as the message. Match the register of the original (casual vs. formal). Keep it concise. Output ONLY the reply itself — no preamble, no quotes, no explanation."

if [ -n "$HINT" ]; then
    INSTRUCTION="$INSTRUCTION

Additional guidance for the tone or content of the reply: $HINT"
fi

printf '%s' "$INPUT" | run_claude "$INSTRUCTION"
