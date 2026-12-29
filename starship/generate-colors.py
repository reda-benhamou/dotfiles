from pathlib import Path
import re

# Directories
home = Path.home()

palette_dir = home / ".config/waybar/colors"
template_path = home / ".config/starship/template.toml"
output_dir = home / ".cache/starship-wallust"

output_dir.mkdir(parents=True, exist_ok=True)

# Monitor configuration
monitors = {
    "eDP-1": "edp",
    "DP-1": "dp",
}


# Blend two hexadecimal colors
def blend(first, second, amount):
    result = []

    for i in (1, 3, 5):
        a = int(first[i : i + 2], 16)
        b = int(second[i : i + 2], 16)

        value = round(a * (1 - amount) + b * amount)
        result.append(f"{value:02x}")

    return "#" + "".join(result)


# Read Starship template
template = template_path.read_text()

# Generate a theme for each monitor
for monitor, prefix in monitors.items():
    css_path = palette_dir / f"{monitor}.css"

    if not css_path.exists():
        print(f"Missing palette: {monitor}")
        continue

    css = css_path.read_text()

    colors = dict(
        re.findall(
            rf"{prefix}-(\w+)\s+(#[0-9a-fA-F]{{6}})",
            css,
        )
    )

    if not {"color7", "color5"} <= colors.keys():
        print(f"Invalid palette: {monitor}")
        continue

    # Balanced wallpaper colors
    accent = blend(colors["color7"], "#ffffff", 0.25)
    secondary = blend(colors["color5"], "#ffffff", 0.55)
    muted = blend("#9a9daf", colors["color7"], 0.12)

    # Replace placeholders
    config = template.replace("__ACCENT__", accent)
    config = config.replace("__SECONDARY__", secondary)
    config = config.replace("__MUTED__", muted)

    # Save generated configuration
    output = output_dir / f"{monitor}.toml"
    output.write_text(config)

    print(f"{monitor} theme generated")
    print(f"  Accent:    {accent}")
    print(f"  Secondary: {secondary}")
    print(f"  Muted:     {muted}")
