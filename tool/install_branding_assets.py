from __future__ import annotations

import shutil
from pathlib import Path

from PIL import Image

SRC_ICON = Path(
    r"C:\Users\hp\.cursor\projects\d-Android-Projects-MyProjects-travel-split\assets\travelsplit_icon_blue.jpg"
)
SRC_LOGO = Path(
    r"C:\Users\hp\.cursor\projects\d-Android-Projects-MyProjects-travel-split\assets\travelsplit_logo_blue.jpg"
)
ROOT = Path(__file__).resolve().parents[1]
BRAND = ROOT / "assets" / "branding"
RES = ROOT / "android" / "app" / "src" / "main" / "res"


def main() -> None:
    BRAND.mkdir(parents=True, exist_ok=True)

    icon = Image.open(SRC_ICON).convert("RGBA")
    master = icon.resize((1024, 1024), Image.Resampling.LANCZOS)
    master.save(BRAND / "app_icon.png", "PNG")
    shutil.copy2(SRC_ICON, BRAND / "app_icon_source.jpg")

    logo = Image.open(SRC_LOGO).convert("RGBA")
    pixels = logo.load()
    assert pixels is not None
    width, height = logo.size
    for y in range(height):
        for x in range(width):
            r, g, b, _a = pixels[x, y]
            if r > 245 and g > 245 and b > 245:
                pixels[x, y] = (r, g, b, 0)
    logo.save(BRAND / "logo.png", "PNG")
    shutil.copy2(SRC_LOGO, BRAND / "logo_source.jpg")

    for folder, size in {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }.items():
        out_dir = RES / folder
        out_dir.mkdir(parents=True, exist_ok=True)
        master.resize((size, size), Image.Resampling.LANCZOS).save(
            out_dir / "ic_launcher.png",
            "PNG",
        )

    for folder, size in {
        "mipmap-mdpi": 108,
        "mipmap-hdpi": 162,
        "mipmap-xhdpi": 216,
        "mipmap-xxhdpi": 324,
        "mipmap-xxxhdpi": 432,
    }.items():
        canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        inner = int(size * 0.72)
        fg = master.resize((inner, inner), Image.Resampling.LANCZOS)
        offset = ((size - inner) // 2, (size - inner) // 2)
        canvas.paste(fg, offset, fg)
        (RES / folder).mkdir(parents=True, exist_ok=True)
        canvas.save(RES / folder / "ic_launcher_foreground.png", "PNG")

    print(f"Wrote {BRAND / 'app_icon.png'}")
    print(f"Wrote {BRAND / 'logo.png'}")
    print("Updated Android mipmaps + adaptive foregrounds")


if __name__ == "__main__":
    main()
