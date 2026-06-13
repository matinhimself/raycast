#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title Claude Rewrite
# @raycast.mode fullOutput
# @raycast.packageName Claude

# @raycast.icon ✍️
# @raycast.argument1 { "type": "text", "placeholder": "Text (or leave empty to use clipboard)", "optional": true }
# @raycast.description Rewrite text for clarity. Result is shown and copied to the clipboard.

set -euo pipefail
source "$(dirname "$0")/_lib.sh"

INPUT="$(get_input "${1:-}")"

printf '%s' "$INPUT" | run_claude "Rewrite the following text to be clearer, more concise, and well-phrased while preserving the original meaning, tone, and language. Output ONLY the rewritten text — no preamble, no quotes, no explanation."
