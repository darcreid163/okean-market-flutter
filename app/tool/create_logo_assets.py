#!/usr/bin/env python3
"""Prepare the exact Океан.Маркет logo for Flutter and Android splash.

The source image is used without extracting, recolouring or redrawing it.
Transparent pixels are normalised to white RGB with zero alpha to avoid a
black rectangle on Android renderers that inspect RGB below transparency.

Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.
"""
from __future__ import annotations

import argparse
from pathlib import Path

from PIL import Image, ImageOps


def normalise_transparency(image: Image.Image) -> Image.Image:
    rgba = image.convert("RGBA")
    pixels = []
    for red, green, blue, alpha in rgba.getdata():
        if alpha == 0:
            pixels.append((255, 255, 255, 0))
        else:
            pixels.append((red, green, blue, alpha))
    rgba.putdata(pixels)
    return rgba


def contained(source: Image.Image, size: int, inner: int) -> Image.Image:
    logo = ImageOps.contain(source, (inner, inner), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (size, size), (255, 255, 255, 0))
    canvas.alpha_composite(
        logo,
        ((size - logo.width) // 2, (size - logo.height) // 2),
    )
    return canvas


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project", required=True, type=Path)
    args = parser.parse_args()

    assets = args.project / "assets" / "images"
    source_path = assets / "okean_logo.png"
    if not source_path.exists():
        raise SystemExit(f"Logo not found: {source_path}")

    source = normalise_transparency(Image.open(source_path))
    source.save(source_path, optimize=True)
    contained(source, 1024, 980).save(
        assets / "okean_logo_mark.png",
        optimize=True,
    )
    contained(source, 512, 488).save(
        assets / "okean_splash_logo.png",
        optimize=True,
    )
    print("Prepared exact Океан.Маркет logo without extraction")


if __name__ == "__main__":
    main()
