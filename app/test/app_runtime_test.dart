// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter_test/flutter_test.dart';
import 'package:okean_market_app/models/app_runtime.dart';

void main() {
  test('compares semantic versions', () {
    expect(compareVersions('0.5.0', '0.4.1'), greaterThan(0));
    expect(compareVersions('1.0', '1.0.0'), 0);
    expect(compareVersions('0.4.1', '0.5.0'), lessThan(0));
  });
}
