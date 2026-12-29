#!/usr/bin/env bash

dir="$HOME/Pictures/wallpapers"
conf="$HOME/.config/hypr/hyprpaper.conf"
state="$HOME/.config/hypr/wallpaper-state"
theme="$HOME/.config/rofi/wallpaper.rasi"

mkdir -p "$state"

# Select monitor
mon=$(printf 'eDP-1\nDP-1\n' |
  rofi -dmenu -no-custom -p "Monitor") || exit 0

[ -z "$mon" ] && exit 0

# Collect wallpapers
mapfile -d '' -t images < <(
  find -L "$dir" -maxdepth 1 -type f \
    \( -iname '*.jpg' -o -iname '*.jpeg' \
    -o -iname '*.png' -o -iname '*.webp' \) \
    -print0 | sort -z
  )

  ((${#images[@]})) || exit 0

# Visual wallpaper gallery
index=$(
  for path in "${images[@]}"; do
    name="${path##*/}"
    name="${name%.*}"
    name="${name//-/ }"
    name="${name//_/ }"
    name=$(printf '%s' "$name" |
      sed -E 's/(^| )([a-z])/\1\u\2/g')

    printf '%s\0icon\x1f%s\n' "$name" "$path"
  done | rofi -dmenu -i -no-custom -show-icons \
    -format i \
    -p "Wallpaper" \
    -theme-str "$(cat "$theme")"
  ) || exit 0

  [[ "$index" =~ ^[0-9]+$ ]] || exit 0
  ((index < ${#images[@]})) || exit 0

    img="${images[$index]}"

# Apply wallpaper
hyprctl hyprpaper wallpaper "$mon,$img" || exit 1
echo "$img" > "$state/$mon"

# Update dynamic colors
if "$HOME/.config/waybar/update-colors.sh" "$mon" "$img"; then
  # Generate dynamic Starship themes
  python "$HOME/.config/starship/generate-colors.py"

  pkill -SIGUSR2 -x waybar
  hyprctl reload
else
  echo "Failed to update monitor colours" >&2
fi

# Save wallpapers for next reboot
{
  echo "splash = false"

  for m in eDP-1 DP-1; do
    [ -f "$state/$m" ] || continue
    printf '\nwallpaper {\n    monitor = %s\n    path = %s\n    fit_mode = cover\n}\n' \
      "$m" "$(cat "$state/$m")"
    done
  } > "$conf"
