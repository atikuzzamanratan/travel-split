import 'package:flutter/material.dart';

/// One choice for sort or filter dropdowns.
final class ListQueryOption<T> {
  const ListQueryOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// Compact sort + filter controls for list screens.
class ListQueryBar<TSort, TFilter> extends StatelessWidget {
  const ListQueryBar({
    super.key,
    required this.sortLabel,
    required this.sortValue,
    required this.sortOptions,
    required this.onSortChanged,
    required this.filterLabel,
    required this.filterValue,
    required this.filterOptions,
    required this.onFilterChanged,
    this.resultCountText,
  });

  final String sortLabel;
  final TSort sortValue;
  final List<ListQueryOption<TSort>> sortOptions;
  final ValueChanged<TSort> onSortChanged;
  final String filterLabel;
  final TFilter filterValue;
  final List<ListQueryOption<TFilter>> filterOptions;
  final ValueChanged<TFilter> onFilterChanged;
  final String? resultCountText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _QueryDropdown<TSort>(
                  label: sortLabel,
                  value: sortValue,
                  options: sortOptions,
                  onChanged: onSortChanged,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QueryDropdown<TFilter>(
                  label: filterLabel,
                  value: filterValue,
                  options: filterOptions,
                  onChanged: onFilterChanged,
                ),
              ),
            ],
          ),
          if (resultCountText != null) ...[
            const SizedBox(height: 6),
            Text(
              resultCountText!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QueryDropdown<T> extends StatelessWidget {
  const _QueryDropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<ListQueryOption<T>> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final resolved = options.any((o) => o.value == value)
        ? value
        : options.first.value;
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        border: const OutlineInputBorder(),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          isExpanded: true,
          isDense: true,
          value: resolved,
          items: [
            for (final option in options)
              DropdownMenuItem(
                value: option.value,
                child: Text(option.label, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (next) {
            if (next != null) onChanged(next);
          },
        ),
      ),
    );
  }
}

/// Circular leading badge showing 1-based list position.
class NumberedListBadge extends StatelessWidget {
  const NumberedListBadge({super.key, required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CircleAvatar(
      radius: 16,
      backgroundColor: theme.colorScheme.secondaryContainer,
      foregroundColor: theme.colorScheme.onSecondaryContainer,
      child: Text(
        '$number',
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
