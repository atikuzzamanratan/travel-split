import 'package:flutter/material.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.privacyTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(l10n.privacyBody, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}
