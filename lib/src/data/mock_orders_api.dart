import '../domain/errors.dart';
import '../domain/models.dart';
import 'order_json.dart';
import 'orders_api.dart';

/// Adaptador em memória com as mesmas regras do backend: estoque, transições,
/// idempotência por actionId e progressão automática approved → processing → shipped.
/// Os dados vêm de contracts/fixtures/orders.json (cópia em assets/fixtures).
class MockOrdersApi implements OrdersApi {
  MockOrdersApi._(this._users, this._orders, this._stock);

  /// Cria a partir do JSON do fixture (já decodificado).
  factory MockOrdersApi.fromFixture(Map<String, Object?> fixture) {
    final users = {
      for (final raw in fixture['users']! as List<Object?>)
        (raw! as Map<String, Object?>)['email']! as String:
            userFromJson(raw as Map<String, Object?>),
    };
    final orders = <String, Order>{};
    for (final raw in fixture['orders']! as List<Object?>) {
      final o = orderFromJson(raw! as Map<String, Object?>);
      orders[o.id] = o;
    }
    final stock = <String, int>{};
    for (final raw in fixture['products']! as List<Object?>) {
      final p = raw! as Map<String, Object?>;
      stock[p['id']! as String] = p['stock']! as int;
    }
    return MockOrdersApi._(users, orders, stock);
  }

  final Map<String, User> _users; // chave: e-mail
  final Map<String, Order> _orders; // chave: id
  final Map<String, int> _stock; // chave: productId
  // actionId -> pedido e decisão. Só é registrado quando a decisão de fato é aplicada.
  final Map<String, ({String orderId, DecisionKind kind})> _seenActions = {};
  String? _token;
  int _clock = 0;

  static const _password = 'demo-password';

  @override
  void setToken(String? token) => _token = token;

  /// Token sem estado no servidor (como um JWT): sobrevive a recarregar a página.
  User _currentUser() {
    final t = _token;
    final user = (t != null && t.startsWith('mock.')) ? _userById(t.substring(5)) : null;
    if (user == null) {
      throw const ApiException(
          status: 401, code: 'unauthenticated', title: 'Não autenticado');
    }
    return user;
  }

  User? _userById(String id) {
    for (final u in _users.values) {
      if (u.id == id) return u;
    }
    return null;
  }

  @override
  Future<Session> login({required String email, required String password}) async {
    if (email.isEmpty || password.isEmpty) {
      throw const ApiException(
          status: 422, code: 'validation_failed', title: 'Dados inválidos');
    }
    final user = _users[email];
    if (user == null || password != _password) {
      throw const ApiException(
          status: 401, code: 'invalid_credentials', title: 'Credenciais inválidas');
    }
    final token = 'mock.${user.id}';
    _token = token;
    return Session(token: token, user: user);
  }

  /// O token do mock não tem estado: não há o que invalidar.
  @override
  Future<void> logout() async {}

  /// Cada leitura avança um passo os pedidos aprovados, como o processamento assíncrono do backend.
  void _advance() {
    for (final id in _orders.keys.toList()) {
      final o = _orders[id]!;
      final next = switch (o.status) {
        OrderStatus.approved => (OrderStatus.processing, OrderEventType.processing),
        OrderStatus.processing => (OrderStatus.shipped, OrderEventType.shipped),
        _ => null,
      };
      if (next == null) continue;
      _orders[id] = _withEvent(o, next.$1, OrderEvent(
          type: next.$2, at: _now(), actor: null, note: null));
    }
  }

  DateTime _now() {
    _clock++;
    return DateTime.utc(2026, 12, 24, 12).add(Duration(minutes: _clock));
  }

  Order _withEvent(Order o, OrderStatus status, OrderEvent event) => Order(
        id: o.id,
        number: o.number,
        status: status,
        customer: o.customer,
        items: o.items,
        totalCents: o.totalCents,
        createdAt: o.createdAt,
        events: [...o.events, event],
      );

  @override
  Future<List<Order>> listOrders() async {
    _currentUser();
    _advance();
    final list = _orders.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<Order> getOrder(String id) async {
    _currentUser();
    _advance();
    final o = _orders[id];
    if (o == null) {
      throw const ApiException(status: 404, code: 'not_found', title: 'Pedido não encontrado');
    }
    return o;
  }

  @override
  Future<Order> approve({required String id, required String actionId, String? note}) async {
    final user = _currentUser();
    return _decide(user, id, actionId, DecisionKind.approve, note);
  }

  @override
  Future<Order> reject({required String id, required String actionId, required String note}) async {
    final user = _currentUser();
    return _decide(user, id, actionId, DecisionKind.reject, note);
  }

  Order _decide(User user, String id, String actionId, DecisionKind kind, String? note) {
    if (user.role != Role.manager) {
      throw const ApiException(status: 403, code: 'forbidden', title: 'Só gestores decidem');
    }
    final order = _orders[id];
    if (order == null) {
      throw const ApiException(status: 404, code: 'not_found', title: 'Pedido não encontrado');
    }
    // Mesmo actionId, mesmo pedido e decisão: devolve o resultado original sem efeito novo.
    // actionId usado em outro pedido ou decisão: 409 action_id_conflict.
    final seen = _seenActions[actionId];
    if (seen != null) {
      if (seen.orderId == id && seen.kind == kind) return _orders[id]!;
      throw const ApiException(
          status: 409, code: 'action_id_conflict', title: 'actionId já usado');
    }
    if (kind == DecisionKind.reject && (note ?? '').trim().length < 3) {
      throw const ApiException(
          status: 422, code: 'validation_failed', title: 'Motivo obrigatório');
    }
    if (!order.status.isPending) {
      throw ApiException(
          status: 409,
          code: 'invalid_transition',
          title: 'Transição inválida',
          detail: 'Pedido já está em ${order.status.wire}.');
    }
    if (kind == DecisionKind.approve) {
      for (final item in order.items) {
        if ((_stock[item.productId] ?? 0) < item.quantity) {
          throw ApiException(
              status: 409,
              code: 'insufficient_stock',
              title: 'Estoque insuficiente',
              detail: item.sku);
        }
      }
      for (final item in order.items) {
        _stock[item.productId] = _stock[item.productId]! - item.quantity;
      }
    }
    final decided = _withEvent(
      order,
      kind == DecisionKind.approve ? OrderStatus.approved : OrderStatus.rejected,
      OrderEvent(
        type: kind == DecisionKind.approve ? OrderEventType.approved : OrderEventType.rejected,
        at: _now(),
        actor: user.name,
        note: (note == null || note.isEmpty) ? null : note,
      ),
    );
    _orders[id] = decided;
    _seenActions[actionId] = (orderId: id, kind: kind);
    return decided;
  }

  /// Demonstração de conflito: outro gestor decide o pedido no servidor, sem o aparelho saber.
  Order simulateOtherManager(String orderId, DecisionKind kind) {
    final other = _users.values.firstWhere((u) => u.role == Role.manager);
    final actionId = 'other-${_clock + 1}-$orderId';
    return _decide(other, orderId, actionId, kind, 'Decidido por outro gestor');
  }
}
