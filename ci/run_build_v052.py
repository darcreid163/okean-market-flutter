#!/usr/bin/env python3
"""Rebuild and upgrade Океан.Маркет Flutter to 0.5.2.

Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.
"""
from __future__ import annotations

import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
WORKSPACE = ROOT / "workspace"


def main() -> None:
    subprocess.run(
        [sys.executable, str(ROOT / "ci" / "run_build_v051.py")],
        cwd=ROOT,
        check=True,
    )

    old_project = WORKSPACE / "okean_market_flutter_0.5.1"
    new_project = WORKSPACE / "okean_market_flutter_0.5.2"
    if new_project.exists():
        shutil.rmtree(new_project)
    old_project.rename(new_project)

    subprocess.run(
        [
            sys.executable,
            str(ROOT / "ci" / "apply_v052.py"),
            "--project",
            str(new_project),
        ],
        cwd=ROOT,
        check=True,
    )
    print(f"Project ready: {new_project}")


if __name__ == "__main__":
    main()
