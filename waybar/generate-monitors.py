from pathlib import Path
import re
import tempfile

# Directories
waybar_dir = Path.home() / ".config/waybar"
palette_dir = waybar_dir / "colors"
template_path = waybar_dir / "monitor-template.css"
output_path = waybar_dir / "monitor-colors.css"

# Read CSS template
template = template_path.read_text()

if "__MONITOR__" not in template or "__PREFIX__" not in template:
    raise SystemExit("Invalid monitor template")

imports = []
styles = []

# Discover monitor palettes
for palette in sorted(palette_dir.glob("*.css")):
    monitor = palette.stem

    if not re.fullmatch(r"[a-zA-Z0-9_-]+", monitor):
        continue

    css = palette.read_text()

    # Extract the existing CSS prefix
    match = re.search(
        r"@define-color\s+(\w+)-color7\s+#[0-9a-fA-F]{6};",
        css,
    )

    if not match:
        raise SystemExit(f"Invalid palette: {monitor}")

    prefix = match.group(1)

    # Verify background colour
    if not re.search(
        rf"@define-color\s+{prefix}-bg\s+#[0-9a-fA-F]{{6}};",
        css,
    ):
        raise SystemExit(f"Missing background: {monitor}")

    # Generate CSS imports
    imports.append(f'@import "colors/{palette.name}";')

    # Generate monitor styling
    style = template.replace("__MONITOR__", monitor)
    style = style.replace("__PREFIX__", prefix)

    styles.append(f"/* {monitor} */\n{style}")

    print(f"Generated styling for {monitor} ({prefix})")

if not styles:
    raise SystemExit("No valid monitor palettes found")

# Combine imports and styling
content = "/* Automatically generated — do not edit */\n\n"
content += "\n".join(imports)
content += "\n\n"
content += "\n\n".join(styles)

# Replace the output file atomically
with tempfile.NamedTemporaryFile(
    mode="w",
    dir=waybar_dir,
    delete=False,
) as tmp:
    tmp.write(content)
    temporary_path = Path(tmp.name)

temporary_path.replace(output_path)

print("Waybar monitor configuration generated successfully")
