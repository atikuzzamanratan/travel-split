import 'package:travelsplit/core/currency/money_format.dart';
import 'package:travelsplit/core/currency/supported_currencies.dart';
import 'package:travelsplit/core/time/date_display.dart';
import 'package:travelsplit/features/balances/domain/balance_models.dart';
import 'package:travelsplit/features/expenses/domain/expense.dart';
import 'package:travelsplit/features/export/domain/csv_codec.dart';
import 'package:travelsplit/features/export/domain/trip_export_bundle.dart';
import 'package:travelsplit/features/participants/domain/participant.dart';
import 'package:travelsplit/features/settlements/domain/settlement.dart';
import 'package:travelsplit/features/settlements/domain/settlement_suggestion.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';

/// Labels for the human-readable text summary (from l10n).
final class TripExportTextLabels {
  const TripExportTextLabels({
    required this.appTitle,
    required this.summaryTitle,
    required this.totalExpensesLabel,
    required this.balancesTitle,
    required this.suggestionsTitle,
    required this.expensesTitle,
    required this.settlementsTitle,
    required this.settledLabel,
    required this.shouldReceiveLabel,
    required this.owesLabel,
    required this.transferLine,
    required this.noSuggestions,
    required this.noExpenses,
    required this.disclaimer,
    required this.exportedAtLabel,
  });

  final String appTitle;
  final String summaryTitle;
  final String totalExpensesLabel;
  final String balancesTitle;
  final String suggestionsTitle;
  final String expensesTitle;
  final String settlementsTitle;
  final String settledLabel;
  final String Function(String amount) shouldReceiveLabel;
  final String Function(String amount) owesLabel;
  final String Function(String from, String to, String amount) transferLine;
  final String noSuggestions;
  final String noExpenses;
  final String disclaimer;
  final String Function(String timestamp) exportedAtLabel;
}

/// Pure builder for trip text share and CSV export (no Flutter/IO).
final class TripExportBuilder {
  const TripExportBuilder();

  TripExportBundle build({
    required Trip trip,
    required List<Participant> participants,
    required List<Expense> expenses,
    required List<ExpenseCategory> categories,
    required List<Settlement> settlements,
    required TripBalanceSummary balanceSummary,
    required List<SettlementSuggestion> suggestions,
    required TripExportTextLabels labels,
    DateTime? exportedAtUtc,
    bool includeNotes = false,
  }) {
    final at = exportedAtUtc ?? DateTime.now().toUtc();
    final nameById = {for (final p in participants) p.id: p.displayName};
    final categoryById = {for (final c in categories) c.id: c.nameKey};
    final stamp = _fileStamp(at);
    final safeTrip = _safeFileToken(trip.name);

    String money(int minor, {String? currencyCode}) => formatMoney(
      minorUnits: minor,
      currencyCode: currencyCode ?? trip.currencyCode,
      minorUnit: trip.currencyMinorUnit,
    );

    final text = _buildTextSummary(
      trip: trip,
      nameById: nameById,
      expenses: expenses,
      settlements: settlements,
      balanceSummary: balanceSummary,
      suggestions: suggestions,
      labels: labels,
      money: money,
      exportedAt: at,
      includeNotes: includeNotes,
    );

    final files = [
      TripExportFile(
        fileName: 'TravelSplit_${safeTrip}_${stamp}_expenses.csv',
        contents: _expensesCsv(
          trip: trip,
          expenses: expenses,
          nameById: nameById,
          categoryById: categoryById,
          money: money,
          includeNotes: includeNotes,
        ),
      ),
      TripExportFile(
        fileName: 'TravelSplit_${safeTrip}_${stamp}_allocations.csv',
        contents: _allocationsCsv(
          trip: trip,
          expenses: expenses,
          nameById: nameById,
          money: money,
        ),
      ),
      TripExportFile(
        fileName: 'TravelSplit_${safeTrip}_${stamp}_balances.csv',
        contents: _balancesCsv(
          trip: trip,
          balances: balanceSummary.balances,
          nameById: nameById,
          money: money,
        ),
      ),
      TripExportFile(
        fileName: 'TravelSplit_${safeTrip}_${stamp}_settlements.csv',
        contents: _settlementsCsv(
          trip: trip,
          settlements: settlements,
          nameById: nameById,
          money: money,
          includeNotes: includeNotes,
        ),
      ),
    ];

    return TripExportBundle(
      tripName: trip.name,
      exportedAtUtc: at,
      textSummary: text,
      files: files,
    );
  }

