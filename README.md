# Arch Linux Dotfiles

I use Hyprland on Arch Linux with a different wallpaper and colour palette on each display. Press **Super + W** to pick a wallpaper. The picker detects active monitors and goes straight to the gallery when only one is connected.

Move a terminal between displays and the Starship prompt changes colour while you type. Neovim follows the window too, including the dashboard, file tree and status bar.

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

## Dynamic Per-Monitor Theming

![Two displays with independent Waybar and Neovim colours](screenshots/per-monitor.png)

### How it works

1. Bash queries Hyprland for active outputs. Rofi shows a searchable gallery with wallpaper previews.
2. Hyprpaper applies the selected image. The picker saves its path under the output name and rebuilds `hyprpaper.conf` from all saved assignments, including disconnected outputs whose images still exist.
3. Wallust extracts colours. A shell script writes a separate CSS palette for each output.
4. Two Python scripts scan the saved palettes. One generates Waybar rules from a shared CSS template. The other generates a Starship theme for each output.
5. The picker reloads Waybar and Hyprland. Lua reads the palettes to set focused window border gradients and Neovim colours.

![Rofi wallpaper gallery](screenshots/wallpaper-picker.png)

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

### Implementation

| File | Role |
| --- | --- |
| [pick-wallpaper.sh](hypr/pick-wallpaper.sh) | Detect outputs, apply wallpapers and save assignments |
| [monitor-borders.lua](hypr/monitor-borders.lua) | Build gradient border rules from saved palettes |
| [update-colors.sh](waybar/update-colors.sh) | Run Wallust and write per-output CSS |
| [generate-monitors.py](waybar/generate-monitors.py) | Generate CSS imports and output selectors |
| [monitor-template.css](waybar/monitor-template.css) | Define module colours, workspace states and hover effects |
| [style.css](waybar/style.css) | Set the shared Waybar layout and import generated rules |
| [wallust.lua](nvim/lua/wallust.lua) | Match the terminal window to its output and theme Neovim |
| [generate-colors.py](starship/generate-colors.py) | Generate Starship configurations |
| [template.toml](starship/template.toml) | Define the prompt layout and colour placeholders |
| [wallust.zsh](zsh/wallust.zsh) | Listen for Hyprland events and refresh the prompt |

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

These are my personal dotfiles. Back up your configuration before merging files. Run the commands from the repository root in an existing Hyprland session.

### Requirements

- **Desktop** — Arch Linux, Hyprland with Lua configuration, Hyprpaper, Waybar, Wallust, Rofi and a Nerd Font
- **Scripts** — Bash, Python 3, jq and GNU core utilities
- **Editor and shell** — Neovim, Starship, Zsh, Oh My Zsh, zsh-autosuggestions and zsh-syntax-highlighting
- **Optional** — Hyprlock and the desktop integrations shown above

### 1. Prepare the desktop

Keep your existing Waybar module configuration. Review [hyprland.lua](hypr/hyprland.lua) for the picker binding, Hyprpaper startup and border rules. Adapt display positions, resolutions and scaling to your hardware. The colour scripts discover monitor names automatically.

Merge the [Wallust configuration](wallust/) into `~/.config/wallust/`. Check that its Waybar template writes `~/.config/waybar/colors.css` with the `wp-` prefix. Install the base Rofi theme under `~/.local/share/rofi/themes/` and copy `wallpaper.rasi` into `~/.config/rofi/`. Place images in `~/Pictures/wallpapers/`.

### 2. Install the picker and generators

```bash
mkdir -p ~/.config/{hypr,waybar,starship,zsh,nvim/lua}
install -m 755 hypr/pick-wallpaper.sh ~/.config/hypr/
install -m 755 waybar/update-colors.sh ~/.config/waybar/
cp hypr/monitor-borders.lua ~/.config/hypr/
cp waybar/generate-monitors.py waybar/monitor-template.css ~/.config/waybar/
cp starship/generate-colors.py starship/template.toml ~/.config/starship/
cp zsh/wallust.zsh ~/.config/zsh/
cp nvim/lua/wallust.lua ~/.config/nvim/lua/
```

### 3. Generate palettes before loading the stylesheet

Start Hyprpaper if it is not already running. Run the picker once for each connected output. After the first run, check that Hyprpaper is using the selected image.

```bash
~/.config/hypr/pick-wallpaper.sh
hyprctl hyprpaper listactive
```

The picker creates local files that are excluded from Git. Verify both CSS imports exist before installing the stylesheet.

```bash
test -s ~/.config/waybar/colors.css &&
  test -s ~/.config/waybar/monitor-colors.css &&
  cp waybar/style.css ~/.config/waybar/style.css
```

Start Waybar or reload the running bar with `pkill -SIGUSR2 -x waybar`. Use **Super + W** to assign a wallpaper when you connect a new display.

### 4. Enable Neovim and Zsh

Add this after your plugin and colour scheme setup in `~/.config/nvim/init.lua`.

```lua
require("wallust")
```

Use the provided [.zshrc](.zshrc) or replace your existing Starship initialisation with the following line. Load autosuggestions before it and syntax highlighting last.

```zsh
source "$HOME/.config/zsh/wallust.zsh"
```

Open a new terminal. Move it between monitors with a partially typed command to check that the prompt changes colour without losing your input. In Neovim, run `:WallustMonitor` to check the detected output.

### 5. Inspect or rebuild local themes

```bash
hyprctl monitors -j | jq -r '.[].name'
hyprctl configerrors
python ~/.config/waybar/generate-monitors.py
python ~/.config/starship/generate-colors.py
```

The generators read `~/.config/waybar/colors/*.css` and write `~/.config/waybar/monitor-colors.css` and `~/.cache/starship-wallust/*.toml`. Saved palettes can include disconnected outputs.

### Testing and limitations

I tested the picker with one and two displays, switched themes between `eDP-1` and `DP-1`, and checked wallpaper restoration after reconnecting the external display. The picker keeps saved assignments in `~/.config/hypr/wallpaper-state/`. Restoration after a full reboot and installation on other machines still need testing.

Some third-party configurations are omitted because redistribution permission has not been established.

## Planned Improvements

- Further Waybar customisations
- Improved colour contrast and readability
- Installation and backup script
- Additional application integrations

## Credits

- [Joséan Martinez](https://www.josean.com/) – inspiration and base configuration.
- [dev-environment-files](https://github.com/josean-dev/dev-environment-files) – original development environment.
- [Rofi Themes Collection](https://github.com/lr-tech/rofi-themes-collection) – modified Simple Tokyo Night theme (GPL-3.0).
- [SilentSDDM](https://github.com/uiriansan/SilentSDDM) – customised animated login screen (GPL-3.0-or-later).
