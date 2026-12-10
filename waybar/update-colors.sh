#!/usr/bin/env bash

set -euo pipefail

monitor="$1"
wallpaper="$2"
waybar_dir="$HOME/.config/waybar"

case "$monitor" in
    eDP-1) prefix="edp" ;;
    DP-1)  prefix="dp" ;;
    *) exit 1 ;;
esac

mkdir -p "$waybar_dir/colors"

wallust run -s "$wallpaper"

sed "s/wp-/$prefix-/g" \
    "$waybar_dir/colors.css" \
