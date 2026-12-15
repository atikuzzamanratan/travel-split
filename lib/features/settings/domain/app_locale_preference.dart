/// User language preference (system / English / Bangla).
enum AppLocalePreference { system, english, bangla }

extension AppLocalePreferenceX on AppLocalePreference {
  String get storageValue => name;

  static AppLocalePreference fromStorage(String? value) {
    return AppLocalePreference.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AppLocalePreference.english,
    );
  }
}
