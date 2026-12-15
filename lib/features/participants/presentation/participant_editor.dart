import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/core/database/database_providers.dart';
import 'package:travelsplit/core/errors/failure_message.dart';
import 'package:travelsplit/features/participants/domain/participant.dart';
import 'package:travelsplit/features/participants/presentation/participants_providers.dart';

Future<void> showParticipantEditor({
  required BuildContext context,
  required WidgetRef ref,
  required String tripId,
  Participant? existing,
  required List<Participant> currentParticipants,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return _ParticipantEditorSheet(
        tripId: tripId,
        existing: existing,
        currentParticipants: currentParticipants,
        parentRef: ref,
      );
    },
  );
}

class _ParticipantEditorSheet extends ConsumerStatefulWidget {
  const _ParticipantEditorSheet({
    required this.tripId,
    required this.existing,
    required this.currentParticipants,
    required this.parentRef,
  });

  final String tripId;
  final Participant? existing;
  final List<Participant> currentParticipants;
  final WidgetRef parentRef;

  @override
  ConsumerState<_ParticipantEditorSheet> createState() =>
      _ParticipantEditorSheetState();
}

class _ParticipantEditorSheetState
    extends ConsumerState<_ParticipantEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _noteController;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existing?.displayName ?? '',
    );
    _noteController = TextEditingController(text: widget.existing?.note ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;

    final l10n = AppLocalizations.of(context);
    final name = _nameController.text.trim();
    final duplicate = widget.currentParticipants.any(
      (p) =>
          p.id != widget.existing?.id &&
          p.displayName.toLowerCase() == name.toLowerCase(),
    );
    if (duplicate) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.participantDuplicateTitle),
          content: Text(l10n.participantDuplicateBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.commonContinue),
            ),
          ],
        ),
      );
      if (proceed != true) return;
    }

    setState(() => _saving = true);
    final note = _noteController.text.trim();
    final repo = widget.parentRef.read(participantRepositoryProvider);
    final existing = widget.existing;
    final result = existing == null
        ? await repo.add(
            tripId: widget.tripId,
            displayName: name,
            note: note.isEmpty ? null : note,
          )
        : await repo.update(
            Participant(
              id: existing.id,
              tripId: existing.tripId,
              displayName: name,
              colorKey: existing.colorKey,
              note: note.isEmpty ? null : note,
              createdAt: existing.createdAt,
              updatedAt: existing.updatedAt,
            ),
          );

    if (!mounted) return;
    setState(() => _saving = false);

    result.fold(
      onSuccess: (_) {
        widget.parentRef.invalidate(participantsByTripProvider(widget.tripId));
        final messenger = ScaffoldMessenger.of(context);
        Navigator.pop(context);
        messenger.showSnackBar(SnackBar(content: Text(l10n.participantSaved)));
      },
      onFailure: (failure) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failureMessage(failure))));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.existing == null
                  ? l10n.participantAddTitle
                  : l10n.participantEditTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              autofocus: true,
              decoration: InputDecoration(labelText: l10n.participantNameLabel),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.participantNameRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteController,
              decoration: InputDecoration(labelText: l10n.participantNoteLabel),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(l10n.commonSave),
            ),
          ],
        ),
      ),
    );
  }
}
