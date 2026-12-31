import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/app_controller.dart';
import '../app/theme.dart';
import '../domain/decision.dart';
import '../domain/models.dart';
import '../sync/decision_queue.dart';
import 'queue_sheet.dart';
import 'widgets.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key, required this.app});

  final AppController app;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  bool _pendingTab = true;

  @override
  void initState() {
    super.initState();
    // Depois do primeiro frame: notifyListeners durante o build derrubaria o roteador.
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.app.refresh());
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final l = context.l10n;
    final c = context.colors;
    return ListenableBuilder(
      listenable: Listenable.merge([app, app.queue]),
      builder: (context, _) {
        final pending = app.orders.where((o) => o.status.isPending).toList();
        final decided = app.orders.where((o) => !o.status.isPending).toList()
          ..sort((a, b) => (b.lastDecisionAt ?? b.createdAt)
              .compareTo(a.lastDecisionAt ?? a.createdAt));
        final list = _pendingTab ? pending : decided.take(12).toList();
        final truncated = !_pendingTab && decided.length > list.length;
        final q = app.queue;
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                const DemoBanner(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(l.appTitle, style: Theme.of(context).textTheme.headlineSmall),
                      ),
                      PopupMenuButton<String>(
                        tooltip: l.languageLabel,
                        icon: Icon(Icons.translate, color: c.muted),
                        onSelected: (code) => app.setLocale(Locale(code)),
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'pt', child: Text('Português')),
                          PopupMenuItem(value: 'en', child: Text('English')),
                          PopupMenuItem(value: 'es', child: Text('Español')),
                        ],
                      ),
                      IconButton(
                        tooltip: l.logout,
                        icon: Icon(Icons.logout, color: c.muted),
                        onPressed: app.logout,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: ConnectionSwitch(
                    online: app.online,
                    onChanged: (v) => app.setOnline(v),
                  ),
                ),
                if (!app.online)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Text(l.offlineHint, style: TextStyle(color: c.warning, fontSize: 12)),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: _QueueBar(queue: q, onTap: () => showQueueSheet(context, app)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: _Tabs(
                    pendingTab: _pendingTab,
                    pendingCount: pending.length,
                    onChanged: (v) => setState(() => _pendingTab = v),
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: app.refresh,
                    child: _body(context, list, app, truncated: truncated, total: decided.length),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, List<Order> list, AppController app,
      {required bool truncated, required int total}) {
    final l = context.l10n;
    final c = context.colors;
    if (app.loadError != null && app.orders.isEmpty) {
      return ListView(children: [
        const SizedBox(height: 60),
        Center(child: Text(l.loadError, style: TextStyle(color: c.muted))),
        Center(
          child: TextButton(onPressed: app.refresh, child: Text(l.retry)),
        ),
      ]);
    }
    if (list.isEmpty) {
      return ListView(children: [
        const SizedBox(height: 60),
        Center(
          child: Text(
            _pendingTab ? l.pendingEmpty : l.recentEmpty,
            style: TextStyle(color: c.muted),
            textAlign: TextAlign.center,
          ),
        ),
      ]);
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      itemCount: list.length + (truncated ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        if (i == list.length) {
          return Text(l.truncatedNotice(list.length, total),
              textAlign: TextAlign.center, style: TextStyle(color: c.muted, fontSize: 12));
        }
        return _OrderCard(
          order: list[i],
          decision: app.queue.pendingFor(list[i].id),
          conflict: _conflictFor(app.queue.items, list[i].id),
          onTap: () => context.go('/orders/${list[i].id}'),
        );
      },
    );
  }

  PendingDecision? _conflictFor(List<PendingDecision> items, String orderId) {
    for (final d in items) {
      if (d.orderId == orderId && d.state == DecisionState.conflict) return d;
    }
    return null;
  }
}

class _QueueBar extends StatelessWidget {
  const _QueueBar({required this.queue, required this.onTap});

  final DecisionQueue queue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final count = queue.items.length;
    final conflicts = queue.conflictCount;
    final hasIssue = conflicts > 0;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: c.surface2,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: hasIssue ? c.danger : c.border),
          ),
          child: Row(
            children: [
              Icon(hasIssue ? Icons.report_problem_outlined : Icons.cloud_queue,
                  size: 18, color: hasIssue ? c.danger : c.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(l.queueSummary(count), style: Theme.of(context).textTheme.bodyMedium),
              ),
              if (hasIssue) ...[
                const SizedBox(width: 8),
                Pill(label: l.queueConflictCount(conflicts), color: c.danger, icon: Icons.error_outline),
              ],
              Icon(Icons.chevron_right, color: c.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.pendingTab, required this.pendingCount, required this.onChanged});

  final bool pendingTab;
  final int pendingCount;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    Widget tab(String label, bool selected, VoidCallback onTap) {
      return Expanded(
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(
                  color: selected ? c.accent : c.border, width: selected ? 2 : 1)),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                color: selected ? c.text : c.muted,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      );
    }

    return Row(children: [
      tab('${l.tabPending} · $pendingCount', pendingTab, () => onChanged(true)),
      tab(l.tabRecent, !pendingTab, () => onChanged(false)),
    ]);
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.decision,
    required this.conflict,
    required this.onTap,
  });

  final Order order;
  final PendingDecision? decision;
  final PendingDecision? conflict;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: conflict != null ? c.danger : c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(order.number, style: TextStyle(color: c.accent, fontWeight: FontWeight.w700, letterSpacing: 0.4)),
                  const Spacer(),
                  Text(moneyText(context, order.totalCents),
                      style: Theme.of(context).textTheme.labelLarge),
                ],
              ),
              const SizedBox(height: 6),
              Text(order.customer.name, style: Theme.of(context).textTheme.titleMedium,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text('${order.customer.city} · ${l.quantityShort(order.items.fold(0, (s, i) => s + i.quantity))}',
                  style: Theme.of(context).textTheme.bodySmall),
              if (conflict != null || decision != null) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (conflict != null)
                      Pill(label: l.conflictBadge, color: c.danger, icon: Icons.error_outline)
                    else if (decision != null)
                      Pill(
                        label: l.savedOnDevice,
                        color: c.warning,
                        icon: Icons.save_alt_outlined,
                      ),
                    if (decision != null && conflict == null)
                      Pill(
                        label: decision!.kind == DecisionKind.approve ? l.approve : l.reject,
                        color: c.muted,
                      ),
                  ],
                ),
              ] else if (!order.status.isPending) ...[
                const SizedBox(height: 10),
                Pill(label: statusLabel(l, order.status), color: order.status == OrderStatus.rejected ? c.danger : c.success),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
