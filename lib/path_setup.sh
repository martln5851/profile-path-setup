#!/usr/bin/env bash
# path_setup.sh - put local bin directories on PATH.

PATHSETUP_CONFIG="${PATHSETUP_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/paths/paths.toml}"

# Expand a leading ~ and any literal $HOME in a config value.
ps_expand() {
    local value="$1"
    case "$value" in
        "~") value="$HOME" ;;
        "~/"*) value="$HOME/${value#~/}" ;;
    esac
    printf '%s' "${value//\$HOME/$HOME}"
}

# Print the path values from the config, in file order.
ps_entries() {
    local line value
    [ -r "$PATHSETUP_CONFIG" ] || return 0
    while IFS= read -r line || [ -n "$line" ]; do
        case "$line" in
            'path = "'*'"')
                value="${line#path = \"}"
                value="${value%\"}"
                printf '%s\n' "$value"
                ;;
        esac
    done < "$PATHSETUP_CONFIG"
}

# Walk the config and prepend every entry.
ps_load() {
    local entry
    while IFS= read -r entry; do
        [ -n "$entry" ] || continue
        PATH="$(ps_expand "$entry"):$PATH"
    done < <(ps_entries)
    export PATH
}

ps_load
