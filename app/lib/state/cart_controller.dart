// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/cart.dart';
import '../models/user_profile.dart';
import '../repositories/cart_repository.dart';

/// Serializes all cart mutations.
///
/// Store API returns the full cart after every mutation. Two parallel updates
/// (for example a fast double tap on "+") can complete out of order and the
/// older response would overwrite the newer cart. A single queue guarantees
/// that the local cart always reflects the last completed server state.
class CartController extends ChangeNotifier {
  CartController(this._repository);
  final CartRepository _repository;

  CartData cart = const CartData();
  bool loading = false;
  bool _placingOrder = false;
  bool get busy => loading || mutating || _placingOrder;
  bool mutating = false;
  String? error;

  final Set<String> _busyKeys = <String>{};
  Future<void> _tail = Future<void>.value();
  int _epoch = 0;

  bool isBusy(String key) => _busyKeys.contains(key);

  Future<void> load() => _enqueue(() async {
    final epoch = _epoch;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final next = await _repository.cart();
      if (epoch == _epoch) cart = next;
    } on Exception catch (exception) {
      if (epoch == _epoch) error = exception.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  });

  Future<bool> add(int productId, {int quantity = 1}) => _mutate(
    action: () => _repository.add(productId, quantity < 1 ? 1 : quantity),
  );

  Future<bool> update(String key, int quantity) {
    if (quantity <= 0) return remove(key);
    final item = _itemForKey(key);
    if (item == null) return Future<bool>.value(false);
    final clamped = item.quantityLimit.clamp(quantity);
    if (clamped == item.quantity) return Future<bool>.value(true);
    return _mutate(key: key, action: () => _repository.update(key, clamped));
  }

  Future<bool> remove(String key) =>
      _mutate(key: key, action: () => _repository.remove(key));

  Future<bool> updateCustomer(AddressData billing, AddressData shipping) =>
      _mutate(action: () => _repository.updateCustomer(billing, shipping));

  Future<bool> selectShipping(String rateId) =>
      _mutate(action: () => _repository.selectShipping(rateId));

  Future<CheckoutResult> checkout({
    required AddressData billing,
    required AddressData shipping,
    required String paymentMethod,
    String note = '',
  }) async {
    if (_placingOrder) throw Exception('Заказ уже отправляется');
    final epoch = _epoch;
    _placingOrder = true;
    error = null;
    notifyListeners();
    try {
      final result = await _enqueue(() async {
        if (epoch != _epoch) throw Exception('Сеанс изменился');
        if (cart.isEmpty) throw Exception('Корзина пуста');
        if (cart.needsPayment && !cart.accepts(paymentMethod)) {
          throw Exception('Выберите доступный способ оплаты');
        }
        return _repository.checkout(
          billing: billing,
          shipping: shipping,
          paymentMethod: cart.needsPayment ? paymentMethod : '',
          note: note,
        );
      });
      if (epoch != _epoch) throw Exception('Сеанс изменился');
      if (result.orderId <= 0) {
        throw Exception('Проверьте историю заказов перед повторной отправкой');
      }
      cart = const CartData();
      await load();
      if (epoch != _epoch) throw Exception('Сеанс изменился');
      return result;
    } on Exception catch (exception) {
      if (epoch == _epoch) error = exception.toString();
      rethrow;
    } finally {
      _placingOrder = false;
      notifyListeners();
    }
  }

  /// Clears local state immediately, e.g. after logout. The guest cart token
  /// is removed by [AuthRepository], so the next load starts a fresh cart.
  void clear() {
    _epoch++;
    cart = const CartData();
    error = null;
    loading = false;
    mutating = false;
    _busyKeys.clear();
    notifyListeners();
  }

  CartItemData? _itemForKey(String key) {
    for (final item in cart.items) {
      if (item.key == key) return item;
    }
    return null;
  }

  Future<bool> _mutate({
    String? key,
    required Future<CartData> Function() action,
  }) => _enqueue(() async {
    final epoch = _epoch;
    mutating = true;
    error = null;
    if (key != null) _busyKeys.add(key);
    notifyListeners();
    try {
      final next = await action();
      if (epoch == _epoch) cart = next;
      return true;
    } on Exception catch (exception) {
      if (epoch == _epoch) error = exception.toString();
      return false;
    } finally {
      if (key != null) _busyKeys.remove(key);
      mutating = false;
      notifyListeners();
    }
  });

  Future<T> _enqueue<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _tail = _tail.then((_) async {
      try {
        completer.complete(await action());
      } on Object catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }
}
