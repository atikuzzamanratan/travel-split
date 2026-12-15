import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travelsplit/features/settings/data/shared_preferences_settings_repository.dart';
import 'package:travelsplit/features/settings/domain/app_locale_preference.dart';

void main() {
  late SharedPreferencesSettingsRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    repository = SharedPreferencesSettingsRepository(prefs);
  });

  test('defaults theme to system and locale to English', () {
    expect(repository.readThemeModeSync(), ThemeMode.system);
    expect(repository.readLocalePreferenceSync(), AppLocalePreference.english);
  });

  test('defaults currency to BDT', () {
    expect(repository.readDefaultCurrencyCodeSync(), 'BDT');
  });

  test('persists theme mode', () async {
    final write = await repository.writeThemeMode(ThemeMode.dark);
    expect(write.isSuccess, isTrue);

    final read = await repository.readThemeMode();
    expect(read.valueOrNull, ThemeMode.dark);
  });

  test('persists locale preference', () async {
    final write = await repository.writeLocalePreference(
      AppLocalePreference.bangla,
    );
    expect(write.isSuccess, isTrue);

    final read = await repository.readLocalePreference();
    expect(read.valueOrNull, AppLocalePreference.bangla);
  });

  test('persists default currency code', () async {
    final write = await repository.writeDefaultCurrencyCode('USD');
    expect(write.isSuccess, isTrue);

    final read = await repository.readDefaultCurrencyCode();
    expect(read.valueOrNull, 'USD');
    expect(repository.readDefaultCurrencyCodeSync(), 'USD');
  });
}
