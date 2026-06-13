#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title Claude Translate → English
# @raycast.mode fullOutput
# @raycast.packageName Claude

# @raycast.icon 🇬🇧
# @raycast.argument1 { "type": "text", "placeholder": "Text (or leave empty for clipboard)", "optional": true }
# @raycast.description Translate text into English.

set -euo pipefail
source "$(dirname "$0")/_lib.sh"

INPUT="$(get_input "${1:-}")"

printf '%s' "$INPUT" | run_claude "Translate the following text into English. Preserve meaning, tone, register, and formatting. Use natural, fluent English — not a literal word-for-word rendering. If the text is already in English, output it unchanged. Output ONLY the translated text — no preamble, no quotes, no transliteration, no language labels."
