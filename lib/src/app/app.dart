import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import 'app_controller.dart';
import 'palette.dart';
import 'router.dart';
import 'theme.dart';
import 'url_params.dart';

/// Idiomas suportados. Tradução ausente quebra os testes (test/unit/l10n_test.dart).
const supportedLocales = [Locale('pt'), Locale('en'), Locale('es')];

class ApprovalsApp extends StatefulWidget {
  const ApprovalsApp({super.key, required this.app, required this.palette});

  final AppController app;
  final DemoPalette palette;

  @override
  State<ApprovalsApp> createState() => _ApprovalsAppState();
}

class _ApprovalsAppState extends State<ApprovalsApp> {
  late final GoRouter _router = buildRouter(widget.app);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.app,
      builder: (context, _) => MaterialApp.router(
        title: 'Aprovações',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(widget.palette),
        locale: widget.app.locale,
        supportedLocales: supportedLocales,
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: _router,
        // A faixa de links da web (web/index.html) fica acima do app: o conteúdo começa abaixo dela.
        builder: (context, child) => Padding(
          padding: EdgeInsets.only(top: webLinkStripInset()),
          child: PhoneFrame(child: child ?? const SizedBox.shrink()),
        ),
      ),
    );
  }
}

/// Em telas largas o app aparece na largura de celular (390 px), centralizado, sem esticar.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child});

  final Widget child;

  static const double width = 390;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= width + 24) return child;
        return ColoredBox(
          color: c.surface2,
          child: Center(
            child: Container(
              width: width,
              height: constraints.maxHeight.clamp(600, 844).toDouble(),
              decoration: BoxDecoration(
                color: c.bg,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: c.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: child,
            ),
          ),
        );
      },
    );
  }
}
