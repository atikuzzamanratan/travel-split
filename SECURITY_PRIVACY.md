# Security and Privacy Requirements

## 1. Data classification
Trip names, participant names, destinations, expense titles, notes, and amounts can reveal personal information. Treat all trip records as private user data.

## 2. Local storage
- Store app data in the app's private storage/database.
- Do not store data in public shared folders by default.
- Use OS-provided secure storage only for secrets, not as a replacement for a database.
- Evaluate database encryption only if the threat model and implementation justify it; do not claim encryption unless it is actually implemented and tested.

## 3. Network behavior
- No trip or participant data may be transmitted to a server in MVP.
- Ads and billing SDKs may communicate with their providers; disclose their behavior in the privacy policy and Google Play Data Safety form.
- Do not include personal trip data in analytics events, crash reports, or logs.
- Do not add analytics without product-owner approval and privacy review.

## 4. Permissions
- Do not request contacts, location, camera, microphone, or storage permissions unless a corresponding feature requires them.
- If receipt capture is added, request camera access only when needed and explain why.
- Use Android photo picker where possible instead of broad storage permission.

## 5. Export safety
- Sharing/export is a user-initiated action.
- Preview sensitive content before sharing.
- Avoid writing exported files to public storage unless the user explicitly chooses that destination.
- Do not expose private notes by default.

## 6. App lock
App lock is not required for MVP. If added later, use platform biometrics/PIN securely and do not invent custom cryptography.

## 7. Privacy policy and Play Console
- Clearly explain local data storage.
- Disclose ads, billing, analytics, and crash-reporting SDKs actually included.
- Complete Data Safety based on the real build and SDK behavior, not assumptions.
- Provide a privacy policy URL before release if required by the distribution setup.
- Do not claim "no data collected" without checking every SDK and Play Console requirement.
