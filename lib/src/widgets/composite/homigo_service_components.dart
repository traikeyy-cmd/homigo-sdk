import 'package:flutter/material.dart';

import '../../design_system/theme/homigo_appearance.dart';

enum HomiGoActionKind { primary, outline, text }

/// Compact by default; width follows content unless explicitly expanded.
/// Native Material controls preserve focus, semantics and keyboard support.
class HomiGoCompactAction extends StatelessWidget {
  const HomiGoCompactAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = HomiGoActionKind.primary,
    this.icon,
    this.loading = false,
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final HomiGoActionKind kind;
  final IconData? icon;
  final bool loading, expanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = HomiGoAppearance.of(context).compactStyle(theme);
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (loading)
          const SizedBox.square(
            dimension: 14,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        else if (icon != null)
          Icon(icon, size: 16),
        if (loading || icon != null) const SizedBox(width: 6),
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
    final callback = loading ? null : onPressed;
    final button = switch (kind) {
      HomiGoActionKind.primary => FilledButton(
        onPressed: callback,
        style: style,
        child: child,
      ),
      HomiGoActionKind.outline => OutlinedButton(
        onPressed: callback,
        style: style,
        child: child,
      ),
      HomiGoActionKind.text => TextButton(
        onPressed: callback,
        style: style,
        child: child,
      ),
    };
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Static, low-overhead surface. No blur, raster effects or looping animation.
class HomiGoPanel extends StatelessWidget {
  const HomiGoPanel({super.key, required this.child, this.padding});
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final a = HomiGoAppearance.of(context);
    final s = Theme.of(context).colorScheme;
    return Material(
      color: s.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(a.radius),
        side: BorderSide(color: s.outlineVariant),
      ),
      child: Padding(
        padding: padding ?? EdgeInsets.all(a.spacing),
        child: child,
      ),
    );
  }
}

/// Trust is determined by the host, never by the SDK.
class HomiGoVerificationMark extends StatelessWidget {
  const HomiGoVerificationMark({
    super.key,
    required this.verified,
    required this.label,
  });
  final bool verified;
  final String label;

  @override
  Widget build(BuildContext context) => verified
      ? Tooltip(
          message: label,
          child: Icon(
            Icons.verified_rounded,
            color: HomiGoAppearance.of(context).verificationColor,
            size: 19,
          ),
        )
      : const SizedBox.shrink();
}

@immutable
class HomiGoMetricData {
  const HomiGoMetricData({required this.label, required this.value, this.icon});
  final String label, value;
  final IconData? icon;
}

class HomiGoMetricTile extends StatelessWidget {
  const HomiGoMetricTile({super.key, required this.data});
  final HomiGoMetricData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (data.icon != null) ...[
          Icon(data.icon, color: theme.colorScheme.onSurfaceVariant, size: 17),
          const SizedBox(height: 3),
        ],
        Text(
          data.value,
          style: theme.textTheme.titleSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2),
        Text(
          data.label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// Presentation only. The app supplies all localized strings, data and actions.
/// Artwork is a Widget, so a bundled logo needs no network or image storage.
class HomiGoProviderCard extends StatelessWidget {
  const HomiGoProviderCard({
    super.key,
    required this.name,
    required this.identity,
    required this.service,
    required this.avatar,
    required this.priceLabel,
    required this.price,
    required this.metrics,
    required this.selectLabel,
    required this.detailsLabel,
    required this.verificationLabel,
    this.verified = false,
    this.onSelect,
    this.onDetails,
  });

  final String name, identity, service, priceLabel, price;
  final String selectLabel, detailsLabel, verificationLabel;
  final Widget avatar;
  final List<HomiGoMetricData> metrics;
  final bool verified;
  final VoidCallback? onSelect, onDetails;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    return HomiGoPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox.square(dimension: 48, child: avatar),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(name, style: theme.textTheme.titleMedium),
                        ),
                        if (verified) ...[
                          const SizedBox(width: 4),
                          HomiGoVerificationMark(
                            verified: true,
                            label: verificationLabel,
                          ),
                        ],
                      ],
                    ),
                    Text(
                      identity,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: s.onSurfaceVariant,
                      ),
                    ),
                    Text(service, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          if (metrics.isNotEmpty) ...[
            const SizedBox(height: 12),
            DecoratedBox(
              decoration: BoxDecoration(
                color: s.surfaceContainerLow,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final largeText =
                        MediaQuery.textScalerOf(context).scale(14) > 20;
                    final columns =
                        (constraints.maxWidth / (largeText ? 130 : 90))
                            .floor()
                            .clamp(1, 3)
                            .toInt();
                    final width =
                        (constraints.maxWidth - (columns - 1) * 6) / columns;
                    return Wrap(
                      spacing: 6,
                      runSpacing: 8,
                      children: [
                        for (final metric in metrics)
                          SizedBox(
                            width: width,
                            child: HomiGoMetricTile(data: metric),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(priceLabel, style: theme.textTheme.bodySmall),
              ),
              Flexible(
                child: Text(
                  price,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            children: [
              HomiGoCompactAction(
                label: detailsLabel,
                kind: HomiGoActionKind.outline,
                onPressed: onDetails,
              ),
              HomiGoCompactAction(label: selectLabel, onPressed: onSelect),
            ],
          ),
        ],
      ),
    );
  }
}
