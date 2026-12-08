# BlackArch Dotfiles

A red-on-black desktop setup for Hyprland and i3.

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

## Customize colors

Edit the relevant app config, then reload that app. Main files:

- Hyprland: `.config/hypr/hyprland.lua`
- Waybar: `.config/waybar/style.css`
- Kitty: `.config/kitty/kitty.conf`
- Rofi: `.config/rofi/config.rasi`
- i3: `.config/i3/config`

Other app settings are in `.config/`.
