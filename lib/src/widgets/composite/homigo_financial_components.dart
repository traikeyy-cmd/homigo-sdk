import 'package:flutter/material.dart';

import 'homigo_service_components.dart';

/// Monetary values are formatted and calculated by the host. No arithmetic,
/// currency conversion, payment, balance fetching or tax logic lives here.
@immutable
class HomiGoAmountLine {
  const HomiGoAmountLine({required this.label, required this.value});
  final String label, value;
}

class HomiGoFinancialSummary extends StatelessWidget {
  const HomiGoFinancialSummary({
    super.key,
    required this.title,
    required this.lines,
    required this.totalLabel,
    required this.total,
    this.actions = const [],
  });
  final String title, totalLabel, total;
  final List<HomiGoAmountLine> lines;
  final List<Widget> actions;

  Widget _line(
    BuildContext context,
    HomiGoAmountLine line, {
    bool prominent = false,
  }) {
    final theme = Theme.of(context);
    final style = prominent
        ? theme.textTheme.titleMedium
        : theme.textTheme.bodyMedium;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(line.label, style: style)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            line.value,
            textAlign: TextAlign.end,
            style: style?.copyWith(
              fontWeight: prominent ? FontWeight.w700 : FontWeight.w500,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return HomiGoPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _line(context, line),
            ),
          const Divider(height: 18),
          _line(
            context,
            HomiGoAmountLine(label: totalLabel, value: total),
            prominent: true,
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              alignment: WrapAlignment.end,
              children: actions,
            ),
          ],
        ],
      ),
    );
  }
}

/// A controlled privacy view. Hidden balances are not inserted into the
/// widget or semantics trees. This is display privacy, not authentication.
class HomiGoBalanceCard extends StatelessWidget {
  const HomiGoBalanceCard({
    super.key,
    required this.title,
    required this.amount,
    required this.hidden,
    required this.hiddenLabel,
    required this.showLabel,
    required this.hideLabel,
    this.onVisibilityChanged,
    this.subtitle,
    this.actions = const [],
  });

  final String title, amount, hiddenLabel, showLabel, hideLabel;
  final bool hidden;
  final ValueChanged<bool>? onVisibilityChanged;
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    return HomiGoPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
              if (onVisibilityChanged != null)
                IconButton(
                  tooltip: hidden ? showLabel : hideLabel,
                  icon: Icon(
                    hidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                  ),
                  onPressed: () => onVisibilityChanged!(!hidden),
                ),
            ],
          ),
          Text(
            hidden ? hiddenLabel : amount,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: s.onSurfaceVariant,
              ),
            ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 4, children: actions),
          ],
        ],
      ),
    );
  }
}
