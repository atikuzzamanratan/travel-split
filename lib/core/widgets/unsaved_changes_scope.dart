import 'package:flutter/material.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';

/// Blocks back/pop when [isDirty] and asks before discarding.
class UnsavedChangesScope extends StatefulWidget {
  const UnsavedChangesScope({
    super.key,
    required this.isDirty,
    required this.child,
  });

  final bool isDirty;
  final Widget child;

  static Future<bool> confirmDiscard(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.unsavedChangesTitle),
        content: Text(l10n.unsavedChangesBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.unsavedChangesDiscard),
          ),
        ],
      ),
    );
    return result == true;
  }

  @override
  State<UnsavedChangesScope> createState() => _UnsavedChangesScopeState();
}

class _UnsavedChangesScopeState extends State<UnsavedChangesScope> {
  var _allowPop = false;

  @override
  Widget build(BuildContext context) {
    final block = widget.isDirty && !_allowPop;
    return PopScope(
      canPop: !block,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || !block) return;
        final discard = await UnsavedChangesScope.confirmDiscard(context);
        if (!context.mounted || !discard) return;
        setState(() => _allowPop = true);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        });
      },
      child: widget.child,
    );
  }
}
