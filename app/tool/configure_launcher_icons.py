#!/usr/bin/env python3
"""Create enlarged Android launcher icons for Океан.Маркет.

Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.
"""
from __future__ import annotations

import argparse
from pathlib import Path

from PIL import Image, ImageOps

WHITE = (255, 255, 255, 255)


def alpha_crop(image: Image.Image) -> Image.Image:
    rgba = image.convert("RGBA")
    bbox = rgba.getbbox()
    return rgba.crop(bbox) if bbox else rgba


def make_icon(source: Image.Image, size: int) -> Image.Image:
    canvas = Image.new("RGBA", (size, size), WHITE)
    trimmed = alpha_crop(source)
    inner = max(1, round(size * 0.94))
    contained = ImageOps.contain(trimmed, (inner, inner), Image.Resampling.LANCZOS)
    x = (size - contained.width) // 2
    y = (size - contained.height) // 2
    canvas.alpha_composite(contained, (x, y))
    return canvas


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project", required=True, type=Path)
    args = parser.parse_args()

    source_path = args.project / "assets" / "images" / "okean_logo.png"
    source = Image.open(source_path).convert("RGBA")
    sizes = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    for folder, size in sizes.items():
        target = (
            args.project
            / "android"
            / "app"
            / "src"
            / "main"
            / "res"
            / folder
            / "ic_launcher.png"
        )
        target.parent.mkdir(parents=True, exist_ok=True)
        make_icon(source, size).save(target, optimize=True)
        print(f"Saved {target}")


if __name__ == "__main__":
    main()
