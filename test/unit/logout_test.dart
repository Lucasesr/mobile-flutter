import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_flutter_demo/src/app/app_controller.dart';
import 'package:mobile_flutter_demo/src/data/http_orders_api.dart';
import 'package:mobile_flutter_demo/src/data/storage.dart';

import '../support/fixtures.dart';

void main() {
  test('sair invalida o token também no servidor', () async {
    final sent = <String>[];
    final client = MockClient((r) async {
      sent.add('${r.method} ${r.url.path} ${r.headers['Authorization']}');
      if (r.url.path.endsWith('/login')) {
        return http.Response(
            jsonEncode({
              'token': 't1',
              'user': {'id': 'usr_1', 'name': 'Ana', 'email': 'manager@example.com', 'role': 'manager'},
            }),
            200);
      }
      if (r.url.path.endsWith('/logout')) return http.Response('', 204);
      return http.Response(jsonEncode({'data': <Object>[]}), 200);
    });
    final app = AppController(
      api: HttpOrdersApi(baseUrl: 'http://x/api', client: client),
      tokenStore: MemoryTokenStore(),
      kv: MemoryKeyValueStore(),
      mock: newMock(),
    );
    await app.start();
    await app.login('manager@example.com', 'demo-password');
    await app.logout();
    await Future<void>.delayed(Duration.zero);
    expect(sent, contains('POST /api/auth/logout Bearer t1'));
    expect(app.isLoggedIn, isFalse);
  });
}
