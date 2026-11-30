# Android: сборка Океан.Маркет 0.6.0

## Требования

- Windows 10/11 x64
- Android Studio (актуальная стабильная версия)
- Flutter SDK 3.50.0 (stable)
- Android SDK Platform и Build Tools, Android SDK Command-line Tools
- JDK 17 (Android Studio может использовать встроенный JBR)

## Открытие проекта

1. Клонируйте репозиторий:
   `git clone https://github.com/darcreid163/okean-market-flutter.git`
2. В Android Studio выберите **Open** и откройте каталог `app`.
3. Дождитесь синхронизации Gradle и индексации.
4. В терминале Android Studio выполните:
   `flutter doctor -v`
   `flutter pub get`
   `flutter analyze`
   `flutter test`

Если Android-папка отсутствует в checkout, сгенерируйте её из каталога `app`:
`flutter create --platforms=android --project-name okean_market_app --org market.okean .`

## Сборка APK

Из каталога `app`:

- Установочный debug APK: `flutter build apk --debug`
- Release-вариант для внутреннего тестирования: `flutter build apk --release`

Файлы:
- debug: `build/app/outputs/flutter-apk/app-debug.apk`
- release: `build/app/outputs/flutter-apk/app-release.apk`

Для установки через USB с включённой USB debugging:
`adb install -r build/app/outputs/flutter-apk/app-release.apk`

Либо скопируйте APK на телефон, откройте его и разрешите установку из этого источника.

## Подпись перед публичным распространением

CI создаёт release APK с временной/стандартной debug-подписью, предназначенный для проверки и установки тестировщиками. Это НЕ постоянный ключ издателя и не подходит для Google Play или гарантированного обновления поверх будущих релизов.

Перед публичным релизом владелец приложения должен создать и безопасно хранить собственный upload/release keystore, перенести пароли и файл ключа в GitHub Actions Secrets, подключить release signing в Gradle и проверить сертификат. Не коммитьте keystore или пароли в репозиторий.

## Что проверяет CI

- Flutter dependency resolution
- Dart formatting
- flutter analyze
- flutter test
- Android release APK build
- SHA-256 и проверку подписи APK

Сборка не заменяет ручную проверку на физических Android-устройствах, а также тестирование авторизации, корзины, оплаты и push-уведомлений на production API.
