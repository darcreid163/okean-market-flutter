"""Read-only public storefront smoke test. Never log response bodies."""
import json
from urllib.parse import urlencode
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
    if "delivery/lookup?" in path:
        threshold = float(data.get("free_threshold") or 0)
        return f"city found={bool(data.get('found'))}, threshold={threshold}"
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
    return f"{len(items)} items"


if __name__ == "__main__":
    failed = False
    # Inspect the public schema only, without logging address data.
    def schema(value, depth=0):
        if depth > 3:
            return type(value).__name__
        if isinstance(value, dict):
            return {k: schema(v, depth+1) for k,v in list(value.items())[:35]
                    if k.isascii() and k.replace("_","").isalpha()}
        if isinstance(value, list) and value:
            return [schema(value[0], depth+1)]
        return type(value).__name__
    print("Delivery config schema", schema(get("okean-delivery/v1/config")))
    lookup = "okean-mobile/v1/delivery/lookup?" + urlencode({"city": "Тольятти", "subtotal": 2350})
    for route in (lookup, "okean-mobile/v1/home", "okean-mobile/v1/catalog/categories",
                  "okean-mobile/v1/catalog/products?per_page=2", "wc/store/v1/cart"):
        try:
            print(route, check(route))
        except (OSError, ValueError, TypeError, AttributeError) as error:
            failed = True
            print(route, type(error).__name__, getattr(error, "code", ""))
    raise SystemExit(int(failed))
