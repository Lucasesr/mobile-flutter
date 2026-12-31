import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/app_controller.dart';
import '../app/theme.dart';
import '../domain/decision.dart';
import '../domain/models.dart';
import 'decision_sheet.dart';
import 'queue_sheet.dart';
import 'widgets.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.app, required this.orderId});

  final AppController app;
  final String orderId;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  @override
  void initState() {
    super.initState();
    // Rota direta (ou recarregada): busca o pedido se ainda não estiver no cache.
    if (widget.app.orderById(widget.orderId) == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.app.refreshOrder(widget.orderId));
    }
  }

  Future<void> _decide(Order order, DecisionKind kind) async {
    final note = await showDecisionSheet(context, kind);
    if (note == null || !mounted) return;
    await widget.app.decide(order, kind, note: note);
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final l = context.l10n;
    final c = context.colors;
    return ListenableBuilder(
      listenable: Listenable.merge([app, app.queue]),
      builder: (context, _) {
        final order = app.orderById(widget.orderId);
        final queueItems = app.queue.items.where((d) => d.orderId == widget.orderId).toList();
        final pending = app.queue.pendingFor(widget.orderId);
        final conflict = queueItems.where((d) => d.state == DecisionState.conflict).firstOrNull;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: c.bg,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go('/'),
            ),
            title: Text(order == null ? '' : l.orderTitle(order.number)),
          ),
          body: order == null
              ? Center(child: Text(l.orderNotFound, style: TextStyle(color: c.muted)))
              : SafeArea(
                  top: false,
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          children: [
                            _Header(order: order),
                            const SizedBox(height: 14),
                            if (conflict != null)
                              _ConflictCard(decision: conflict, onResolve: () => showQueueSheet(context, app))
                            else if (pending != null)
                              _SavedCard(decision: pending),
                            const SizedBox(height: 14),
                            _Section(title: l.itemsTitle, child: _Items(order: order)),
                            const SizedBox(height: 14),
                            _Section(title: l.historyTitle, child: _History(order: order)),
                          ],
                        ),
                      ),
                      if (order.status.isPending && pending == null)
                        _DecisionBar(
                          onApprove: () => _decide(order, DecisionKind.approve),
                          onReject: () => _decide(order, DecisionKind.reject),
                        ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Pill(
          label: statusLabel(l, order.status),
          color: order.status == OrderStatus.rejected
              ? c.danger
              : (order.status.isPending ? c.warning : c.success),
        ),
        const SizedBox(height: 12),
        Text(order.customer.name, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text('${order.customer.city} · ${l.createdLabel} ${dateText(context, order.createdAt)}',
            style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 14),
        Text(l.totalLabel, style: Theme.of(context).textTheme.bodySmall),
        Text(moneyText(context, order.totalCents),
            style: TextStyle(color: c.accent, fontSize: 28, fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _SavedCard extends StatelessWidget {
  const _SavedCard({required this.decision});

  final PendingDecision decision;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final label = decision.kind == DecisionKind.approve ? l.decisionApprovedLabel : l.decisionRejectedLabel;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.warning.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Pill(label: l.savedOnDevice, color: c.warning, icon: Icons.save_alt_outlined),
          const SizedBox(height: 8),
          Text(l.decisionQueuedBadge(label), style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 4),
          Text(l.decisionSavedNotice, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _ConflictCard extends StatelessWidget {
  const _ConflictCard({required this.decision, required this.onResolve});

  final PendingDecision decision;
  final VoidCallback onResolve;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final reason = switch (decision.conflictCode) {
      'invalid_transition' => l.conflictInvalidTransition,
      'insufficient_stock' => l.conflictInsufficientStock,
      'action_id_conflict' => l.conflictActionIdConflict,
      'forbidden' => l.conflictForbidden,
      'not_found' => l.conflictNotFound,
      'validation_failed' => l.conflictValidation,
      _ => l.conflictOther,
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.danger.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.danger),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Pill(label: l.conflictBadge, color: c.danger, icon: Icons.error_outline),
          const SizedBox(height: 8),
          Text(reason, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: onResolve,
            style: OutlinedButton.styleFrom(foregroundColor: c.danger, side: BorderSide(color: c.danger)),
            child: Text(l.queueTitle),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(),
              style: TextStyle(color: c.muted, fontSize: 11, letterSpacing: 1.4, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _Items extends StatelessWidget {
  const _Items({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Column(
      children: [
        for (final item in order.items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: Theme.of(context).textTheme.bodyMedium),
                      Text('${item.sku} · ${l.quantityShort(item.quantity)}',
                          style: TextStyle(color: c.muted, fontSize: 12)),
                    ],
                  ),
                ),
                Text(moneyText(context, item.unitPriceCents * item.quantity),
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
      ],
    );
  }
}

class _History extends StatelessWidget {
  const _History({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Column(
      children: [
        for (final e in order.events)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: e.type == OrderEventType.rejected ? c.danger : c.accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(eventLabel(l, e.type), style: Theme.of(context).textTheme.bodyMedium),
                      Text('${dateText(context, e.at)} · ${e.actor ?? l.actorSystem}',
                          style: TextStyle(color: c.muted, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _DecisionBar extends StatelessWidget {
  const _DecisionBar({required this.onApprove, required this.onReject});

  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              key: const ValueKey('reject-button'),
              onPressed: onReject,
              style: OutlinedButton.styleFrom(
                foregroundColor: c.danger,
                side: BorderSide(color: c.danger),
                minimumSize: const Size.fromHeight(52),
              ),
              child: Text(l.reject),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton(
              key: const ValueKey('approve-button'),
              onPressed: onApprove,
              style: FilledButton.styleFrom(
                backgroundColor: c.accent,
                foregroundColor: c.onAccent,
                minimumSize: const Size.fromHeight(52),
              ),
              child: Text(l.approve),
            ),
          ),
        ],
      ),
    );
  }
}
