#!/bin/bash
# Interactive manager for the Claude Raycast scripts.
# - Edit repo aliases in repos.conf
# - Regenerate claude-commit-message.personal.sh with a Raycast dropdown
#
# Run: bash scripts/manage.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONF="$SCRIPT_DIR/repos.conf"
SOURCE="$SCRIPT_DIR/claude-commit-message.sh"
PERSONAL="$SCRIPT_DIR/claude-commit-message.personal.sh"

ensure_conf() {
    if [ ! -f "$CONF" ]; then
        cat > "$CONF" <<'EOF'
# Repo aliases for the Claude commit-message script.
# Format: <alias> <path>
EOF
        echo "Created empty $CONF."
    fi
}

# Print all alias/path pairs, skipping comments and blanks.
each_entry() {
    awk '!/^[[:space:]]*#/ && NF >= 2 {
        alias=$1
        $1=""
        sub(/^[[:space:]]+/, "")
        print alias "\t" $0
    }' "$CONF"
}

list_repos() {
    echo
    echo "Configured repos:"
    local count=0
    while IFS=$'\t' read -r alias path; do
        printf "  %-15s %s\n" "$alias" "$path"
        count=$((count + 1))
    done < <(each_entry)
    if [ "$count" -eq 0 ]; then
        echo "  (none yet — add one with option 2)"
    fi
    echo
}

alias_exists() {
    awk -v k="$1" '!/^[[:space:]]*#/ && $1 == k { f=1 } END { exit !f }' "$CONF"
}

add_repo() {
    read -rp "Alias: " alias
    [ -z "$alias" ] && { echo "Aborted: empty alias."; return; }
    if [[ "$alias" =~ [[:space:]] ]]; then
        echo "Alias cannot contain whitespace."
        return
    fi
    if alias_exists "$alias"; then
        echo "Alias '$alias' already exists. Remove it first."
        return
    fi
    read -rp "Path: " path
    [ -z "$path" ] && { echo "Aborted: empty path."; return; }
    path="${path/#\~/$HOME}"
    if [ ! -d "$path" ]; then
        echo "Path does not exist: $path"
        return
    fi
    if [ ! -d "$path/.git" ]; then
        read -rp "Warning: $path is not a git repository. Add anyway? [y/N] " yn
        [[ "$yn" =~ ^[Yy]$ ]] || { echo "Aborted."; return; }
    fi
    printf '%-15s %s\n' "$alias" "$path" >> "$CONF"
    echo "Added: $alias → $path"
    generate_personal
}

remove_repo() {
    list_repos
    read -rp "Alias to remove: " alias
    [ -z "$alias" ] && return
    if ! alias_exists "$alias"; then
        echo "No such alias: $alias"
        return
    fi
    awk -v k="$alias" '/^[[:space:]]*#/ || NF < 2 || $1 != k' "$CONF" > "$CONF.tmp"
    mv "$CONF.tmp" "$CONF"
    echo "Removed: $alias"
    if each_entry | grep -q .; then
        generate_personal
    elif [ -f "$PERSONAL" ]; then
        rm -f "$PERSONAL"
        echo "No repos left — removed $PERSONAL."
    fi
}

# Escape a string for embedding in a JSON string literal.
json_escape() {
    local s="$1"
    s="${s//\\/\\\\}"
    s="${s//\"/\\\"}"
    printf '%s' "$s"
}

generate_personal() {
    if [ ! -f "$SOURCE" ]; then
        echo "Source script not found: $SOURCE"
        return
    fi

    local entries=""
    local count=0
    while IFS=$'\t' read -r alias path; do
        local t v
        t="$(json_escape "$alias")"
        v="$(json_escape "$path")"
        [ -n "$entries" ] && entries+=", "
        entries+="{\"title\": \"$t\", \"value\": \"$v\"}"
        count=$((count + 1))
    done < <(each_entry)

    if [ "$count" -eq 0 ]; then
        echo "No repos configured. Add at least one before generating."
        return
    fi

    awk -v entries="$entries" '
        /^# @raycast\.title / {
            print "# @raycast.title Claude Commit Message (Picker)"; next
        }
        /^# @raycast\.argument1 / {
            print "# @raycast.argument1 { \"type\": \"dropdown\", \"placeholder\": \"Repo\", \"data\": [" entries "], \"optional\": false }"; next
        }
        /^# @raycast\.description / {
            print "# @raycast.description Generate a conventional commit message. Pick a repo from your configured list."; next
        }
        { print }
    ' "$SOURCE" > "$PERSONAL"

    chmod +x "$PERSONAL"
    echo "Generated $PERSONAL ($count repo$( [ "$count" -ne 1 ] && echo s ) in dropdown)."
    echo "Open Raycast and search 'Claude Commit Message (Picker)' to use it."
}

menu() {
    cat <<'EOF'
Claude Raycast script manager
  1) List repos
  2) Add repo
  3) Remove repo
  4) Regenerate Raycast picker script
  q) Quit
EOF
}

main() {
    ensure_conf
    while true; do
        echo
        menu
        read -rp "> " choice
        case "$choice" in
            1) list_repos ;;
            2) add_repo ;;
            3) remove_repo ;;
            4) generate_personal ;;
            q|Q|"") echo "Bye."; exit 0 ;;
            *) echo "Unknown choice: $choice" ;;
        esac
    done
}

main
