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
  bool loading = false;int _ticket=0;
  String? error;

  Future<void> loadOrders() async {
    final ticket=++_ticket; loading = true;
    error = null;
    notifyListeners();
    try {
 final result=await _repository.orders();
 if(ticket==_ticket)orders=result.items;
    } on Exception catch (exception) {
      if(ticket==_ticket)error = exception.toString();
    } finally {
      if(ticket==_ticket)loading = false;
      notifyListeners();
    }
  }

  void clearOrders() {
    _ticket++;loading=false;orders = const [];
    error = null;
    notifyListeners();
  }

  Future<OrderData> order(int id) => _repository.order(id);
}
