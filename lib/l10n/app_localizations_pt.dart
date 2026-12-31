// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Aprovações';

  @override
  String get demoBanner => 'Demonstração · dados fictícios';

  @override
  String get backToPortfolio => '← Portfólio';

  @override
  String get loginTitle => 'Entrar como gestor';

  @override
  String get loginSubtitle => 'Aprove ou recuse pedidos, mesmo sem conexão.';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get passwordLabel => 'Senha';

  @override
  String get loginButton => 'Entrar';

  @override
  String get loginInvalid => 'E-mail ou senha incorretos.';

  @override
  String get loginManagerOnly => 'Esta tela é só para gestores.';

  @override
  String get loginDemoHint => 'Demo: manager@example.com · senha demo-password';

  @override
  String get tabPending => 'Pendentes';

  @override
  String get tabRecent => 'Decididos';

  @override
  String get pendingEmpty => 'Nenhum pedido aguardando aprovação.';

  @override
  String get recentEmpty => 'Nenhum pedido decidido ainda.';

  @override
  String get connectionLabel => 'Conexão';

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get offlineHint =>
      'Sem conexão: as decisões ficam salvas neste aparelho.';

  @override
  String queueSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count decisões salvas neste aparelho',
      one: '1 decisão salva neste aparelho',
      zero: 'Nada pendente de envio',
    );
    return '$_temp0';
  }

  @override
  String queueConflictCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conflitos',
      one: '1 conflito',
    );
    return '$_temp0';
  }

  @override
  String get savedOnDevice => 'Salvo neste aparelho';

  @override
  String get confirmedByServer => 'Confirmado pelo servidor';

  @override
  String get conflictBadge => 'Conflito';

  @override
  String get queueTitle => 'Fila de decisões';

  @override
  String get queueEmpty => 'Nenhuma decisão na fila.';

  @override
  String get queueSentTitle => 'Confirmadas nesta sessão';

  @override
  String queueAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tentativas',
      one: '1 tentativa',
    );
    return '$_temp0';
  }

  @override
  String get queueWaiting => 'Aguardando conexão';

  @override
  String get queueSending => 'Enviando';

  @override
  String get queueRetryNow => 'Tentar agora';

  @override
  String get queuePaused => 'Fila pausada: entre de novo para enviar.';

  @override
  String get conflictInvalidTransition =>
      'Outro gestor já decidiu este pedido.';

  @override
  String get conflictInsufficientStock => 'Estoque insuficiente para aprovar.';

  @override
  String get conflictOther => 'O servidor recusou esta decisão.';

  @override
  String get conflictReload => 'Ver pedido atualizado';

  @override
  String get conflictDismiss => 'Descartar';

  @override
  String get approve => 'Aprovar';

  @override
  String get reject => 'Recusar';

  @override
  String get approveTitle => 'Aprovar pedido';

  @override
  String get rejectTitle => 'Recusar pedido';

  @override
  String get noteOptional => 'Observação (opcional)';

  @override
  String get noteRequired => 'Motivo (obrigatório)';

  @override
  String get noteRequiredError =>
      'Informe um motivo com pelo menos 3 caracteres.';

  @override
  String get confirm => 'Confirmar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get decisionSavedNotice =>
      'Salvo neste aparelho. Será enviado quando houver conexão.';

  @override
  String decisionQueuedBadge(String decision) {
    return 'Decisão salva: $decision';
  }

  @override
  String get decisionApprovedLabel => 'aprovar';

  @override
  String get decisionRejectedLabel => 'recusar';

  @override
  String get statusPendingApproval => 'Aguardando aprovação';

  @override
  String get statusApproved => 'Aprovado';

  @override
  String get statusProcessing => 'Em processamento';

  @override
  String get statusShipped => 'Enviado';

  @override
  String get statusRejected => 'Recusado';

  @override
  String get eventCreated => 'Pedido criado';

  @override
  String get eventApproved => 'Aprovado';

  @override
  String get eventRejected => 'Recusado';

  @override
  String get eventProcessing => 'Em processamento';

  @override
  String get eventShipped => 'Enviado';

  @override
  String get actorSystem => 'Automático';

  @override
  String get customerLabel => 'Cliente';

  @override
  String get createdLabel => 'Criado em';

  @override
  String get itemsTitle => 'Itens';

  @override
  String get totalLabel => 'Total';

  @override
  String get historyTitle => 'Histórico';

  @override
  String quantityShort(int count) {
    return '$count un.';
  }

  @override
  String get sessionExpired => 'Sessão expirada. Entre de novo para continuar.';

  @override
  String get logout => 'Sair';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get demoControlsTitle => 'Demonstração: outro gestor';

  @override
  String get demoOtherApproves => 'Outro gestor aprova';

  @override
  String get demoOtherRejects => 'Outro gestor recusa';

  @override
  String get demoOtherHint =>
      'Decide o pedido no servidor fictício, sem avisar o aparelho.';

  @override
  String get orderNotFound => 'Pedido não encontrado.';

  @override
  String get loadError => 'Não foi possível carregar os pedidos.';

  @override
  String get retry => 'Tentar de novo';

  @override
  String orderTitle(String number) {
    return 'Pedido $number';
  }

  @override
  String get syncedNow => 'Atualizado agora';

  @override
  String get loginRateLimited =>
      'Muitas tentativas. Aguarde um pouco e tente de novo.';

  @override
  String get conflictActionIdConflict =>
      'Este envio já foi usado em outra decisão. Descarte e refaça a ação.';

  @override
  String get conflictForbidden => 'Seu usuário não pode decidir este pedido.';

  @override
  String get conflictNotFound => 'Este pedido não existe mais no servidor.';

  @override
  String get conflictValidation => 'O servidor recusou os dados desta decisão.';

  @override
  String truncatedNotice(int count, int total) {
    return 'Mostrando os $count mais recentes de $total.';
  }
}
