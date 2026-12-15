import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/core/errors/failure_message.dart';
import 'package:travelsplit/features/balances/presentation/balances_providers.dart';
import 'package:travelsplit/features/expenses/presentation/expenses_providers.dart';
import 'package:travelsplit/features/export/domain/trip_export_builder.dart';
import 'package:travelsplit/features/export/domain/trip_export_bundle.dart';
import 'package:travelsplit/features/export/presentation/export_providers.dart';
import 'package:travelsplit/features/participants/presentation/participants_providers.dart';
import 'package:travelsplit/features/settlements/presentation/settlements_providers.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';

Future<void> showTripExportSheet({
  required BuildContext context,
  required WidgetRef ref,
  required Trip trip,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      return SafeArea(
        child: _TripExportSheetBody(trip: trip, parentRef: ref),
      );
    },
  );
}

class _TripExportSheetBody extends StatefulWidget {
  const _TripExportSheetBody({required this.trip, required this.parentRef});

  final Trip trip;
  final WidgetRef parentRef;

  @override
  State<_TripExportSheetBody> createState() => _TripExportSheetBodyState();
}

class _TripExportSheetBodyState extends State<_TripExportSheetBody> {
  var _busy = false;

  TripExportTextLabels _labels(AppLocalizations l10n) {
    return TripExportTextLabels(
      appTitle: l10n.appTitle,
      summaryTitle: l10n.exportTextSummaryHeading,
      totalExpensesLabel: l10n.overviewTotalExpenses,
      balancesTitle: l10n.overviewBalancesTitle,
      suggestionsTitle: l10n.settleSuggestionsTitle,
      expensesTitle: l10n.expensesTitle,
      settlementsTitle: l10n.settleHistoryTitle,
      settledLabel: l10n.balanceSettled,
      shouldReceiveLabel: l10n.balanceShouldReceive,
      owesLabel: l10n.balanceOwes,
      transferLine: l10n.settleTransferLine,
      noSuggestions: l10n.settleSuggestionsEmpty,
      noExpenses: l10n.expensesEmpty,
      disclaimer: l10n.exportDisclaimer,
      exportedAtLabel: l10n.exportTimestamp,
    );
  }

  Future<({TripExportBundle bundle, String subject})> _buildBundle(
    AppLocalizations l10n,
  ) async {
    final tripId = widget.trip.id;
    final ref = widget.parentRef;
    final participants = await ref.read(
      participantsByTripProvider(tripId).future,
    );
    final expenses = await ref.read(expensesByTripProvider(tripId).future);
    final categories = await ref.read(expenseCategoriesProvider.future);
    final settlements = await ref.read(
      settlementsByTripProvider(tripId).future,
    );
    final summary = await ref.read(tripBalanceSummaryProvider(tripId).future);
    final suggestions = await ref.read(
      settlementSuggestionsProvider(tripId).future,
    );

    final bundle = ref
        .read(tripExportBuilderProvider)
        .build(
          trip: widget.trip,
          participants: participants,
          expenses: expenses,
          categories: categories,
          settlements: settlements,
          balanceSummary: summary,
          suggestions: suggestions,
          labels: _labels(l10n),
        );
    return (bundle: bundle, subject: l10n.exportShareSubject(widget.trip.name));
  }

  Future<void> _shareText() async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context);
    try {
      final ready = await _buildBundle(l10n);
      if (!mounted) return;
      await widget.parentRef
          .read(tripShareServiceProvider)
          .shareText(ready.bundle.textSummary, subject: ready.subject);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.exportSharedMessage)));
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failureMessage(error))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _shareCsv() async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context);
    try {
      final ready = await _buildBundle(l10n);
      if (!mounted) return;
      await widget.parentRef
          .read(tripShareServiceProvider)
          .shareCsvFiles(ready.bundle, subject: ready.subject);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.exportCsvSharedMessage)));
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failureMessage(error))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              l10n.exportSheetTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              l10n.exportSheetBody,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.chat_outlined),
            title: Text(l10n.exportShareTextAction),
            subtitle: Text(l10n.exportShareTextSubtitle),
            enabled: !_busy,
            onTap: _shareText,
          ),
          ListTile(
            leading: const Icon(Icons.table_chart_outlined),
            title: Text(l10n.exportShareCsvAction),
            subtitle: Text(l10n.exportShareCsvSubtitle),
            enabled: !_busy,
            onTap: _shareCsv,
          ),
          if (_busy)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
