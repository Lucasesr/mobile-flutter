import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/orders_api.dart';
import '../data/storage.dart';
import '../domain/decision.dart';
import '../domain/errors.dart';
import '../domain/models.dart';

typedef Scheduler = Timer Function(Duration delay, void Function() callback);

/// Fila persistente de decisões. Regras:
/// - envia em ordem; um pedido com decisão presa (conflito ou aguardando retry) segura as decisões seguintes do mesmo pedido;
/// - erro de rede ou 5xx: nova tentativa com backoff, sempre com o mesmo actionId;
/// - 401: pausa a fila e chama [onAuthRequired]; nada é descartado;
/// - falha inesperada (ex.: resposta ilegível): também espera e tenta de novo, nunca fica presa em "enviando";
/// - cada usuário tem a sua fila: uma decisão nunca sai com o login de outra pessoa;
/// - 409/403/404/422: vira conflito visível, resolvido pelo usuário (ver [retryConflict], [dismiss]).
class DecisionQueue extends ChangeNotifier {
  DecisionQueue({
    required OrdersApi api,
    required KeyValueStore store,
    required this.onConfirmed,
    required this.onAuthRequired,
    Duration Function(int attempt)? backoff,
    DateTime Function()? now,
    Scheduler? scheduler,
  })  : _api = api,
        _store = store,
        _backoff = backoff ?? defaultBackoff,
        _now = now ?? DateTime.now,
        _schedule = scheduler ?? _defaultScheduler;

  static const _keyPrefix = 'portfolio.mobile.queue.v1';
  static String storageKeyFor(String userId) => '$_keyPrefix.$userId';

  /// Cópia do conteúdo ilegível, para não apagar em silêncio o que o usuário decidiu.
  static String corruptKeyFor(String userId) => '${storageKeyFor(userId)}.corrupt';

  /// 2 s, 4 s, 8 s ... até 30 s.
  static Duration defaultBackoff(int attempt) {
    final seconds = 2 << (attempt - 1).clamp(0, 4);
    return Duration(seconds: seconds.clamp(2, 30));
  }

  static Timer _defaultScheduler(Duration delay, void Function() callback) =>
      Timer(delay, callback);

  final OrdersApi _api;
  final KeyValueStore _store;
  final Duration Function(int attempt) _backoff;
  final DateTime Function() _now;
  final Scheduler _schedule;

  /// Chamado após 200: o pedido confirmado pelo servidor.
  final void Function(Order order, PendingDecision decision) onConfirmed;

  /// Chamado no 401: a interface deve pedir login.
  final void Function() onAuthRequired;

  List<PendingDecision> _items = const [];
  bool _paused = false;
  bool _flushing = false;
  String? _userId;

  /// Muda a cada abertura ou fechamento: resposta de uma sessão anterior é ignorada.
  int _session = 0;
  Timer? _retryTimer;

  List<PendingDecision> get items => List.unmodifiable(_items);
  bool get paused => _paused;
  int get conflictCount =>
      _items.where((d) => d.state == DecisionState.conflict).length;

  /// Decisões ainda não confirmadas para [orderId] (para a UI mostrar "salvo neste aparelho").
  PendingDecision? pendingFor(String orderId) {
    for (final d in _items) {
      if (d.orderId == orderId && d.state != DecisionState.conflict) return d;
    }
    return null;
  }

  /// Abre a fila de [userId]. Conteúdo ilegível é guardado à parte e a fila começa vazia.
  Future<void> open(String userId) async {
    close();
    final session = _session;
    _userId = userId;
    final raw = await _store.read(storageKeyFor(userId));
    if (raw == null || session != _session) return;
    try {
      final list = jsonDecode(raw) as List<Object?>;
      _items = [
        for (final e in list) PendingDecision.fromJson(e! as Map<String, Object?>),
      ];
    } catch (_) {
      await _store.write(corruptKeyFor(userId), raw);
    }
    notifyListeners();
  }

  /// Fecha a fila ao sair. O que está salvo continua no aparelho, para o próximo login do mesmo usuário.
  void close() {
    stop();
    _session++;
    _userId = null;
    _items = const [];
    _paused = false;
    _flushing = false;
  }

  Future<void> enqueue(PendingDecision decision) async {
    _items = [..._items, decision];
    await _persist();
    notifyListeners();
  }

