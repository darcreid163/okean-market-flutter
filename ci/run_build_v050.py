#!/usr/bin/env python3
"""Rebuild Океан.Маркет Flutter 0.5.0 from verified clean chunks.

Author: Андриянов Николай Геннадьевич
Author Role: Сис-Админ Океан
Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.
"""

from __future__ import annotations

import importlib.util
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MODULE_PATH = ROOT / "ci" / "build_v050.py"

spec = importlib.util.spec_from_file_location("okean_build_v050", MODULE_PATH)
if spec is None or spec.loader is None:
    raise SystemExit("Не удалось загрузить ci/build_v050.py")

module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

# Exact clean byte sequence of /mnt/data/v050-overlay.zip.
# Each chunk is checked independently, then the reconstructed ZIP is checked
# against V050_ZIP_SHA and opened with ZipFile.testzip().
module.V050_PARTS = {
    "source/v050-clean/part-00.b64": "483d425eae5832b3e25f086b2bc60e498900d0db78190c53364fd68ae379cc9a",
    "source/v050-clean/part-01.b64": "010ba60be7edf93c54186dd9e2c04ab4f91ae0805e94e3fd6bd5565e90eb2cd5",
    "source/v050-overlay/part-02.b64": "6d4812e5fdd18f55617e77480570b573ba0b8476be65afe304763cbbee2fae50",
    "source/v050-overlay/part-03.b64": "c73296273015a1a85e8990c5d29a627197aae3a51adcef42ce8ac7e43f5aadc6",
    "source/v050-overlay/part-04.b64": "6fe73683d290acfc79ac5f209984a4f411d236e8903592561cdef6b98b600b0e",
    "source/v050-clean/part-06.b64": "daa2135b10bc3bc71a2977943ca73fd226f88539d0575787d9aa16649e15818d",
    "source/v050-overlay/part-07-small.b64": "985f04a46f697fd9301110fd47d8b0638d07169b717229194c8c5b8caf962029",
    "source/v050-overlay/part-08-small.b64": "bf485e8ac837ca0894e08a7acf62285ab9edbec1b39624ecdf6c3b4be7504495",
    "source/v050-overlay/part-09-small.b64": "4192eb742adc5b5e5cbbc568083eca433c5c1a84e9eb56229acd9b31719ff2bf",
    "source/v050-overlay/part-10-small.b64": "4550ae2f1dc84ae2d32933fd085ed70479264070fff2c6a37d52186d77d2f9b6",
    "source/v050-clean/part-11a.b64": "0be9eddeff61c14c88e4060ce794bba0605779a83db0ea41a4da8799cf04a833",
    "source/v050-clean/part-11b.b64": "cfd03a1fa3fabcb3e00135dd5a730f57d7cf69b8e2dced7db85e837f8f77e673",
    "source/v050-overlay/part-12-small.b64": "0c158600095b6f16732786f9cc9a16eed5f19cd514b88ffce334ebed3da3f020",
    "source/v050-overlay/part-13-small.b64": "ab1836097be503669e6c521834768f5ca30cf1e0594fa08b708c8e44b42e29cd",
    "source/v050-clean/part-14a.b64": "530ac8ec2f988a6cd05377f7e4c4fac4e004c7964b5c2bf9174a87c81b499945",
    "source/v050-clean/part-14b.b64": "5992f05ed8fab4619b95397ae972d63fde42ad0c62599db9ba433589673ac3f0",
    "source/v050-clean/part-15a.b64": "206b001b11f726f1067f26fcaaaa01486e1b63a01eb0dfe69521c2aafe7e976e",
    "source/v050-clean/part-15b.b64": "2187fee165baab1a1445526a2edb866f568f6ea31040e352a5e8aa6b06254041",
    "source/v050-clean/part-16a.b64": "a4a8fcf06ea1349d78166be9b256c8c21c9f48ba153f18a97651caa16876fefc",
    "source/v050-clean/part-16b.b64": "66b7abfdce2941eb0c914af0fb0e3840cf32ca74ed59803193ed164bcaf3166b",
    "source/v050-overlay/part-17-small.b64": "1434371b89767a81ed98f42fbd94ae4c42e9cfaa86b49412796f1f8d6fb8dc81",
    "source/v050-overlay/part-18-small.b64": "f45812c535e1b602e9c00b8794b2c0023c68c5ebdc581f749757af57cdfb3621",
}

module.main()
