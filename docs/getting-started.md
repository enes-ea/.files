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
  [enes-ea/mangobar](https://github.com/enes-ea/mangobar). Those are the
  versions these configs are tested against.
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

Install the Go `dot` binary before deploying:

```bash
paru -S dot-bin
# or download a release binary from https://github.com/enes-ea/dot/releases
# or run `make install` from a local dot checkout
```

If you already have configs in `~/.config` or your home directory, do not let
`dot` overwrite them silently. Run `dot link --dry-run` first, then use
`dot link --backup` to move existing targets into `.backups/`.

You can also install the declared packages from the manifest:

```bash
dot install
```

## Deploy the configs

```bash
dot link
```

This reads `dot.toml` and links every matching `[[links]]` entry into
`~/.config` or `$HOME`, including the profile-filtered `machine.local.conf`
links. See [dotfiles-manager.md](dotfiles-manager.md) for the link model.

Verify the result and inspect the active profile:

```bash
dot link --check
dot config show
```

## Restore vendor files

Fish plugins, the mpv `uosc`/`thumbfast` scripts, and Yazi plugins are not
tracked in git. They are declared under `[vendor.*]` and restored with:

```bash
dot bootstrap
```

The task installs Fisher if needed, restores pinned mpv scripts, and runs
`ya pkg install`. Use `dot bootstrap --force` to reinstall the mpv scripts even
when they already exist. `fish` and `ya` are optional; each task is skipped when
its executable is missing. The same stage runs at the end of `dot update`.

## Host profiles

`dot` selects a profile for the current machine:

1. `--profile <name>`
2. `DOT_PROFILE`
3. `profile = "..."` in `dot.local.toml`
4. the hostname, when `[profiles.<hostname>]` exists
5. `default`

Profile-filtered link entries expose the selected file as `machine.local.conf`.
This repository has `alpha`, `beta`, and `default` entries for Mango monitor and
trackpad settings and for Kitty font sizing:

```bash
dot link --profile beta
dot config show
```

Machine-only overrides belong in gitignored `dot.local.toml`, not in committed
profile files. See [dotfiles-manager.md](dotfiles-manager.md) for the
precedence and link-filter rules.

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
dot link --check       # all links verified
dot doctor --exit-code # environment, config, and link checks
dot bootstrap          # run again; should report files already installed
rp                     # git repository dashboard
fuzzel-keybinds        # keybind search; confirms Keybinds doc is found
```

If something is missing, see the [scripts reference](scripts.md) for tool
dependencies and [troubleshooting.md](troubleshooting.md) for common fixes.
