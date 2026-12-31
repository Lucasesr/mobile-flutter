/// Modelos do domínio. Espelham contracts/orders.yaml; valores monetários em centavos de BRL.
enum OrderStatus {
  pendingApproval('pending_approval'),
  approved('approved'),
  processing('processing'),
  shipped('shipped'),
  rejected('rejected');

  const OrderStatus(this.wire);

  final String wire;

  bool get isPending => this == pendingApproval;

  static OrderStatus fromWire(String value) {
    for (final s in values) {
      if (s.wire == value) return s;
    }
    throw FormatException('Status desconhecido: $value');
  }
}

enum Role {
  manager,
  seller;

  static Role fromWire(String value) =>
      value == 'manager' ? Role.manager : Role.seller;
}

enum DecisionKind {
  approve,
  reject;

  String get wire => name;
}

enum OrderEventType {
  created,
  approved,
  rejected,
  processing,
  shipped;

  static OrderEventType fromWire(String value) =>
      values.firstWhere((e) => e.name == value,
          orElse: () => throw FormatException('Evento desconhecido: $value'));
}

class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  final String id;
  final String name;
  final String email;
  final Role role;
}

class Customer {
  const Customer({required this.id, required this.name, required this.city});

  final String id;
  final String name;
  final String city;
}

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.sku,
    required this.name,
    required this.quantity,
    required this.unitPriceCents,
  });

  final String productId;
  final String sku;
  final String name;
  final int quantity;
  final int unitPriceCents;
}

class OrderEvent {
  const OrderEvent({
    required this.type,
    required this.at,
    required this.actor,
    required this.note,
  });

  final OrderEventType type;
  final DateTime at;
  final String? actor;
  final String? note;
}

class Order {
  const Order({
    required this.id,
    required this.number,
    required this.status,
    required this.customer,
    required this.items,
    required this.totalCents,
    required this.createdAt,
    required this.events,
  });

  final String id;
  final String number;
  final OrderStatus status;
  final Customer customer;
  final List<OrderItem> items;
  final int totalCents;
  final DateTime createdAt;
  final List<OrderEvent> events;

  /// Data da última decisão humana (approved/rejected), usada em "Decididos".
  DateTime? get lastDecisionAt {
    DateTime? at;
    for (final e in events) {
      if (e.type == OrderEventType.approved || e.type == OrderEventType.rejected) {
        if (at == null || e.at.isAfter(at)) at = e.at;
      }
    }
    return at;
  }
}

class Session {
  const Session({required this.token, required this.user});

  final String token;
  final User user;
}
