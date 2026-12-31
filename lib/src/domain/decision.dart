import 'models.dart';

enum DecisionState {
  /// Salva no aparelho, aguardando envio (ou nova tentativa).
  queued,
  /// Requisição em andamento.
  sending,
  /// O servidor recusou (409, 403, 404, 422). Fica visível até o usuário resolver.
  conflict;

  static DecisionState fromWire(String value) =>
      values.firstWhere((s) => s.name == value, orElse: () => queued);
}

/// Decisão tomada offline ou ainda não confirmada. [actionId] é gerado no toque
/// e reenviado idêntico em cada tentativa, para o servidor não duplicar o efeito.
class PendingDecision {
  const PendingDecision({
    required this.actionId,
    required this.orderId,
    required this.orderNumber,
    required this.kind,
    required this.note,
    required this.createdAt,
    this.attempts = 0,
    this.state = DecisionState.queued,
    this.conflictCode,
    this.nextAttemptAt,
  });

  factory PendingDecision.fromJson(Map<String, Object?> json) {
    return PendingDecision(
      actionId: json['actionId']! as String,
      orderId: json['orderId']! as String,
      orderNumber: json['orderNumber']! as String,
      kind: DecisionKind.values.byName(json['kind']! as String),
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['createdAt']! as String),
      attempts: (json['attempts'] as int?) ?? 0,
      // Um envio interrompido por fechar o app volta a ser "salvo".
      state: _restoredState(json['state'] as String?),
      conflictCode: json['conflictCode'] as String?,
      nextAttemptAt: json['nextAttemptAt'] == null
          ? null
          : DateTime.parse(json['nextAttemptAt']! as String),
    );
  }

  /// Um envio interrompido por fechar o app volta a ser "salvo".
  static DecisionState _restoredState(String? wire) {
    final s = DecisionState.fromWire(wire ?? 'queued');
    return s == DecisionState.sending ? DecisionState.queued : s;
  }

  final String actionId;
  final String orderId;
  final String orderNumber;
  final DecisionKind kind;
  final String? note;
  final DateTime createdAt;
  final int attempts;
  final DecisionState state;
  final String? conflictCode;
  final DateTime? nextAttemptAt;

  PendingDecision copyWith({
    int? attempts,
    DecisionState? state,
    String? conflictCode,
    DateTime? nextAttemptAt,
    bool clearNextAttempt = false,
    bool clearConflict = false,
  }) {
    return PendingDecision(
      actionId: actionId,
      orderId: orderId,
      orderNumber: orderNumber,
      kind: kind,
      note: note,
      createdAt: createdAt,
      attempts: attempts ?? this.attempts,
      state: state ?? this.state,
      conflictCode: clearConflict ? null : (conflictCode ?? this.conflictCode),
      nextAttemptAt:
          clearNextAttempt ? null : (nextAttemptAt ?? this.nextAttemptAt),
    );
  }

  Map<String, Object?> toJson() => {
        'actionId': actionId,
        'orderId': orderId,
        'orderNumber': orderNumber,
        'kind': kind.wire,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
        'attempts': attempts,
        'state': state.name,
        'conflictCode': conflictCode,
        'nextAttemptAt': nextAttemptAt?.toIso8601String(),
      };
}
