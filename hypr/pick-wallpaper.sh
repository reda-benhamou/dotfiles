#!/usr/bin/env bash

dir="$HOME/Pictures/wallpapers"
conf="$HOME/.config/hypr/hyprpaper.conf"
state="$HOME/.config/hypr/wallpaper-state"
theme="$HOME/.config/rofi/wallpaper.rasi"

mkdir -p "$state"

# Detect connected monitors dynamically
mapfile -t monitors < <(
  hyprctl monitors -j | jq -r '.[].name'
  )

# Exit if no monitors were detected
((${#monitors[@]})) || exit 1

# Select monitor
if ((${#monitors[@]} == 1)); then
  mon="${monitors[0]}"
else
  mon=$(printf '%s\n' "${monitors[@]}" |
    rofi -dmenu -no-custom -p "monitor") || exit 0
fi

[[ -n "$mon" ]] || exit 0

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

# Generate Hyprpaper configuration dynamically
tmp=$(mktemp "${conf}.XXXXXX") || exit 1
trap 'rm -f "$tmp"' EXIT

{
  echo "splash = false"

  for file in "$state"/*; do
    # Skip invalid state files
    [[ -f "$file" ]] || continue

    # Extract monitor name
    m="${file##*/}"

    # Validate monitor name
    [[ "$m" =~ ^[a-zA-Z0-9_-]+$ ]] || continue

    # Read saved wallpaper
    wallpaper=$(cat "$file")

    # Skip missing wallpaper files
    [[ -f "$wallpaper" ]] || continue

    printf '\nwallpaper {\n'
    printf '    monitor = %s\n' "$m"
    printf '    path = %s\n' "$wallpaper"
    printf '    fit_mode = cover\n'
    printf '}\n'
  done
} > "$tmp" || exit 1

# Replace configuration safely
mv "$tmp" "$conf" || exit 1
