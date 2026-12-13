# Scripts Reference

`bin/` is linked to `~/.local/bin`, so every executable there is on `PATH`.
Scripts without arguments are usually called from Mango keybindings or Fuzzel.
Fish functions live in `fish/functions/`.

## Repository and project helpers

### `rp`

A bordered, mouse-friendly Git repository dashboard with status, statistics, and
GitHub/local contribution heatmaps. The installed binary lives at `bin/rp`.

```bash
rp                      # interactive TUI
rp --plain              # classic text report
rp --json               # machine-readable output
rp --fetch --plain      # fetch before reporting (network)
rp [-a] [--json] [-q] [--no-mouse] [ROOT...]
```

- `-a, --all` — show clean repositories too.
- `--fetch` — fetch before checking (network).
- `--json` — machine-readable output.
- `-q, --quiet` — exit code only.
- `-u, --no-untracked` — ignore untracked files.
- `-s, --submodules` — include submodules.
- `--no-mouse` — disable mouse hover and click support.
- Default roots: `~/Code` and `~/.files`.

Exit codes: `0` all clean, `1` something needs attention, `2` error or no
repositories found. Requires `git`; the GitHub heatmap uses `gh` or
`GITHUB_TOKEN`/`GH_TOKEN`. Config lives at `~/.config/rp/config.toml`.

### `project-lib.sh`

Shared library sourced by the project pickers. It sets `PROJECT_DIRS`,
`PROJECT_LABELS`, `PROJECT_CATEGORIES`, and `PROJECT_ROOTS`. Use
`project_entries [ROOT...]`; the default root is `~/Code`. It prefers `fd` and
falls back to `find`.

### `fuzzel-project`

Pick a git repo with Fuzzel and open a five-tab Kitty session configured by
`kitty/sessions/project.conf` (`edit`, `term`, `docs`, `runner`, `git`).

Per-repo sessions are selected by `kitty/sessions/sessions.map`, whose lines
are `<repo path or glob> <session file>` and where the first match wins. For
example, `~/Code/Work/LabOps` opens `kitty/sessions/labops.conf` (terminal,
opencode, `lab-sv`, `lab-dc`). Repos without a match fall back to
`project.conf`.

```bash
fuzzel-project [ROOT...]
```

Default root: `~/Code`. Requires `fuzzel`, `kitty`, and `fd` (or `find`).

### `fzf-project`

Pick a git repo with Fuzzel's FZF counterpart and print its path.

```bash
fzf-project [ROOT...]
```

Default root: `~/Code`. Use the Fish wrapper `proj` to change directory:

```fish
proj              # pick under ~/Code and cd
proj ~/Work ~/OSS # pick under custom roots
```

## Launchers and pickers

### `fuzzel-bookmarks`

Pick a Helium/Chromium bookmark or recent history entry and open it.
Reads `~/.config/net.imput.helium` by default; override with `HELIUM_ROOT`.
Falls back to the first profile's `History` when there are no bookmarks.
Requires `fuzzel`, `jq`, `sqlite3`, and `xdg-open`.

### `fuzzel-emoji`

Search a built-in emoji list and copy the selection to the clipboard.
Requires `fuzzel`, `wl-copy`, and `notify-send`.

### `fuzzel-gopass`

Pick a `gopass` entry, copy the password, and clear the clipboard after 45
seconds. Requires `gopass`, `fuzzel`, `wl-copy`, and `notify-send`.

### `fuzzel-keybinds`

Parse `keybinds/KEYBINDS.md`, search every documented shortcut, and copy the
selected line. Requires `gawk`, `fuzzel`, `wl-copy`, and `notify-send`.

### `fuzzel-kill`

Pick a non-root process and send it `SIGTERM`. Requires `fuzzel` and
`notify-send`.

### `fuzzel-power`

Power menu with suspend, reboot, poweroff, and logout. Logout dispatches
`quit` through `mmsg`, so it only works under Mango. Requires `fuzzel`,
`systemctl`, and `mmsg`.

### `fuzzel-search`

Web search and URL opener with history.

```bash
fuzzel-search [-c|--clear]
```

Prefixes:

