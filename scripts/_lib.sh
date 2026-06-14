# Shared helpers for the Claude Raycast script commands.
# Source this from every script: `source "$(dirname "$0")/_lib.sh"`.

# Resolve the claude binary. Raycast scripts run in a non-interactive shell
# without ~/.zshrc, so PATH may not include Homebrew. Fall back to the
# known install path.
if ! command -v claude >/dev/null 2>&1; then
    export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
fi

# Optional per-machine overrides (proxy settings, custom env, etc.).
# Create scripts/_lib.local.sh from _lib.local.sh.example to use.
# This file is gitignored so personal settings stay off the repo.
if [ -f "$(dirname "$0")/_lib.local.sh" ]; then
    source "$(dirname "$0")/_lib.local.sh"
fi

# get_input: prints the input text for a command.
# Priority: $1 (Raycast argument) -> clipboard (pbpaste).
get_input() {
    if [ -n "${1:-}" ]; then
        printf '%s' "$1"
    else
        pbpaste
    fi
}

# resolve_repo: takes a string that's either a repo alias (defined in
# scripts/repos.conf) or a literal path, and prints the resolved absolute path.
# Falls back to the input unchanged if no alias matches.
resolve_repo() {
    local key="$1"
    local conf="$(dirname "$0")/repos.conf"
    if [ -f "$conf" ]; then
        # Match the alias as the first whitespace-separated token on a non-comment line.
        local path
        path="$(awk -v k="$key" '!/^[[:space:]]*#/ && $1 == k { $1=""; sub(/^[[:space:]]+/, ""); print; exit }' "$conf")"
        if [ -n "$path" ]; then
            printf '%s' "${path/#\~/$HOME}"
            return
        fi
    fi
    printf '%s' "${key/#\~/$HOME}"
}

# run_claude: takes a system instruction as $1 and the user content on stdin,
# prints the model output to stdout, and also copies it to the clipboard.
run_claude() {
    local instruction="$1"
    local content
    content="$(cat)"

    if [ -z "$content" ]; then
        echo "No input. Provide text as an argument or copy it to the clipboard first." >&2
        exit 1
    fi

    local full_prompt
    full_prompt="${instruction}

---
${content}"

    # claude -p prints the model's response and exits. tee duplicates the
    # output to the clipboard so it's ready to paste anywhere.
    claude -p "$full_prompt" | tee >(pbcopy)
}
