#!/usr/bin/env bash
# path_setup.sh - put existing local bin directories on PATH.
# Sourced from .profile. Sourcing it twice leaves PATH unchanged.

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

# True when the argument is already an element of PATH.
ps_on_path() {
    case ":${PATH}:" in
        *":$1:"*) return 0 ;;
        *) return 1 ;;
    esac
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

# Prepend one directory when it exists and is not on PATH yet.
ps_add() {
    local dir
    dir="$(ps_expand "$1")"
    [ -n "$dir" ] || return 0
    [ -d "$dir" ] || return 0
    ps_on_path "$dir" && return 0
    PATH="$dir:$PATH"
    export PATH
    return 0
}

# Walk the config and add every usable entry.
ps_load() {
    local entry
    while IFS= read -r entry; do
        [ -n "$entry" ] || continue
        ps_add "$entry"
    done < <(ps_entries)
}

if [ "${PATHSETUP_AUTOLOAD:-1}" = "1" ]; then
    ps_load
fi
