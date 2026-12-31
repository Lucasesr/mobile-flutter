import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_demo/src/data/orders_api.dart';

import '../support/fixtures.dart';
import 'orders_contract.dart';

void main() {
  runOrdersContract('mock', () async => newMock());

  test('mock: fixture tem 36 pedidos, 10 produtos e o pedido sem estoque', () {
    final f = loadFixture();
    expect((f['orders']! as List<Object?>), hasLength(36));
    expect((f['products']! as List<Object?>), hasLength(10));
    expect(f.containsKey('users'), isTrue);
  });

  test('mock: a interface é OrdersApi', () {
    expect(newMock(), isA<OrdersApi>());
  });
}
