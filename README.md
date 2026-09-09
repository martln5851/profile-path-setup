# profile-path-setup

Local `bin` directories on `PATH` only when they exist. The list lives in
`paths.toml`; the loader is one sourced shell file with no dependencies
beyond bash.

## Quick start

```sh
git clone https://github.com/martln5851/profile-path-setup.git
cd profile-path-setup
install -Dm644 lib/path_setup.sh ~/.config/paths/lib/path_setup.sh
install -Dm644 config/paths.toml ~/.config/paths/paths.toml
install -Dm755 bin/path-check ~/.local/bin/path-check
```

Add the loader to `~/.profile`:

```sh
. "${XDG_CONFIG_HOME:-$HOME/.config}/paths/lib/path_setup.sh"
```

## What it does

`path-check` prints the configured entries and their state:

```
$ path-check
on   /home/ada/.local/bin
on   /home/ada/bin
skip /home/ada/go/bin (missing)
skip /opt/homebrew/bin (missing)
4 entries, 2 on PATH
```

`on` means the directory exists and is already on `PATH`. `skip` means it
does not exist, so nothing is added.

## Config format

`paths.toml` holds one table per directory. Order is preserved; each
directory is prepended, so the first entry ends up first on `PATH`.

```toml
[[dirs]]
path = "$HOME/.local/bin"
note = "user scripts"
```

Keys inside a `[[dirs]]` table:

| key | required | meaning |
| --- | --- | --- |
| `path` | yes | directory to check; `~` and `$HOME` expand |
| `note` | no | comment for humans, ignored by the loader |

## Behaviour

- missing directories are skipped, never created
- a directory already on `PATH` is left alone
- sourcing twice does not duplicate entries
- `$HOME` and a leading `~` expand; nothing else is interpreted

## Exit codes

| code | meaning |
| --- | --- |
| 0 | report written |
| 2 | config missing, unreadable, or unknown flag |

## Testing

```sh
tests/run_tests.sh
```

The runner checks syntax with `bash -n`, parses the TOML with Python's
`tomllib`, then sources the loader against a temporary config to confirm
that existing directories are added and missing ones are not.

## License

MIT. See `LICENSE`.
