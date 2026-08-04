#!/usr/bin/env python3
"""Rebuild the Океан.Маркет Flutter 0.5.0 source tree in GitHub Actions.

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

BASE_PARTS = {
    "source/parts/part-00.b64": "fec6f8e9044c51104cf4b424d0fcdb7c1bf850e57e2718cecec401e84dd67a5a",
    "source/parts/part-01.b64": "29b05f794d3b561294a90eed72c95e034da7fcdff1dde4b06a159d75605ef81a",
    "source/parts/part-02.b64": "cff48964d0373db61993f6522290e73cfbe2e7d26afde6dd234c52e921a88df9",
    "source/parts/part-03.b64": "a8e0c2db33e21bc573f7d42429d702c2ebf8c89a485a79adea3ea54428f7fbf0",
    "source/parts/part-04.b64": "4e3738f2740946807abc27926dd0f928dcb774fd85e0362fb6dde32118464e11",
    "source/parts/part-05a.b64": "ff3476ef10d1680f896f534779985c8b6d7409c8e43a1fb409b9f2ef47452b33",
    "source/parts/part-05b.b64": "a02be26612019dde1a8b3547a652a82b6ff53ed04c8dde679ab149b0b9bce9eb",
    "source/parts/part-06.b64": "57bf1212bf16923bd6ac612c9b2dde25bd66e3b830b238435620869e1d380e71",
    "source/parts/part-07.b64": "7a656494d5bf5c0ad941fa747b98c3d0356ea296da7be599dd1d5c9e06920d2d",
}
BASE_ZIP_SHA = "43d14adb33987de3209063b0e4f4894afcc043ef7bc47f16f6cc7d7689252e74"

V041_PARTS = {
    "source/v041-overlay/part-00.b64": "4adcc99fce16f871c4083ce13505b491b5144f0273563c8699b72cdf15bb4358",
    "source/v041-overlay/part-01a.b64": "f67f7ff7450857292ae8d2a122a6a3536d7112dc8b21ddc38bc103ea2d8f9700",
    "source/v041-overlay/part-01b.b64": "058926c3a45060639b8f78b1b7daed8681faa4c20d12373b7dc9c67a2c84b410",
    "source/v041-overlay/part-02.b64": "9292555bdd6e0286dbabf320c48c02d0ab118253b34596a4eaea3225e6a785d1",
    "source/v041-overlay/part-03.b64": "1fbc0dd87f4144a96079163219cd4b8fe7d49520558d3f99eefc04989e51bce6",
    "source/v041-overlay/part-04.b64": "016e59a76ebd55dc90e7014b3e69cb6e77b5cdc73a1644f38445cf3fa801c000",
}
V041_ZIP_SHA = "3a99679516100a006e72a4a6608e8289eb2cd0816634dab1707c52eb0e5ae2bf"

V050_PARTS = {
    "source/v050-overlay/part-00.b64": "483d425eae5832b3e25f086b2bc60e498900d0db78190c53364fd68ae379cc9a",
    "source/v050-overlay/part-01.b64": "010ba60be7edf93c54186dd9e2c04ab4f91ae0805e94e3fd6bd5565e90eb2cd5",
    "source/v050-overlay/part-02.b64": "6d4812e5fdd18f55617e77480570b573ba0b8476be65afe304763cbbee2fae50",
    "source/v050-overlay/part-03.b64": "c73296273015a1a85e8990c5d29a627197aae3a51adcef42ce8ac7e43f5aadc6",
    "source/v050-overlay/part-04.b64": "6fe73683d290acfc79ac5f209984a4f411d236e8903592561cdef6b98b600b0e",
    "source/v050-overlay/part-06-small.b64": "daa2135b10bc3bc71a2977943ca73fd226f88539d0575787d9aa16649e15818d",
    "source/v050-overlay/part-07-small.b64": "985f04a46f697fd9301110fd47d8b0638d07169b717229194c8c5b8caf962029",
    "source/v050-overlay/part-08-small.b64": "bf485e8ac837ca0894e08a7acf62285ab9edbec1b39624ecdf6c3b4be7504495",
    "source/v050-overlay/part-09-small.b64": "4192eb742adc5b5e5cbbc568083eca433c5c1a84e9eb56229acd9b31719ff2bf",
    "source/v050-overlay/part-10-small.b64": "4550ae2f1dc84ae2d32933fd085ed70479264070fff2c6a37d52186d77d2f9b6",
    "source/v050-overlay/part-11-small.b64": "63e8a733912bf023518685bc813c9a1866d27365f5feea9869cfea43fdfa3d84",
    "source/v050-overlay/part-12-small.b64": "0c158600095b6f16732786f9cc9a16eed5f19cd514b88ffce334ebed3da3f020",
    "source/v050-overlay/part-13-small.b64": "ab1836097be503669e6c521834768f5ca30cf1e0594fa08b708c8e44b42e29cd",
    "source/v050-overlay/part-14a-small.b64": "530ac8ec2f988a6cd05377f7e4c4fac4e004c7964b5c2bf9174a87c81b499945",
    "source/v050-overlay/part-14b-small.b64": "5992f05ed8fab4619b95397ae972d63fde42ad0c62599db9ba433589673ac3f0",
    "source/v050-overlay/part-15a-small.b64": "206b001b11f726f1067f26fcaaaa01486e1b63a01eb0dfe69521c2aafe7e976e",
    "source/v050-overlay/part-15b-small.b64": "2187fee165baab1a1445526a2edb866f568f6ea31040e352a5e8aa6b06254041",
    "source/v050-overlay/part-16-small.b64": "3d574720772b0290797a6c8c5e3296fa8069eb14d69205629a2199645e6c425f",
    "source/v050-overlay/part-17-small.b64": "1434371b89767a81ed98f42fbd94ae4c42e9cfaa86b49412796f1f8d6fb8dc81",
    "source/v050-overlay/part-18-small.b64": "f45812c535e1b602e9c00b8794b2c0023c68c5ebdc581f749757af57cdfb3621",
}
V050_ZIP_SHA = "8be73917e91e67ef23ae2eafb6586994e100f96fa35a387f19c2ebb7cecf4c3c"


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def verify_file(path: Path, expected: str) -> bytes:
    data = path.read_bytes()
    actual = sha256_bytes(data)
    if actual != expected:
        raise SystemExit(f"SHA-256 mismatch: {path}: expected {expected}, got {actual}")
    print(f"OK {path.relative_to(ROOT)}")
    return data


def rebuild_zip(parts: dict[str, str], expected_zip_sha: str, target: Path) -> None:
    encoded = b"".join(verify_file(ROOT / name, digest) for name, digest in parts.items())
    try:
        decoded = base64.b64decode(encoded, validate=True)
    except Exception as error:  # noqa: BLE001
        raise SystemExit(f"Base64 decode failed for {target}: {error}") from error
    actual = sha256_bytes(decoded)
    if actual != expected_zip_sha:
        raise SystemExit(f"ZIP SHA-256 mismatch: {target}: expected {expected_zip_sha}, got {actual}")
    target.write_bytes(decoded)
    with zipfile.ZipFile(target) as archive:
        bad = archive.testzip()
        if bad:
            raise SystemExit(f"Corrupted ZIP member: {bad}")
    print(f"OK {target.name}: {actual}")


def extract(zip_path: Path, destination: Path) -> None:
    with zipfile.ZipFile(zip_path) as archive:
        archive.extractall(destination)


def overlay(source: Path, destination: Path) -> None:
    if not source.is_dir():
        raise SystemExit(f"Overlay directory missing: {source}")
    shutil.copytree(source, destination, dirs_exist_ok=True)


def main() -> None:
    if WORKSPACE.exists():
        shutil.rmtree(WORKSPACE)
    WORKSPACE.mkdir(parents=True)

    base_zip = WORKSPACE / "base.zip"
    rebuild_zip(BASE_PARTS, BASE_ZIP_SHA, base_zip)
    extract(base_zip, WORKSPACE)
    subprocess.run([sys.executable, str(ROOT / "ci" / "patch_source.py")], cwd=ROOT, check=True)
    project_020 = WORKSPACE / "okean_market_flutter_0.2.0"
    overlay(ROOT / "ci" / "v030_overlay", project_020)
    project_030 = WORKSPACE / "okean_market_flutter_0.3.0"
    project_020.rename(project_030)

    v041_zip = WORKSPACE / "v041-overlay.zip"
    rebuild_zip(V041_PARTS, V041_ZIP_SHA, v041_zip)
    extract(v041_zip, ROOT)
    overlay(ROOT / "ci" / "v041_overlay", project_030)
    project_041 = WORKSPACE / "okean_market_flutter_0.4.1"
    project_030.rename(project_041)

    v050_zip = WORKSPACE / "v050-overlay.zip"
    rebuild_zip(V050_PARTS, V050_ZIP_SHA, v050_zip)
    extract(v050_zip, ROOT)
    overlay(ROOT / "ci" / "v050_overlay", project_041)
    project_050 = WORKSPACE / "okean_market_flutter_0.5.0"
    project_041.rename(project_050)

    signing_dir = project_050 / "tool" / "signing"
    signing_dir.mkdir(parents=True, exist_ok=True)
    key_encoded = (ROOT / "ci" / "signing" / "okean-test.jks.b64").read_bytes()
    (signing_dir / "okean-test.jks").write_bytes(base64.b64decode(key_encoded))
    print(f"Project ready: {project_050}")


if __name__ == "__main__":
    main()
