from pathlib import Path

from PIL import Image, ImageChops, ImageOps

root = Path(__file__).resolve().parent.parent
source_path = root / "tool" / "custom_icon.png"
output_dir = root / "tool" / "custom_icon_output"
output_dir.mkdir(parents=True, exist_ok=True)

image = Image.open(source_path).convert("RGBA")

# تشخیص و حذف حاشیه تقریباً سفید اطراف تصویر
rgb = image.convert("RGB")
white = Image.new("RGB", rgb.size, (255, 255, 255))
difference = ImageChops.difference(rgb, white).convert("L")
mask = difference.point(
    lambda value: 255 if value > 18 else 0
)
bounds = mask.getbbox()

if bounds is not None:
    width, height = image.size
    margin = max(2, int(min(width, height) * 0.004))

    left = max(0, bounds[0] - margin)
    top = max(0, bounds[1] - margin)
    right = min(width, bounds[2] + margin)
    bottom = min(height, bounds[3] + margin)

    image = image.crop((left, top, right, bottom))

# قرار دادن تصویر در یک بوم کاملاً مربع
side = max(image.size)
square = Image.new("RGBA", (side, side), (0, 0, 0, 0))
square.paste(
    image,
    ((side - image.width) // 2, (side - image.height) // 2),
    image,
)

icon = ImageOps.contain(
    square,
    (1024, 1024),
    Image.Resampling.LANCZOS,
)

icon.save(output_dir / "app_icon.png")

sizes = {
    "mdpi": 48,
    "hdpi": 72,
    "xhdpi": 96,
    "xxhdpi": 144,
    "xxxhdpi": 192,
}

for density, size in sizes.items():
    resized = icon.resize(
        (size, size),
        Image.Resampling.LANCZOS,
    )
    resized.save(output_dir / f"ic_launcher_{density}.png")

print("Custom Android icons created successfully.")
