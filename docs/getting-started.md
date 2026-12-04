# Getting Started

This repository is a personal Arch Linux + Wayland setup. The main pieces are
Mango (window manager), Mangobar, Kitty, Fish, and Neovim, all themed with
Carbonfox. The instructions below assume a fresh Arch install and a checkout at
`~/.files`.

## Prerequisites

Install the core tools from the official repositories:

```bash
paru -S --needed \
    fish kitty neovim git curl unzip jq gawk \
    fd fzf zoxide bat eza git-delta btop yazi vivid \
    zathura mpv yt-dlp fuzzel mako swaybg swayidle grim slurp \
    wl-clipboard playerctl sqlite nodejs npm go rustup uv gopass \
    bind dnscrypt-proxy openconnect qalculate-gtk qt6ct \
    ttf-jetbrains-mono-nerd
```

The compositor, bar, browser, and a few desktop apps live in the AUR:

```bash
paru -S --needed mango mangobar helium-browser surge spotify vpn-slice
```

Notes:

- `mango` provides the compositor and `mmsg`; `mangobar` is the status bar.
- These dotfiles target patched forks of both tools:
  [enes-ea/mango](https://github.com/enes-ea/mango) and
  [enes-ea/mangobar](https://github.com/enes-ea/mangobar). Build those forks
  instead of plain upstream if you want identical behavior.
- `bind` provides `dig` for the DNS helpers in `bin/`.
- Install a Tela icon theme (for example `tela-icon-theme`) if Fuzzel icons
  are missing; `fuzzel/fuzzel.ini` uses `Tela-circle-blue-dark`.
- The Neovim config uses `vim.pack` and installs plugins/tools on first launch,
  so the first start needs network access.

## Clone

The `dot` deployer expects the repository at `~/.files`:

```bash
git clone git@github.com:enes-ea/.files.git ~/.files
cd ~/.files
```

If you already have configs in `~/.config` or your home directory, back them up
first. `dot` replaces the targets listed in `links.json` with symlinks.

## Deploy the configs

```bash
./bin/dot
```

This reads `links.json` and links every entry into `~/.config` or `$HOME`,
then links the per-host profile overrides. See
[dotfiles-manager.md](dotfiles-manager.md) for how the link model works.

## Restore vendor files

Fish plugins, the mpv `uosc`/`thumbfast` scripts, and Yazi plugins are not
tracked in git. Restore them with:

```bash
./bin/dot-bootstrap
```

The script installs Fisher if needed, restores pinned mpv scripts, and runs
`ya pkg install`. Use `./bin/dot-bootstrap --force` to reinstall the mpv scripts
even when they already exist. `fish` and `ya` are optional; the script skips
those sections when they are missing.

## Host profiles

`dot` selects a profile for the current machine:

1. `DOT_PROFILE` if set.
2. The machine hostname (`uname -n`).
3. `default.conf` as a fallback.

Each app with a `profiles/` directory gets a `machine.local.conf` symlink in the
repo pointing at the selected profile. Today this is used for Mango monitor and
trackpad settings and for Kitty font sizing:

```bash
DOT_PROFILE=beta ./bin/dot
```

## Shell

Fish is the configured shell:

```bash
chsh -s /usr/bin/fish
```

`bashrc` and `bash_profile` are kept as a fallback. Kitty is configured to
launch Fish directly, and Neovim uses Fish as its shell.

## Autologin (optional)

`autologin.conf` is a systemd drop-in that starts Mango on `tty1` via
`bash_profile`:

```bash
sudo mkdir -p /etc/systemd/system/getty@tty1.service.d
sudo cp ~/.files/autologin.conf /etc/systemd/system/getty@tty1.service.d/
```

Replace the `--autologin` username with your own before enabling it. This is
optional; start Mango from your display manager or TTY if you prefer.

## Verify

After deploying and bootstrapping, log out and back in, then check:

```bash
dot-bootstrap          # run again; should report files already installed
repos                  # git repo status helper
fuzzel-keybinds        # keybind search; confirms Keybinds doc is found
```

If something is missing, see the [scripts reference](scripts.md) for tool
dependencies and the [troubleshooting section](../README.md#troubleshooting).
