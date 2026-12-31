// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Approvals';

  @override
  String get demoBanner => 'Demo · fictional data';

  @override
  String get backToPortfolio => '← Portfolio';

  @override
  String get loginTitle => 'Sign in as manager';

  @override
  String get loginSubtitle => 'Approve or reject orders, even offline.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginInvalid => 'Wrong email or password.';

  @override
  String get loginManagerOnly => 'This screen is for managers only.';

  @override
  String get loginDemoHint =>
      'Demo: manager@example.com · password demo-password';

  @override
  String get tabPending => 'Pending';

  @override
  String get tabRecent => 'Decided';

  @override
  String get pendingEmpty => 'No orders waiting for approval.';

  @override
  String get recentEmpty => 'No orders decided yet.';

  @override
  String get connectionLabel => 'Connection';

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get offlineHint => 'No connection: decisions are kept on this device.';

  @override
  String queueSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count decisions saved on this device',
      one: '1 decision saved on this device',
      zero: 'Nothing waiting to send',
    );
    return '$_temp0';
  }

  @override
  String queueConflictCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conflicts',
      one: '1 conflict',
    );
    return '$_temp0';
  }

  @override
  String get savedOnDevice => 'Saved on this device';

  @override
  String get confirmedByServer => 'Confirmed by server';

  @override
  String get conflictBadge => 'Conflict';

  @override
  String get queueTitle => 'Decision queue';

  @override
  String get queueEmpty => 'No decisions in the queue.';

  @override
  String get queueSentTitle => 'Confirmed this session';

  @override
  String queueAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attempts',
      one: '1 attempt',
    );
    return '$_temp0';
  }

  @override
  String get queueWaiting => 'Waiting for connection';

  @override
  String get queueSending => 'Sending';

  @override
  String get queueRetryNow => 'Try now';

  @override
  String get queuePaused => 'Queue paused: sign in again to send.';

  @override
  String get conflictInvalidTransition =>
      'Another manager has already decided this order.';

  @override
  String get conflictInsufficientStock => 'Not enough stock to approve.';

  @override
  String get conflictOther => 'The server rejected this decision.';

  @override
  String get conflictReload => 'View updated order';

  @override
  String get conflictDismiss => 'Dismiss';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get approveTitle => 'Approve order';

  @override
  String get rejectTitle => 'Reject order';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get noteRequired => 'Reason (required)';

  @override
  String get noteRequiredError => 'Enter a reason with at least 3 characters.';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => 'Cancel';

  @override
  String get decisionSavedNotice =>
      'Saved on this device. It will be sent when there is a connection.';

  @override
  String decisionQueuedBadge(String decision) {
    return 'Decision saved: $decision';
  }

  @override
  String get decisionApprovedLabel => 'approve';

  @override
  String get decisionRejectedLabel => 'reject';

  @override
  String get statusPendingApproval => 'Awaiting approval';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusProcessing => 'Processing';

  @override
  String get statusShipped => 'Shipped';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get eventCreated => 'Order created';

  @override
  String get eventApproved => 'Approved';

  @override
  String get eventRejected => 'Rejected';

  @override
  String get eventProcessing => 'Processing';

  @override
  String get eventShipped => 'Shipped';

  @override
  String get actorSystem => 'Automatic';

  @override
  String get customerLabel => 'Customer';

  @override
  String get createdLabel => 'Created';

  @override
  String get itemsTitle => 'Items';

  @override
  String get totalLabel => 'Total';

  @override
  String get historyTitle => 'History';

  @override
  String quantityShort(int count) {
    return '$count pcs';
  }

  @override
  String get sessionExpired => 'Session expired. Sign in again to continue.';

  @override
  String get logout => 'Sign out';

  @override
  String get languageLabel => 'Language';

  @override
  String get demoControlsTitle => 'Demo: another manager';

  @override
  String get demoOtherApproves => 'Another manager approves';

  @override
  String get demoOtherRejects => 'Another manager rejects';

  @override
  String get demoOtherHint =>
      'Decides the order on the fictional server, without telling this device.';

  @override
  String get orderNotFound => 'Order not found.';

  @override
  String get loadError => 'Could not load orders.';

  @override
  String get retry => 'Try again';

  @override
  String orderTitle(String number) {
    return 'Order $number';
  }

  @override
  String get syncedNow => 'Updated just now';

  @override
  String get loginRateLimited =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get conflictActionIdConflict =>
      'This action ID was already used for another decision. Dismiss it and redo the action.';

  @override
  String get conflictForbidden => 'Your user cannot decide this order.';

  @override
  String get conflictNotFound => 'This order no longer exists on the server.';

  @override
  String get conflictValidation => 'The server rejected this decision\'s data.';

  @override
  String truncatedNotice(int count, int total) {
    return 'Showing the $count most recent of $total.';
  }
}
