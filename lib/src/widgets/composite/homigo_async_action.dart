import 'package:flutter/material.dart';

import 'homigo_service_components.dart';

/// Runs a host-owned asynchronous action without artificial delays.
/// While pending, further taps are ignored. Errors are forwarded to the
/// host's required error handler; the SDK never retries a financial action.
class HomiGoAsyncAction extends StatefulWidget {
  const HomiGoAsyncAction({
    super.key,
    required this.label,
    required this.onExecute,
    required this.onError,
    this.pendingLabel,
    this.kind = HomiGoActionKind.primary,
    this.icon,
    this.expanded = false,
  });

  final String label;
  final String? pendingLabel;
  final Future<void> Function()? onExecute;
  final void Function(Object error, StackTrace stackTrace) onError;
  final HomiGoActionKind kind;
  final IconData? icon;
  final bool expanded;

  @override
  State<HomiGoAsyncAction> createState() => _HomiGoAsyncActionState();
}

class _HomiGoAsyncActionState extends State<HomiGoAsyncAction> {
  bool _pending = false;

  Future<void> _execute() async {
    final action = widget.onExecute;
    if (_pending || action == null) return;
    final onError = widget.onError;
    setState(() => _pending = true);
    try {
      await action();
    } catch (error, stackTrace) {
      onError(error, stackTrace);
    } finally {
      if (mounted) setState(() => _pending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: _pending,
    child: HomiGoCompactAction(
      label: _pending ? widget.pendingLabel ?? widget.label : widget.label,
      kind: widget.kind,
      icon: widget.icon,
      expanded: widget.expanded,
      loading: _pending,
      onPressed: _pending || widget.onExecute == null ? null : _execute,
    ),
  );
}
