import 'package:flutter/material.dart';

import 'homigo_service_components.dart';

@immutable
class HomiGoFilterOption<T> {
  const HomiGoFilterOption({
    required this.value,
    required this.label,
    this.enabled = true,
  });
  final T value;
  final String label;
  final bool enabled;
}

/// Controlled selection: the host decides when and how to run a search.
/// Wrapping chips avoid horizontal clipping on small screens and large text.
class HomiGoFilterGroup<T> extends StatelessWidget {
  const HomiGoFilterGroup({
    super.key,
    required this.options,
    required this.selected,
    this.onChanged,
  });
  final List<HomiGoFilterOption<T>> options;
  final T? selected;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final option in options)
        ChoiceChip(
          label: Text(option.label),
          selected: option.value == selected,
          materialTapTargetSize: MaterialTapTargetSize.padded,
          visualDensity: VisualDensity.standard,
          onSelected: option.enabled && onChanged != null
              ? (active) {
                  if (active && option.value != selected) {
                    onChanged!(option.value);
                  }
                }
              : null,
        ),
    ],
  );
}

enum HomiGoViewState { loading, empty, error, offline }

/// Static empty/error states and an indicator only while truly loading.
/// No automatic retry, artificial wait or network dependency.
class HomiGoStatePanel extends StatelessWidget {
  const HomiGoStatePanel({
    super.key,
    required this.state,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.icon,
  });
  final HomiGoViewState state;
  final String title;
  final String? message, actionLabel;
  final VoidCallback? onAction;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    final loading = state == HomiGoViewState.loading;
    return HomiGoPanel(
      child: Semantics(
        liveRegion: loading || state == HomiGoViewState.error,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (loading)
              const SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Icon(
                icon ??
                    switch (state) {
                      HomiGoViewState.empty => Icons.inbox_outlined,
                      HomiGoViewState.error => Icons.error_outline,
                      HomiGoViewState.offline => Icons.wifi_off_rounded,
                      HomiGoViewState.loading => Icons.hourglass_empty,
                    },
                size: 28,
                color: state == HomiGoViewState.error
                    ? s.error
                    : s.onSurfaceVariant,
              ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            if (message != null) ...[
              const SizedBox(height: 4),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: s.onSurfaceVariant,
                ),
              ),
            ],
            if (!loading && actionLabel != null && onAction != null) ...[
              const SizedBox(height: 8),
              HomiGoCompactAction(
                label: actionLabel!,
                onPressed: onAction,
                kind: HomiGoActionKind.outline,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Display only: file selection, permissions, uploads and deletion are
/// explicitly delegated to the host. No network images are created here.
class HomiGoAttachmentTile extends StatelessWidget {
  const HomiGoAttachmentTile({
    super.key,
    required this.name,
    this.subtitle,
    this.artwork,
    this.onOpen,
    this.onRemove,
    this.removeLabel,
  }) : assert(onRemove == null || removeLabel != null);

  final String name;
  final String? subtitle, removeLabel;
  final Widget? artwork;
  final VoidCallback? onOpen, onRemove;

  @override
  Widget build(BuildContext context) => HomiGoPanel(
    padding: const EdgeInsets.all(8),
    child: Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: onOpen,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: 36,
                    child:
                        artwork ??
                        const Icon(Icons.description_outlined, size: 22),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (onRemove != null)
          IconButton(
            tooltip: removeLabel,
            icon: const Icon(Icons.close, size: 18),
            onPressed: onRemove,
          ),
      ],
    ),
  );
}
