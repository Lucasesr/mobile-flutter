import 'package:go_router/go_router.dart';

import '../presentation/login_screen.dart';
import '../presentation/order_detail_screen.dart';
import '../presentation/orders_screen.dart';
import 'app_controller.dart';

/// Rotas com hash (#/orders/PED-...). Recarregar uma rota interna precisa funcionar:
/// a sessão é restaurada do armazenamento antes de decidir entre login e a rota pedida.
GoRouter buildRouter(AppController app) {
  return GoRouter(
    refreshListenable: app,
    initialLocation: '/',
    redirect: (context, state) {
      final atLogin = state.matchedLocation == '/login';
      if (!app.isLoggedIn) return atLogin ? null : '/login';
      if (atLogin) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (c, s) => LoginScreen(app: app)),
      GoRoute(path: '/', builder: (c, s) => OrdersScreen(app: app)),
      GoRoute(
        path: '/orders/:id',
        builder: (c, s) => OrderDetailScreen(app: app, orderId: s.pathParameters['id']!),
      ),
    ],
  );
}
