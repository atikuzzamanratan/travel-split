# Monetization Strategy

## 1. Monetization hypothesis
Potential model:
- Free tier with core trip and expense functionality.
- AdMob banner ads in non-critical areas.
- Optional one-time Pro unlock to remove ads and unlock convenience features.

Validate market demand and store policy before finalizing limits or prices.

## 2. Free tier recommendation
Keep the core value usable:
- Create and manage trips.
- Add participants.
- Add expenses and use all core split methods.
- View balances and settlement suggestions.
- Record settlements.
- Basic text share.
- A reasonable number of active trips if a limit is validated.

Do not lock calculation correctness or access to existing trip data behind payment.

## 3. Pro feature candidates
- Unlimited active trips.
- PDF reports.
- CSV export (consider keeping basic CSV free).
- Full backup and restore.
- Receipt attachments.
- Advanced trip statistics.
- Custom categories and templates.
- Remove ads.

## 4. Ads
- Use test ad IDs during development.
- Never click live ads during testing.
- Avoid ads on expense entry, split editing, settlement confirmation, and other high-focus flows.
- Prefer a restrained banner on Trips or Settings.
- Do not let ad load failures affect core features.
- Review current Google Play and AdMob policies before release.

## 5. Billing
- Use Google Play Billing through a maintained Flutter package.
- Verify purchase state using supported platform mechanisms.
- Provide restore purchase.
- Handle pending, cancelled, refunded, and unavailable states.
- Do not hardcode product IDs in multiple places.
- Keep Pro status handling testable.
- Do not claim a purchase succeeded until platform confirmation is received.

## 6. Pricing and limits
No final price, active-trip cap, or Pro feature limit is set in this specification. Validate through competitor research, user feedback, and store experiments before launch.
