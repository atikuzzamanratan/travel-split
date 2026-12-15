# Localization Requirements

## 1. Languages
- English (`en`)
- Bangla (`bn`)

## 2. Implementation
- Use Flutter localization tooling or another standard localization approach.
- Do not hardcode user-facing strings in widgets.
- Keep translation keys stable.
- Use pluralization and parameterized strings correctly.
- Review Bangla translations for natural wording rather than literal machine translation.

## 3. Formatting
- Format currency using the trip currency and selected locale.
- Preserve currency code where ambiguity is possible.
- Date display follows selected locale, while stored date values remain locale-independent.
- Use locale-aware number formatting for display only.
- Do not parse user-entered localized text as a financial value without explicit normalization and validation.

## 4. UI validation
Test:
- Long Bangla labels.
- Mixed English/Bangla names.
- Large amounts.
- Long participant names.
- Small Android screens.
- Increased system font size.
- RTL readiness should be considered, but MVP languages are left-to-right.
