#!/bin/sh
set -eu
wallpaper="${HOME}/Pictures/Backgrounds/CacheyOS Neon Noir Hacker.png"
if [ ! -r "$wallpaper" ]; then
    wallpaper="$HOME/.local/share/backgrounds/blackarch-arch-blood-moon.png"
fi

# Start Hyprpaper if it is not already running.
if ! pgrep -x hyprpaper >/dev/null 2>&1; then
    hyprpaper >/tmp/hyprpaper.log 2>&1 &
fi

# Wait for Hyprpaper's IPC socket before sending wallpaper requests.
tries=0
while [ "$tries" -lt 30 ]; do
    if hyprctl hyprpaper listactive >/dev/null 2>&1; then
        break
    fi
    tries=$((tries + 1))
    sleep 1
done

# Assign the image to each named monitor so an older per-monitor wallpaper
# cannot override the fallback wallpaper.
hyprctl monitors -j | jq -r '.[].name' | while IFS= read -r monitor; do
    [ -n "$monitor" ] && hyprctl hyprpaper wallpaper "$monitor,$wallpaper,cover"
done
