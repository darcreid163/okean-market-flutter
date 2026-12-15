import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ShopHistory extends ChangeNotifier {
  final SharedPreferences _prefs;
  ShopHistory(this._prefs);
  String _owner = 'guest';
  String get _prefix => 'shop.history.v1.$_owner.';
  List<String> get searches => _prefs.getStringList('${_prefix}queries') ?? [];
  List<String> get viewed => _prefs.getStringList('${_prefix}views') ?? [];
  void switchUser(int? user) {
    _owner = user?.toString() ?? 'guest';
    notifyListeners();
  }

  Future<void> record(String key, String text) async {
    final value = text.trim();
    if (value.isEmpty) return;
    final path = '$_prefix$key';
    final list = _prefs.getStringList(path) ?? [];
    list.removeWhere((x) => x.toLowerCase() == value.toLowerCase());
    await _prefs.setStringList(path, [value, ...list.take(19)]);
    notifyListeners();
  }

  Future<void> clear() async {
    final prefix = _prefix;
    await Future.wait([
      _prefs.remove('${prefix}queries'),
      _prefs.remove('${prefix}views'),
    ]);
    notifyListeners();
  }
}
