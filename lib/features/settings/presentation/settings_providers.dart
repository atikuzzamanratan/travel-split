import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
    state = code;
    await ref.read(settingsRepositoryProvider).writeDefaultCurrencyCode(code);
  }
}

Locale? resolveAppLocale(AppLocalePreference preference) {
  return switch (preference) {
    AppLocalePreference.system => null,
    AppLocalePreference.english => const Locale('en'),
    AppLocalePreference.bangla => const Locale('bn'),
  };
}
