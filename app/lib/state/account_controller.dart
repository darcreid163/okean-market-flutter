// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter/foundation.dart';

import '../models/order.dart';
import '../repositories/account_repository.dart';

class AccountController extends ChangeNotifier {
  AccountController(this._repository);
  final AccountRepository _repository;

  List<OrderData> orders = const [];
  bool loading = false;
  String? error;

  Future<void> loadOrders() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      orders = (await _repository.orders()).items;
    } on Exception catch (exception) {
      error = exception.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void clearOrders() {
    orders = const [];
    error = null;
    notifyListeners();
  }

  Future<OrderData> order(int id) => _repository.order(id);
}
