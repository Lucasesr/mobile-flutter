import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../data/mock_orders_api.dart';
import '../data/orders_api.dart';
import '../data/storage.dart';
import '../domain/decision.dart';
import '../domain/errors.dart';
import '../domain/models.dart';
import 'url_params.dart';
import '../sync/decision_queue.dart';

/// Confirmação recebida do servidor nesta sessão (para a lista "Confirmadas").
class Confirmation {
  const Confirmation(this.decision, this.order);

  final PendingDecision decision;
  final Order order;
}

/// Estado da aplicação: sessão, conexão simulada, cache de pedidos e fila.
/// Um ChangeNotifier só: as telas leem daqui e o roteador reage a [isLoggedIn].
class AppController extends ChangeNotifier {
  AppController({
    required this.api,
    required this.tokenStore,
    required this.kv,
    required this.mock,
    Uuid? uuid,
    DecisionQueue Function(AppController self)? queueBuilder,
  }) : _uuid = uuid ?? const Uuid() {
    queue = queueBuilder != null
        ? queueBuilder(this)
        : DecisionQueue(
            api: api,
            store: kv,
            onConfirmed: onConfirmed,
            onAuthRequired: onAuthRequired,
          );
  }

  final OrdersApi api;
  final TokenStore tokenStore;
  final KeyValueStore kv;

  /// Não nulo só no modo mock: habilita o controle "outro gestor decide".
  final MockOrdersApi? mock;
  late final DecisionQueue queue;
  final Uuid _uuid;

  static const _userKey = 'portfolio.mobile.user.v1';
  static const localeKey = 'portfolio.mobile.lang';

  Locale _locale = const Locale('pt');
  Locale get locale => _locale;

  /// Idioma escolhido no app. ?lang= tem prioridade e é aplicado pelo main.
  Future<void> setLocale(Locale value) async {
    _locale = value;
    setBootLang(value.languageCode);
    await kv.write(localeKey, value.languageCode);
    notifyListeners();
  }

  void applyInitialLocale(Locale value) {
    _locale = value;
    setBootLang(value.languageCode);
  }

  User? _user;
  bool _online = true;
  bool _sessionExpired = false;
  bool _loading = false;
  String? _loadError;
  List<Order> _orders = const [];
  final List<Confirmation> _confirmations = [];

  User? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get online => _online;
  bool get sessionExpired => _sessionExpired;
  bool get loading => _loading;
  String? get loadError => _loadError;
  List<Order> get orders => _orders;
  List<Confirmation> get confirmations => List.unmodifiable(_confirmations);

  /// Pedido pelo id (cache local; a tela de detalhe chama [refreshOrder] se faltar).
  Order? orderById(String id) {
    for (final o in _orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  /// Carrega a sessão salva e a fila, sem rede.
  Future<void> start() async {
    final token = await tokenStore.read();
    final rawUser = await kv.read(_userKey);
    if (token != null && rawUser != null) {
      final j = jsonDecode(rawUser) as Map<String, Object?>;
      api.setToken(token);
      _user = User(
        id: j['id']! as String,
        name: j['name']! as String,
        email: j['email']! as String,
        role: Role.fromWire(j['role']! as String),
      );
      await queue.open(_user!.id);
    }
    notifyListeners();
    // Ao abrir o app (ou recarregar), envia o que ficou salvo se houver conexão.
    if (_user != null && _online) {
      await queue.flush(ignoreBackoff: true);
      await refresh();
    }
  }

  /// Entrada de gestor. Seller recebe recusa clara.
  Future<String?> login(String email, String password) async {
    final Session session;
    try {
      session = await api.login(email: email, password: password);
    } on ApiException catch (e) {
      return e.isRateLimited ? 'rate_limited' : 'invalid';
    } on NetworkException {
      return 'offline';
    }
    if (session.user.role != Role.manager) return 'manager_only';
    await tokenStore.write(session.token);
    await kv.write(_userKey, jsonEncode({
      'id': session.user.id,
      'name': session.user.name,
      'email': session.user.email,
      'role': session.user.role.name,
    }));
    api.setToken(session.token);
    await queue.open(session.user.id);
    _user = session.user;
    _sessionExpired = false;
    notifyListeners();
    await refresh();
    await queue.resume();
    return null;
  }

  Future<void> logout() async {
    // Apagar só no aparelho deixaria o token válido até vencer. Sem rede, sai do mesmo jeito.
    unawaited(api.logout().catchError((Object _) {}));
    _user = null;
    _orders = const [];
    _confirmations.clear();
    await tokenStore.clear();
    await kv.delete(_userKey);
    api.setToken(null);
    queue.close();
    notifyListeners();
  }

  Future<void> refresh() async {
    if (_user == null) return;
    _loading = true;
    notifyListeners();
    try {
      _orders = await api.listOrders();
      _loadError = null;
    } on NetworkException {
      _loadError = 'offline';
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        onAuthRequired();
      } else {
        _loadError = 'error';
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refreshOrder(String id) async {
    try {
      final o = await api.getOrder(id);
      _replaceOrder(o);
    } on ApiException catch (e) {
      if (e.isUnauthorized) onAuthRequired();
    } on NetworkException {
      // Sem conexão: mantém o que já está no cache.
    }
  }

  /// Toca em Aprovar/Recusar: salva a decisão com UUID novo e tenta enviar.
  Future<void> decide(Order order, DecisionKind kind, {String? note}) async {
    final decision = PendingDecision(
      actionId: _uuid.v4(),
      orderId: order.id,
      orderNumber: order.number,
      kind: kind,
      note: (note == null || note.trim().isEmpty) ? null : note.trim(),
      createdAt: DateTime.now(),
    );
    await queue.enqueue(decision);
    await queue.flush();
  }

  Future<void> setOnline(bool value) async {
    _online = value;
    notifyListeners();
    if (value) {
      await queue.flush(ignoreBackoff: true);
      await refresh();
    }
  }

  /// Ação só da demonstração: outro gestor decide o pedido no servidor fictício.
  Future<void> simulateOtherManager(String orderId, DecisionKind kind) async {
    final m = mock;
    if (m == null) return;
    try {
      m.simulateOtherManager(orderId, kind);
    } on ApiException {
      // Pedido já decidido: nada a fazer, a lista mostra o estado atual.
    }
    await refresh();
  }

  void _replaceOrder(Order o) {
    _orders = [for (final x in _orders) x.id == o.id ? o : x];
    if (!_orders.any((x) => x.id == o.id)) _orders = [..._orders, o];
    notifyListeners();
  }

  void onConfirmed(Order order, PendingDecision decision) {
    _replaceOrder(order);
    _confirmations.insert(0, Confirmation(decision, order));
    notifyListeners();
  }

  /// Chamado pela fila no 401: pausa (a fila já pausou), limpa a sessão e pede login.
  void onAuthRequired() {
    _sessionExpired = true;
    _user = null;
    api.setToken(null);
    tokenStore.clear();
    notifyListeners();
  }
}
