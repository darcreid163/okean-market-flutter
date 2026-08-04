ОКЕАН.МАРКЕТ — СЕРВЕРНЫЙ КОМПЛЕКТ МОБИЛЬНОГО ПРИЛОЖЕНИЯ
Mobile API 1.4.0 + App Console 1.0.0

Author: Андриянов Николай Геннадьевич
Author Role: Сис-Админ Океан
Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

Состав релиза:
- okean-mobile-api-v1.4.0.zip
- okean-app-console-v1.0.0.zip
- контрольные суммы SHA-256
- общий пакет okean-mobile-server-pack-v1.0.0.zip

Порядок установки:
1. Сделать резервную копию сайта и базы данных.
2. Установить и активировать App Console 1.0.0.
3. Обновить Mobile API до 1.4.0 поверх действующей версии.
4. Открыть Океан.Маркет → App Console и сохранить конфигурацию.
5. Проверить /wp-json/okean-mobile/v1/health, /bootstrap и /home.
6. После проверки отключить старый Mobile Control, если он установлен.

Проверки релиза:
- PHP lint всех PHP-файлов;
- проверка OpenAPI JSON;
- сверка 21 маршрута Flutter 0.5.0;
- PHP-тесты feature flags, истории отката и Cache-Control;
- проверка JavaScript App Console;
- проверка целостности всех ZIP.
