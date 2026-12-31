import '../domain/errors.dart';
import '../domain/models.dart';

/// Interface única do repositório. Dois adaptadores: mock (padrão) e http.
abstract interface class OrdersApi {
  void setToken(String? token);

  Future<Session> login({required String email, required String password});

  /// Invalida o token no servidor.
  Future<void> logout();

  /// Todos os pedidos (perPage 100, uma página nesta demo).
  Future<List<Order>> listOrders();

  Future<Order> getOrder(String id);

  /// Idempotente por [actionId]: repetir devolve o pedido sem novo efeito.
  Future<Order> approve({
    required String id,
    required String actionId,
    String? note,
  });

  Future<Order> reject({
    required String id,
    required String actionId,
    required String note,
  });
}

/// Simula falta de conexão. O aparelho nunca chega ao adaptador quando [online] é falso.
class SwitchableOrdersApi implements OrdersApi {
  SwitchableOrdersApi(this._inner, {required bool Function() online})
      : _online = online;

  final OrdersApi _inner;
  final bool Function() _online;

  void _check() {
    if (!_online()) throw const NetworkException('offline simulado');
  }

  @override
  void setToken(String? token) => _inner.setToken(token);

  @override
  Future<void> logout() async {
    _check();
    return _inner.logout();
  }

  @override
  Future<Session> login({required String email, required String password}) async {
    _check();
    return _inner.login(email: email, password: password);
  }

  @override
  Future<List<Order>> listOrders() async {
    _check();
    return _inner.listOrders();
  }

  @override
  Future<Order> getOrder(String id) async {
    _check();
    return _inner.getOrder(id);
  }

  @override
  Future<Order> approve({required String id, required String actionId, String? note}) async {
    _check();
    return _inner.approve(id: id, actionId: actionId, note: note);
  }

  @override
  Future<Order> reject({required String id, required String actionId, required String note}) async {
    _check();
    return _inner.reject(id: id, actionId: actionId, note: note);
  }
}
