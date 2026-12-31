import 'dart:convert';
import 'dart:io';

import 'package:mobile_flutter_demo/src/data/mock_orders_api.dart';

/// Lê o fixture copiado em assets/fixtures (os testes rodam com a pasta do pacote como cwd).
Map<String, Object?> loadFixture() {
  final text = File('assets/fixtures/orders.json').readAsStringSync();
  return jsonDecode(text) as Map<String, Object?>;
}

MockOrdersApi newMock() => MockOrdersApi.fromFixture(loadFixture());