  String _buildTextSummary({
    required Trip trip,
    required Map<String, String> nameById,
    required List<Expense> expenses,
    required List<Settlement> settlements,
    required TripBalanceSummary balanceSummary,
    required List<SettlementSuggestion> suggestions,
    required TripExportTextLabels labels,
    required String Function(int minor, {String? currencyCode}) money,
    required DateTime exportedAt,
    required bool includeNotes,
  }) {
    final buffer = StringBuffer()
      ..writeln(labels.appTitle)
      ..writeln(labels.summaryTitle)
      ..writeln(trip.name);
    if (trip.destination != null && trip.destination!.trim().isNotEmpty) {
      buffer.writeln(trip.destination);
    }
    buffer
      ..writeln(SupportedCurrencies.symbolFor(trip.currencyCode))
      ..writeln(labels.exportedAtLabel(exportedAt.toIso8601String()))
      ..writeln()
      ..writeln(
        '${labels.totalExpensesLabel}: '
        '${money(balanceSummary.totalExpensesMinor)}',
      )
      ..writeln()
      ..writeln(labels.balancesTitle);

    for (final balance in balanceSummary.balances) {
      final name = nameById[balance.participantId] ?? balance.participantId;
      final amount = money(balance.netMinor.abs());
      final status = balance.netMinor == 0
          ? labels.settledLabel
          : balance.netMinor > 0
          ? labels.shouldReceiveLabel(amount)
          : labels.owesLabel(amount);
      buffer.writeln('- $name: $status');
    }

    buffer
      ..writeln()
      ..writeln(labels.suggestionsTitle);
    if (suggestions.isEmpty) {
      buffer.writeln(labels.noSuggestions);
    } else {
      for (final suggestion in suggestions) {
        buffer.writeln(
          '- ${labels.transferLine(nameById[suggestion.fromParticipantId] ?? suggestion.fromParticipantId, nameById[suggestion.toParticipantId] ?? suggestion.toParticipantId, money(suggestion.amountMinor))}',
        );
      }
    }

    buffer
      ..writeln()
      ..writeln(labels.expensesTitle);
    if (expenses.isEmpty) {
      buffer.writeln(labels.noExpenses);
    } else {
      for (final expense in expenses) {
        final payer = expense.payerParticipantId == null
            ? 'common_fund'
            : (nameById[expense.payerParticipantId!] ??
                  expense.payerParticipantId!);
        final line =
            '- ${DateDisplay.formatWithTime(expense.expenseDate, expense.expenseTimeMinutes)} · ${expense.title} · '
            '${money(expense.amountMinor, currencyCode: expense.currencyCode)} · $payer';
        buffer.writeln(line);
        if (includeNotes &&
            expense.note != null &&
            expense.note!.trim().isNotEmpty) {
          buffer.writeln('  ${expense.note}');
        }
      }
    }

    if (settlements.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln(labels.settlementsTitle);
      for (final settlement in settlements) {
        buffer.writeln(
          '- ${settlement.settlementDate.toIso()} · ${labels.transferLine(nameById[settlement.fromParticipantId] ?? settlement.fromParticipantId, nameById[settlement.toParticipantId] ?? settlement.toParticipantId, money(settlement.amountMinor, currencyCode: settlement.currencyCode))}',
        );
        if (includeNotes &&
            settlement.note != null &&
            settlement.note!.trim().isNotEmpty) {
          buffer.writeln('  ${settlement.note}');
        }
      }
    }

    buffer
      ..writeln()
      ..writeln(labels.disclaimer);
    return buffer.toString().trimRight();
  }

