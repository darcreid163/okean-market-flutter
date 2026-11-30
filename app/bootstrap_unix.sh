#!/usr/bin/env bash
set -euo pipefail

echo "Океан.Маркет Flutter 0.2.0"
echo "Author: Андриянов Николай Геннадьевич. Сис-Админ Океан."
command -v flutter >/dev/null || { echo "Flutter не найден в PATH"; exit 1; }
flutter create . --project-name okean_market_app --org market.okean --platforms=android,ios
flutter pub get
flutter analyze
flutter test
echo "Проект подготовлен. Запуск: flutter run"
