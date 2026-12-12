import 'package:flutter/material.dart';

import '../display/homigo_display_components.dart' show HomiGoStatus;
import 'homigo_service_components.dart';

/// Semantic status, not a domain state machine. All labels are host-localized.
class HomiGoCompactStatus extends StatelessWidget {
  const HomiGoCompactStatus({
    super.key,
    required this.label,
    this.status = HomiGoStatus.neutral,
  });

  final String label;
  final HomiGoStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    final dark = s.brightness == Brightness.dark;
    final color = switch (status) {
      HomiGoStatus.info => s.onTertiaryContainer,
      HomiGoStatus.success =>
        dark ? const Color(0xFF8ADBB0) : const Color(0xFF17683E),
      HomiGoStatus.warning =>
        dark ? const Color(0xFFFFD58B) : const Color(0xFF805100),
      HomiGoStatus.error => s.onErrorContainer,
      HomiGoStatus.neutral => s.onSurfaceVariant,
    };
    final background = switch (status) {
      HomiGoStatus.info => s.tertiaryContainer,
      HomiGoStatus.error => s.errorContainer,
      _ => Color.alphaBlend(color.withValues(alpha: .09), s.surface),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Host supplies order reference, status and optional actions. No database calls.
class HomiGoOrderCard extends StatelessWidget {
  const HomiGoOrderCard({
    super.key,
    required this.reference,
    required this.title,
    required this.statusLabel,
    this.status = HomiGoStatus.neutral,
    this.artwork,
    this.subtitle,
    this.amount,
    this.metadata = const [],
    this.actions = const [],
  });

  final String reference, title, statusLabel;
  final HomiGoStatus status;
  final Widget? artwork;
  final String? subtitle, amount;
  final List<String> metadata;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return HomiGoPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(reference, style: muted)),
              const SizedBox(width: 8),
              Flexible(
                child: HomiGoCompactStatus(label: statusLabel, status: status),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (artwork != null) ...[
                SizedBox.square(dimension: 44, child: artwork),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    if (subtitle != null) Text(subtitle!, style: muted),
                  ],
                ),
              ),
            ],
          ),
          if (metadata.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [for (final item in metadata) Text(item, style: muted)],
            ),
          ],
          if (amount != null || actions.isNotEmpty) ...[
            const Divider(height: 20),
            if (amount != null)
              Text(
                amount!,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            if (actions.isNotEmpty)
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 4,
                children: actions,
              ),
          ],
        ],
      ),
    );
  }
}

/// The host owns the route and service availability.
class HomiGoServiceCard extends StatelessWidget {
  const HomiGoServiceCard({
    super.key,
    required this.title,
    required this.artwork,
    this.description,
    this.price,
    this.onTap,
  });

  final String title;
  final Widget artwork;
  final String? description, price;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    return HomiGoPanel(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SizedBox.square(dimension: 44, child: artwork),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    if (description != null)
                      Text(
                        description!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: s.onSurfaceVariant,
                        ),
                      ),
                    if (price != null)
                      Text(price!, style: theme.textTheme.labelLarge),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(
                  Icons.chevron_right,
                  textDirection: Directionality.of(context),
                  color: s.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

enum HomiGoTimelineState { pending, active, complete, failed }

@immutable
class HomiGoTimelineEntry {
  const HomiGoTimelineEntry({
    required this.title,
    required this.state,
    this.description,
    this.time,
  });
  final String title;
  final HomiGoTimelineState state;
  final String? description, time;
}

/// Static timeline with no polling, timers or inferred order transitions.
/// Labels for states are passed by the host for accessible announcements.
class HomiGoOrderTimeline extends StatelessWidget {
  const HomiGoOrderTimeline({
    super.key,
    required this.entries,
    required this.stateLabels,
  });
  final List<HomiGoTimelineEntry> entries;
  final Map<HomiGoTimelineState, String> stateLabels;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < entries.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == entries.length - 1 ? 0 : 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  label: stateLabels[entries[i].state],
                  child: ExcludeSemantics(
                    child: Icon(
                      switch (entries[i].state) {
                        HomiGoTimelineState.complete =>
                          Icons.check_circle_rounded,
                        HomiGoTimelineState.active =>
                          Icons.radio_button_checked,
                        HomiGoTimelineState.failed => Icons.error_outline,
                        HomiGoTimelineState.pending =>
                          Icons.radio_button_unchecked,
                      },
                      size: 22,
                      color: switch (entries[i].state) {
                        HomiGoTimelineState.complete =>
                          s.brightness == Brightness.dark
                              ? const Color(0xFF8ADBB0)
                              : const Color(0xFF17683E),
                        HomiGoTimelineState.active => s.onSurface,
                        HomiGoTimelineState.failed => s.error,
                        HomiGoTimelineState.pending => s.onSurfaceVariant,
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entries[i].title, style: theme.textTheme.titleSmall),
                      if (entries[i].description != null)
                        Text(
                          entries[i].description!,
                          style: theme.textTheme.bodySmall,
                        ),
                      if (entries[i].time != null)
                        Text(
                          entries[i].time!,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: s.onSurfaceVariant,
                          ),
                        ),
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