  String _expensesCsv({
    required Trip trip,
    required List<Expense> expenses,
    required Map<String, String> nameById,
    required Map<String, String> categoryById,
    required String Function(int minor, {String? currencyCode}) money,
    required bool includeNotes,
  }) {
    final header = <Object?>[
      'date',
      'time',
      'title',
      'category',
      'payer',
      'total',
      'currency',
      'split_method',
      if (includeNotes) 'note',
    ];
    final rows = <List<Object?>>[
      header,
      for (final expense in expenses)
        [
          expense.expenseDate.toIso(),
          expense.timeLabel,
          expense.title,
          categoryById[expense.categoryId] ?? expense.categoryId,
          expense.payerParticipantId == null
              ? 'common_fund'
              : (nameById[expense.payerParticipantId!] ??
                    expense.payerParticipantId!),
          money(expense.amountMinor, currencyCode: expense.currencyCode),
          expense.currencyCode,
          expense.splitMethod.name,
          if (includeNotes) expense.note ?? '',
        ],
    ];
    return CsvCodec.document(rows);
  }

  String _allocationsCsv({
    required Trip trip,
    required List<Expense> expenses,
    required Map<String, String> nameById,
    required String Function(int minor, {String? currencyCode}) money,
  }) {
    final rows = <List<Object?>>[
      [
        'expense_id',
        'expense_title',
        'participant',
        'allocated_amount',
        'currency',
      ],
      for (final expense in expenses)
        for (final allocation in expense.allocations)
          [
            expense.id,
            expense.title,
            nameById[allocation.participantId] ?? allocation.participantId,
            money(allocation.amountMinor),
            trip.currencyCode,
          ],
    ];
    return CsvCodec.document(rows);
  }

  String _balancesCsv({
    required Trip trip,
    required List<ParticipantBalance> balances,
    required Map<String, String> nameById,
    required String Function(int minor, {String? currencyCode}) money,
  }) {
    final rows = <List<Object?>>[
      [
        'participant',
        'paid',
        'share',
        'settlements_sent',
        'settlements_received',
        'net_balance',
        'currency',
      ],
      for (final balance in balances)
        [
          nameById[balance.participantId] ?? balance.participantId,
          money(balance.paidMinor),
          money(balance.shareMinor),
          money(balance.settlementSentMinor),
          money(balance.settlementReceivedMinor),
          money(balance.netMinor),
          trip.currencyCode,
        ],
    ];
    return CsvCodec.document(rows);
  }

  String _settlementsCsv({
    required Trip trip,
    required List<Settlement> settlements,
    required Map<String, String> nameById,
    required String Function(int minor, {String? currencyCode}) money,
    required bool includeNotes,
  }) {
    final rows = <List<Object?>>[
      ['date', 'from', 'to', 'amount', 'currency', if (includeNotes) 'note'],
      for (final settlement in settlements)
        [
          settlement.settlementDate.toIso(),
          nameById[settlement.fromParticipantId] ??
              settlement.fromParticipantId,
          nameById[settlement.toParticipantId] ?? settlement.toParticipantId,
          money(settlement.amountMinor, currencyCode: settlement.currencyCode),
          settlement.currencyCode,
          if (includeNotes) settlement.note ?? '',
        ],
    ];
    return CsvCodec.document(rows);
  }

  static String _fileStamp(DateTime utc) {
    final y = utc.year.toString().padLeft(4, '0');
    final m = utc.month.toString().padLeft(2, '0');
    final d = utc.day.toString().padLeft(2, '0');
    final h = utc.hour.toString().padLeft(2, '0');
    final min = utc.minute.toString().padLeft(2, '0');
    final s = utc.second.toString().padLeft(2, '0');
    return '$y$m${d}T$h$min${s}Z';
  }

  static String _safeFileToken(String name) {
    final cleaned = name
        .trim()
        .replaceAll(RegExp(r'[^\w\-]+'), '_')
        .replaceAll(RegExp(r'_+'), '_');
    if (cleaned.isEmpty) {
      return 'trip';
    }
    return cleaned.length <= 40 ? cleaned : cleaned.substring(0, 40);
  }
}
