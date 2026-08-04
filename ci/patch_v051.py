#!/usr/bin/env python3
"""Apply final analyzer-safe fixes to Океан.Маркет Flutter 0.5.1.

Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.
"""

from __future__ import annotations

import re
from pathlib import Path


def replace_once(path: Path, old: str, new: str) -> None:
    content = path.read_text(encoding="utf-8")
    if old not in content:
        raise SystemExit(f"Expected fragment not found: {path}")
    path.write_text(content.replace(old, new, 1), encoding="utf-8")
    print(f"Patched {path}")


def main() -> None:
    root = Path(__file__).resolve().parents[1]
    project = root / "workspace" / "okean_market_flutter_0.5.1"

    replace_once(
        project / "lib" / "models" / "home_content.dart",
        ".clamp(3, 20) as int",
        ".clamp(3, 20)",
    )

    home = project / "lib" / "screens" / "home_screen.dart"
    content = home.read_text(encoding="utf-8")
    updated, count = re.subn(
        r"\nclass _WidePromo extends StatelessWidget \{.*?\n\}\n\n(?=class _ServiceBlock)",
        "\n",
        content,
        count=1,
        flags=re.DOTALL,
    )
    if count != 1:
        raise SystemExit(f"Legacy _WidePromo block not found: {home}")
    home.write_text(updated, encoding="utf-8")
    print(f"Removed legacy _WidePromo from {home}")


if __name__ == "__main__":
    main()
