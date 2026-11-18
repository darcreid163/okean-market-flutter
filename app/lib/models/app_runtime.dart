// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import '../core/config/app_config.dart';
import '../core/utils/json_read.dart';

class AppRuntimeConfig {
  const AppRuntimeConfig({
    this.latestVersion = '0.6.0',
    this.minimumVersion = '0.5.0',
    this.forceUpdate = false,
    this.maintenance = false,
    this.downloadUrl = '',
    this.message = '',
    this.features = const {},
    this.storeName = 'Океан.Маркет',
    this.currencySymbol = AppConfig.defaultCurrencySymbol,
    this.currencyDecimals = AppConfig.defaultCurrencyDecimals,
  });

  final String latestVersion;
  final String minimumVersion;
  final bool forceUpdate;
  final bool maintenance;
  final String downloadUrl;
  final String message;
  final Map<String, bool> features;
  final String storeName;
  final String currencySymbol;
  final int currencyDecimals;

  bool feature(String key, [bool fallback = true]) => features[key] ?? fallback;

  bool get requiresUpdate =>
      forceUpdate &&
      compareVersions(AppRuntime.currentVersion, minimumVersion) < 0;

  factory AppRuntimeConfig.fromJson(Map<String, dynamic> json) {
    final app = readMap(json['app']);
    final store = readMap(json['store']);
    final featureMap = readMap(json['features']);
    return AppRuntimeConfig(
      latestVersion: readString(app['latest_version'], '0.6.0'),
      minimumVersion: readString(app['minimum_version'], '0.5.0'),
      forceUpdate: readBool(app['force_update']),
      maintenance: readBool(app['maintenance']),
      downloadUrl: readString(app['download_url']),
      message: readString(app['message']),
      features: featureMap.map(
        (key, value) => MapEntry(key, readBool(value, true)),
      ),
      storeName: readString(store['name'], 'Океан.Маркет'),
      currencySymbol: readString(
        store['currency_symbol'],
        AppConfig.defaultCurrencySymbol,
      ),
      currencyDecimals: readInt(
        store['currency_decimals'],
        AppConfig.defaultCurrencyDecimals,
      ),
    );
  }
}

abstract final class AppRuntime {
  static const currentVersion = '0.6.0';
}

int compareVersions(String left, String right) {
  final a = left.split('.').map((item) => int.tryParse(item) ?? 0).toList();
  final b = right.split('.').map((item) => int.tryParse(item) ?? 0).toList();
  final length = a.length > b.length ? a.length : b.length;
  for (var i = 0; i < length; i++) {
    final av = i < a.length ? a[i] : 0;
    final bv = i < b.length ? b[i] : 0;
    if (av != bv) return av.compareTo(bv);
  }
  return 0;
}
