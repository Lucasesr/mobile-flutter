import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../domain/models.dart';
import 'widgets.dart';

/// Abre a folha de decisão. Retorna a observação (pode ser vazia) ou nulo se cancelou.
Future<String?> showDecisionSheet(BuildContext context, DecisionKind kind) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _DecisionSheet(kind: kind),
  );
}

class _DecisionSheet extends StatefulWidget {
  const _DecisionSheet({required this.kind});

  final DecisionKind kind;

  @override
  State<_DecisionSheet> createState() => _DecisionSheetState();
}

class _DecisionSheetState extends State<_DecisionSheet> {
  final _note = TextEditingController();
  String? _error;

  bool get _isReject => widget.kind == DecisionKind.reject;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _confirm() {
    final text = _note.text.trim();
    if (_isReject && text.length < 3) {
      setState(() => _error = context.l10n.noteRequiredError);
      return;
    }
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(_isReject ? l.rejectTitle : l.approveTitle,
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(l.decisionSavedNotice, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('decision-note'),
            controller: _note,
            maxLength: 500,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: _isReject ? l.noteRequired : l.noteOptional,
              errorText: _error,
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: c.text,
                    side: BorderSide(color: c.control),
                    minimumSize: const Size.fromHeight(50),
                  ),
                  child: Text(l.cancel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  key: const ValueKey('decision-confirm'),
                  onPressed: _confirm,
                  style: FilledButton.styleFrom(
                    backgroundColor: _isReject ? c.danger : c.accent,
                    foregroundColor: c.onAccent,
                    minimumSize: const Size.fromHeight(50),
                  ),
                  child: Text(l.confirm),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
