import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/features/settings/domain/app_locale_preference.dart';
import 'package:travelsplit/features/settings/domain/settings_repository.dart';

/// [SettingsRepository] backed by [SharedPreferences].
final class SharedPreferencesSettingsRepository implements SettingsRepository {
  SharedPreferencesSettingsRepository(this._prefs);

  static const themeKey = 'settings.theme_mode';
  static const localeKey = 'settings.locale';
  static const currencyKey = 'settings.default_currency';

  /// Product-approved MVP default for new trips.
  static const defaultCurrencyCode = 'BDT';

  final SharedPreferences _prefs;

  ThemeMode readThemeModeSync() =>
      _themeModeFromStorage(_prefs.getString(themeKey));

  AppLocalePreference readLocalePreferenceSync() =>
      AppLocalePreferenceX.fromStorage(_prefs.getString(localeKey));

  String readDefaultCurrencyCodeSync() =>
      _prefs.getString(currencyKey) ?? defaultCurrencyCode;

  @override
  Future<Result<ThemeMode>> readThemeMode() async {
    try {
      return Success(readThemeModeSync());
    } on Object catch (error) {
      return Failure(StorageFailure('Could not read theme.', cause: error));
    }
  }

  @override
  Future<Result<void>> writeThemeMode(ThemeMode mode) async {
    try {
      await _prefs.setString(themeKey, mode.name);
      return const Success(null);
    } on Object catch (error) {
      return Failure(StorageFailure('Could not save theme.', cause: error));
    }
  }

  @override
  Future<Result<AppLocalePreference>> readLocalePreference() async {
    try {
      return Success(readLocalePreferenceSync());
    } on Object catch (error) {
      return Failure(StorageFailure('Could not read language.', cause: error));
    }
  }

  @override
  Future<Result<void>> writeLocalePreference(
    AppLocalePreference preference,
  ) async {
    try {
      await _prefs.setString(localeKey, preference.storageValue);
      return const Success(null);
    } on Object catch (error) {
      return Failure(StorageFailure('Could not save language.', cause: error));
    }
  }

  @override
  Future<Result<String>> readDefaultCurrencyCode() async {
    try {
      return Success(readDefaultCurrencyCodeSync());
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not read default currency.', cause: error),
      );
    }
  }

  @override
  Future<Result<void>> writeDefaultCurrencyCode(String code) async {
    try {
      await _prefs.setString(currencyKey, code);
      return const Success(null);
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not save default currency.', cause: error),
      );
    }
  }

  static ThemeMode _themeModeFromStorage(String? value) {
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => ThemeMode.system,
    );
  }
}
