#!/usr/bin/env python3
"""Configure Android branding, Internet permission and test release signing.

Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.
"""

from __future__ import annotations

import argparse
import re
import shutil
from pathlib import Path


def configure_manifest(project: Path) -> None:
    path = project / "android" / "app" / "src" / "main" / "AndroidManifest.xml"
    text = path.read_text(encoding="utf-8")
    if "android.permission.INTERNET" not in text:
        text = text.replace(
            '<manifest xmlns:android="http://schemas.android.com/apk/res/android">',
            '<manifest xmlns:android="http://schemas.android.com/apk/res/android">\n'
            '    <uses-permission android:name="android.permission.INTERNET" />',
            1,
        )
    text = re.sub(
        r'android:label="[^"]*"',
        'android:label="Океан.Маркет"',
        text,
        count=1,
    )
    path.write_text(text, encoding="utf-8")
    print(f"Configured {path}")


def configure_splash_compatibility(project: Path) -> None:
    """Remove the invalid framework-prefixed AndroidX splash attribute.

    Flutter switches from LaunchTheme to NormalTheme through AndroidManifest
    metadata, so postSplashScreenTheme is not required here.
    """

    path = project / "tool" / "configure_native_splash.py"
    if not path.exists():
        return

    text = path.read_text(encoding="utf-8")
    invalid_line = (
        '        <item name="android:postSplashScreenTheme">'
        '@style/NormalTheme</item>\n'
    )
    if invalid_line in text:
        text = text.replace(invalid_line, "", 1)
        path.write_text(text, encoding="utf-8")
        print(f"Patched splash compatibility in {path}")


def configure_signing(project: Path) -> None:
    signing_source = project / "tool" / "signing" / "okean-test.jks"
    signing_target = project / "android" / "app" / "okean-test.jks"
    if not signing_source.exists():
        raise SystemExit(f"Signing key missing: {signing_source}")
    shutil.copy2(signing_source, signing_target)

    key_properties = project / "android" / "key.properties"
    key_properties.write_text(
        "storePassword=okean-test-2026\n"
        "keyPassword=okean-test-2026\n"
        "keyAlias=okean_test\n"
        "storeFile=okean-test.jks\n",
        encoding="utf-8",
    )

    gradle = project / "android" / "app" / "build.gradle.kts"
    text = gradle.read_text(encoding="utf-8")
    imports = "import java.io.FileInputStream\nimport java.util.Properties\n\n"
    if "import java.util.Properties" not in text:
        text = imports + text

    properties_block = (
        "val keystoreProperties = Properties()\n"
        "val keystorePropertiesFile = rootProject.file(\"key.properties\")\n"
        "if (keystorePropertiesFile.exists()) {\n"
        "    keystoreProperties.load(FileInputStream(keystorePropertiesFile))\n"
        "}\n\n"
    )
    if "val keystoreProperties = Properties()" not in text:
        text = text.replace("plugins {", properties_block + "plugins {", 1)

    replacement = '''
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = file(keystoreProperties["storeFile"] as String)
            storePassword = keystoreProperties["storePassword"] as String
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
'''
    pattern = re.compile(
        r"\n\s*buildTypes\s*\{.*?\n\s*\}\s*\n\}",
        re.DOTALL,
    )
    match = pattern.search(text)
    if not match:
        raise SystemExit("Could not locate Android buildTypes block")
    text = text[: match.start()] + "\n" + replacement + "}\n" + text[match.end() :]
    gradle.write_text(text, encoding="utf-8")
    print(f"Configured {gradle}")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project", required=True, type=Path)
    args = parser.parse_args()
    configure_manifest(args.project)
    configure_splash_compatibility(args.project)
    configure_signing(args.project)


if __name__ == "__main__":
    main()
