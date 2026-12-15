import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travelsplit/core/currency/money_format.dart';
import 'package:travelsplit/features/settings/presentation/settings_providers.dart';
import 'package:travelsplit/features/trips/domain/trip_currency.dart';

String formatMoneyWithRef(
  WidgetRef ref, {
  required int minorUnits,
  required String currencyCode,
  required int minorUnit,
  String? symbolOverride,
}) {
  final custom = ref.read(customCurrenciesProvider);
  final position = ref.read(currencyMarkPositionProvider);
  return formatMoney(
    minorUnits: minorUnits,
    currencyCode: currencyCode,
    minorUnit: minorUnit,
    position: position,
    customCurrencies: custom,
    symbolOverride: symbolOverride,
  );
}

int minorUnitForTripCurrency({
  required String currencyCode,
  required List<TripCurrency> tripCurrencies,
  required int fallbackMinorUnit,
}) {
  for (final currency in tripCurrencies) {
    if (currency.currencyCode == currencyCode) {
      return currency.currencyMinorUnit;
    }
  }
  return fallbackMinorUnit;
}

String? symbolForTripCurrency({
  required String currencyCode,
  required List<TripCurrency> tripCurrencies,
}) {
  for (final currency in tripCurrencies) {
    if (currency.currencyCode == currencyCode) {
      final symbol = currency.symbol?.trim();
      if (symbol != null && symbol.isNotEmpty) return symbol;
      return null;
    }
  }
  return null;
}
