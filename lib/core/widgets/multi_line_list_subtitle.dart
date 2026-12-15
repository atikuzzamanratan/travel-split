import 'package:flutter/material.dart';

/// Stacks non-empty detail lines under a list title (expenses, people, settle).
class MultiLineListSubtitle extends StatelessWidget {
  const MultiLineListSubtitle({super.key, required this.lines});

  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final visible = lines
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList(growable: false);
    if (visible.isEmpty) {
      return const SizedBox.shrink();
    }

    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < visible.length; i++) ...[
          if (i > 0) const SizedBox(height: 2),
          Text(visible[i], style: style),
        ],
      ],
    );
  }
}
