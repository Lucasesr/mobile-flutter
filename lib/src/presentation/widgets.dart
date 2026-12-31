import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../app/theme.dart';
import '../domain/models.dart';
import '../../l10n/app_localizations.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

String moneyText(BuildContext context, int cents) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return NumberFormat.currency(locale: locale, symbol: 'R\$', decimalDigits: 2)
      .format(cents / 100);
}

String dateText(BuildContext context, DateTime utc) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMd(locale).add_Hm().format(utc.toLocal());
}

String statusLabel(AppLocalizations l, OrderStatus s) => switch (s) {
      OrderStatus.pendingApproval => l.statusPendingApproval,
      OrderStatus.approved => l.statusApproved,
      OrderStatus.processing => l.statusProcessing,
      OrderStatus.shipped => l.statusShipped,
      OrderStatus.rejected => l.statusRejected,
    };

String eventLabel(AppLocalizations l, OrderEventType t) => switch (t) {
      OrderEventType.created => l.eventCreated,
      OrderEventType.approved => l.eventApproved,
      OrderEventType.rejected => l.eventRejected,
      OrderEventType.processing => l.eventProcessing,
      OrderEventType.shipped => l.eventShipped,
    };

/// Cápsula de estado. A cor vem da paleta, nunca fixa.
class Pill extends StatelessWidget {
  const Pill({super.key, required this.label, required this.color, this.icon});

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Interruptor de conexão simulada. Visível o tempo todo na tela de pedidos.
class ConnectionSwitch extends StatelessWidget {
  const ConnectionSwitch({super.key, required this.online, required this.onChanged});

  final bool online;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = context.l10n;
    return Semantics(
      toggled: online,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.control),
        ),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: online ? c.success : c.warning,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${l.connectionLabel}: ${online ? l.online : l.offline}',
                style: Theme.of(context).textTheme.bodyMedium,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Switch(
              key: const ValueKey('connection-switch'),
              value: online,
              onChanged: onChanged,
              activeThumbColor: c.onAccent,
              activeTrackColor: c.accent,
              inactiveThumbColor: c.muted,
              inactiveTrackColor: c.surface2,
              trackOutlineColor: WidgetStatePropertyAll(c.control),
            ),
          ],
        ),
      ),
    );
  }
}

class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      color: c.accent.withValues(alpha: 0.14),
      child: Text(
        context.l10n.demoBanner,
        textAlign: TextAlign.center,
        style: TextStyle(color: c.accent, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
