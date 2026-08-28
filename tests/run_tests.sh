#!/usr/bin/env bash
# run_tests.sh - syntax, config, and PATH behaviour checks.
set -u

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
failures=0

ok() { printf 'ok   %s\n' "$1"; }
bad() { printf 'FAIL %s\n' "$1"; failures=$((failures + 1)); }

check() {
    local name="$1"
    shift
    if "$@" >/dev/null 2>&1; then
        ok "$name"
    else
        bad "$name"
    fi
}

for script in lib/path_setup.sh bin/path-check tests/run_tests.sh; do
    check "syntax $script" bash -n "$repo_root/$script"
done

check "toml parses" python3 -c \
    'import sys, tomllib; tomllib.load(open(sys.argv[1], "rb"))' \
    "$repo_root/config/paths.toml"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/bin"
printf '[[dirs]]\npath = "%s/bin"\n\n[[dirs]]\npath = "%s/gone"\n' "$work" "$work" > "$work/paths.toml"

adds_existing() {
    (
        PATHSETUP_CONFIG="$work/paths.toml"
        export PATHSETUP_CONFIG
        # shellcheck source=../lib/path_setup.sh
        . "$repo_root/lib/path_setup.sh"
        case ":$PATH:" in
            *":$work/bin:"*) exit 0 ;;
            *) exit 1 ;;
        esac
    )
}

skips_missing() {
    (
        PATHSETUP_CONFIG="$work/paths.toml"
        export PATHSETUP_CONFIG
        . "$repo_root/lib/path_setup.sh"
        case ":$PATH:" in
            *":$work/gone:"*) exit 1 ;;
            *) exit 0 ;
        esac
    )
}

idempotent() {
    (
        PATHSETUP_CONFIG="$work/paths.toml"
        export PATHSETUP_CONFIG
        . "$repo_root/lib/path_setup.sh"
        before="$PATH"
        ps_load
        [ "$before" = "$PATH" ]
    )
}

check "existing dir added" adds_existing
check "missing dir skipped" skips_missing
check "second load is a no-op" idempotent

printf '\n%d failure(s)\n' "$failures"
[ "$failures" -eq 0 ]
