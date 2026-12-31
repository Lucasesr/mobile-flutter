// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Aprobaciones';

  @override
  String get demoBanner => 'Demostración · datos ficticios';

  @override
  String get backToPortfolio => '← Portafolio';

  @override
  String get loginTitle => 'Entrar como gerente';

  @override
  String get loginSubtitle =>
      'Aprueba o rechaza pedidos, incluso sin conexión.';

  @override
  String get emailLabel => 'Correo electrónico';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get loginButton => 'Entrar';

  @override
  String get loginInvalid => 'Correo o contraseña incorrectos.';

  @override
  String get loginManagerOnly => 'Esta pantalla es solo para gerentes.';

  @override
  String get loginDemoHint =>
      'Demo: manager@example.com · contraseña demo-password';

  @override
  String get tabPending => 'Pendientes';

  @override
  String get tabRecent => 'Decididos';

  @override
  String get pendingEmpty => 'Ningún pedido espera aprobación.';

  @override
  String get recentEmpty => 'Ningún pedido decidido todavía.';

  @override
  String get connectionLabel => 'Conexión';

  @override
  String get online => 'En línea';

  @override
  String get offline => 'Sin conexión';

  @override
  String get offlineHint =>
      'Sin conexión: las decisiones quedan guardadas en este dispositivo.';

  @override
  String queueSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count decisiones guardadas en este dispositivo',
      one: '1 decisión guardada en este dispositivo',
      zero: 'Nada pendiente de envío',
    );
    return '$_temp0';
  }

  @override
  String queueConflictCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conflictos',
      one: '1 conflicto',
    );
    return '$_temp0';
  }

  @override
  String get savedOnDevice => 'Guardado en este dispositivo';

  @override
  String get confirmedByServer => 'Confirmado por el servidor';

  @override
  String get conflictBadge => 'Conflicto';

  @override
  String get queueTitle => 'Cola de decisiones';

  @override
  String get queueEmpty => 'No hay decisiones en la cola.';

  @override
  String get queueSentTitle => 'Confirmadas en esta sesión';

  @override
  String queueAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count intentos',
      one: '1 intento',
    );
    return '$_temp0';
  }

  @override
  String get queueWaiting => 'Esperando conexión';

  @override
  String get queueSending => 'Enviando';

  @override
  String get queueRetryNow => 'Intentar ahora';

  @override
  String get queuePaused =>
      'Cola en pausa: inicia sesión de nuevo para enviar.';

  @override
  String get conflictInvalidTransition =>
      'Otro gerente ya decidió este pedido.';

  @override
  String get conflictInsufficientStock => 'Stock insuficiente para aprobar.';

  @override
  String get conflictOther => 'El servidor rechazó esta decisión.';

  @override
  String get conflictReload => 'Ver pedido actualizado';

  @override
  String get conflictDismiss => 'Descartar';

  @override
  String get approve => 'Aprobar';

  @override
  String get reject => 'Rechazar';

  @override
  String get approveTitle => 'Aprobar pedido';

  @override
  String get rejectTitle => 'Rechazar pedido';

  @override
  String get noteOptional => 'Nota (opcional)';

  @override
  String get noteRequired => 'Motivo (obligatorio)';

  @override
  String get noteRequiredError => 'Escribe un motivo de al menos 3 caracteres.';

  @override
  String get confirm => 'Confirmar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get decisionSavedNotice =>
      'Guardado en este dispositivo. Se enviará cuando haya conexión.';

  @override
  String decisionQueuedBadge(String decision) {
    return 'Decisión guardada: $decision';
  }

  @override
  String get decisionApprovedLabel => 'aprobar';

  @override
  String get decisionRejectedLabel => 'rechazar';

  @override
  String get statusPendingApproval => 'Esperando aprobación';

  @override
  String get statusApproved => 'Aprobado';

  @override
  String get statusProcessing => 'En procesamiento';

  @override
  String get statusShipped => 'Enviado';

  @override
  String get statusRejected => 'Rechazado';

  @override
  String get eventCreated => 'Pedido creado';

  @override
  String get eventApproved => 'Aprobado';

  @override
  String get eventRejected => 'Rechazado';

  @override
  String get eventProcessing => 'En procesamiento';

  @override
  String get eventShipped => 'Enviado';

  @override
  String get actorSystem => 'Automático';

  @override
  String get customerLabel => 'Cliente';

  @override
  String get createdLabel => 'Creado el';

  @override
  String get itemsTitle => 'Artículos';

  @override
  String get totalLabel => 'Total';

  @override
  String get historyTitle => 'Historial';

  @override
  String quantityShort(int count) {
    return '$count u.';
  }

  @override
  String get sessionExpired =>
      'Sesión expirada. Inicia sesión de nuevo para continuar.';

  @override
  String get logout => 'Salir';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get demoControlsTitle => 'Demostración: otro gerente';

  @override
  String get demoOtherApproves => 'Otro gerente aprueba';

  @override
  String get demoOtherRejects => 'Otro gerente rechaza';

  @override
  String get demoOtherHint =>
      'Decide el pedido en el servidor ficticio, sin avisar a este dispositivo.';

  @override
  String get orderNotFound => 'Pedido no encontrado.';

  @override
  String get loadError => 'No se pudieron cargar los pedidos.';

  @override
  String get retry => 'Intentar de nuevo';

  @override
  String orderTitle(String number) {
    return 'Pedido $number';
  }

  @override
  String get syncedNow => 'Actualizado ahora';

  @override
  String get loginRateLimited =>
      'Demasiados intentos. Espera un momento y vuelve a intentarlo.';

  @override
  String get conflictActionIdConflict =>
      'Este identificador ya se usó en otra decisión. Descártala y repite la acción.';

  @override
  String get conflictForbidden => 'Tu usuario no puede decidir este pedido.';

  @override
  String get conflictNotFound => 'Este pedido ya no existe en el servidor.';

  @override
  String get conflictValidation =>
      'El servidor rechazó los datos de esta decisión.';

  @override
  String truncatedNotice(int count, int total) {
    return 'Mostrando los $count más recientes de $total.';
  }
}
