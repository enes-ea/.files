# Dotfiles Manager

`~/.files` is deployed by the Go [`dot`](https://github.com/enes-ea/dot) tool.
The manifest is [`dot.toml`](../dot.toml); there is no `links.json`.

The default root is `~/.files`. Override it with `--root` or `DOTFILES_DIR`.

## Requirements

- The `dot` binary:
  - `paru -S dot-bin` on Arch, or
  - a release binary from <https://github.com/enes-ea/dot/releases>, or
  - `make install` from a local `dot` checkout.
- `git` and the normal tools listed in
  [getting-started.md](getting-started.md).

The tracked `bin/dot` shim is linked to `~/.local/bin/dot` and executes the
installed binary at `~/.local/share/dot/dot`. Set `DOT_BIN` to override that
path.

## Usage

```bash
dot link             # deploy every matching [[links]] entry
dot link --check     # report drift without changing anything (exit 1 on drift)
dot link --dry-run   # show the plan without writing
dot prune            # remove managed links no longer in dot.toml
```

Run `dot config check` after editing the manifest. `dot config show` prints the
active profile, platform, and effective paths.

### Replacing existing files

`dot link` refuses to replace a real file, directory, or wrong symlink.

```bash
dot link --backup    # move the old target into .backups/ first
dot link --force     # overwrite the old target
```

Use `--backup` for the first deploy on a machine that already has configs.

## Links

Each `[[links]]` entry describes one managed path:

```toml
[[links]]
type = "dir"
src = "kitty"
dst = "kitty"

[[links]]
type = "file"
src = "bashrc"
dst = ".bashrc"
root = "home"
```

| Field | Description |
|-------|-------------|
| `src` | Path inside `~/.files`. |
| `dst` | Path below the target root. |
| `root` | `config` (default) links into `~/.config`; `home` links into `$HOME`. |
| `type` | `file`, `dir`, or `auto`. Checked after wildcard expansion. |
| `glob` | Expands under `$HOME`; links `src` into `<match>/<dst>` for each match. |
| `profiles` | Optional profile allowlist. Omitted matches every profile. |
| `platforms` | Optional OS allowlist (`linux`, `darwin`, `windows`). |

`src` and `dst` support `*`. A `*` in `dst` is replaced by the matching
segment from `src`, so `themes/*` → `themes/*` preserves filenames. If `dst`
has no wildcard and several files match, `dst` is treated as a directory.

The same `dst` may appear more than once only when the profile/platform filters
cannot overlap. `dot config check` rejects ambiguous duplicates.

## Profiles

Profile selection order:

1. `--profile <name>`
2. `DOT_PROFILE`
3. `profile = "..."` in `dot.local.toml`
4. hostname, when `[profiles.<hostname>]` exists
5. `default`

`[profiles.<name>]` carries package groups and package lists:

```toml
[profiles.alpha]
groups = ["deps", "tools", "dev"]
```

Links are filtered separately with `profiles = [...]`. This repository exposes
the selected Kitty and Mango profile as `machine.local.conf`:

```toml
[[links]]
type = "file"
src = "kitty/profiles/alpha.conf"
dst = "kitty/machine.local.conf"
profiles = ["alpha"]
```

There are matching entries for `beta` and `default`, and the same three for
Mango. Because the profile sets are disjoint, they can share the
`machine.local.conf` destination.

Mango sources `~/.config/mango/machine.local.conf`. Kitty uses
`globinclude *.local.conf`. The generated `machine.local.conf` symlinks are
gitignored.

## Local overrides

Create `dot.local.toml` next to `dot.toml` for machine-only values. It is
gitignored and loaded last:

```toml
profile = "beta"

[[links]]
type = "file"
src = "local/kitty.conf"
dst = "kitty/extra.conf"
```

Package lists and groups are appended, maps are overridden per key, profiles
are merged, and links are appended. `[host.*]` sections are rejected; use
`[profiles.*]`.

## Adding a managed config

The easiest path is `dot adopt`:

```bash
dot adopt ~/.config/app          # move it into ~/.files and link it
dot adopt ~/.config/foo/bar.conf
dot adopt ~/.bashrc
dot adopt ./tool --as scripts/tool
dot adopt ~/.config/app --dry-run
```

Defaults:

- Paths under `~/.config` keep their relative path.
- Home dotfiles use the basename without the leading dot.
- Paths outside both use `adopt/<basename>`.
- `--as` sets the stored path; `--flat` keeps only the basename.
- `--link-root config|home` selects the link destination.
- `--print` prints the `[[links]]` block without changing anything.

To do it manually:

1. Put the file or directory under `~/.files`.
2. Add a matching `[[links]]` entry to `dot.toml`.
3. Run `dot config check` and `dot link`.
4. Confirm the link with `ls -l ~/.config/<dst>`.

## Removing a managed config

1. Delete the `[[links]]` entry from `dot.toml` (and any `dot.local.toml`
   override).
2. Run `dot prune` to remove stale managed links and copies.
3. `dot prune --dry-run` first if you want to review the removal plan.

`dot prune` only removes paths recorded in `.dot/links.json`. Symlinks must
point back inside the dotfiles root; copy-mode files are removed only when they
were recorded as managed copies.

## Vendor files

Fish plugins, mpv `uosc`/`thumbfast`, and Yazi plugins are not tracked in git.
They are declared under `[vendor.*]` and restored with:

```bash
dot bootstrap
dot bootstrap --force    # reinstall even when present
```

The same stage runs at the end of `dot update`. `fish` and `ya` are optional;
the task skips each one when the executable is missing.

## Gitignored pieces

- `gitconfig-local` — private Git identity/signing overrides, included by
  `gitconfig`.
- `*/machine.local.conf` — generated profile links.
- `dot.local.toml` — machine-only overrides.
- `.dot/` — tool state, link inventory, lock, and logs.
- `.backups/` — local backups created by `dot link --backup`.
- Vendor files restored by `dot bootstrap`: Fish plugins/functions, mpv
  scripts, and Yazi plugins/flavors.
- `fish/fish_variables` — per-machine Fish state.

Do not add these to `dot.toml`; they are generated or managed separately.
