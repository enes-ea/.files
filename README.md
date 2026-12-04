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

The deployer expects the repository at `~/.files`:

```bash
git clone git@github.com:enes-ea/.files.git ~/.files
cd ~/.files

./bin/dot            # symlink configs from links.json
./bin/dot-bootstrap  # restore untracked vendor files
```

Log out and back in afterwards. `dot` replaces existing targets with symlinks,
so back up any configs you want to keep first. Full prerequisites and optional
steps are in [docs/getting-started.md](docs/getting-started.md).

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
├── links.json    # manifest used by bin/dot
└── autologin.conf
```

## Documentation

- [Getting started](docs/getting-started.md) — prerequisites, deploy,
  bootstrap, host profiles, autologin.
- [Dotfiles manager](docs/dotfiles-manager.md) — `links.json`, `bin/dot`,
  profiles, and how to add or remove a managed config.
- [Scripts reference](docs/scripts.md) — `bin/` helpers and custom Fish
  functions.
- [Theming](docs/theming.md) — Carbonfox theme files per application and how
  to change the palette.
- [Keybind atlas](keybinds/KEYBINDS.md) — every shortcut across Mango, Kitty,
  Neovim, and Fish, including conflict notes.

## How it fits together

- **Patched compositor and bar.** This setup targets patched forks of Mango and
  Mangobar: [enes-ea/mango](https://github.com/enes-ea/mango) and
  [enes-ea/mangobar](https://github.com/enes-ea/mangobar). Build those if you
  want behavior identical to this configuration.
- **Config links.** `bin/dot` reads [`links.json`](links.json) and symlinks
  each entry into `~/.config` or `$HOME`. Directories and files are both
  supported. See [docs/dotfiles-manager.md](docs/dotfiles-manager.md).
- **Per-host profiles.** `dot` selects `profiles/$DOT_PROFILE.conf`,
  `profiles/$(uname -n).conf`, or `profiles/default.conf` and exposes it as
  `machine.local.conf` inside the repo. Mango and Kitty use this for monitor,
  trackpad, and font-size differences.
- **Untracked vendor files.** Fish plugins, mpv `uosc`/`thumbfast`, and Yazi
  plugins are gitignored and restored by `bin/dot-bootstrap`.
- **Private Git settings.** `gitconfig` includes `~/.files/gitconfig-local`,
  which is gitignored and holds the local identity/signing overrides.
- **Theme.** Carbonfox theme files live next to each app (`bat/themes`,
  `btop/themes`, `fish/themes`, `kitty/kitty.conf`, `nvim` via Nightfox,
  `gtk-*`, `qt6ct`, `fuzzel`, `mangobar`, `surge`, `vivid`, `yazi`, `delta`).

## Troubleshooting

- **Missing Fish functions or plugins** — run `./bin/dot-bootstrap`; vendor
  files are not tracked in git.
- **Missing mpv or Yazi features** — reinstall with
  `./bin/dot-bootstrap --force`.
- **`dot` reports a recursive symlink** — a target directory such as
  `~/.config` resolves back into `~/.files`. Point it at a real directory and
  re-run `dot`.
- **`dot` overwrote a config** — it deletes existing targets before linking;
  restore from your own backup and re-run.
- **`fuzzel-keybinds` cannot find the atlas** — the script looks for
  `~/.files/keybinds/KEYBINDS.md`; keep the repo at `~/.files`.
- **DNS helpers fail** — install `bind` for `dig` and make sure
  `dnscrypt-proxy` is active for `dns-latency`.
- **Commands not found** — `bin/` is linked to `~/.local/bin`; confirm that
  directory is on `PATH`.
