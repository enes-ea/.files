# Troubleshooting

## Deployer

### `dot` must run from `~/.files`

`bin/dot` hard-codes the repository root to `$HOME/.files`. If the repo lives
elsewhere, move or clone it there:

```bash
git clone git@github.com:enes-ea/.files.git ~/.files
cd ~/.files && ./bin/dot
```

### `dot` overwrote an existing config

The deployer deletes each target before creating the symlink. There is no
automatic backup. Restore the file from your own backup, then decide whether to
keep it tracked in this repo or store it as a profile override.

### “would create a recursive symlink”

The target's parent directory resolves back into the repository, usually
because `~/.config` itself is a symlink to `~/.files`. Make `~/.config` a real
directory, then re-run `./bin/dot`.

### A config is not linked

Check that the entry exists in `links.json`, then inspect the target:

```bash
ls -l ~/.config/<dst>
```

`dot` only creates links for entries in the manifest. Removing an entry does not
remove its old symlink; delete that manually.

## Profiles

### `machine.local.conf` is missing or stale

Re-run `dot` for the intended host:

```bash
DOT_PROFILE=beta ./bin/dot
```

Mango sources `~/.config/mango/machine.local.conf`; Kitty uses
`globinclude *.local.conf`. If the hostname does not match a profile, `dot`
falls back to `profiles/default.conf`.

## Commands and PATH

### A `bin/` script is not found

`links.json` links `bin/` to `~/.local/bin`. Confirm the link and that the
directory is on `PATH`:

```bash
ls -l ~/.local/bin
fish -c 'echo $PATH' | tr ' ' '\n' | grep -F ~/.local/bin
```

Log out and back in after changing shell or PATH settings.

### Fish functions or plugins are missing

Vendor files are not tracked in git. Restore them:

```bash
./bin/dot-bootstrap
```

If Fisher itself is missing, the bootstrap script installs it first. Check the
installed set with `fisher list`.

### mpv or Yazi features are missing

The `uosc`/`thumbfast` scripts and Yazi plugins are restored by the bootstrap
script. Force a reinstall of the mpv scripts:

```bash
./bin/dot-bootstrap --force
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
