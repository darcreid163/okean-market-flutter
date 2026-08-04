#!/usr/bin/env python3
"""Rebuild and upgrade Океан.Маркет Flutter to 0.5.1.

Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.
"""

from __future__ import annotations

import base64
import hashlib
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
WORKSPACE = ROOT / "workspace"

PARTS = {
    "source/v051-overlay/part-000.b64": "109355b1f56e89ced1e1a3b9e0fbb0968d56a971ff40d013fbab2a44c48e9fe9",
    "source/v051-overlay/part-001.b64": "c2254b7249f33592603f4476583f9bd32410a73f27d002dc4279cac9375637ba",
    "source/v051-overlay/part-002.b64": "da5d42e061a384a953641a03979f0ba5d62cd68a570342117922cbb00a536da4",
    "source/v051-overlay/part-003.b64": "a2fbcba17c89a3460ac3e613bc081b0aa3b15d214d71b6788c716c26e8af5246",
    "source/v051-overlay/part-004.b64": "8791d6dec5829c152bcd6dafd65bb7a3128622d81661567596a4f657eebc6c81",
    "source/v051-overlay/part-005.b64": "6d66cbd71c138dc61e138a3184be2ecde70715b688933ced27654753e452cd33",
    "source/v051-overlay/part-006.b64": "6b92a4eef07e50fbf70f8232d1b72aed6724089b7d2997f0bf5e14ed25515efc",
    "source/v051-overlay/part-007.b64": "70a015c79470864f467355c599689e2eb3831e807fe734e45383708290c589f5",
    "source/v051-overlay/part-008.b64": "9380ade8ca90b781965cb14eb49a201b3c2829f2e414491520c6de165855fef1",
    "source/v051-overlay/part-009.b64": "7e298e38e2dbba861bdc08df5e536acd87d051c9664168efbd9d355ff80a7c77",
    "source/v051-overlay/part-010.b64": "8af62a70e70b78c481da022e7d4e1ff1d396618e7d08cf22d80b20bd85085c67",
}
ZIP_SHA256 = "4cacf55781859aed1e7a4df534588cdb1b5e1d1e5ee5be440812e0c8d984c139"


def digest(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def main() -> None:
    subprocess.run([sys.executable, str(ROOT / "ci" / "run_build_v050.py")], cwd=ROOT, check=True)

    encoded_parts: list[bytes] = []
    for relative, expected in PARTS.items():
        path = ROOT / relative
        data = b"".join(path.read_bytes().split())
        actual = digest(data)
        if actual != expected:
            raise SystemExit(f"SHA-256 mismatch: {relative}: expected {expected}, got {actual}")
        encoded_parts.append(data)
        print(f"OK {relative}")

    archive_bytes = base64.b64decode(b"".join(encoded_parts), validate=True)
    actual_zip = digest(archive_bytes)
    if actual_zip != ZIP_SHA256:
        raise SystemExit(f"Overlay ZIP mismatch: expected {ZIP_SHA256}, got {actual_zip}")

    archive_path = WORKSPACE / "v051-overlay.zip"
    archive_path.write_bytes(archive_bytes)
    with zipfile.ZipFile(archive_path) as archive:
        bad_member = archive.testzip()
        if bad_member:
            raise SystemExit(f"Corrupted ZIP member: {bad_member}")
        archive.extractall(ROOT)

    old_project = WORKSPACE / "okean_market_flutter_0.5.0"
    new_project = WORKSPACE / "okean_market_flutter_0.5.1"
    if new_project.exists():
        shutil.rmtree(new_project)
    shutil.copytree(ROOT / "ci" / "v051_overlay", old_project, dirs_exist_ok=True)
    old_project.rename(new_project)

    subprocess.run([sys.executable, str(ROOT / "ci" / "patch_v051.py")], cwd=ROOT, check=True)
    print(f"Project ready: {new_project}")


if __name__ == "__main__":
    main()
