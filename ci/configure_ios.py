#!/usr/bin/env python3
"""Configure the Океан.Маркет Flutter project for an iOS test build.

Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.
"""
from __future__ import annotations

import argparse
import json
import plistlib
import re
from pathlib import Path

from PIL import Image, ImageOps

WHITE = (255, 255, 255, 255)


def load_logo(path: Path) -> Image.Image:
    with Image.open(path) as source:
        source.load()
        return source.convert("RGBA")


def contained(
    source: Image.Image,
    size: int,
    background: tuple[int, int, int, int] | None,
    padding: float,
) -> Image.Image:
    canvas = Image.new("RGBA", (size, size), background or (0, 0, 0, 0))
    inner = max(1, round(size * (1 - padding * 2)))
    logo = ImageOps.contain(source, (inner, inner), Image.Resampling.LANCZOS)
    canvas.alpha_composite(
        logo,
        ((size - logo.width) // 2, (size - logo.height) // 2),
    )
    return canvas


def configure_app_icons(project: Path, logo: Image.Image) -> None:
    icon_dir = project / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
    contents_path = icon_dir / "Contents.json"
    contents = json.loads(contents_path.read_text(encoding="utf-8"))
    for image in contents.get("images", []):
        filename = image.get("filename")
        size_text = image.get("size")
        scale_text = image.get("scale")
        if not filename or not size_text or not scale_text:
            continue
        points = float(str(size_text).split("x", 1)[0])
        scale = float(str(scale_text).rstrip("x"))
        pixels = max(1, round(points * scale))
        icon = contained(logo, pixels, WHITE, 0.06).convert("RGB")
        icon.save(icon_dir / filename, optimize=True)
        print(f"iOS AppIcon: {filename} ({pixels}x{pixels})")


def configure_launch_image(project: Path, logo: Image.Image) -> None:
    launch_dir = project / "ios" / "Runner" / "Assets.xcassets" / "LaunchImage.imageset"
    launch_dir.mkdir(parents=True, exist_ok=True)
    contents = {
        "images": [
            {"idiom": "universal", "filename": "LaunchImage.png", "scale": "1x"},
            {"idiom": "universal", "filename": "LaunchImage@2x.png", "scale": "2x"},
            {"idiom": "universal", "filename": "LaunchImage@3x.png", "scale": "3x"},
        ],
        "info": {"version": 1, "author": "xcode"},
    }
    (launch_dir / "Contents.json").write_text(
        json.dumps(contents, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    for scale, filename in (
        (1, "LaunchImage.png"),
        (2, "LaunchImage@2x.png"),
        (3, "LaunchImage@3x.png"),
    ):
        pixels = 260 * scale
        image = contained(logo, pixels, None, 0.02)
        image.save(launch_dir / filename, optimize=True)
        print(f"iOS LaunchImage: {filename} ({pixels}x{pixels})")


def configure_storyboard(project: Path) -> None:
    path = project / "ios" / "Runner" / "Base.lproj" / "LaunchScreen.storyboard"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(
        '''<?xml version="1.0" encoding="UTF-8"?>
<document type="com.apple.InterfaceBuilder3.CocoaTouch.Storyboard.XIB" version="3.0" toolsVersion="23094" targetRuntime="iOS.CocoaTouch" propertyAccessControl="none" useAutolayout="YES" launchScreen="YES" colorMatched="YES" initialViewController="01J-lp-oVM">
    <device id="retina6_12" orientation="portrait" appearance="light"/>
    <dependencies>
        <deployment identifier="iOS"/>
        <plugIn identifier="com.apple.InterfaceBuilder.IBCocoaTouchPlugin" version="23084"/>
        <capability name="Safe area layout guides" minToolsVersion="9.0"/>
        <capability name="documents saved in the Xcode 8 format" minToolsVersion="8.0"/>
    </dependencies>
    <scenes>
        <scene sceneID="EHf-IW-A2E">
            <objects>
                <viewController id="01J-lp-oVM" sceneMemberID="viewController">
                    <view key="view" contentMode="scaleToFill" id="Ze5-6b-2t3">
                        <rect key="frame" x="0.0" y="0.0" width="393" height="852"/>
                        <autoresizingMask key="autoresizingMask" widthSizable="YES" heightSizable="YES"/>
                        <subviews>
                            <imageView clipsSubviews="YES" userInteractionEnabled="NO" contentMode="scaleAspectFit" image="LaunchImage" translatesAutoresizingMaskIntoConstraints="NO" id="YRO-k0-Ey4">
                                <rect key="frame" x="66.5" y="296" width="260" height="260"/>
                                <constraints>
                                    <constraint firstAttribute="width" constant="260" id="logo-width"/>
                                    <constraint firstAttribute="height" constant="260" id="logo-height"/>
                                </constraints>
                            </imageView>
                        </subviews>
                        <viewLayoutGuide key="safeArea" id="Bcu-3y-fUS"/>
                        <color key="backgroundColor" red="0.9333333333" green="0.9607843137" blue="1" alpha="1" colorSpace="custom" customColorSpace="sRGB"/>
                        <constraints>
                            <constraint firstItem="YRO-k0-Ey4" firstAttribute="centerX" secondItem="Ze5-6b-2t3" secondAttribute="centerX" id="logo-center-x"/>
                            <constraint firstItem="YRO-k0-Ey4" firstAttribute="centerY" secondItem="Ze5-6b-2t3" secondAttribute="centerY" id="logo-center-y"/>
                        </constraints>
                    </view>
                </viewController>
                <placeholder placeholderIdentifier="IBFirstResponder" id="iYj-Kq-Ea1" userLabel="First Responder" sceneMemberID="firstResponder"/>
            </objects>
            <point key="canvasLocation" x="53" y="375"/>
        </scene>
    </scenes>
    <resources>
        <image name="LaunchImage" width="260" height="260"/>
    </resources>
</document>
''',
        encoding="utf-8",
    )


def configure_plist(project: Path) -> None:
    path = project / "ios" / "Runner" / "Info.plist"
    with path.open("rb") as handle:
        data = plistlib.load(handle)
    data["CFBundleDisplayName"] = "Океан.Маркет"
    data["CFBundleName"] = "Океан.Маркет"
    data["ITSAppUsesNonExemptEncryption"] = False
    data["UIViewControllerBasedStatusBarAppearance"] = True
    with path.open("wb") as handle:
        plistlib.dump(data, handle, sort_keys=False)


def configure_project(project: Path) -> None:
    path = project / "ios" / "Runner.xcodeproj" / "project.pbxproj"
    text = path.read_text(encoding="utf-8")
    text = re.sub(
        r"IPHONEOS_DEPLOYMENT_TARGET = [^;]+;",
        "IPHONEOS_DEPLOYMENT_TARGET = 13.0;",
        text,
    )
    path.write_text(text, encoding="utf-8")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project", type=Path, required=True)
    parser.add_argument("--source", type=Path, required=True)
    args = parser.parse_args()

    logo = load_logo(args.source)
    configure_app_icons(args.project, logo)
    configure_launch_image(args.project, logo)
    configure_storyboard(args.project)
    configure_plist(args.project)
    configure_project(args.project)
    print("Configured iOS test project for Океан.Маркет")


if __name__ == "__main__":
    main()
