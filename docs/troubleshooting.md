# Troubleshooting

## Links

### `dot` cannot find the dotfiles root

The default root is `~/.files`. Set a different checkout explicitly:

```bash
dot link --root /path/to/.files
DOTFILES_DIR=/path/to/.files dot link
```

### `dot link` refuses to replace a target

This is intentional. Inspect the plan, then choose one:

```bash
dot link --dry-run
dot link --backup   # move the old target into .backups/
dot link --force    # overwrite the old target
```

### “would create a recursive symlink”

The target's parent directory resolves back into the repository, usually
because `~/.config` itself is a symlink to `~/.files`. Make `~/.config` a real
directory, then re-run `dot link`.

### A config is not linked

Check that the entry exists in `dot.toml` and matches the active profile and
platform:

```bash
dot config show
dot link --check
ls -l ~/.config/<dst>
```

`dot` only creates links for matching manifest entries. Removing an entry does
not remove its old link until `dot prune` runs:

```bash
dot prune --dry-run
dot prune
```

## Profiles

### The wrong profile is active

Check the resolved profile and override it explicitly:

```bash
dot config show
dot link --profile beta
DOT_PROFILE=beta dot link
```

Precedence is `--profile`, `DOT_PROFILE`, `profile` in `dot.local.toml`, the
hostname, then `default`. Profile-filtered links only deploy when their
`profiles` list matches the active profile.

### `machine.local.conf` is missing or stale

Mango sources `~/.config/mango/machine.local.conf`; Kitty uses
`globinclude *.local.conf`. Those files are managed by explicit
profile-filtered links in `dot.toml`. Re-run:

```bash
dot link --profile alpha
dot link --check
```

If the hostname does not match a declared `[profiles.<name>]`, `dot` falls back
to the `default` profile.

## Commands and PATH

### A `bin/` script is not found

`dot.toml` links `bin/` to `~/.local/bin`. Confirm the link and that the
directory is on `PATH`:

```bash
ls -l ~/.local/bin
fish -c 'echo $PATH' | tr ' ' '\n' | grep -F ~/.local/bin
```

Log out and back in after changing shell or PATH settings.

### Fish functions or plugins are missing

Vendor files are not tracked in git. Restore them:

```bash
dot bootstrap
```

If Fisher itself is missing, the fish vendor task installs it first. Check the
installed set with `fisher list`.

### mpv or Yazi features are missing

The `uosc`/`thumbfast` scripts and Yazi plugins are restored by
`dot bootstrap`. Force a reinstall of the mpv scripts:

```bash
dot bootstrap --force
```

### `fuzzel-keybinds` cannot find the atlas

It expects `~/.files/keybinds/KEYBINDS.md`. Keep the repository at `~/.files`,
or edit `MD` in `bin/fuzzel-keybinds`.

## Appearance

### Icons are missing in Fuzzel or GTK apps

Install a Tela icon theme, for example `tela-icon-theme`. The configs request
`Tela-circle-blue-dark`.

### Text shows missing-glyph boxes

Install JetBrainsMono Nerd Font (`ttf-jetbrains-mono-nerd`) and restart the
application. GTK applications additionally use Inter.

### An app ignores the Carbonfox theme

Some theme files contain absolute paths. Verify these still point at your
checkout:

- `btop/btop.conf` — `color_theme`
- `qt6ct/qt6ct.conf` — color scheme and stylesheet paths
- `surge/settings.toml` — `theme_path`

See [theming.md](theming.md) for the full list. GTK 3/4 use Adwaita dark plus
the CSS overrides in `gtk-3.0/` and `gtk-4.0/`; a GTK app that hard-codes its
own theme may ignore them.

### Mangobar looks wrong or crashes

Restart it directly to see errors:

```bash
mangobar -c ~/.files/mangobar/config.jsonc -s ~/.files/mangobar/style.css
```

`bin/mangobar-restart` does the same after killing the running instance.

## Mango

### Mango does not start

Start it from a TTY to see compositor errors. If it starts but a setting does
not apply, reload the config with `Super+Shift+R`. Check that the profile
selected by `dot` matches the machine.

### Autologin does not work

`autologin.conf` is a systemd getty drop-in. Confirm it is installed at
`/etc/systemd/system/getty@tty1.service.d/autologin.conf` and that its
`--autologin` username matches your account.

## DNS helpers

### `dns-latency` or `dns-rank` reports missing tools

Install `bind` for `dig` and `gawk` for the statistics. `dns-rank` also needs
`curl`.

### `dns-latency` warns that `dnscrypt-proxy` is inactive

Start or enable the service:

```bash
systemctl status dnscrypt-proxy
sudo systemctl enable --now dnscrypt-proxy
```

If the service is running but results look cached, use `dns-latency --restart`
to clear the in-memory cache before measuring.

## Neovim

### First launch is slow or plugins fail to install

The config uses `vim.pack` and installs plugins, Mason tools, and tree-sitter
parsers on first start. Make sure the machine has network access, then restart.
Update everything with:

```bash
nvim -c UpdateAll
```

### LSP or formatter is missing

Mason installs the configured servers and tools on startup. Check with
`:Mason`, and confirm `~/.local/share/nvim/mason/bin` is on `PATH`.

## Kitty

### Window-management keybindings fail

Some Kitty shortcuts use remote control (`neighboring_window.py`,
`split_window.py`, `relative_resize.py`). `kitty/kitty.conf` enables
`allow_remote_control yes` and `listen_on unix:@mykitty`; keep both settings if
you use those bindings.
