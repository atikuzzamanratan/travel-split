import 'package:flutter/material.dart';
import 'package:travelsplit/core/currency/currency_definition.dart';
import 'package:travelsplit/core/currency/currency_mark_position.dart';
import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/features/settings/domain/app_locale_preference.dart';

/// Persistence contract for app-level preferences.
abstract interface class SettingsRepository {
  Future<Result<ThemeMode>> readThemeMode();

  Future<Result<void>> writeThemeMode(ThemeMode mode);

  Future<Result<AppLocalePreference>> readLocalePreference();

  Future<Result<void>> writeLocalePreference(AppLocalePreference preference);

  Future<Result<String>> readDefaultCurrencyCode();

  Future<Result<void>> writeDefaultCurrencyCode(String code);

  Future<Result<CurrencyMarkPosition>> readCurrencyMarkPosition();

  Future<Result<void>> writeCurrencyMarkPosition(CurrencyMarkPosition position);

  Future<Result<List<CurrencyDefinition>>> readCustomCurrencies();

  Future<Result<void>> writeCustomCurrencies(List<CurrencyDefinition> currencies);
}
