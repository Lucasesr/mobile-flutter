import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;

import 'package:http/http.dart' as http;

import '../domain/errors.dart';
import '../domain/models.dart';
import 'order_json.dart';
import 'orders_api.dart';

/// Adaptador HTTP do contrato orders.yaml. Erros RFC 9457 viram [ApiException].
class HttpOrdersApi implements OrdersApi {
  HttpOrdersApi({required this.baseUrl, http.Client? client})
      : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;
  String? _token;

  static const _timeout = Duration(seconds: 8);

  @override
  void setToken(String? token) => _token = token;

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Future<Object?> _send(String method, String path, {Object? body}) async {
    final encoded = body == null ? null : jsonEncode(body);
    http.Response response;
    try {
      final uri = _uri(path);
      final future = switch (method) {
        'GET' => _client.get(uri, headers: _headers),
        'POST' => _client.post(uri, headers: _headers, body: encoded),
        _ => throw ArgumentError(method),
      };
      response = await future.timeout(_timeout);
    } on SocketException catch (e) {
      throw NetworkException(e.message);
    } on TimeoutException {
      throw const NetworkException('tempo esgotado');
    } on http.ClientException catch (e) {
      throw NetworkException(e.message);
    }
    if (response.statusCode >= 400) {
      throw _problem(response);
    }
    if (response.body.isEmpty) return null;
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  ApiException _problem(http.Response r) {
    var code = 'internal_error';
    var title = 'Erro ${r.statusCode}';
    String? detail;
    try {
      final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, Object?>;
      code = (j['code'] as String?) ?? code;
      title = (j['title'] as String?) ?? title;
      detail = j['detail'] as String?;
    } on FormatException {
      // Corpo que não é JSON: mantém o código HTTP.
    }
    return ApiException(status: r.statusCode, code: code, title: title, detail: detail);
  }

  @override
  Future<Session> login({required String email, required String password}) async {
    final j = await _send('POST', '/auth/login', body: {'email': email, 'password': password})
        as Map<String, Object?>;
    return Session(
      token: j['token']! as String,
      user: userFromJson(j['user']! as Map<String, Object?>),
    );
  }

  @override
  Future<void> logout() async {
    await _send('POST', '/auth/logout');
  }

  @override
  Future<List<Order>> listOrders() async {
    final j = await _send('GET', '/orders?perPage=100') as Map<String, Object?>;
    return [for (final o in j['data']! as List<Object?>) orderFromJson(o! as Map<String, Object?>)];
  }

  @override
  Future<Order> getOrder(String id) async {
    final j = await _send('GET', '/orders/$id') as Map<String, Object?>;
    return orderFromJson(j);
  }

  @override
  Future<Order> approve({required String id, required String actionId, String? note}) async {
    final j = await _send('POST', '/orders/$id/approve', body: {
      'actionId': actionId,
      if (note != null && note.isNotEmpty) 'note': note,
    }) as Map<String, Object?>;
    return orderFromJson(j);
  }

  @override
  Future<Order> reject({required String id, required String actionId, required String note}) async {
    final j = await _send('POST', '/orders/$id/reject', body: {
      'actionId': actionId,
      'note': note,
    }) as Map<String, Object?>;
    return orderFromJson(j);
  }
}
