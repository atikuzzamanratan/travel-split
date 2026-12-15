# Android Release Checklist

## 1. Before project setup
- Confirm final app name and package ID.
- Recommended ID: `com.lokojtech.travelsplit`.
- Check package ID availability in the developer's Play Console.
- Confirm minimum/target SDK requirements against current Google Play policy.
- Select supported Flutter/Dart versions and dependency versions.

## 2. Build configuration
- Configure application ID consistently.
- Configure app name, launcher icon, splash screen, version name/code.
- Create release signing configuration securely.
- Never commit signing keys, passwords, or service credentials.
- Configure app links only if required.
- Remove debug banners and test configurations from production.

## 3. Store listing
Prepare:
- App title.
- Short description.
- Full description.
- App icon.
- Phone screenshots.
- Feature graphic if required.
- Support contact.
- Privacy policy URL.
- Content rating and target audience declarations.
- Data Safety form based on actual SDKs and app behavior.

## 4. Monetization readiness
- Use production ad IDs only after testing.
- Verify ad placements comply with current policies.
- Configure Play Billing products if Pro is enabled.
- Test purchase, cancellation, pending, restore and refund paths.
- Do not advertise unavailable features.

## 5. Final QA
- Run all tests.
- Build signed Android App Bundle.
- Install and test release build.
- Verify offline functionality.
- Verify database persistence and upgrade migration.
- Verify exports and sharing.
- Verify English/Bangla.
- Verify no debug or sensitive logs.
- Review privacy policy and Data Safety disclosures.

## 6. Release
- Upload to internal testing first.
- Test on real devices.
- Resolve Play Console warnings.
- Roll out gradually where available.
- Monitor crashes, reviews, and user feedback.
- Keep a release/change log.
