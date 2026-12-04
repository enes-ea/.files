# Dotfiles Manager

The repository is deployed with a small Bash script, `bin/dot`. It reads
`links.json` and replaces each target with a symlink back into `~/.files`. There
is no subcommand interface: running `dot` deploys everything.

## Requirements

- Bash
- `jq`
- `realpath` (coreutils)

## Usage

```bash
./bin/dot
```

The repository root is hard-coded to `$HOME/.files`, so clone the repo there.
Existing files at each target are deleted before the symlink is created:

```bash
rm -rf "$link"
ln -s "$target" "$link"
```

Back up anything you care about before the first run.

## links.json

`links.json` is a JSON array. Each entry describes one managed path:

```json
{
  "type": "dir",
  "src": "kitty",
  "dst": "kitty"
}
```

| Field  | Required | Description |
|--------|----------|-------------|
| `src`  | yes | Path inside `~/.files`. |
| `dst`  | yes | Path below the target root. |
| `root` | no | `config` (default) links into `~/.config`; `home` links into `$HOME`. |
| `type` | no | Documents whether `src` is a file or directory. `dot` does not branch on it. |
| `glob` | no | Shell glob expanded under `$HOME`; `dot` links `src` into `<match>/<dst>` for every matching directory. |

Examples from the current file:

```json
{ "type": "dir",  "src": "kitty",  "dst": "kitty" }
{ "type": "file", "src": "bashrc", "dst": ".bashrc", "root": "home" }
```

The first links `~/.files/kitty` to `~/.config/kitty`. The second links
`~/.files/bashrc` to `~/.bashrc`.

### Glob entries

A glob entry is useful when an application creates per-profile directories
under `$HOME`. For each directory matching the glob, `dot` links
`<src>` to `<profile>/<dst>`. No glob entries are currently configured.

## Safety check

Before creating a link, `dot` resolves the target's parent directory. If the
link would resolve back into the source (`~/.config` itself pointing at
`~/.files`, for example), it prints an error and skips that entry instead of
creating a recursive symlink.

## Profiles

After processing `links.json`, `dot` looks for every `*/profiles` directory.
For each app it selects:

1. `profiles/$DOT_PROFILE.conf` when `DOT_PROFILE` is set.
2. `profiles/$(uname -n).conf` otherwise.
3. `profiles/default.conf` as the fallback.

The selected file is symlinked to `<app>/machine.local.conf` inside the repo,
which applications source or include. For example, Mango loads
`~/.config/mango/machine.local.conf`, and Kitty uses `globinclude
*.local.conf`.

`machine.local.conf` is generated and gitignored, so it is never committed.

## Adding a managed config

1. Put the file or directory under `~/.files`.
2. Add an entry to `links.json` with the correct `src`, `dst`, and `root`.
3. Run `./bin/dot`.
4. Confirm the symlink:

   ```bash
   ls -l ~/.config/<dst>
   ```

If the application supports per-host overrides, add `profiles/default.conf`
instead of hard-coding machine-specific values.

## Removing a managed config

1. Delete the entry from `links.json`.
2. Remove the stale symlink manually, for example:

   ```bash
   rm ~/.config/<dst>
   ```

`dot` only creates links; it does not know which targets were removed from the
manifest.

## Gitignored pieces

Some paths are deliberately kept out of git:

- `gitconfig-local` — private Git identity/signing overrides, included by
  `gitconfig`.
- `*/machine.local.conf` — generated profile links.
- `.backups/` — local backups.
- Vendor files restored by `bin/dot-bootstrap`: Fish plugins/functions, mpv
  scripts, and Yazi plugins/flavors.
- `fish/fish_variables` — per-machine Fish state.

Do not add these to `links.json`; they are either generated or managed by the
bootstrap script.
