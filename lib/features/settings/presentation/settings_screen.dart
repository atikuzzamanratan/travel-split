import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/app/router/app_routes.dart';
import 'package:travelsplit/core/currency/currency_definition.dart';
import 'package:travelsplit/core/currency/currency_mark_position.dart';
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
    final markPosition = ref.watch(currencyMarkPositionProvider);
    final catalog = ref.watch(catalogCurrenciesProvider);
    final custom = ref.watch(customCurrenciesProvider);

    final defaultInCatalog = catalog.any((c) => c.code == defaultCurrency);
    final defaultItems = [
      ...catalog,
      if (!defaultInCatalog)
        SupportedCurrencies.resolve(
          defaultCurrency,
          custom: custom,
        ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 32),
        children: [
          ListTile(
            title: Text(l10n.settingsAppearance),
            subtitle: Text(l10n.settingsTheme),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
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
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: DropdownButtonFormField<String>(
              key: ValueKey(defaultCurrency),
              initialValue: defaultCurrency,
              decoration: InputDecoration(labelText: l10n.tripCurrencyLabel),
              items: [
                for (final currency in defaultItems)
                  DropdownMenuItem(
                    value: currency.code,
                    child: Text(
                      currency.hasSymbol
                          ? '${currency.displayMark} ${currency.code}'
                          : currency.code,
                    ),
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
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: OutlinedButton.icon(
              onPressed: () => _showCustomCurrencyDialog(context, ref),
              icon: const Icon(Icons.add),
              label: Text(l10n.settingsAddCustomCurrency),
            ),
          ),
          if (custom.isNotEmpty) ...[
            ListTile(title: Text(l10n.settingsCustomCurrenciesTitle)),
            for (final currency in custom)
              ListTile(
                title: Text(
                  currency.hasSymbol
                      ? '${currency.displayMark} ${currency.code}'
                      : currency.code,
                ),
                subtitle: Text(
                  '${l10n.settingsCurrencyDecimalsLabel}: ${currency.minorUnit}',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => ref
                      .read(customCurrenciesProvider.notifier)
                      .remove(currency.code),
                ),
              ),
          ],
          const SizedBox(height: 8),
          ListTile(
            title: Text(l10n.settingsCurrencyMarkPosition),
            subtitle: Text(l10n.settingsCurrencyMarkPositionHint),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SegmentedButton<CurrencyMarkPosition>(
              segments: [
                ButtonSegment(
                  value: CurrencyMarkPosition.prefix,
                  label: Text(l10n.settingsCurrencyMarkPrefix),
                ),
                ButtonSegment(
                  value: CurrencyMarkPosition.suffix,
                  label: Text(l10n.settingsCurrencyMarkSuffix),
                ),
              ],
              selected: {markPosition},
              onSelectionChanged: (selected) {
                ref
                    .read(currencyMarkPositionProvider.notifier)
                    .setPosition(selected.first);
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

  Future<void> _showCustomCurrencyDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l10n = AppLocalizations.of(context);
    final codeController = TextEditingController();
    final symbolController = TextEditingController();
    var decimals = 2;
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(l10n.settingsCustomCurrencyTitle),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: codeController,
                      textCapitalization: TextCapitalization.characters,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z]')),
                        LengthLimitingTextInputFormatter(8),
                      ],
                      decoration: InputDecoration(
                        labelText: l10n.settingsCurrencyCodeLabel,
                        hintText: l10n.settingsCurrencyCodeHint,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return l10n.settingsCurrencyCodeRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: symbolController,
                      decoration: InputDecoration(
                        labelText: l10n.settingsCurrencySymbolLabel,
                        hintText: l10n.settingsCurrencySymbolHint,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue: decimals,
                      decoration: InputDecoration(
                        labelText: l10n.settingsCurrencyDecimalsLabel,
                      ),
                      items: [
                        for (final value in const [0, 1, 2, 3])
                          DropdownMenuItem(
                            value: value,
                            child: Text('$value'),
                          ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => decimals = value);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(l10n.commonCancel),
                ),
                FilledButton(
                  onPressed: () {
                    if (formKey.currentState?.validate() != true) return;
                    Navigator.pop(context, true);
                  },
                  child: Text(l10n.commonSave),
                ),
              ],
            );
          },
        );
      },
    );

    if (saved != true) {
      codeController.dispose();
      symbolController.dispose();
      return;
    }

    await ref.read(customCurrenciesProvider.notifier).upsert(
      CurrencyDefinition(
        code: codeController.text.trim().toUpperCase(),
        minorUnit: decimals,
        symbol: symbolController.text.trim(),
      ),
    );
    codeController.dispose();
    symbolController.dispose();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.settingsCustomCurrencySaved)),
    );
  }
}
