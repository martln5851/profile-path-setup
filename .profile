# shellcheck shell=sh
# ~/.profile - login environment, shared by sh and bash.

# Local bin directories are listed in paths.toml; missing ones are skipped.
paths_lib="${XDG_CONFIG_HOME:-$HOME/.config}/paths/lib/path_setup.sh"
if [ -r "$paths_lib" ]; then
    . "$paths_lib"
fi

# Shell history and pager defaults.
HISTSIZE=5000
export HISTSIZE
export LESS="-R"

EDITOR="${EDITOR:-vi}"
PAGER="${PAGER:-less}"
BROWSER="${BROWSER:-w3m}"
export EDITOR PAGER BROWSER

umask 022
