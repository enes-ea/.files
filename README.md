# .files

Personal dotfiles for an Arch Linux + Wayland desktop. The setup is built
around Mango, Kitty, Fish, and Neovim, with a Carbonfox theme shared across the
compositor, bar, terminal, editor, and GUI apps.

## Stack

| Area | Tool |
|------|------|
| Compositor | [Mango](https://github.com/mangowm/mango) ([patched fork](https://github.com/enes-ea/mango)) |
| Status bar | [Mangobar](https://github.com/mangowm/mangobar) ([patched fork](https://github.com/enes-ea/mangobar)) |
| Terminal | [Kitty](https://sw.kovidgoyal.net/kitty/) |
| Shell | [Fish](https://fishshell.com/) |
| Editor | [Neovim](https://neovim.io/) |
| Launcher | [Fuzzel](https://codeberg.org/dnkl/fuzzel) |
| File manager | [Yazi](https://yazi-rs.github.io/) |
| Notifications | [Mako](https://github.com/emersion/mako) |
| Media | mpv, yt-dlp, Zathura |
| Theme | Carbonfox (Nightfox family) |

## Quick start

Install the Go `dot` binary first — from AUR with `paru -S dot-bin`, from the
[releases page](https://github.com/enes-ea/dot/releases), or with
`make install` from the `dot` source checkout. On this machine the
`~/.files/bin/dot` shim executes the binary at `~/.local/share/dot/dot`.

The manifest expects the repository at `~/.files`:

```bash
git clone git@github.com:enes-ea/.files.git ~/.files
cd ~/.files

dot link         # link dot.toml entries into ~/.config and $HOME
dot bootstrap    # restore fish, mpv, and yazi vendor files
```

Log out and back in afterwards. Existing real files are not replaced silently:
use `dot link --backup` to move them into `.backups/`, or `dot link --force` to
overwrite them. Full prerequisites and optional steps are in
[docs/getting-started.md](docs/getting-started.md).

## Repository layout

```text
.
├── bin/          # helper scripts, linked to ~/.local/bin
├── docs/         # setup and reference documentation
├── keybinds/     # cross-application keybind atlas and generated includes
├── fish/         # Fish config, functions, themes, vendor plugins
├── kitty/        # terminal config, profiles, sessions, helper scripts
├── mango/        # compositor config and per-host profiles
├── mangobar/     # status bar config, style, and colors
├── nvim/         # Neovim config (vim.pack, LSP, pickers)
├── yazi/         # file manager config and pinned plugins
├── <app>/        # other app configs (bat, btop, mpv, fuzzel, ...)
├── dot.toml      # packages, profiles, links, vendors, and updaters
└── autologin.conf
```

## Documentation

- [Getting started](docs/getting-started.md) — prerequisites, deploy,
  bootstrap, host profiles, autologin.
- [Dotfiles manager](docs/dotfiles-manager.md) — `dot.toml`, profiles, local
  overrides, and how to add or remove a managed config.
- [Scripts reference](docs/scripts.md) — `bin/` helpers and custom Fish
  functions.
- [Theming](docs/theming.md) — Carbonfox theme files per application and how
  to change the palette.
- [Troubleshooting](docs/troubleshooting.md) — deployer, profiles, vendor
  files, appearance, Mango, DNS, Neovim, and Kitty issues.
- [Keybind atlas](keybinds/KEYBINDS.md) — every shortcut across Mango, Kitty,
  Neovim, and Fish, including conflict notes.

## How it fits together

- **Patched compositor and bar.** This setup targets patched forks of Mango and
  Mangobar: [enes-ea/mango](https://github.com/enes-ea/mango) and
  [enes-ea/mangobar](https://github.com/enes-ea/mangobar). Those are the
  versions these configs are tested against.
- **Config links.** [`dot.toml`](dot.toml) declares `[[links]]` and links each
  entry into `~/.config` or `$HOME`. Directories and files are both supported.
  See [docs/dotfiles-manager.md](docs/dotfiles-manager.md).
- **Per-host profiles.** `dot` selects a profile from `--profile`,
  `DOT_PROFILE`, `dot.local.toml`, the hostname, or `default`. Profile-filtered
  link entries expose `profiles/<name>.conf` as `machine.local.conf` for Mango
  and Kitty, covering monitor, trackpad, and font-size differences. Inspect the
  active profile with `dot config show` or `dot status`.
- **Local overrides.** `dot.local.toml` is gitignored, loaded after `dot.toml`,
  and holds machine-only links, packages, or settings.
- **Vendor files.** Fish plugins, mpv `uosc`/`thumbfast`, and Yazi plugins are
  gitignored and restored by `dot bootstrap` (or the final stage of
  `dot update`).
- **Private Git settings.** `gitconfig` includes `~/.files/gitconfig-local`,
  which is gitignored and holds the local identity/signing overrides.
- **Theme.** Carbonfox theme files live next to each app (`bat/themes`,
  `btop/themes`, `fish/themes`, `kitty/kitty.conf`, `nvim` via Nightfox,
  `gtk-*`, `qt6ct`, `fuzzel`, `mangobar`, `mangohud`, `surge`, `vivid`,
  `yazi`, `delta`).

## Troubleshooting

Common issues are covered in [docs/troubleshooting.md](docs/troubleshooting.md),
including symlink loops, profiles, missing vendor files, PATH problems, theme
paths, Mango startup, DNS helpers, and first-time Neovim setup.
