# BlackArch dotfiles

Personal BlackArch rice: an **i3** (X11) session and a **Hyprland** (Wayland)
session sharing one red-on-black theme, with the same look carried through
waybar, rofi, mako, kitty and the starship prompt.

Every file is symlinked into `$HOME`, so editing a file here changes the live
config immediately.

## Screenshot

![The Hyprland session: waybar, kitty running fastfetch and the blood-moon
wallpaper](docs/rice.png)

Captured from the live Hyprland session at 1920×1080 (the file here is scaled
to 1280px wide): waybar on top, four-pixel gaps, kitty in `xos4 Terminus` and
the wallpaper from `.local/share/backgrounds/`. The X11 session uses the same
wallpaper and font.

## Contents

| Path | What it is |
| --- | --- |
| `.xinitrc` | `startx` entry point — runs i3 |
| `.config/i3/config` | i3 config: gaps, keybinds, i3bar with i3status |
| `.i3status.conf` | i3status bar modules |
| `.config/hypr/hyprland.lua` | Hyprland config (Lua API) |
| `.config/hypr/hyprlock.conf` | lock screen |
| `.config/hypr/hyprpaper.conf`, `.config/hypr/set-wallpaper.sh` | wallpaper daemon and its on-login helper |
| `.config/waybar/` | waybar config, `style.css`, logo |
| `.config/rofi/config.rasi` | rofi launcher theme |
| `.config/mako/config` | notification daemon |
| `.config/kitty/` | terminal; colours come from `theme-colors.conf` |
| `.config/starship/theme.toml` | shell prompt |
| `.config/gtk-3.0/`, `.config/gtk-4.0/`, `.config/environment.d/` | GTK settings and dark-mode env |
| `.zshrc`, `.bashrc` | shells: prompt, history, completion, aliases |
| `.Xresources`, `.Xdefaults` | urxvt resources |
| `.fehbg` | X11 wallpaper command (repo wallpaper), autostarted by i3 |
| `.local/bin/waybar-music` | waybar "now playing" module (playerctl) |
| `.local/share/backgrounds/blackarch-arch-blood-moon.png` | wallpaper |
| `.metadata/` | snapshot of the source machine: pacman packages, font families, xrandr |
| `docs/rice.png` | the screenshot at the top |

## Install

