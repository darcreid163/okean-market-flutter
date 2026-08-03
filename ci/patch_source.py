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
        ("import '../models/cart.dart';\n", ""),
    ],
    ROOT / "lib/screens/orders_screen.dart": [
        (
            "'${order.statusName}\n${order.shippingMethod}',",
            "'${order.statusName}\\n${order.shippingMethod}',",
        ),
        ("separatorBuilder: (_, __) =>", "separatorBuilder: (_, _) =>"),
    ],
    ROOT / "lib/core/app_services.dart": [
        (
            "    account.orders = const [];\n    account.notifyListeners();",
            "    account.clearOrders();",
        ),
    ],
    ROOT / "lib/state/account_controller.dart": [
        (
            "\n  Future<OrderData> order(int id) => _repository.order(id);",
            "\n  void clearOrders() {\n"
            "    orders = const [];\n"
            "    error = null;\n"
            "    notifyListeners();\n"
            "  }\n\n"
            "  Future<OrderData> order(int id) => _repository.order(id);",
        ),
    ],
    ROOT / "lib/core/utils/money.dart": [
        (
            "    if (remaining > 1 && remaining % 3 == 1) buffer.write(' ');",
            "    if (remaining > 1 && remaining % 3 == 1) {\n"
            "      buffer.write(' ');\n"
            "    }",
        ),
        (
            "  for (var i = 0; i < minorUnit; i++) divisor *= 10;",
            "  for (var i = 0; i < minorUnit; i++) {\n"
            "    divisor *= 10;\n"
            "  }",
        ),
    ],
    ROOT / "lib/screens/cart_screen.dart": [
        ("separatorBuilder: (_, __) =>", "separatorBuilder: (_, _) =>"),
    ],
    ROOT / "lib/screens/contacts_screen.dart": [
        (
            "          if (snapshot.hasError) return Center(child: Text('${snapshot.error}'));",
            "          if (snapshot.hasError) {\n"
            "            return Center(child: Text('${snapshot.error}'));\n"
            "          }",
        ),
        ("separatorBuilder: (_, __) =>", "separatorBuilder: (_, _) =>"),
    ],
    ROOT / "lib/widgets/product_card.dart": [
        ("errorWidget: (_, __, ___) =>", "errorWidget: (_, _, _) =>"),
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
