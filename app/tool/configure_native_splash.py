#!/usr/bin/env python3
"""Configure native Android splash screen for Океан.Маркет.

Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.
"""
from __future__ import annotations

import argparse
import shutil
from pathlib import Path

BACKGROUND = "#7C3AED"
STATUS = "#6D28D9"


def write(path: Path, content: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")


def configure(project: Path) -> None:
    android = project / "android" / "app" / "src" / "main"
    source_logo = project / "assets" / "images" / "okean_splash_logo.png"
    target_logo = android / "res" / "drawable-nodpi" / "okean_splash_logo.png"
    target_logo.parent.mkdir(parents=True, exist_ok=True)
    if not source_logo.exists():
        raise SystemExit(f"Logo not found: {source_logo}")
    shutil.copy2(source_logo, target_logo)

    write(
        android / "res" / "drawable" / "launch_background.xml",
        f'''<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:drawable="{BACKGROUND}" />
    <item>
        <bitmap
            android:gravity="center"
            android:src="@drawable/okean_splash_logo" />
    </item>
</layer-list>
''',
    )

    write(
        android / "res" / "values" / "colors.xml",
        f'''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="okean_splash_background">{BACKGROUND}</color>
    <color name="okean_splash_status">{STATUS}</color>
</resources>
''',
    )

    write(
        android / "res" / "values" / "styles.xml",
        '''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="LaunchTheme" parent="@android:style/Theme.Light.NoTitleBar">
        <item name="android:forceDarkAllowed">false</item>
        <item name="android:windowFullscreen">true</item>
        <item name="android:windowBackground">@drawable/launch_background</item>
    </style>
    <style name="NormalTheme" parent="@android:style/Theme.Light.NoTitleBar">
        <item name="android:windowLightStatusBar">true</item>
        <item name="android:statusBarColor">@color/okean_splash_status</item>
        <item name="android:navigationBarColor">@android:color/white</item>
        <item name="android:windowBackground">?android:colorBackground</item>
    </style>
</resources>
''',
    )

    write(
        android / "res" / "values-v31" / "styles.xml",
        '''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="LaunchTheme" parent="@android:style/Theme.Light.NoTitleBar">
        <item name="android:windowSplashScreenBackground">@color/okean_splash_background</item>
        <item name="android:windowSplashScreenAnimatedIcon">@drawable/okean_splash_logo</item>
        <item name="android:windowSplashScreenIconBackgroundColor">@android:color/transparent</item>
        <item name="android:windowSplashScreenAnimationDuration">500</item>
    </style>
    <style name="NormalTheme" parent="@android:style/Theme.Light.NoTitleBar">
        <item name="android:windowLightStatusBar">true</item>
        <item name="android:statusBarColor">@color/okean_splash_status</item>
        <item name="android:navigationBarColor">@android:color/white</item>
        <item name="android:windowBackground">?android:colorBackground</item>
    </style>
</resources>
''',
    )
    print("Configured native Android splash screen")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project", type=Path, required=True)
    args = parser.parse_args()
    configure(args.project)


if __name__ == "__main__":
    main()
