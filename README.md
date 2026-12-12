# BlackArch Dotfiles

A desktop setup for Hyprland and i3.

![BlackArch desktop](docs/rice.png)

## Setup

On Arch or CachyOS, clone the repo and install the packages for the desktop you
want:

```bash
git clone https://github.com/nickczak/blackarch-dotfiles.git
cd blackarch-dotfiles
sudo pacman -S --needed $(cat packages/hyprland.txt) # Hyprland
# sudo pacman -S --needed $(cat packages/i3.txt)     # optional i3/X11
./install.sh --dry-run
./install.sh
```

The installer backs up files it replaces to `~/.dotfiles-backup/`. It does not
install packages. Optional dependencies are listed in `packages/`.

After the initial install, run `./update.sh` to fast-forward this checkout.
Existing symlinked dotfiles pick up the changes automatically; the updater does
not install links for newly added files.

Hyprland uses Brave for **Super + B**. Install `brave-bin` from the CachyOS
repository or the AUR on Arch. Use **Super + Shift + F** to maximize or restore
the focused window. **Super + F** toggles fullscreen.

## Cursor, wallpaper, and local overrides

Install the WhiteSur XCursor theme as `WhiteSur-cursors` under
`~/.local/share/icons/` to use the configured pointer.

The wallpaper scripts prefer `~/Pictures/Backgrounds/CacheyOS Neon Noir Hacker.png`
when it exists and otherwise use the bundled wallpaper.

Put machine-specific Hyprland settings in `~/.config/hypr/local.lua`. For
example, use `hl.config({ input = { sensitivity = -0.25 } })` to slow the
pointer on one machine.

## Customize colors

Edit the relevant app config, then reload that app. Main files:

- Hyprland: `.config/hypr/hyprland.lua`
- Waybar: `.config/waybar/style.css`
- Kitty: `.config/kitty/kitty.conf`
- Rofi: `.config/rofi/config.rasi`
- i3: `.config/i3/config`

Other app settings are in `.config/`.
