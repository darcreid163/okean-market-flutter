// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter/foundation.dart';

import '../models/home_content.dart';
import '../services/mobile_api_service.dart';

class HomeController extends ChangeNotifier {
  HomeController(this._api);

  final MobileApiService _api;

  HomeContent content = HomeContent.fallback();
  bool loading = false;
  String? error;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      content = await _api.home();
    } on Exception catch (exception) {
      content = HomeContent.fallback();
      error = exception.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
