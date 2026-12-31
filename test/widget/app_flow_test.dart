import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mobile_flutter_demo/src/app/app.dart';
import 'package:mobile_flutter_demo/src/app/app_controller.dart';
import 'package:mobile_flutter_demo/src/app/palette.dart';
import 'package:mobile_flutter_demo/src/data/orders_api.dart';
import 'package:mobile_flutter_demo/src/data/storage.dart';
import 'package:mobile_flutter_demo/src/domain/decision.dart';
import 'package:mobile_flutter_demo/src/domain/models.dart';

import '../support/fixtures.dart';

Future<AppController> _boot(WidgetTester tester) async {
  final mock = newMock();
  late AppController controller;
  final api = SwitchableOrdersApi(mock, online: () => controller.online);
  controller = AppController(
    api: api,
    tokenStore: MemoryTokenStore(),
    kv: MemoryKeyValueStore(),
    mock: mock,
  );
  await controller.start();
  // Leitura real de arquivo precisa sair da zona falsa do testWidgets.
  await tester.runAsync(() => initializeDateFormatting());
  final paletteText = await tester.runAsync(() => _readAsset('assets/palettes.json'));
  final palettes = PaletteSet.fromJsonString(paletteText!);
  await tester.pumpWidget(ApprovalsApp(app: controller, palette: palettes.resolve(null)));
  await tester.pumpAndSettle();
  return controller;
}

Future<String> _readAsset(String path) => File(path).readAsString();

void main() {
  testWidgets('offline: aprova, vê "salvo neste aparelho", reconecta e sincroniza', (tester) async {
    tester.view.physicalSize = const Size(390 * 2, 800 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final app = await _boot(tester);
    expect(find.text('Entrar como gestor'), findsOneWidget);

    await app.login('manager@example.com', 'demo-password');
    await tester.pumpAndSettle();
    expect(find.textContaining('PED-2036'), findsOneWidget);

    // Desliga a conexão pelo interruptor visível.
    await tester.tap(find.byKey(const ValueKey('connection-switch')));
    await tester.pumpAndSettle();
    expect(app.online, isFalse);

    await tester.tap(find.textContaining('PED-2036').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('approve-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('decision-confirm')));
    await tester.pumpAndSettle();

    expect(find.text('Salvo neste aparelho'), findsWidgets);
    expect(app.queue.items, hasLength(1));
    expect(app.queue.items.single.state, DecisionState.queued);
    // Ainda não confirmado pelo servidor: o pedido continua pendente no cache.
    expect(app.orderById('ord_036')!.status, OrderStatus.pendingApproval);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('connection-switch')));
    await tester.pumpAndSettle();

    expect(app.queue.items, isEmpty);
    expect(app.orderById('ord_036')!.status, isNot(OrderStatus.pendingApproval));
    expect(app.confirmations, hasLength(1));
  });

  testWidgets('recusar exige motivo', (tester) async {
    final app = await _boot(tester);
    await app.login('manager@example.com', 'demo-password');
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('PED-2036').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reject-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('decision-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Informe um motivo com pelo menos 3 caracteres.'), findsOneWidget);
    expect(app.queue.items, isEmpty);
  });

  testWidgets('layout de 360 px sem estouro na lista e no detalhe', (tester) async {
    tester.view.physicalSize = const Size(360 * 2, 780 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final app = await _boot(tester);
    await app.login('manager@example.com', 'demo-password');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.textContaining('PED-2036').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
