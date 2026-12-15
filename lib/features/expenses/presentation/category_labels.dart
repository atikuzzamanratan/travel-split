import 'package:travelsplit/app/localization/generated/app_localizations.dart';

String categoryLabel(AppLocalizations l10n, String nameKey) {
  return switch (nameKey) {
    'category_accommodation' => l10n.category_accommodation,
    'category_food_drinks' => l10n.category_food_drinks,
    'category_transport' => l10n.category_transport,
    'category_fuel' => l10n.category_fuel,
    'category_tickets_activities' => l10n.category_tickets_activities,
    'category_shopping' => l10n.category_shopping,
    'category_groceries' => l10n.category_groceries,
    'category_other' => l10n.category_other,
    _ => nameKey,
  };
}
