$ErrorActionPreference = "Stop"

Write-Host "Океан.Маркет Flutter 0.2.0" -ForegroundColor Cyan
Write-Host "Author: Андриянов Николай Геннадьевич. Сис-Админ Океан."

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    throw "Flutter не найден в PATH. Установите Flutter Stable и перезапустите PowerShell."
}

flutter create . --project-name okean_market_app --org market.okean --platforms=android,ios
flutter pub get
flutter analyze
flutter test

Write-Host "Проект подготовлен. Запуск: flutter run" -ForegroundColor Green
