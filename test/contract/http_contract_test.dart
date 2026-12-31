import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_demo/src/data/http_orders_api.dart';

import '../support/stub_server.dart';
import '../support/fixtures.dart';
import 'orders_contract.dart';

/// Por padrão usa o stub local (o backend real não é tocado por estes testes).
/// Para rodar contra o backend real, defina ORDERS_API_URL (ex.: http://127.0.0.1:4720/api).
void main() {
  late String baseUrl;
  StubServer? stub;
  var backend = 'stub';

  setUpAll(() async {
    final configured = Platform.environment['ORDERS_API_URL'];
    if (configured != null && configured.isNotEmpty) {
      baseUrl = configured;
      backend = 'real (ORDERS_API_URL)';
    } else {
      stub = StubServer(newMock());
      await stub!.start();
      baseUrl = stub!.baseUrl;
    }
    // ignore: avoid_print
    print('Contrato HTTP contra: $backend ($baseUrl)');
  });

  tearDownAll(() async => stub?.close());

  runOrdersContract('http', () async => HttpOrdersApi(baseUrl: baseUrl));
}
