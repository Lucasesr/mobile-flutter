import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_demo/src/data/mock_orders_api.dart';
import 'package:mobile_flutter_demo/src/data/orders_api.dart';
import 'package:mobile_flutter_demo/src/data/storage.dart';
import 'package:mobile_flutter_demo/src/domain/decision.dart';
import 'package:mobile_flutter_demo/src/domain/errors.dart';
import 'package:mobile_flutter_demo/src/domain/models.dart';
import 'package:mobile_flutter_demo/src/sync/decision_queue.dart';

import '../support/fixtures.dart';

/// Relógio manual: o teste decide quando o tempo passa.
class Clock {
  DateTime now = DateTime.utc(2026, 12, 24, 12);
  DateTime call() => now;
}

/// Registra cada actionId enviado e injeta falhas programadas (rede, 5xx).
class RecordingApi implements OrdersApi {
  @override
  Future<void> logout() async {}

  RecordingApi(this.inner);

  final OrdersApi inner;
  final List<String> sent = [];
  final List<Object> failures = [];

  /// Quando definido, a aprovação só responde depois que ele completar.
  Future<void>? gate;

  void _maybeFail() {
    if (failures.isNotEmpty) throw failures.removeAt(0);
  }

  @override
  void setToken(String? token) => inner.setToken(token);

  @override
  Future<Session> login({required String email, required String password}) =>
      inner.login(email: email, password: password);

  @override
  Future<List<Order>> listOrders() => inner.listOrders();

  @override
  Future<Order> getOrder(String id) => inner.getOrder(id);

  @override
  Future<Order> approve({required String id, required String actionId, String? note}) async {
    sent.add('approve:$id:$actionId');
    if (gate != null) await gate;
    _maybeFail();
    return inner.approve(id: id, actionId: actionId, note: note);
  }

  @override
  Future<Order> reject({required String id, required String actionId, required String note}) async {
    sent.add('reject:$id:$actionId');
    _maybeFail();
    return inner.reject(id: id, actionId: actionId, note: note);
  }
}