An Arch-based system with `pacman`, and the packages from [Packages](#packages)
installed first — the configs only call out to them, they install nothing.

### 1. Clone

```bash
git clone https://github.com/nickczak/blackarch-dotfiles.git
cd blackarch-dotfiles
```

### 2. Link the files into `$HOME`

```bash
./install.sh --dry-run   # show what would be linked
./install.sh             # link everything into $HOME
```

`install.sh` links each file to the same relative path under `$HOME`, so existing
directories such as `~/.config` stay real directories and only the config files
inside them become symlinks. Anything already in the way is moved to
`~/.dotfiles-backup/<timestamp>/` before it is replaced, and re-running skips
links that already point here. `.git`, `.gitignore`, `README.md` and the script
itself are not linked. After a `git pull` the links already point at the repo,
so the script has nothing left to do.

### 3. Refresh the font cache

```bash
fc-cache -fv
fc-match "xos4 Terminus"   # must name a Terminus font, not the fallback
```

## Starting a session

### X11: `startx`

`startx` ships in `xorg-xinit` and has to run from a TTY, not from inside an
existing graphical session (switch with `Ctrl+Alt+F2` first):

```bash
startx             # next free X display, usually :0
startx -- :1       # force display :1
startx -- vt2      # start on VT 2
```

What happens:

1. `startx` calls `xinit`, which starts the X server.
2. `xinit` runs `~/.xinitrc`, the symlink to this repo's `.xinitrc`; that file
   is a shell script holding `exec i3` (it does not need to be executable).
3. i3 reads `~/.config/i3/config`, applies the gaps and keybinds, starts i3bar
   with i3status (`.i3status.conf`), and runs `~/.fehbg` to set the wallpaper.

`xinit` runs either `~/.xinitrc` or the system `/etc/X11/xinit/xinitrc`, never
both. The BlackArch system file only merges X resources and sets
`/usr/share/blackarch/wallpaper.jpg` — it starts no window manager — so the
symlink is what gives you a session. The flip side is that it also replaces the
`xrdb -merge ~/.Xresources` step, so add
`xrdb -merge ~/.Xresources` before `exec i3` if you use urxvt. The i3 config
can be checked without starting X:

```bash
i3 -C -c ~/.config/i3/config
```

### Wayland: Hyprland

Choose the Hyprland session in SDDM (or run `Hyprland` from a TTY).
`hyprland.lua` autostarts `set-wallpaper.sh` — hyprpaper with the wallpaper in
this repo — plus `waybar` and `mako`.

## Packages

```bash
sudo pacman -S --needed \
  i3-wm i3status i3lock i3blocks \
  hyprland hyprpaper hyprlock hypridle \
  sddm xorg-server xorg-xinit xorg-xrdb xorg-xrandr xorg-setxkbmap \
  xorg-xbacklight xorg-xkbcomp xorg-xmodmap xorg-xprop xorg-xauth \
  xorg-xwayland xorgproto xterm xf86-input-libinput qt6-wayland \
  kitty rofi mako waybar starship feh \
  terminus-font ttf-dejavu ttf-liberation \
  playerctl jq grim slurp python-gobject \
  polkit udisks2 networkmanager bluez bluez-utils \
  pipewire pipewire-pulse wireplumber brightnessctl \
  thunar firefox scrot zsh brave-bin
```

`dolphin` is bound to `SUPER+E` in the Hyprland config but is not part of the
captured package set, so install it separately if you want that bind to work.

## Fonts

The whole rice is set in **xos4 Terminus**, provided by the `terminus-font`
package (`xos4 Terminus`, `Terminus`, `Terminus (TTF)` families):

- i3 title font `pango:xos4 Terminus bold 8`, bar font `pango:xos4 Terminus 8`
- rofi `xos4 Terminus 12`, mako `xos4 Terminus 9`, kitty `xos4 Terminus 11`
- waybar `"xos4 Terminus", monospace` in `style.css`
- urxvt `xft:xos4 Terminus:size=12` in `.Xresources`

Install `terminus-font`, then refresh the cache with `fc-cache -fv`. Without it
these tools silently fall back to a default monospace font; the i3 config keeps
commented `DejaVu Sans Mono` alternatives.

## Notes

- Gaps are built into i3 (4.22+), so `i3-gaps` is not needed.
- `startx` runs only `~/.xinitrc`, so the BlackArch system `xinitrc` (X resource
  merge, VirtualBox clients, its own wallpaper) is skipped. `.Xresources` is
  therefore not loaded unless `xrdb -merge ~/.Xresources` is added to it.
- The Hyprland side hardcodes `/home/martini/...`: the wallpaper path in
  `set-wallpaper.sh`, its autostart entry, and the screenshot bind that saves to
  `~/Pictures/screenshots`. Update those paths if your username differs.
- `set-wallpaper.sh` needs `hyprpaper`, `hyprctl` and `jq`.
- `waybar/config.jsonc` is Hyprland-specific (`hyprland/workspaces`,
  `hyprland/window`); the i3 session uses the i3bar + i3status bar configured in
  the i3 config instead.
- The i3 config autostarts `~/.fehbg`, which runs
  `feh --bg-scale "$HOME/.local/share/backgrounds/blackarch-arch-blood-moon.png"`
  — the same wallpaper the Hyprland side uses, so both sessions share one.
  (BlackArch's system `xinitrc` sets its own stock wallpaper, but it is skipped
  when `~/.xinitrc` exists.) The `i3-config-wizard` line at the bottom exits
  because `~/.config/i3/config` exists.
- No notifications under X11: `mako` is a Wayland-only daemon (it is part of the
  Hyprland autostart) and the package set has no X11 daemon such as `dunst`.
  Install `dunst` and add `exec --no-startup-id dunst` to the i3 config if you
  want them. There is likewise no polkit authentication agent installed (only the
  `polkit` framework), so GUI password prompts have nothing to talk to.
- There is no compositor in the package set (no `picom`), so X11 has no shadows,
  blur or window transparency; kitty's `background_opacity 0.78` is drawn by kitty
  itself and works without one.
- `~/.local/bin/waybar-music` is a Python 3 script that shells out to
  `playerctl`.
- `.metadata/` records the machine the files were captured from
  (`pacman -Q`, font families, `xrandr`); it is reference material, not
  something that gets installed.
