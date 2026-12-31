import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/date_symbol_data_local.dart';

import 'src/app/app.dart';
import 'src/app/app_controller.dart';
import 'src/app/config.dart';
import 'src/app/palette.dart';
import 'src/app/url_params.dart';
import 'src/data/http_orders_api.dart';
import 'src/data/mock_orders_api.dart';
import 'src/data/orders_api.dart';
import 'src/data/storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();

  final palettes = PaletteSet.fromJsonString(
      await rootBundle.loadString('assets/palettes.json'));
  final palette = palettes.resolve(bootAttribute('palette'));
  final kv = PrefsKeyValueStore();

  MockOrdersApi? mock;
  final OrdersApi base;
  if (apiMode == 'http') {
    base = HttpOrdersApi(baseUrl: apiBase);
  } else {
    final fixture = jsonDecode(await rootBundle.loadString('assets/fixtures/orders.json'))
        as Map<String, Object?>;
    mock = MockOrdersApi.fromFixture(fixture);
    base = mock;
  }

  late final AppController controller;
  // A conexão é simulada pelo interruptor do app, não pelo sistema.
  final api = SwitchableOrdersApi(base, online: () => controller.online);
  controller = AppController(
    api: api,
    tokenStore: SecureTokenStore(),
    kv: kv,
    mock: mock,
  );
  final savedLang = await kv.read(AppController.localeKey);
  controller.applyInitialLocale(
      Locale(bootAttribute('lang') ?? savedLang ?? 'pt'));
  await controller.start();

  runApp(ApprovalsApp(app: controller, palette: palette));
}
