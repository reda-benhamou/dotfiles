# Arch Linux Dotfiles

My personal Arch Linux setup with Hyprland and a customised development environment.

This configuration is a work in progress, especially my Waybar setup.

## Setup

| Component               | Tool       |
| ----------------------- | ---------- |
| Operating System        | Arch Linux |
| Compositor              | Hyprland   |
| Status Bar              | Waybar     |
| Terminal                | Ghostty    |
| Shell                   | Zsh        |
| Text Editor             | Neovim     |
| Application Launcher    | Rofi       |
| Shell Prompt            | Starship   |
| Lock Screen             | Hyprlock   |
| Colour Scheme Generator | Wallust    |
| Notification Center     | SwayNC     |
| Power Menu              | Wlogout    |
| Wallpaper manager       | Hyprpaper  |
| Login Screen Theme      | SilentSDDM |
| Display Manager         | SDDM       |

## Screenshots

### Warm Theme

![Warm Theme](screenshots/desktop-warm.png)

### Cool Theme

![Cool Theme](screenshots/desktop-cool.png)

### Green Theme

![Green Theme](screenshots/desktop-green.png)

## Waybar Customisations

- Transparent background
- Dynamic colour scheme
- Keyboard layout indicator (EN, DE, AR)
- SwayNC notification integration
- Wlogout power menu
- Custom hover effects
- Zen Browser calendar integration
- Custom module arrangement

## Wallpaper & Dynamic Colours

- Searchable Rofi wallpaper gallery with image previews
- Automatic formatting of wallpaper names
- Separate wallpapers for each monitor using Hyprpaper
- Automatic colour generation with Wallust
- Independent Waybar colour palettes for each monitor
- Wallpaper-adaptive icons and indicators
- Automatic Waybar reload when changing wallpapers
- Persistent wallpaper selection
- Independent wallpaper-adaptive Hyprland border gradients for each monitor
- Automatic Hyprland reload when changing wallpapers

**Keybinding:** `SUPER + W`

### Wallpaper Picker

![Wallpaper Picker](screenshots/wallpaper-picker.png)

## Animated Login Screen

Customised SilentSDDM v1.5.0 theme featuring:

- Animated video background
- Custom clock and date layout
- Lavender and blue colour scheme
- Transparent password input
- Custom avatar styling
- Left-aligned login interface
- Redesigned session and power menus
- Static fallback background

### Preview

![SilentSDDM Preview](screenshots/sddm-preview.png)

### Animation

![SilentSDDM Animation](screenshots/sddm-preview.gif)

Background media files are not included.

## Configuration & Installation

### Requirements

- Arch Linux
- Hyprland
- Hyprpaper
- Hyprlock
- Waybar
- Wallust
- Rofi
- Bash
- Nerd Fonts

### Installation

1. Back up your existing configuration files.
2. Copy the required configuration files into `~/.config/`.
3. Copy the base Rofi theme into `~/.local/share/rofi/themes/` and `wallpaper.rasi` into `~/.config/rofi/`.
4. Copy `.zshrc` into your home directory if you want to use my shell configuration.
5. Import `monitor-colors.css` at the top of your existing Waybar stylesheet.
6. Adjust the monitor names and wallpaper paths for your system.
7. Use `SUPER + W` to select a wallpaper and automatically update its colour palette.

### Notes

- The multi-monitor setup is currently configured for `eDP-1` and `DP-1`.
- An existing Waybar configuration is required.
- Some third-party configurations are not included because redistribution permission has not been established.
- This project is still under development.
- Installation on other systems has not yet been tested.

## Planned Improvements

- Wallpaper-adaptive Neovim theme
- Dynamic Zsh and Starship colours
- Further Waybar customisations
- Improved colour contrast and readability

## Credits

- [Joséan Martinez](https://www.josean.com/) – inspiration and base configuration.
  - [dev-environment-files](https://github.com/josean-dev/dev-environment-files)

- [Rofi Themes Collection](https://github.com/lr-tech/rofi-themes-collection) – modified Simple Tokyo Night theme (GPL-3.0).

- [SilentSDDM](https://github.com/uiriansan/SilentSDDM) – customised animated login screen (GPL-3.0-or-later).
