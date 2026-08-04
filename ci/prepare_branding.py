#!/usr/bin/env python3
"""Prepare Океан.Маркет logo asset and Android launcher icons.

Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.
"""

from __future__ import annotations

import argparse
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont, ImageOps

NAVY = (6, 23, 47, 255)
BLUE = (11, 108, 255, 255)
WHITE = (255, 255, 255, 255)


def fallback_logo(size: int = 1024) -> Image.Image:
    image = Image.new("RGBA", (size, size), NAVY)
    draw = ImageDraw.Draw(image)
    for y in range(size):
        ratio = y / max(size - 1, 1)
        color = tuple(
            round(NAVY[i] * (1 - ratio) + BLUE[i] * ratio) for i in range(3)
        ) + (255,)
        draw.line((0, y, size, y), fill=color)

    draw.arc(
        (size * 0.12, size * 0.34, size * 0.88, size * 0.94),
        185,
        350,
        fill=WHITE,
        width=max(8, size // 36),
    )
    draw.arc(
        (size * 0.20, size * 0.43, size * 0.80, size * 0.88),
        190,
        345,
        fill=WHITE,
        width=max(6, size // 52),
    )

    try:
        font = ImageFont.truetype(
            "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
            size // 4,
        )
    except OSError:
        font = ImageFont.load_default()
    text = "ОМ"
    box = draw.textbbox((0, 0), text, font=font)
    width = box[2] - box[0]
    height = box[3] - box[1]
    draw.text(
        ((size - width) / 2, size * 0.22 - height / 2),
        text,
        font=font,
        fill=WHITE,
    )
    return image


def load_logo(path: Path) -> Image.Image:
    try:
        with Image.open(path) as source:
            source.load()
            return source.convert("RGBA")
    except Exception as error:  # noqa: BLE001 - fallback is intentional in CI.
        print(f"Logo source unavailable ({error}); using branded fallback.")
        return fallback_logo()


def square_canvas(
    source: Image.Image,
    size: int,
    padding_ratio: float,
    background: tuple[int, int, int, int],
) -> Image.Image:
    canvas = Image.new("RGBA", (size, size), background)
    inner = max(1, round(size * (1 - 2 * padding_ratio)))
    contained = ImageOps.contain(source, (inner, inner), Image.Resampling.LANCZOS)
    x = (size - contained.width) // 2
    y = (size - contained.height) // 2
    if contained.mode == "RGBA":
        canvas.alpha_composite(contained, (x, y))
    else:
        canvas.paste(contained, (x, y))
    return canvas


def save_assets(project: Path, source: Image.Image) -> None:
    assets_dir = project / "assets" / "images"
    assets_dir.mkdir(parents=True, exist_ok=True)
    in_app = square_canvas(source, 1024, 0.04, WHITE)
    in_app.save(assets_dir / "okean_logo.png", optimize=True)
    print(f"Saved {assets_dir / 'okean_logo.png'}")


def save_android_icons(project: Path, source: Image.Image) -> None:
    sizes = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    for folder, size in sizes.items():
        target_dir = (
            project / "android" / "app" / "src" / "main" / "res" / folder
        )
        target_dir.mkdir(parents=True, exist_ok=True)
        # Белый фон ярлыка и фирменный логотип Океан.Маркет по центру.
        icon = square_canvas(source, size, 0.10, WHITE)
        icon.save(target_dir / "ic_launcher.png", optimize=True)
        print(f"Saved {target_dir / 'ic_launcher.png'}")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project", required=True, type=Path)
    parser.add_argument("--source", required=True, type=Path)
    parser.add_argument("--android-icons", action="store_true")
    args = parser.parse_args()

    logo = load_logo(args.source)
    save_assets(args.project, logo)
    if args.android_icons:
        save_android_icons(args.project, logo)


if __name__ == "__main__":
    main()
