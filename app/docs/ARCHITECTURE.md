# Архитектура приложения Океан.Маркет

**Автор:** Андриянов Николай Геннадьевич. Сис-Админ Океан.

```text
UI → Controllers → Repositories → Services → WordPress/WooCommerce API
```

## API

- Mobile API: профиль, токен, каталог, заказы, избранное, доставка, менеджеры.
- Store API: корзина, адрес, ставки доставки и checkout.

## Хранение

- Bearer-токен и Cart-Token: `flutter_secure_storage`.
- гостевое избранное и лёгкие настройки: `shared_preferences`.
- пароли и платёжные данные не сохраняются.

## Безопасность

Mobile API 1.1.0 распознаёт Bearer-токен только для собственных маршрутов и клиентского WooCommerce Store API. Административный REST API WordPress этим токеном не открывается.
