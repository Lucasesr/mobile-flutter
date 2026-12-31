import 'package:flutter/material.dart';

import '../app/app_controller.dart';
import '../app/theme.dart';
import '../domain/decision.dart';
import '../domain/models.dart';
import 'widgets.dart';

Future<void> showQueueSheet(BuildContext context, AppController app) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.colors.surface,
    constraints: const BoxConstraints(maxWidth: 390),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => ListenableBuilder(
      listenable: Listenable.merge([app, app.queue]),
      builder: (context, _) => _QueueSheet(app: app),
    ),
  );
}

class _QueueSheet extends StatelessWidget {
  const _QueueSheet({required this.app});

  final AppController app;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final items = app.queue.items;
    final confirmed = app.confirmations;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.86),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Text(l.queueTitle, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(l.queueSummary(items.length), style: Theme.of(context).textTheme.bodySmall),
            if (app.queue.paused) ...[
              const SizedBox(height: 12),
              Pill(label: l.queuePaused, color: c.warning, icon: Icons.lock_outline),
            ],
            const SizedBox(height: 16),
            if (items.isEmpty)
              Text(l.queueEmpty, style: TextStyle(color: c.muted))
            else
              for (final d in items) _QueueTile(decision: d, app: app),
            const SizedBox(height: 18),
            Text(l.queueSentTitle.toUpperCase(),
                style: TextStyle(color: c.muted, fontSize: 11, letterSpacing: 1.4, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            if (confirmed.isEmpty)
              Text(l.confirmedByServer, style: TextStyle(color: c.muted, fontSize: 12))
            else
              for (final x in confirmed.take(8))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_outline, size: 16, color: c.success),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${x.order.number} · ${x.decision.kind == DecisionKind.approve ? l.approve : l.reject} · ${l.confirmedByServer}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: c.text),
                        ),
                      ),
                    ],
                  ),
                ),
            if (app.mock != null) ...[
              const SizedBox(height: 20),
              _DemoControls(app: app),
            ],
          ],
        ),
      ),
    );
  }
}

class _QueueTile extends StatelessWidget {
  const _QueueTile({required this.decision, required this.app});

  final PendingDecision decision;
  final AppController app;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final conflict = decision.state == DecisionState.conflict;
    final kindLabel = decision.kind == DecisionKind.approve ? l.approve : l.reject;
    final reason = switch (decision.conflictCode) {
      'invalid_transition' => l.conflictInvalidTransition,
      'insufficient_stock' => l.conflictInsufficientStock,
      'action_id_conflict' => l.conflictActionIdConflict,
      'forbidden' => l.conflictForbidden,
      'not_found' => l.conflictNotFound,
      'validation_failed' => l.conflictValidation,
      null => null,
      _ => l.conflictOther,
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: conflict ? c.danger : c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('${decision.orderNumber} · $kindLabel',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const Spacer(),
              conflict
                  ? Pill(label: l.conflictBadge, color: c.danger, icon: Icons.error_outline)
                  : Pill(
                      label: decision.state == DecisionState.sending ? l.queueSending : l.queueWaiting,
                      color: c.warning,
                    ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            conflict
                ? reason!
                : (decision.attempts > 0 ? l.queueAttempts(decision.attempts) : l.savedOnDevice),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: conflict ? c.danger : c.muted),
          ),
          const SizedBox(height: 10),
          if (conflict)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: () async {
                    await app.refreshOrder(decision.orderId);
                    await app.queue.dismiss(decision.actionId);
                  },
                  child: Text(l.conflictReload),
                ),
                OutlinedButton(
                  onPressed: () => app.queue.retryConflict(decision.actionId),
                  child: Text(l.queueRetryNow),
                ),
                TextButton(
                  onPressed: () => app.queue.dismiss(decision.actionId),
                  child: Text(l.conflictDismiss),
                ),
              ],
            )
          else if (decision.state != DecisionState.sending)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () => app.queue.flush(ignoreBackoff: true),
                child: Text(l.queueRetryNow),
              ),
            ),
        ],
      ),
    );
  }
}

/// Só no modo mock: outro gestor decide um pedido no servidor fictício, para provocar o conflito.
class _DemoControls extends StatelessWidget {
  const _DemoControls({required this.app});

  final AppController app;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final pendingOrders = app.orders.where((o) => o.status.isPending).toList();
    if (pendingOrders.isEmpty) return const SizedBox.shrink();
    Order target = pendingOrders.first;
    for (final o in pendingOrders) {
      if (app.queue.pendingFor(o.id) != null) {
        target = o;
        break;
      }
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.control, style: BorderStyle.solid),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.demoControlsTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(l.demoOtherHint, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                key: const ValueKey('demo-other-approves'),
                onPressed: () => app.simulateOtherManager(target.id, DecisionKind.approve),
                child: Text('${l.demoOtherApproves} · ${target.number}'),
              ),
              OutlinedButton(
                key: const ValueKey('demo-other-rejects'),
                onPressed: () => app.simulateOtherManager(target.id, DecisionKind.reject),
                child: Text('${l.demoOtherRejects} · ${target.number}'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
