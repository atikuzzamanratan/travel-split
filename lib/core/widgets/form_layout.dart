import 'package:flutter/material.dart';

/// Shared spacing for form screens so fields don’t feel cramped.
abstract final class FormLayout {
  static const edgePadding = EdgeInsets.fromLTRB(20, 16, 20, 32);
  static const fieldGap = SizedBox(height: 16);
  static const sectionGap = SizedBox(height: 24);
  static const sectionTitleGap = SizedBox(height: 10);
}

/// Date row styled like other outlined/filled form fields.
class FormDateField extends StatelessWidget {
  const FormDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onPick,
    this.helperText,
    this.onClear,
  });

  final String label;
  final String value;
  final String? helperText;
  final VoidCallback onPick;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onClear != null)
              IconButton(
                onPressed: onClear,
                icon: const Icon(Icons.clear),
              ),
            IconButton(
              onPressed: onPick,
              icon: const Icon(Icons.calendar_today_outlined),
            ),
          ],
        ),
      ),
      child: Text(value, style: Theme.of(context).textTheme.bodyLarge),
    );
  }
}
