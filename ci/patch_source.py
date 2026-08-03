# Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
# Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

from pathlib import Path

ROOT = Path("workspace/okean_market_flutter_0.2.0")

patches = {
    ROOT / "lib/screens/checkout_screen.dart": [
        (
            "'Номер заказа: ${result.orderId}\nСтатус: ${result.status}',",
            "'Номер заказа: ${result.orderId}\\nСтатус: ${result.status}',",
        ),
    ],
    ROOT / "lib/screens/orders_screen.dart": [
        (
            "'${order.statusName}\n${order.shippingMethod}',",
            "'${order.statusName}\\n${order.shippingMethod}',",
        ),
    ],
}

for path, replacements in patches.items():
    text = path.read_text(encoding="utf-8")
    for old, new in replacements:
        if old not in text:
            raise SystemExit(f"Expected pattern not found in {path}: {old!r}")
        text = text.replace(old, new, 1)
    path.write_text(text, encoding="utf-8")
    print(f"Patched {path}")
