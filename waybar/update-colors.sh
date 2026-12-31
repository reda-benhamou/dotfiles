#!/usr/bin/env bash

set -euo pipefail

monitor="$1"
wallpaper="$2"
waybar_dir="$HOME/.config/waybar/"

# Validate monitor name
[[ "$monitor" =~ ^[a-zA-Z0-9_-]+$ ]] || exit 1

# Preserve existing CSS prefixes
case "$monitor" in
  eDP-1) prefix="edp" ;;
  DP-1) prefix="dp" ;;
  *)
    # Generate a prefix for additional monitors
    prefix="mon_$(printf '%s' "$monitor" | od -An -tx1 | tr -d ' \n')"
    ;;
esac

# Create palette directory
mkdir -p "$waybar_dir/colors"

# Generate Wallust colours
wallust run -s "$wallpaper"

# Verify generated palette
[[ -s "$waybar_dir/colors.css" ]] || exit 1

# Create temporary file
tmp=$(mktemp "$waybar_dir/colors/.palette.XXXXXX")
trap 'rm -f "$tmp"' EXIT

# Generate monitor-specific CSS
sed "s/wp-/$prefix-/g" \
    "$waybar_dir/colors.css" > "$tmp"

# Validate generated colours
grep -q "@define-color $prefix-color4 " "$tmp"
grep -q "@define-color $prefix-color6 " "$tmp"
grep -q "@define-color $prefix-color7 " "$tmp"
grep -q "@define-color $prefix-bg " "$tmp"

# Safely replace the existing palette
mv "$tmp" "$waybar_dir/colors/$monitor.css"

# Regenerate dynamic Waybar monitor styling
python "$waybar_dir/generate-monitors.py"
