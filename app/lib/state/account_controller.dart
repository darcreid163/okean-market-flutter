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
  int _ticket = 0;
  int _page = 0;
  bool hasMore = false;
  String? error;

  Future<void> loadOrders() => _load(1);

  Future<void> more() async {
    if (!loading && hasMore) await _load(_page + 1);
  }

  Future<void> _load(int page) async {
    final ticket = ++_ticket;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repository.orders(page: page);
      if (ticket != _ticket) return;
      final seen = page == 1 ? <int>{} : orders.map((o) => o.id).toSet();
      final fresh = result.items.where((o) => seen.add(o.id)).toList();
      orders = page == 1 ? fresh : [...orders, ...fresh];
      _page = page;
      hasMore = fresh.isNotEmpty && page < result.pagination.totalPages;
    } on Exception catch (exception) {
      if (ticket == _ticket) error = exception.toString();
    } finally {
      if (ticket == _ticket) loading = false;
      notifyListeners();
    }
  }

  void clearOrders() {
    _ticket++;
    hasMore = false;
    loading = false;
    orders = const [];
    error = null;
    notifyListeners();
  }

  Future<OrderData> order(int id) => _repository.order(id);
}
