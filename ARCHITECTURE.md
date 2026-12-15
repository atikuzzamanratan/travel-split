# Technical Architecture

## 1. Recommended stack
- Flutter stable channel and Dart stable compatible with selected Flutter version.
- Material 3.
- Local database: Drift/SQLite is a strong option; agent may recommend an equivalent maintained package.
- State management: choose one maintained approach (Riverpod, Bloc, or Provider) and use consistently.
- Routing: choose a maintained Flutter router or Navigator approach.
- Localization: Flutter gen-l10n/ARB or another standard localization solution.
- Local export: platform-supported file/share packages.
- Notifications are not required for the core MVP; do not add permissions without a product requirement.

The agent must verify current package compatibility and licenses before adding dependencies.

## 2. Architecture style
Use a feature-first, layered architecture:
- Presentation: screens, widgets, view models/controllers.
- Domain: entities, value objects, calculation services, use cases.
- Data: database tables/DAOs, repository implementations, serializers.
- Core: currency, date, localization, errors, theme, shared utilities.

Keep financial calculations independent of Flutter UI and database implementation.

## 3. Suggested project structure

```text
lib/
  app/
    app.dart
    router/
    theme/
    localization/
  core/
    currency/
    database/
    errors/
    formatting/
    utils/
  features/
    trips/
      data/
      domain/
      presentation/
    participants/
      data/
      domain/
      presentation/
    expenses/
      data/
      domain/
      presentation/
    balances/
      domain/
      presentation/
    settlements/
      data/
      domain/
      presentation/
    settings/
      data/
      presentation/
    export/
      data/
      domain/
      presentation/
  main.dart
test/
  core/
  features/
```

## 4. Domain services
Implement pure, testable services:
- `ExpenseSplitCalculator`
- `TripBalanceCalculator`
- `SettlementSuggestionCalculator`
- `CurrencyAmount` / money value object
- `DateOnly` abstraction if needed

These services must not depend on widgets, platform channels, database classes, or network access.

## 5. Repository interfaces
Examples:
- `TripRepository`
- `ParticipantRepository`
- `ExpenseRepository`
- `SettlementRepository`
- `SettingsRepository`

Use transactions for creating/updating an expense and all its allocations.

## 6. Error handling
- Domain validation errors should be typed and actionable.
- Database errors should be translated into user-friendly messages.
- Do not swallow errors silently.
- Do not show raw exceptions or stack traces to users.
- Log only non-sensitive diagnostic details.

## 7. Dependency rules
- Presentation depends on domain abstractions.
- Data implements domain repository contracts.
- Domain must not depend on presentation or data.
- No direct database queries inside widgets.
- No calculation logic duplicated in UI components.

## 8. Performance
- Paginate or efficiently query long expense lists if necessary.
- Add indexes for trip IDs, dates, payer IDs, and expense title search if justified.
- Avoid recalculating all trips when only one trip changes.
- Use database transactions and appropriate async operations.

## 9. Architecture decisions
Before implementation, the agent must document:
- Chosen state management and routing.
- Database package and migration approach.
- Money representation.
- Date-only representation.
- Export mechanism.
- Testing strategy.
- Dependency versions and compatibility.
