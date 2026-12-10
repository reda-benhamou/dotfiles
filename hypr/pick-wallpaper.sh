#!/usr/bin/env bash
dir="$HOME/Pictures/wallpapers"
conf="$HOME/.config/hypr/hyprpaper.conf"
state="$HOME/.config/hypr/wallpaper-state"
mkdir -p "$state"

mon=$(printf 'eDP-1\nDP-1\n' | rofi -dmenu -p "Monitor")
[ -z "$mon" ] && exit 0

img=$(ls "$dir" | rofi -dmenu -p "Wallpaper")
[ -z "$img" ] && exit 0

echo "$dir/$img" > "$state/$mon"
hyprctl hyprpaper wallpaper "$mon,$dir/$img"
if "$HOME/.config/waybar/update-colors.sh" "$mon" "$dir/$img"; then
    pkill -SIGUSR2 -x waybar
else
    echo "Failed to update monitor colours" >&2
fi

# rewrite the config so the choice survives a reboot
{
  echo "splash = false"
  for m in eDP-1 DP-1; do
    [ -f "$state/$m" ] || continue
    printf '\nwallpaper {\n    monitor = %s\n    path = %s\n    fit_mode = cover\n}\n' "$m" "$(cat "$state/$m")"
  done
} > "$conf"
