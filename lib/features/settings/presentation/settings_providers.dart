import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travelsplit/core/currency/currency_definition.dart';
import 'package:travelsplit/core/currency/currency_mark_position.dart';
import 'package:travelsplit/core/currency/supported_currencies.dart';
import 'package:travelsplit/features/settings/data/shared_preferences_settings_repository.dart';
import 'package:travelsplit/features/settings/domain/app_locale_preference.dart';
import 'package:travelsplit/features/settings/domain/settings_repository.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw StateError('sharedPreferencesProvider must be overridden in main().');
});

final sharedPreferencesSettingsRepositoryProvider =
    Provider<SharedPreferencesSettingsRepository>((ref) {
      return SharedPreferencesSettingsRepository(
        ref.watch(sharedPreferencesProvider),
      );
    });

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return ref.watch(sharedPreferencesSettingsRepositoryProvider);
});

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

final localePreferenceProvider =
    NotifierProvider<LocalePreferenceController, AppLocalePreference>(
      LocalePreferenceController.new,
    );

final defaultCurrencyCodeProvider =
    NotifierProvider<DefaultCurrencyCodeController, String>(
      DefaultCurrencyCodeController.new,
    );

final currencyMarkPositionProvider =
    NotifierProvider<CurrencyMarkPositionController, CurrencyMarkPosition>(
      CurrencyMarkPositionController.new,
    );

final customCurrenciesProvider =
    NotifierProvider<CustomCurrenciesController, List<CurrencyDefinition>>(
      CustomCurrenciesController.new,
    );

/// Built-ins + user customs, de-duplicated by code (built-in wins).
final catalogCurrenciesProvider = Provider<List<CurrencyDefinition>>((ref) {
  final custom = ref.watch(customCurrenciesProvider);
  final seen = <String>{};
  final result = <CurrencyDefinition>[];
  for (final currency in [...SupportedCurrencies.all, ...custom]) {
    final code = currency.code.toUpperCase();
    if (seen.add(code)) {
      result.add(
        currency.code == code
            ? currency
            : currency.copyWith(code: code),
      );
    }
  }
  return result;
});

final class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    return ref
        .watch(sharedPreferencesSettingsRepositoryProvider)
        .readThemeModeSync();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await ref.read(settingsRepositoryProvider).writeThemeMode(mode);
  }
}

final class LocalePreferenceController extends Notifier<AppLocalePreference> {
  @override
  AppLocalePreference build() {
    return ref
        .watch(sharedPreferencesSettingsRepositoryProvider)
        .readLocalePreferenceSync();
  }

  Future<void> setLocalePreference(AppLocalePreference preference) async {
    state = preference;
    await ref
        .read(settingsRepositoryProvider)
        .writeLocalePreference(preference);
  }
}

final class DefaultCurrencyCodeController extends Notifier<String> {
  @override
  String build() {
    return ref
        .watch(sharedPreferencesSettingsRepositoryProvider)
        .readDefaultCurrencyCodeSync();
  }

  Future<void> setDefaultCurrencyCode(String code) async {
    state = code.toUpperCase();
    await ref.read(settingsRepositoryProvider).writeDefaultCurrencyCode(code);
  }
}

final class CurrencyMarkPositionController
    extends Notifier<CurrencyMarkPosition> {
  @override
  CurrencyMarkPosition build() {
    return ref
        .watch(sharedPreferencesSettingsRepositoryProvider)
        .readCurrencyMarkPositionSync();
  }

  Future<void> setPosition(CurrencyMarkPosition position) async {
    state = position;
    await ref
        .read(settingsRepositoryProvider)
        .writeCurrencyMarkPosition(position);
  }
}

final class CustomCurrenciesController
    extends Notifier<List<CurrencyDefinition>> {
  @override
  List<CurrencyDefinition> build() {
    return ref
        .watch(sharedPreferencesSettingsRepositoryProvider)
        .readCustomCurrenciesSync();
  }

  Future<void> upsert(CurrencyDefinition currency) async {
    final code = currency.code.toUpperCase().trim();
    if (code.isEmpty) return;
    final next = [
      for (final existing in state)
        if (existing.code.toUpperCase() != code) existing,
      CurrencyDefinition(
        code: code,
        minorUnit: currency.minorUnit,
        symbol: currency.symbol.trim(),
      ),
    ];
    state = next;
    await ref.read(settingsRepositoryProvider).writeCustomCurrencies(next);
  }

  Future<void> remove(String code) async {
    final upper = code.toUpperCase();
    final next = [
      for (final existing in state)
        if (existing.code.toUpperCase() != upper) existing,
    ];
    state = next;
    await ref.read(settingsRepositoryProvider).writeCustomCurrencies(next);
  }
}

Locale? resolveAppLocale(AppLocalePreference preference) {
  return switch (preference) {
    AppLocalePreference.system => null,
    AppLocalePreference.english => const Locale('en'),
    AppLocalePreference.bangla => const Locale('bn'),
  };
}
