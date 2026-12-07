# Theming

The desktop uses the Carbonfox palette from
[nightfox.nvim](https://github.com/EdenEast/nightfox.nvim). There is no
generator or single source of truth: each application has its own theme file,
and the palette is repeated across them.

## Palette

The colors used most often across the configs:

| Role | Hex |
|------|-----|
| Background | `#161616` |
| Darker background | `#0c0c0c` |
| Foreground | `#f2f4f8` |
| Subtle foreground | `#b6b8bb` |
| Muted foreground | `#6e6f70` |
| Surface | `#252525` |
| Border | `#353535` |
| Blue / selection | `#78a9ff` |
| Cyan | `#33b1ff` |
| Teal | `#08bdba` |
| Green | `#25be6a` |
| Red / pink | `#ee5396` |
| Magenta | `#be95ff` |
| Purple | `#a27fd9` |
| Pink accent | `#ff7eb6` |

## Where each theme lives

| Application | Theme source | Applied by |
|-------------|--------------|------------|
| Kitty | `kitty/kitty.conf` | Inline color settings. Font sizes come from `kitty/profiles/*.conf`. |
| Fish | `fish/themes/carbonfox.theme` | `fish_config theme choose carbonfox` in `fish/config.fish`. |
| Neovim | `nvim/lua/plugins.lua` | `nightfox.nvim` with `vim.cmd.colorscheme("carbonfox")`. |
| bat | `bat/themes/carbonfox.tmTheme` | `--theme="carbonfox"` in `bat/config`. |
| delta | `delta/carbonfox.gitconfig` | `features = carbonfox` and `syntax-theme = carbonfox` in `gitconfig`. |
| eza | `eza/theme.yml` | Loaded from the linked `~/.config/eza/` directory. |
| btop | `btop/themes/carbonfox.theme` | Absolute `color_theme` path in `btop/btop.conf`. |
| MangoHud | `mangohud/MangoHud.conf`, `mangohud/presets.conf` | Linked to `~/.config/MangoHud/`. `preset=1,2` starts minimal; `Shift_R+F10` cycles minimal/full, `Shift_R+F12` hides the HUD. |
| Yazi | `yazi/theme.toml` | Inline colors plus a `syntect_theme` pointing at the bat theme. |
| Fuzzel | `fuzzel/fuzzel.ini` | Inline `[colors]` section. |
| Mako | `mako/config` | Inline color keys. |
| Mangobar | `mangobar/colors.css` | Imported by `mangobar/style.css`. |
| mpv | `mpv/mpv.conf` | OSD colors plus `uosc-color` script options. |
| Zathura | `zathura/zathurarc` | Inline color settings. |
| GTK 3 / GTK 4 | `gtk-3.0/gtk.css`, `gtk-4.0/gtk.css` | Carbonfox overrides on top of Adwaita dark. |
| Qt 6 | `qt6ct/colors/carbonfox.conf`, `qt6ct/qss/carbonfox-compact.qss` | Selected by `qt6ct/qt6ct.conf`. |
| Surge | `surge/themes/carbonfox.toml` | `theme_path` in `surge/settings.toml`. |
| Vivid | `vivid/themes/carbonfox.yml` | `LS_COLORS="$(vivid generate carbonfox)"` in `bashrc`. |

Icon theme is `Tela-circle-blue-dark` in GTK, Qt, and Fuzzel. Fonts are
JetBrainsMono Nerd Font throughout, with Inter for GTK applications.

## Changing the theme

Because each app owns its own file, changing the palette means updating the
files above. Some guidelines:

- Keep the shared hex values consistent; the palette table is the reference.
- The bat theme (`.tmTheme`) also drives Yazi's syntax preview through
  `syntect_theme`, and delta uses it as its syntax theme.
- eza and vivid have separate formats and must be updated independently.
- Kitty, Fuzzel, Mako, Mangobar, mpv, Zathura, and the GTK CSS files are edited
  directly rather than generated.

## Absolute paths

A few theme files contain absolute paths tied to this machine:

- `btop/btop.conf` points `color_theme` at
  `/home/enes/.config/btop/themes/carbonfox.theme`.
- `qt6ct/qt6ct.conf` references `/home/enes/.config/qt6ct/colors/carbonfox.conf`
  and `/home/enes/.files/qt6ct/qss/carbonfox-compact.qss`.
- `surge/settings.toml` points `theme_path` at
  `/home/enes/.config/surge/themes/carbonfox.toml`.

If you deploy these dotfiles under a different username or path, update those
references after running `dot`.
