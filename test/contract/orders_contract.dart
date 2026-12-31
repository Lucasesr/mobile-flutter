import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_demo/src/data/orders_api.dart';
import 'package:mobile_flutter_demo/src/domain/errors.dart';
import 'package:mobile_flutter_demo/src/domain/models.dart';

/// Testes de contrato: rodam igual contra o adaptador mock e o http (contracts/orders.yaml).
/// [make] devolve um adaptador novo, com dados frescos quando o backend permite.
void runOrdersContract(String label, Future<OrdersApi> Function() make) {
  group('contrato $label', () {
    test('login de gestor devolve token e papel manager', () async {
      final api = await make();
      final s = await api.login(email: 'manager@example.com', password: 'demo-password');
      expect(s.token, isNotEmpty);
      expect(s.user.role, Role.manager);
    });

    test('login inválido é 401 com code', () async {
      final api = await make();
      await expectLater(
        api.login(email: 'manager@example.com', password: 'errada'),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 401)),
      );
    });

    test('lista pedidos com número PED-NNNN e itens', () async {
      final api = await make();
      await _login(api, 'manager@example.com');
      final list = await api.listOrders();
      expect(list, isNotEmpty);
      for (final o in list) {
        expect(RegExp(r'^PED-\d{4,}$').hasMatch(o.number), isTrue);
        expect(o.items, isNotEmpty);
        expect(o.totalCents, isNonNegative);
      }
    });

    test('pedido por id traz histórico de eventos', () async {
      final api = await make();
      await _login(api, 'manager@example.com');
      final o = await api.getOrder('ord_031');
      expect(o.number, 'PED-2031');
      expect(o.events.first.type, OrderEventType.created);
    });

    test('aprovar pedido pendente muda o status para aprovado ou além', () async {
      final api = await make();
      await _login(api, 'manager@example.com');
      final o = await api.approve(id: 'ord_036', actionId: '11111111-1111-4111-8111-111111111111');
      expect(
        [OrderStatus.approved, OrderStatus.processing, OrderStatus.shipped],
        contains(o.status),
      );
    });

    test('mesmo actionId repetido não gera novo efeito (200 com o pedido original)', () async {
      final api = await make();
      await _login(api, 'manager@example.com');
      const id = '22222222-2222-4222-8222-222222222222';
      await api.approve(id: 'ord_031', actionId: id);
      final again = await api.approve(id: 'ord_031', actionId: id);
      final approvals = again.events.where((e) => e.type == OrderEventType.approved);
      expect(approvals, hasLength(1));
    });

    test('estoque insuficiente vira 409 insufficient_stock (PED-2035)', () async {
      final api = await make();
      await _login(api, 'manager@example.com');
      await expectLater(
        api.approve(id: 'ord_035', actionId: '33333333-3333-4333-8333-333333333333'),
        throwsA(isA<ApiException>()
            .having((e) => e.status, 'status', 409)
            .having((e) => e.code, 'code', 'insufficient_stock')),
      );
    });

    test('decidir pedido já enviado é 409 invalid_transition', () async {
      final api = await make();
      await _login(api, 'manager@example.com');
      await expectLater(
        api.reject(id: 'ord_034', actionId: '44444444-4444-4444-8444-444444444444', note: 'tarde demais'),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'invalid_transition')),
      );
    });

    test('recusar sem motivo válido é 422', () async {
      final api = await make();
      await _login(api, 'manager@example.com');
      await expectLater(
        api.reject(id: 'ord_031', actionId: '55555555-5555-4555-8555-555555555555', note: 'x'),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 422)),
      );
    });

    test('vendedor não decide: 403', () async {
      final api = await make();
      await _login(api, 'seller@example.com');
      await expectLater(
        api.approve(id: 'ord_031', actionId: '66666666-6666-4666-8666-666666666666'),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 403)),
      );
    });

    test('sem token, lista é 401', () async {
      final api = await make();
      api.setToken(null);
      await expectLater(api.listOrders(), throwsA(isA<ApiException>().having((e) => e.isUnauthorized, 'unauthorized', true)));
    });

    test('pedido inexistente é 404', () async {
      final api = await make();
      await _login(api, 'manager@example.com');
      await expectLater(api.getOrder('ord_999999'), throwsA(isA<ApiException>().having((e) => e.status, 'status', 404)));
    });
  });
}

/// Como o app faz: guarda o token devolvido pelo login no adaptador.
Future<void> _login(OrdersApi api, String email) async {
  final s = await api.login(email: email, password: 'demo-password');
  api.setToken(s.token);
}
