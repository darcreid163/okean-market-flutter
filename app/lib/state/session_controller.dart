// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';
import '../repositories/auth_repository.dart';

class SessionController extends ChangeNotifier {
  SessionController(this._repository);
  final AuthRepository _repository;

  UserProfile? profile;
  bool loading = true;
  String? error;

  bool get authenticated => profile != null;

  Future<void> restore() async {
    loading = true;
    notifyListeners();
    profile = await _repository.restore();
    loading = false;
    notifyListeners();
  }

  Future<bool> login(String login, String password) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      profile = await _repository.login(login, password);
      return true;
    } on Exception catch (exception) {
      error = exception.toString();
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
  }) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      profile = await _repository.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        password: password,
      );
      return true;
    } on Exception catch (exception) {
      error = exception.toString();
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    loading = true;
    notifyListeners();
    try {
      await _repository.logout();
    } on Exception {
      // AuthRepository clears local tokens in its own `finally`. Even when the
      // server is unreachable the app must leave the authenticated UI state,
      // otherwise the profile stays visible after the token has been removed.
    } finally {
      profile = null;
      loading = false;
      notifyListeners();
    }
  }

  void updateProfile(UserProfile value) {
    profile = value;
    notifyListeners();
  }
}
