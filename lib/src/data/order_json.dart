import '../domain/models.dart';

/// Conversão do JSON do contrato (Order, User) para o domínio.
Order orderFromJson(Map<String, Object?> j) {
  final customer = j['customer']! as Map<String, Object?>;
  return Order(
    id: j['id']! as String,
    number: j['number']! as String,
    status: OrderStatus.fromWire(j['status']! as String),
    customer: Customer(
      id: customer['id']! as String,
      name: customer['name']! as String,
      city: customer['city']! as String,
    ),
    items: [
      for (final raw in j['items']! as List<Object?>)
        _item(raw! as Map<String, Object?>),
    ],
    totalCents: j['totalCents']! as int,
    createdAt: DateTime.parse(j['createdAt']! as String),
    events: [
      for (final raw in j['events']! as List<Object?>)
        _event(raw! as Map<String, Object?>),
    ],
  );
}

OrderItem _item(Map<String, Object?> j) => OrderItem(
      productId: j['productId']! as String,
      sku: j['sku']! as String,
      name: j['name']! as String,
      quantity: j['quantity']! as int,
      unitPriceCents: j['unitPriceCents']! as int,
    );

OrderEvent _event(Map<String, Object?> j) => OrderEvent(
      type: OrderEventType.fromWire(j['type']! as String),
      at: DateTime.parse(j['at']! as String),
      actor: j['actor'] as String?,
      note: j['note'] as String?,
    );

User userFromJson(Map<String, Object?> j) => User(
      id: j['id']! as String,
      name: j['name']! as String,
      email: j['email']! as String,
      role: Role.fromWire(j['role']! as String),
    );
