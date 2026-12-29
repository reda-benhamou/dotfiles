# Arch Linux Dotfiles

My personal Arch Linux development environment built around Hyprland.

This project explores Linux customisation and automation using
Lua, Python, Bash and Zsh, with a focus on dynamic per-monitor
theming.

Each monitor has its own wallpaper and colour palette. Moving a
terminal or Neovim window between monitors automatically updates
its theme.

## Live Demo

![Dynamic Theming](screenshots/dynamic-theming.gif)

## Setup

| Component               | Tool            |
| ----------------------- | --------------- |
| Operating System        | Arch Linux      |
| Compositor              | Hyprland        |
| Status Bar              | Waybar          |
| Terminal                | kitty / Ghostty |
| Shell                   | Zsh             |
| Text Editor             | Neovim          |
| Application Launcher    | Rofi            |
| Shell Prompt            | Starship        |
| Lock Screen             | Hyprlock        |
| Colour Scheme Generator | Wallust         |
| Notification Center     | SwayNC          |
| Power Menu              | Wlogout         |
| Wallpaper manager       | Hyprpaper       |
| Login Screen Theme      | SilentSDDM      |
| Display Manager         | SDDM            |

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

## Dynamic Per-Monitor Theming

Each monitor maintains an independent colour palette generated
from its wallpaper using Wallust.

Applications automatically adapt their appearance when moved
between monitors, without requiring a restart.

![Per-Monitor Theming](screenshots/per-monitor.png)

### Neovim

A custom Lua module dynamically applies wallpaper-derived colours
to the editor and its plugins.

- Automatic monitor detection using Hyprland
- Dynamic background and accent colours
- Alpha dashboard customisation
- NvimTree file explorer integration
- Bufferline and Lualine integration
- Telescope integration
- Automatic theme refresh
- Custom colour blending for improved readability

| Warm Theme                           | Cool Theme                           |
| ------------------------------------ | ------------------------------------ |
| ![Warm](screenshots/neovim-warm.png) | ![Cool](screenshots/neovim-cool.png) |

### Zsh & Starship

A Python script generates individual Starship configurations
from each monitor's colour palette.

A Zsh event listener connects to Hyprland's IPC socket and
refreshes the prompt when the terminal changes monitors.

- Independent Starship themes per monitor
- Real-time prompt colour updates
- Dynamic syntax highlighting
- Wallpaper-adaptive autosuggestions
- Git branch and status integration
- Preserves partially typed commands during theme changes

### How It Works

1. Select a wallpaper through Rofi.
2. Hyprpaper applies it to the selected monitor.
3. Wallust generates a colour palette.
4. Python generates monitor-specific Starship configurations.
5. Waybar and Hyprland reload their colours.
6. Neovim and Zsh detect monitor changes and apply the
   corresponding palette.

### Implementation

| File                                              | Purpose                                   |
| ------------------------------------------------- | ----------------------------------------- |
| [pick-wallpaper.sh](hypr/pick-wallpaper.sh)       | Wallpaper selection and theme updates     |
| [wallust.lua](nvim/lua/wallust.lua)               | Dynamic Neovim theming                    |
| [generate-colors.py](starship/generate-colors.py) | Starship theme generation                 |
| [template.toml](starship/template.toml)           | Starship configuration template           |
| [wallust.zsh](zsh/wallust.zsh)                    | Monitor detection and live prompt updates |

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
- Python 3
- Neovim
- Zsh
- Oh My Zsh
- Starship
- jq
- zsh-autosuggestions
- zsh-syntax-highlighting

### Installation

Back up your existing configuration files before making changes.

#### 1. Desktop Configuration

- Copy the required Hyprland, Waybar and Wallust files into `~/.config/`.
- Copy the base Rofi theme into `~/.local/share/rofi/themes/`.
- Copy `wallpaper.rasi` into `~/.config/rofi/`.
- Import `monitor-colors.css` at the top of your Waybar stylesheet.
- Adjust monitor names and wallpaper paths for your system.

#### 2. Neovim Integration

Copy the dynamic theme module from the repository root:

```bash
mkdir -p ~/.config/nvim/lua
cp nvim/lua/wallust.lua ~/.config/nvim/lua/
```

Add the following line at the end of `~/.config/nvim/init.lua`:

```lua
require("wallust")
```

Verify monitor detection inside Neovim:

```vim
:WallustMonitor
```

The theme also supports Alpha, NvimTree, Bufferline,
Lualine and Telescope.

#### 3. Starship & Zsh Integration

Copy the theme generator, template and Zsh integration:

```bash
mkdir -p ~/.config/starship ~/.config/zsh

cp starship/generate-colors.py ~/.config/starship/
cp starship/template.toml ~/.config/starship/
cp zsh/wallust.zsh ~/.config/zsh/
```

Use the provided `.zshrc` or integrate the following into your
existing configuration in place of your Starship initialisation:

```zsh
source "$HOME/.config/zsh/wallust.zsh"
```

Load zsh-syntax-highlighting last.

#### 4. Generate Colour Palettes

Use `SUPER + W` to select a wallpaper for each monitor.

Starship themes are automatically generated from the Wallust
colour palettes whenever a wallpaper is applied through the picker.

To regenerate them manually:

```bash
python ~/.config/starship/generate-colors.py
```

Generated themes are stored in:

```text
~/.cache/starship-wallust/
```

Restart your shell to activate the configuration:

```bash
exec zsh
```

#### 5. Monitor Configuration

The current setup uses the following monitor names:

| Monitor          | Identifier |
| ---------------- | ---------- |
| Laptop display   | `eDP-1`    |
| External display | `DP-1`     |

Check your monitor names with:

```bash
hyprctl monitors
```

Update the monitor mappings in the Lua, Python and wallpaper
scripts, along with the corresponding Waybar and Wallust
configuration, if your identifiers differ.

### Notes

- The multi-monitor setup is currently configured for `eDP-1` and `DP-1`.
- An existing Waybar configuration is required.
- Some third-party configurations are not included because redistribution permission has not been established.
- This project is still under development.
- Installation on other systems has not yet been tested.

## Planned Improvements

- Further Waybar customisations
- Improved colour contrast and readability
- Automatic monitor configuration detection
- Installation and backup script
- Additional application integrations

## Credits

- [Joséan Martinez](https://www.josean.com/) – inspiration and base configuration.
- [dev-environment-files](https://github.com/josean-dev/dev-environment-files) – original development environment.
- [Rofi Themes Collection](https://github.com/lr-tech/rofi-themes-collection) – modified Simple Tokyo Night theme (GPL-3.0).
- [SilentSDDM](https://github.com/uiriansan/SilentSDDM) – customised animated login screen (GPL-3.0-or-later).
