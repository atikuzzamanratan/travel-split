import 'package:flutter/material.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const appVersion = '0.1.0';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Image.asset(
              'assets/branding/logo.png',
              height: 72,
              fit: BoxFit.contain,
              semanticLabel: l10n.appTitle,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.appTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(l10n.tagline, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Text(
            l10n.settingsVersion(appVersion),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Text(l10n.aboutBody, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}
