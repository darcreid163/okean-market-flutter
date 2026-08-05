# Океан.Маркет — подписанная iOS IPA для Diawi

Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

## Параметры приложения

- Bundle ID: `market.okean.okeanMarketApp`
- Версия Flutter: `0.5.2`
- Минимальная iOS: `13.0`
- Тип распространения: Apple Ad Hoc
- Workflow: `Signed iOS Ad Hoc IPA`

## Что требуется от Apple Developer

1. Активная подписка Apple Developer Program.
2. Зарегистрированный App ID: `market.okean.okeanMarketApp`.
3. Сертификат Apple Distribution с приватным ключом, экспортированный в `.p12`.
4. Зарегистрированные UDID всех тестовых iPhone.
5. Ad Hoc provisioning profile для указанного App ID, сертификата и тестовых устройств.

## GitHub Secrets

В репозитории откройте:

`Settings → Secrets and variables → Actions → New repository secret`

Создайте четыре секрета:

- `APPLE_CERTIFICATE_P12_BASE64` — Base64 содержимое `.p12`.
- `APPLE_CERTIFICATE_PASSWORD` — пароль, заданный при экспорте `.p12`.
- `APPLE_PROVISIONING_PROFILE_BASE64` — Base64 содержимое `.mobileprovision`.
- `APPLE_KEYCHAIN_PASSWORD` — отдельный длинный случайный пароль для временной связки ключей CI.

Не добавляйте `.p12`, `.mobileprovision`, пароли или Base64-строки в репозиторий, issue, pull request или обычные файлы.

## Получение Base64 на macOS

```bash
base64 -i OkeanDistribution.p12 | pbcopy
base64 -i OkeanMarket_AdHoc.mobileprovision | pbcopy
```

Каждую строку вставляйте в соответствующий GitHub Secret.

## Получение Base64 в Windows PowerShell

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("C:\path\OkeanDistribution.p12")) | Set-Clipboard
[Convert]::ToBase64String([IO.File]::ReadAllBytes("C:\path\OkeanMarket_AdHoc.mobileprovision")) | Set-Clipboard
```

## Запуск сборки

1. Откройте вкладку `Actions` репозитория.
2. Выберите `Signed iOS Ad Hoc IPA`.
3. Нажмите `Run workflow`.
4. После успешного завершения скачайте артефакт `okean-market-ios-v0.5.2-adhoc`.
5. Внутри будет `.ipa`, SHA-256 и отчёт `codesign`.

Workflow автоматически проверяет:

- соответствие provisioning profile Bundle ID приложения;
- наличие списка `ProvisionedDevices`, то есть профиль действительно подходит для Ad Hoc;
- сертификат и приватный ключ;
- Flutter analyze и тесты;
- подпись `.app` внутри IPA;
- наличие `embedded.mobileprovision`;
- SHA-256 итоговой IPA.

## Загрузка в Diawi

1. Загрузите файл `okean-market-ios-v0.5.2-adhoc.ipa`.
2. При необходимости задайте пароль страницы установки.
3. Отправьте ссылку тестировщику.
4. На iPhone ссылку нужно открыть в Safari.
5. UDID iPhone должен присутствовать в Ad Hoc provisioning profile.
6. При первом запуске iPhone должен иметь доступ к интернету для проверки сертификата Apple.

Если добавляется новый iPhone, его UDID нужно зарегистрировать в Apple Developer, затем заново создать или обновить Ad Hoc provisioning profile, заменить GitHub Secret `APPLE_PROVISIONING_PROFILE_BASE64` и повторить workflow.
