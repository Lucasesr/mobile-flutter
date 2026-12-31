import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aprovações'**
  String get appTitle;

  /// No description provided for @demoBanner.
  ///
  /// In pt, this message translates to:
  /// **'Demonstração · dados fictícios'**
  String get demoBanner;

  /// No description provided for @backToPortfolio.
  ///
  /// In pt, this message translates to:
  /// **'← Portfólio'**
  String get backToPortfolio;

  /// No description provided for @loginTitle.
  ///
  /// In pt, this message translates to:
  /// **'Entrar como gestor'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Aprove ou recuse pedidos, mesmo sem conexão.'**
  String get loginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In pt, this message translates to:
  /// **'E-mail'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In pt, this message translates to:
  /// **'Senha'**
  String get passwordLabel;

  /// No description provided for @loginButton.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get loginButton;

  /// No description provided for @loginInvalid.
  ///
  /// In pt, this message translates to:
  /// **'E-mail ou senha incorretos.'**
  String get loginInvalid;

  /// No description provided for @loginManagerOnly.
  ///
  /// In pt, this message translates to:
  /// **'Esta tela é só para gestores.'**
  String get loginManagerOnly;

  /// No description provided for @loginDemoHint.
  ///
  /// In pt, this message translates to:
  /// **'Demo: manager@example.com · senha demo-password'**
  String get loginDemoHint;

  /// No description provided for @tabPending.
  ///
  /// In pt, this message translates to:
  /// **'Pendentes'**
  String get tabPending;

  /// No description provided for @tabRecent.
  ///
  /// In pt, this message translates to:
  /// **'Decididos'**
  String get tabRecent;

  /// No description provided for @pendingEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum pedido aguardando aprovação.'**
  String get pendingEmpty;

  /// No description provided for @recentEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum pedido decidido ainda.'**
  String get recentEmpty;

  /// No description provided for @connectionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Conexão'**
  String get connectionLabel;

  /// No description provided for @online.
  ///
  /// In pt, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In pt, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @offlineHint.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão: as decisões ficam salvas neste aparelho.'**
  String get offlineHint;

  /// No description provided for @queueSummary.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nada pendente de envio} =1{1 decisão salva neste aparelho} other{{count} decisões salvas neste aparelho}}'**
  String queueSummary(int count);

  /// No description provided for @queueConflictCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 conflito} other{{count} conflitos}}'**
  String queueConflictCount(int count);

  /// No description provided for @savedOnDevice.
  ///
  /// In pt, this message translates to:
  /// **'Salvo neste aparelho'**
  String get savedOnDevice;

  /// No description provided for @confirmedByServer.
  ///
  /// In pt, this message translates to:
  /// **'Confirmado pelo servidor'**
  String get confirmedByServer;

  /// No description provided for @conflictBadge.
  ///
  /// In pt, this message translates to:
  /// **'Conflito'**
  String get conflictBadge;

  /// No description provided for @queueTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fila de decisões'**
  String get queueTitle;

  /// No description provided for @queueEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma decisão na fila.'**
  String get queueEmpty;

  /// No description provided for @queueSentTitle.
  ///
  /// In pt, this message translates to:
  /// **'Confirmadas nesta sessão'**
  String get queueSentTitle;

  /// No description provided for @queueAttempts.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 tentativa} other{{count} tentativas}}'**
  String queueAttempts(int count);

  /// No description provided for @queueWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando conexão'**
  String get queueWaiting;

  /// No description provided for @queueSending.
  ///
  /// In pt, this message translates to:
  /// **'Enviando'**
  String get queueSending;

  /// No description provided for @queueRetryNow.
  ///
  /// In pt, this message translates to:
  /// **'Tentar agora'**
  String get queueRetryNow;

  /// No description provided for @queuePaused.
  ///
  /// In pt, this message translates to:
  /// **'Fila pausada: entre de novo para enviar.'**
  String get queuePaused;

  /// No description provided for @conflictInvalidTransition.
  ///
  /// In pt, this message translates to:
  /// **'Outro gestor já decidiu este pedido.'**
  String get conflictInvalidTransition;

  /// No description provided for @conflictInsufficientStock.
  ///
  /// In pt, this message translates to:
  /// **'Estoque insuficiente para aprovar.'**
  String get conflictInsufficientStock;

  /// No description provided for @conflictOther.
  ///
  /// In pt, this message translates to:
  /// **'O servidor recusou esta decisão.'**
  String get conflictOther;

  /// No description provided for @conflictReload.
  ///
  /// In pt, this message translates to:
  /// **'Ver pedido atualizado'**
  String get conflictReload;

  /// No description provided for @conflictDismiss.
  ///
  /// In pt, this message translates to:
  /// **'Descartar'**
  String get conflictDismiss;

  /// No description provided for @approve.
  ///
  /// In pt, this message translates to:
  /// **'Aprovar'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In pt, this message translates to:
  /// **'Recusar'**
  String get reject;

  /// No description provided for @approveTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aprovar pedido'**
  String get approveTitle;

  /// No description provided for @rejectTitle.
  ///
  /// In pt, this message translates to:
  /// **'Recusar pedido'**
  String get rejectTitle;

  /// No description provided for @noteOptional.
  ///
  /// In pt, this message translates to:
  /// **'Observação (opcional)'**
  String get noteOptional;

  /// No description provided for @noteRequired.
  ///
  /// In pt, this message translates to:
  /// **'Motivo (obrigatório)'**
  String get noteRequired;

  /// No description provided for @noteRequiredError.
  ///
  /// In pt, this message translates to:
  /// **'Informe um motivo com pelo menos 3 caracteres.'**
  String get noteRequiredError;

  /// No description provided for @confirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// No description provided for @cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @decisionSavedNotice.
  ///
  /// In pt, this message translates to:
  /// **'Salvo neste aparelho. Será enviado quando houver conexão.'**
  String get decisionSavedNotice;

  /// No description provided for @decisionQueuedBadge.
  ///
  /// In pt, this message translates to:
  /// **'Decisão salva: {decision}'**
  String decisionQueuedBadge(String decision);

  /// No description provided for @decisionApprovedLabel.
  ///
  /// In pt, this message translates to:
  /// **'aprovar'**
  String get decisionApprovedLabel;

  /// No description provided for @decisionRejectedLabel.
  ///
  /// In pt, this message translates to:
  /// **'recusar'**
  String get decisionRejectedLabel;

  /// No description provided for @statusPendingApproval.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando aprovação'**
  String get statusPendingApproval;

  /// No description provided for @statusApproved.
  ///
  /// In pt, this message translates to:
  /// **'Aprovado'**
  String get statusApproved;

  /// No description provided for @statusProcessing.
  ///
  /// In pt, this message translates to:
  /// **'Em processamento'**
  String get statusProcessing;

  /// No description provided for @statusShipped.
  ///
  /// In pt, this message translates to:
  /// **'Enviado'**
  String get statusShipped;

  /// No description provided for @statusRejected.
  ///
  /// In pt, this message translates to:
  /// **'Recusado'**
  String get statusRejected;

  /// No description provided for @eventCreated.
  ///
  /// In pt, this message translates to:
  /// **'Pedido criado'**
  String get eventCreated;

  /// No description provided for @eventApproved.
  ///
  /// In pt, this message translates to:
  /// **'Aprovado'**
  String get eventApproved;

  /// No description provided for @eventRejected.
  ///
  /// In pt, this message translates to:
  /// **'Recusado'**
  String get eventRejected;

  /// No description provided for @eventProcessing.
  ///
  /// In pt, this message translates to:
  /// **'Em processamento'**
  String get eventProcessing;

  /// No description provided for @eventShipped.
  ///
  /// In pt, this message translates to:
  /// **'Enviado'**
  String get eventShipped;

  /// No description provided for @actorSystem.
  ///
  /// In pt, this message translates to:
  /// **'Automático'**
  String get actorSystem;

  /// No description provided for @customerLabel.
  ///
  /// In pt, this message translates to:
  /// **'Cliente'**
  String get customerLabel;

  /// No description provided for @createdLabel.
  ///
  /// In pt, this message translates to:
  /// **'Criado em'**
  String get createdLabel;

  /// No description provided for @itemsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Itens'**
  String get itemsTitle;

  /// No description provided for @totalLabel.
  ///
  /// In pt, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @historyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Histórico'**
  String get historyTitle;

  /// No description provided for @quantityShort.
  ///
  /// In pt, this message translates to:
  /// **'{count} un.'**
  String quantityShort(int count);

  /// No description provided for @sessionExpired.
  ///
  /// In pt, this message translates to:
  /// **'Sessão expirada. Entre de novo para continuar.'**
  String get sessionExpired;

  /// No description provided for @logout.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get logout;

  /// No description provided for @languageLabel.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get languageLabel;

  /// No description provided for @demoControlsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Demonstração: outro gestor'**
  String get demoControlsTitle;

  /// No description provided for @demoOtherApproves.
  ///
  /// In pt, this message translates to:
  /// **'Outro gestor aprova'**
  String get demoOtherApproves;

  /// No description provided for @demoOtherRejects.
  ///
  /// In pt, this message translates to:
  /// **'Outro gestor recusa'**
  String get demoOtherRejects;

  /// No description provided for @demoOtherHint.
  ///
  /// In pt, this message translates to:
  /// **'Decide o pedido no servidor fictício, sem avisar o aparelho.'**
  String get demoOtherHint;

  /// No description provided for @orderNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Pedido não encontrado.'**
  String get orderNotFound;

  /// No description provided for @loadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os pedidos.'**
  String get loadError;

  /// No description provided for @retry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get retry;

  /// No description provided for @orderTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pedido {number}'**
  String orderTitle(String number);

  /// No description provided for @syncedNow.
  ///
  /// In pt, this message translates to:
  /// **'Atualizado agora'**
  String get syncedNow;

  /// No description provided for @loginRateLimited.
  ///
  /// In pt, this message translates to:
  /// **'Muitas tentativas. Aguarde um pouco e tente de novo.'**
  String get loginRateLimited;

  /// No description provided for @conflictActionIdConflict.
  ///
  /// In pt, this message translates to:
  /// **'Este envio já foi usado em outra decisão. Descarte e refaça a ação.'**
  String get conflictActionIdConflict;

  /// No description provided for @conflictForbidden.
  ///
  /// In pt, this message translates to:
  /// **'Seu usuário não pode decidir este pedido.'**
  String get conflictForbidden;

  /// No description provided for @conflictNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Este pedido não existe mais no servidor.'**
  String get conflictNotFound;

  /// No description provided for @conflictValidation.
  ///
  /// In pt, this message translates to:
  /// **'O servidor recusou os dados desta decisão.'**
  String get conflictValidation;

  /// No description provided for @truncatedNotice.
  ///
  /// In pt, this message translates to:
  /// **'Mostrando os {count} mais recentes de {total}.'**
  String truncatedNotice(int count, int total);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