- `!yt <query>` — YouTube search.
- `!gh <path>` — open `https://github.com/<path>`.
- `!git <query>` — GitHub search.
- A full URL opens directly.
- A bare domain such as `example.com` opens over HTTPS.
- Anything else searches Google.

History is stored in `~/.cache/fuzzel-search-history`. `-c` clears it.
Requires `fuzzel`, `python3`, and `xdg-open`.

### `mangobar-restart`

Restart Mangobar with the repository config:

```bash
pkill -x mangobar
mangobar -c ~/.files/mangobar/config.jsonc -s ~/.files/mangobar/style.css
```

The script also forces `LC_TIME=tr_TR.UTF-8`.

### `mpv-picker`

Two-step Fuzzel picker for videos under `~/Files/video`. It lists top-level
folders plus folders under `shared/`, then files in the selected folder, and
opens the result in `mpv`. Requires `fuzzel` and `mpv`.

### `vdisplay`

Create, configure, or destroy a virtual headless output. Useful for screen
sharing a separate 1080p display with a laptop or another device.

```bash
vdisplay on       # create and configure the virtual output
vdisplay off      # destroy virtual outputs
vdisplay status   # show HEADLESS outputs
vdisplay toggle   # destroy if present, otherwise create (default)
```

The output is placed to the right of the active physical monitors, so the same
command works on the desktop and laptop profiles. By default it is named
`HEADLESS-1`, which stays stable across create/destroy cycles and can be used
directly in Sunshine's output configuration. Defaults can be overridden:

```bash
VDISPLAY_NAME=HEADLESS-1 vdisplay on
VDISPLAY_MODE=2560x1440@60Hz vdisplay on
VDISPLAY_SCALE=1.25 vdisplay on
VDISPLAY_GAP=1 vdisplay on
```

`on` removes stray `HEADLESS-*` outputs before creating the configured name, so
the target is the only virtual output. `off` uses
`mmsg dispatch destroy_all_virtual_output`, so it destroys every virtual
output. Requires Mango, `mmsg`, `wlr-randr`, and `jq`.

## DNS helpers

### `dns-latency`

Measure DNS latency through the live `dnscrypt-proxy` resolver.

```bash
dns-latency                 # current cache state
dns-latency --restart       # clear the cache first (sudo)
dns-latency 127.0.0.1:5353  # explicit resolver
```

The default resolver is `127.0.0.1:53`. Without `--restart`, common domains are
usually already cached, so results reflect browsing latency rather than
upstream latency. Requires `dig` (package `bind`) and `gawk`.

### `dns-rank`

Benchmark Quad9 (`9.9.9.9`) against Cloudflare (`1.1.1.1`) from this machine:
cold and warm DNS queries plus HTTPS timings to the returned addresses.

```bash
dns-rank
```

Requires `dig`, `curl`, and `gawk`.

## Fish functions

### Navigation

- `j` — pick a directory under `$PWD` with `fd` + `fzf`, add it to Zoxide, and
  `cd` into it.
- `jw` — same, searching `~/Code`, `~/Documents`, `~/Media`, and `~/.files`.
- `proj` — pick a git repo with `fzf-project` and `cd` into it.

### Maintenance

- `update` — update the system and toolchains:

  ```bash
  paru -Syu --devel --combinedupgrade --sudoloop
  rustup update
  fisher update
  gh extension upgrade --all
  npm update -g
  uv tool upgrade --all
  nvim -c UpdateAll
  ```

- `update-firmware` — refresh and apply `fwupdmgr` updates.
- `kc` — load the Git signing key into the SSH agent with `keychain`:
  `E2F0AA32BE0C869C`. Change the key ID if you use your own.

### VPN

- `univpn` — connect to the university VPN with `openconnect` as a full tunnel
  (all internet IPv4 traffic through `vpn-slice`). Use `univpn --split` for the
  old split-tunnel behavior that only routes the desktop subnet list.

This is specific to the author's institution and credentials. Requires
`openconnect` and `vpn-slice`.

### Shell aliases

The interactive Fish config defines the usual `eza` aliases (`l`, `la`, `lg`,
`ld`, `lS`, `lm`, `lt`, `ltg`), `vim` → `nvim`, `rm` → `rm -r -i`, `on` for
notes, and `t` for `go-task`. See `fish/config.fish` for the full list.
