"""Read-only public storefront smoke test. Never log response bodies."""
import json
from urllib.request import Request, urlopen

BASE = "https://okean.market/wp-json/"


def get(path):
    request = Request(BASE + path, headers={"Accept": "application/json"})
    with urlopen(request, timeout=15) as result:
        if result.status != 200 or result.url != BASE + path:
            raise ValueError("unexpected status or redirect")
        return json.load(result)


def check(path):
    data = get(path)
    if path.endswith("/home"):
        blocks = ("banners", "quick_actions", "sections")
        if not any(isinstance(data.get(key), list) and data[key] for key in blocks):
            raise ValueError("no home blocks")
        return "home blocks available"
    if path.endswith("/cart"):
        if not isinstance(data.get("items"), list) or "totals" not in data:
            raise ValueError("missing cart data")
        return "payment_methods present: " + str("payment_methods" in data)
    items = data.get("items", [])
    if not items or not all(item.get("id") and item.get("name") for item in items):
        raise ValueError("empty or invalid catalog")
    if "catalog/products" in path:
        print("Product fields", sorted(items[0]))
        detail = get("okean-mobile/v1/catalog/products/" + str(int(items[0]["id"])))
        print("Detail fields", sorted(detail))
    return f"{len(items)} items"


if __name__ == "__main__":
    failed = False
    try:
        index = get("okean-mobile/v1")
        print("Profile methods", index["routes"]["/okean-mobile/v1/account/me"]["methods"])
    except (OSError, KeyError, ValueError):
        print("Profile schema unavailable")
    for route in ("okean-mobile/v1/home", "okean-mobile/v1/catalog/categories",
                  "okean-mobile/v1/catalog/products?per_page=2", "wc/store/v1/cart"):
        try:
            print(route, check(route))
        except (OSError, ValueError, TypeError, AttributeError) as error:
            failed = True
            print(route, type(error).__name__, getattr(error, "code", ""))
    raise SystemExit(int(failed))