void main() {
  late MockOrdersApi mock;
  late RecordingApi api;
  late MemoryKeyValueStore store;
  late Clock clock;
  late bool online;
  late List<Order> confirmed;
  late int authCalls;
  late List<Timer> timers;

  setUp(() async {
    mock = newMock();
    await mock.login(email: 'manager@example.com', password: 'demo-password');
    api = RecordingApi(SwitchableOrdersApi(mock, online: () => online));
    store = MemoryKeyValueStore();
    clock = Clock();
    online = true;
    confirmed = [];
    authCalls = 0;
    timers = [];
  });

  tearDown(() {
    for (final t in timers) {
      t.cancel();
    }
  });

  DecisionQueue newQueue() => DecisionQueue(
        api: api,
        store: store,
        now: clock.call,
        onConfirmed: (o, _) => confirmed.add(o),
        onAuthRequired: () => authCalls++,
        scheduler: (d, cb) {
          // Não dispara sozinho: o teste chama flush() quando quiser.
          final t = Timer(const Duration(days: 1), cb);
          timers.add(t);
          return t;
        },
      );

  Future<DecisionQueue> openQueue([String userId = 'manager-a']) async {
    final q = newQueue();
    await q.open(userId);
    return q;
  }

  PendingDecision decision(String actionId, String orderId, String number,
      {DecisionKind kind = DecisionKind.approve, String? note}) {
    return PendingDecision(
      actionId: actionId,
      orderId: orderId,
      orderNumber: number,
      kind: kind,
      note: note,
      createdAt: clock.now,
    );
  }

  test('offline: a decisão fica salva, não some e não altera o pedido', () async {
    online = false;
    final q = await openQueue();
    await q.enqueue(decision('a-1', 'ord_036', 'PED-2036'));

    await q.flush();

    expect(q.items, hasLength(1));
    expect(q.items.single.state, DecisionState.queued);
    expect(q.items.single.attempts, 1);
    expect(q.items.single.nextAttemptAt, isNotNull);
    expect(confirmed, isEmpty);
    expect((await mock.getOrder('ord_036')).status, OrderStatus.pendingApproval);
  });

  test('restart: a fila sobrevive a um novo processo (mesmo armazenamento)', () async {
    online = false;
    final first = await openQueue();
    await first.enqueue(decision('a-2', 'ord_036', 'PED-2036', note: 'ok'));
    await first.flush();

    final restarted = await openQueue();

    expect(restarted.items.map((d) => d.actionId), ['a-2']);
    expect(restarted.items.single.note, 'ok');
    expect(restarted.items.single.attempts, 1);
  });

  test('duplicate: retries reusam o mesmo actionId e o servidor aplica uma vez', () async {
    api.failures.addAll([const NetworkException(), const ApiException(status: 503, code: 'unavailable', title: 'x')]);
    final q = await openQueue();
    await q.enqueue(decision('dup-1', 'ord_036', 'PED-2036'));
    final stockBefore = (await mock.getOrder('ord_036')).items.single.quantity;

    await q.flush(ignoreBackoff: true); // falha de rede
    await q.flush(ignoreBackoff: true); // 503
    await q.flush(ignoreBackoff: true); // ok

    expect(api.sent, everyElement(endsWith(':dup-1')));
    expect(api.sent, hasLength(3));
    expect(confirmed, hasLength(1));
    expect(q.items, isEmpty);
    // Repetir o mesmo actionId diretamente no servidor não baixa o estoque de novo.
    await mock.approve(id: 'ord_036', actionId: 'dup-1');
    final approvals = (await mock.getOrder('ord_036')).events
        .where((e) => e.type == OrderEventType.approved);
    expect(approvals, hasLength(1));
    expect(stockBefore, 3);
  });

  test('order: decisões saem na ordem de toque', () async {
    final q = await openQueue();
    await q.enqueue(decision('o-1', 'ord_036', 'PED-2036'));
    await q.enqueue(decision('o-2', 'ord_031', 'PED-2031', kind: DecisionKind.reject, note: 'sem motivo'));
    await q.enqueue(decision('o-3', 'ord_033', 'PED-2033'));

    await q.flush();

    expect(api.sent, [
      'approve:ord_036:o-1',
      'reject:ord_031:o-2',
      'approve:ord_033:o-3',
    ]);
    expect(confirmed.map((o) => o.number), ['PED-2036', 'PED-2031', 'PED-2033']);
  });

  test('backoff: nova tentativa só depois do prazo, a menos que a conexão volte', () async {
    online = false;
    final q = await openQueue();
    await q.enqueue(decision('b-1', 'ord_036', 'PED-2036'));
    await q.flush();
    final attemptsAt = q.items.single.nextAttemptAt!;
    expect(attemptsAt.difference(clock.now), DecisionQueue.defaultBackoff(1));

    online = true;
    await q.flush(); // ainda no prazo: não envia
    expect(confirmed, isEmpty);

    await q.flush(ignoreBackoff: true); // reconectou: envia já
    expect(confirmed, hasLength(1));
  });

  test('conflict: invalid_transition vira conflito visível e não some', () async {
    final q = await openQueue();
    // Outro gestor já rejeitou o pedido no servidor enquanto o aparelho estava offline.
    mock.simulateOtherManager('ord_031', DecisionKind.reject);
    await q.enqueue(decision('c-1', 'ord_031', 'PED-2031'));
    await q.enqueue(decision('c-2', 'ord_036', 'PED-2036'));

    await q.flush();

    final conflict = q.items.firstWhere((d) => d.actionId == 'c-1');
    expect(conflict.state, DecisionState.conflict);
    expect(conflict.conflictCode, 'invalid_transition');
    expect(q.conflictCount, 1);
    // Outros pedidos seguem.
    expect(confirmed.map((o) => o.number), ['PED-2036']);
  });

  test('conflict: insufficient_stock (PED-2035, headset sem estoque)', () async {
    final q = await openQueue();
    await q.enqueue(decision('s-1', 'ord_035', 'PED-2035'));
    await q.flush();
    expect(q.items.single.conflictCode, 'insufficient_stock');
    expect(q.items.single.state, DecisionState.conflict);
  });

  test('conflict: a decisão presa segura as seguintes do mesmo pedido; dispensar libera', () async {
    final q = await openQueue();
    mock.simulateOtherManager('ord_031', DecisionKind.approve);
    await q.enqueue(decision('k-1', 'ord_031', 'PED-2031'));
    await q.enqueue(decision('k-2', 'ord_031', 'PED-2031', kind: DecisionKind.reject, note: 'x y'));
    await q.flush();
    expect(api.sent, ['approve:ord_031:k-1']);

    await q.dismiss('k-1');
    // Depois de dispensar, a segunda decisão é enviada e também conflita (o pedido já foi decidido no servidor).
    expect(api.sent, ['approve:ord_031:k-1', 'reject:ord_031:k-2']);
    expect(q.items.single.actionId, 'k-2');
    expect(q.items.single.conflictCode, 'invalid_transition');
  });

  test('401 pausa a fila, pede login e não descarta nada; após login a fila segue', () async {
    final q = await openQueue();
    await q.enqueue(decision('u-1', 'ord_036', 'PED-2036'));
    mock.setToken(null);
    api.setToken(null);

    await q.flush();

    expect(q.paused, isTrue);
    expect(authCalls, 1);
    expect(q.items.single.state, DecisionState.queued);
    expect(confirmed, isEmpty);

    // Sem login novo, nada é enviado.
    await q.flush(ignoreBackoff: true);
    expect(api.sent, hasLength(1));

    final session = await mock.login(email: 'manager@example.com', password: 'demo-password');
    api.setToken(session.token);
    await q.resume();
    expect(confirmed, hasLength(1));
    expect(q.items, isEmpty);
  });

  test('conflito resolvido com "ver pedido atualizado" = descartar; retry reenvia com o mesmo actionId', () async {
    final q = await openQueue();
    mock.simulateOtherManager('ord_031', DecisionKind.reject);
    await q.enqueue(decision('r-1', 'ord_031', 'PED-2031'));
    await q.flush();
    expect(q.conflictCount, 1);

    await q.retryConflict('r-1');
    expect(api.sent.last, 'approve:ord_031:r-1');
    expect(q.items.single.state, DecisionState.conflict);
  });

  test('429 é retentado com o mesmo actionId, como erro de rede', () async {
    api.failures.add(const ApiException(status: 429, code: 'rate_limited', title: 'Muitas tentativas'));
    final q = await openQueue();
    await q.enqueue(decision('rl-1', 'ord_036', 'PED-2036'));
    await q.flush(ignoreBackoff: true);
    // Uma tentativa por rodada: a falha fica na fila com backoff.
    expect(api.sent, hasLength(1));
    expect(q.items.single.state, DecisionState.queued);
    expect(q.items.single.attempts, 1);
    await q.flush(ignoreBackoff: true);
    expect(api.sent, everyElement(endsWith(':rl-1')));
    expect(confirmed, hasLength(1));
  });

  test('offline com ignoreBackoff não entra em laço: uma tentativa por rodada', () async {
    online = false;
    final q = await openQueue();
    await q.enqueue(decision('nl-1', 'ord_036', 'PED-2036'));
    await q.enqueue(decision('nl-2', 'ord_031', 'PED-2031'));
    await q.flush(ignoreBackoff: true);
    expect(api.sent, ['approve:ord_036:nl-1', 'approve:ord_031:nl-2']);
    expect(q.items.map((d) => d.attempts), [1, 1]);
  });

  test('409 action_id_conflict é definitivo: conflito visível, sem retry automático', () async {
    api.failures.add(const ApiException(status: 409, code: 'action_id_conflict', title: 'actionId já usado'));
    final q = await openQueue();
    await q.enqueue(decision('ai-1', 'ord_036', 'PED-2036'));
    await q.flush(ignoreBackoff: true);
    expect(q.items.single.state, DecisionState.conflict);
    expect(q.items.single.conflictCode, 'action_id_conflict');
    await q.flush(ignoreBackoff: true);
    expect(api.sent, hasLength(1));
  });

  test('resposta ilegível não prende a decisão em "enviando": agenda nova tentativa', () async {
    api.failures.add(const FormatException('html no lugar de json'));
    final q = await openQueue();
    await q.enqueue(decision('f-1', 'ord_036', 'PED-2036'));

    await q.flush();
    expect(q.items.single.state, DecisionState.queued);
    expect(q.items.single.nextAttemptAt, isNotNull);

    await q.flush(ignoreBackoff: true);
    expect(api.sent, ['approve:ord_036:f-1', 'approve:ord_036:f-1']);
    expect(q.items, isEmpty);
  });

  test('armazenamento ilegível: abre vazia e guarda uma cópia do conteúdo', () async {
    await store.write(DecisionQueue.storageKeyFor('manager-a'), '[{"actionId":');
    final q = await openQueue();

    expect(q.items, isEmpty);
    expect(await store.read(DecisionQueue.corruptKeyFor('manager-a')), '[{"actionId":');
  });

  test('troca de usuário: a decisão de um não sai com o login do outro', () async {
    online = false;
    final q = await openQueue();
    await q.enqueue(decision('s-1', 'ord_036', 'PED-2036'));
    q.close();

    online = true;
    await q.open('manager-b');
    await q.flush(ignoreBackoff: true);
    expect(q.items, isEmpty);
    expect(api.sent, isEmpty);

    await q.open('manager-a');
    await q.flush(ignoreBackoff: true);
    expect(api.sent, ['approve:ord_036:s-1']);
  });

  test('resposta que chega após a troca de usuário não mexe na fila nova', () async {
    final gate = Completer<void>();
    api.gate = gate.future;
    final q = await openQueue();
    await q.enqueue(decision('g-1', 'ord_036', 'PED-2036'));
    final sending = q.flush();

    await q.open('manager-b');
    await q.enqueue(decision('g-2', 'ord_031', 'PED-2031'));
    gate.complete();
    await sending;

    expect(confirmed, isEmpty);
    expect(q.items.map((d) => d.actionId), ['g-2']);
    // A decisão de A continua salva; reenviar é seguro (mesmo actionId).
    await q.open('manager-a');
    expect(q.items.map((d) => d.actionId), ['g-1']);
  });
}
