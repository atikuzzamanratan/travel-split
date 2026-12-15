import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/app/router/app_routes.dart';
import 'package:travelsplit/core/currency/supported_currencies.dart';
import 'package:travelsplit/features/settings/domain/app_locale_preference.dart';
import 'package:travelsplit/features/settings/presentation/about_screen.dart';
import 'package:travelsplit/features/settings/presentation/settings_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final localePreference = ref.watch(localePreferenceProvider);
    final defaultCurrency = ref.watch(defaultCurrencyCodeProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        children: [
          ListTile(
            title: Text(l10n.settingsAppearance),
            subtitle: Text(l10n.settingsTheme),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(l10n.settingsThemeSystem),
                  icon: const Icon(Icons.brightness_auto),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(l10n.settingsThemeLight),
                  icon: const Icon(Icons.light_mode_outlined),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(l10n.settingsThemeDark),
                  icon: const Icon(Icons.dark_mode_outlined),
                ),
              ],
              selected: {themeMode},
              onSelectionChanged: (selected) {
                ref
                    .read(themeModeProvider.notifier)
                    .setThemeMode(selected.first);
              },
            ),
          ),
          const SizedBox(height: 16),
          ListTile(title: Text(l10n.settingsLanguage)),
          RadioGroup<AppLocalePreference>(
            groupValue: localePreference,
            onChanged: (value) {
              if (value == null) {
                return;
              }
              ref
                  .read(localePreferenceProvider.notifier)
                  .setLocalePreference(value);
            },
            child: Column(
              children: [
                RadioListTile<AppLocalePreference>(
                  value: AppLocalePreference.system,
                  title: Text(l10n.settingsLanguageSystem),
                ),
                RadioListTile<AppLocalePreference>(
                  value: AppLocalePreference.english,
                  title: Text(l10n.settingsLanguageEnglish),
                ),
                RadioListTile<AppLocalePreference>(
                  value: AppLocalePreference.bangla,
                  title: Text(l10n.settingsLanguageBangla),
                ),
              ],
            ),
          ),
          const Divider(),
          ListTile(
            title: Text(l10n.settingsDefaultCurrency),
            subtitle: Text(l10n.settingsDefaultCurrencyHint),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonFormField<String>(
              key: ValueKey(defaultCurrency),
              initialValue: defaultCurrency,
              decoration: InputDecoration(labelText: l10n.tripCurrencyLabel),
              items: [
                for (final currency in SupportedCurrencies.all)
                  DropdownMenuItem(
                    value: currency.code,
                    child: Text(currency.code),
                  ),
              ],
              onChanged: (value) {
                if (value == null) return;
                ref
                    .read(defaultCurrencyCodeProvider.notifier)
                    .setDefaultCurrencyCode(value);
              },
            ),
          ),
          const SizedBox(height: 16),
          const Divider(),
          ListTile(
            title: Text(l10n.settingsAbout),
            subtitle: Text(l10n.settingsVersion(AboutScreen.appVersion)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.about),
          ),
          ListTile(
            title: Text(l10n.settingsPrivacy),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.privacy),
          ),
        ],
      ),
    );
  }
}
