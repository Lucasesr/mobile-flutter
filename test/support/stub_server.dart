import 'dart:convert';
import 'dart:io';

import 'package:mobile_flutter_demo/src/data/mock_orders_api.dart';
import 'package:mobile_flutter_demo/src/domain/errors.dart';
import 'package:mobile_flutter_demo/src/domain/models.dart';

/// Stub local do contrato (usado quando o backend real não responde). Expõe o mesmo
/// MockOrdersApi por HTTP, com JSON no formato de contracts/orders.yaml.
class StubServer {
  StubServer(this._mock);

  final MockOrdersApi _mock;
  late HttpServer _server;

  String get baseUrl => 'http://127.0.0.1:${_server.port}/api';

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen(_handle);
  }

  Future<void> close() => _server.close(force: true);

  Future<void> _handle(HttpRequest req) async {
    final auth = req.headers.value('authorization');
    _mock.setToken(auth?.replaceFirst('Bearer ', ''));
    final path = req.uri.path.replaceFirst('/api', '');
    final body = await utf8.decoder.bind(req).join();
    try {
      final result = await _route(req.method, path, req.uri, body.isEmpty ? null : jsonDecode(body) as Map<String, Object?>);
      _write(req, 200, result);
    } on ApiException catch (e) {
      _write(req, e.status, {
        'type': 'https://example.test/problems/${e.code}',
        'title': e.title,
        'status': e.status,
        'code': e.code,
        if (e.detail != null) 'detail': e.detail,
      });
    } on FormatException {
      _write(req, 422, {'type': 'x', 'title': 'Corpo inválido', 'status': 422, 'code': 'validation_failed'});
    }
  }

  Future<Object?> _route(String method, String path, Uri uri, Map<String, Object?>? body) async {
    if (method == 'POST' && path == '/auth/login') {
      final s = await _mock.login(
          email: body!['email']! as String, password: body['password']! as String);
      return {'token': s.token, 'user': _user(s.user)};
    }
    if (method == 'GET' && path == '/orders') {
      final list = await _mock.listOrders();
      return {
        'data': [for (final o in list) _order(o)],
        'meta': {'page': 1, 'perPage': 100, 'total': list.length},
      };
    }
    final m = RegExp(r'^/orders/([^/]+)(?:/(approve|reject))?$').firstMatch(path);
    if (m != null) {
      final id = m.group(1)!;
      final action = m.group(2);
      if (method == 'GET' && action == null) return _order(await _mock.getOrder(id));
      if (method == 'POST' && action == 'approve') {
        final o = await _mock.approve(
            id: id, actionId: body!['actionId']! as String, note: body['note'] as String?);
        return _order(o);
      }
      if (method == 'POST' && action == 'reject') {
        final o = await _mock.reject(
            id: id, actionId: body!['actionId']! as String, note: (body['note'] ?? '') as String);
        return _order(o);
      }
    }
    throw const ApiException(status: 404, code: 'not_found', title: 'Rota não encontrada');
  }

  void _write(HttpRequest req, int status, Object? json) {
    req.response
      ..statusCode = status
      ..headers.contentType = status >= 400
          ? ContentType('application', 'problem+json', charset: 'utf-8')
          : ContentType.json
      ..write(jsonEncode(json));
    req.response.close();
  }

  static Map<String, Object?> _user(User u) => {
        'id': u.id,
        'name': u.name,
        'email': u.email,
        'role': u.role.name,
      };

  static Map<String, Object?> _order(Order o) => {
        'id': o.id,
        'number': o.number,
        'status': o.status.wire,
        'customer': {'id': o.customer.id, 'name': o.customer.name, 'city': o.customer.city},
        'items': [
          for (final i in o.items)
            {
              'productId': i.productId,
              'sku': i.sku,
              'name': i.name,
              'quantity': i.quantity,
              'unitPriceCents': i.unitPriceCents,
            },
        ],
        'totalCents': o.totalCents,
        'createdAt': o.createdAt.toIso8601String(),
        'events': [
          for (final e in o.events)
            {
              'type': e.type.name,
              'at': e.at.toIso8601String(),
              'actor': e.actor,
              'note': e.note,
            },
        ],
      };
}
