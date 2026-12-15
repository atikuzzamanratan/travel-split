import 'package:travelsplit/features/balances/domain/balance_models.dart';

/// Per-currency ledger summaries for a trip (no FX conversion).
final class MultiCurrencyBalanceSummary {
  const MultiCurrencyBalanceSummary({required this.byCurrency});

  final Map<String, TripBalanceSummary> byCurrency;

  List<String> get currencyCodes => byCurrency.keys.toList(growable: false);

  TripBalanceSummary? forCurrency(String code) => byCurrency[code];
}
