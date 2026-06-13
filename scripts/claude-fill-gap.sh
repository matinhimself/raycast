#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title Claude Fill Gap
# @raycast.mode fullOutput
# @raycast.packageName Claude

# @raycast.icon 🧩
# @raycast.argument1 { "type": "text", "placeholder": "Text with ___ or {gap} (or leave empty for clipboard)", "optional": true }
# @raycast.description Fill in gaps marked with ___ or {gap} based on surrounding context.

set -euo pipefail
source "$(dirname "$0")/_lib.sh"

INPUT="$(get_input "${1:-}")"

printf '%s' "$INPUT" | run_claude "The following text contains one or more gaps marked with '___' (three underscores) or '{gap}'. Replace each gap with the most natural, contextually appropriate content. Match the surrounding tone, register, and language. Output ONLY the completed text — no preamble, no quotes, no explanation."