  /// Envia o que for possível agora. Não reentra: chamadas concorrentes são ignoradas.
  /// [ignoreBackoff] é usado ao reconectar: envia já, sem esperar a próxima tentativa.
  Future<void> flush({bool ignoreBackoff = false}) async {
    if (_userId == null || _paused || _flushing) return;
    _flushing = true;
    final session = _session;
    // Cada decisão é tentada no máximo uma vez por rodada: falha na rodada espera a próxima.
    final tried = <String>{};
    try {
      while (true) {
        final next = _nextEligible(ignoreBackoff: ignoreBackoff, tried: tried);
        if (next == null) break;
        tried.add(next.actionId);
        await _send(next, session);
        if (session != _session || _paused) break;
      }
    } finally {
      if (session == _session) {
        _flushing = false;
        _scheduleRetry();
        notifyListeners();
      }
    }
  }

  /// Retoma após novo login.
  Future<void> resume() async {
    _paused = false;
    notifyListeners();
    await flush(ignoreBackoff: true);
  }

  /// Conflito resolvido: tenta de novo com o mesmo actionId (o servidor responde o mesmo resultado se já aplicado).
  Future<void> retryConflict(String actionId) async {
    _update(actionId, (d) => d.copyWith(
          state: DecisionState.queued,
          clearConflict: true,
          clearNextAttempt: true,
        ));
    await _persist();
    notifyListeners();
    await flush();
  }

  Future<void> dismiss(String actionId) async {
    _items = _items.where((d) => d.actionId != actionId).toList();
    await _persist();
    notifyListeners();
    await flush();
  }

  /// Cancela a próxima tentativa agendada, sem apagar nada.
  void stop() {
    _retryTimer?.cancel();
    _retryTimer = null;
  }

  PendingDecision? _nextEligible({required bool ignoreBackoff, required Set<String> tried}) {
    final blocked = <String>{};
    final now = _now();
    for (final d in _items) {
      if (blocked.contains(d.orderId)) continue;
      if (tried.contains(d.actionId)) {
        blocked.add(d.orderId);
        continue;
      }
      if (d.state == DecisionState.conflict) {
        blocked.add(d.orderId);
        continue;
      }
      if (!ignoreBackoff && d.nextAttemptAt != null && d.nextAttemptAt!.isAfter(now)) {
        blocked.add(d.orderId);
        continue;
      }
      return d;
    }
    return null;
  }

  Future<void> _send(PendingDecision d, int session) async {
    _update(d.actionId, (x) => x.copyWith(state: DecisionState.sending));
    notifyListeners();
    try {
      final order = switch (d.kind) {
        DecisionKind.approve => await _api.approve(
            id: d.orderId, actionId: d.actionId, note: d.note),
        DecisionKind.reject => await _api.reject(
            id: d.orderId, actionId: d.actionId, note: d.note ?? ''),
      };
      if (session != _session) return;
      _items = _items.where((x) => x.actionId != d.actionId).toList();
      await _persist();
      onConfirmed(order, d);
    } on ApiException catch (e) {
      if (session != _session) return;
      if (e.isUnauthorized) {
        _update(d.actionId, (x) => x.copyWith(state: DecisionState.queued));
        _paused = true;
        await _persist();
        onAuthRequired();
      } else if (e.isServerError || e.status == 429) {
        await _retryLater(d);
      } else {
        _update(d.actionId, (x) => x.copyWith(
              state: DecisionState.conflict,
              conflictCode: e.code,
            ));
        await _persist();
      }
    } catch (_) {
      // Rede fora do ar ou resposta ilegível: não se sabe se o servidor aplicou.
      // Repetir é seguro, porque o actionId é o mesmo.
      if (session != _session) return;
      await _retryLater(d);
    }
  }

  Future<void> _retryLater(PendingDecision d) async {
    final attempts = d.attempts + 1;
    final at = _now().add(_backoff(attempts));
    _update(d.actionId, (x) => x.copyWith(
          state: DecisionState.queued,
          attempts: attempts,
          nextAttemptAt: at,
        ));
    await _persist();
  }

  void _update(String actionId, PendingDecision Function(PendingDecision) fn) {
    _items = [for (final d in _items) d.actionId == actionId ? fn(d) : d];
  }

  void _scheduleRetry() {
    _retryTimer?.cancel();
    _retryTimer = null;
    if (_paused) return;
    DateTime? earliest;
    for (final d in _items) {
      final at = d.nextAttemptAt;
      if (d.state == DecisionState.queued && at != null) {
        if (earliest == null || at.isBefore(earliest)) earliest = at;
      }
    }
    if (earliest == null) return;
    final delay = earliest.difference(_now());
    _retryTimer = _schedule(delay.isNegative ? Duration.zero : delay, () {
      flush();
    });
  }

  Future<void> _persist() async {
    final userId = _userId;
    if (userId == null) return;
    await _store.write(
      storageKeyFor(userId),
      jsonEncode([for (final d in _items) d.toJson()]),
    );
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
