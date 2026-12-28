from pathlib import Path

import cairosvg
from PIL import Image

root = Path(__file__).resolve().parent.parent
svg_path = root / "tool" / "icon.svg"
assets_dir = root / "tool" / "icon_output"
assets_dir.mkdir(parents=True, exist_ok=True)

png_path = assets_dir / "app_icon.png"
foreground_path = assets_dir / "adaptive_foreground.png"

cairosvg.svg2png(
    url=str(svg_path),
    write_to=str(png_path),
    output_width=1024,
    output_height=1024,
)

icon = Image.open(png_path).convert("RGBA")

# نسخه جدا برای قسمت جلویی آیکون تطبیقی اندروید
canvas = Image.new("RGBA", (432, 432), (0, 0, 0, 0))
scaled = icon.resize((360, 360), Image.Resampling.LANCZOS)
canvas.paste(scaled, (36, 36), scaled)
canvas.save(foreground_path)

# اندازه‌های رایج برای استفاده در تنظیمات آیکون
sizes = {
    "mdpi": 48,
    "hdpi": 72,
    "xhdpi": 96,
    "xxhdpi": 144,
    "xxxhdpi": 192,
}

for density, size in sizes.items():
    resized = icon.resize((size, size), Image.Resampling.LANCZOS)
    resized.save(assets_dir / f"ic_launcher_{density}.png")

print("Icon files created successfully.")
