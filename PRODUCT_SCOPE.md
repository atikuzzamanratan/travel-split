# Product Scope and MVP

## 1. Product vision
Make group-trip expense tracking simple enough that one person can maintain clear, fair records for everyone.

## 2. Target users
- Friends taking a trip together.
- Families sharing holiday costs.
- Couples sharing travel expenses.
- Small tour groups.
- Colleagues travelling for work.

## 3. Main value proposition
"Record once, see who owes whom, and settle up without spreadsheet calculations."

## 4. MVP features (P0)
- Create/edit/archive/delete trips.
- Add/edit participants.
- Record expenses and select payer.
- Equal, exact, percentage, and weighted split.
- Expense list and detail.
- Trip dashboard.
- Per-person paid, owed, and net balance.
- Settlement suggestions.
- Manually record settlements.
- Expense categories.
- Local persistence and database migrations.
- English and Bangla.
- Light/dark/system theme.
- Text share and CSV export.
- Privacy policy and basic app settings.

## 5. Should-have features (P1)
- PDF trip report.
- Receipt image attachments.
- Expense duplication.
- Custom categories.
- Trip templates.
- Optional participant color/avatar.
- Multi-payer expenses.
- More detailed settlement history.

## 6. Future features (P2)
- Household/group collaboration with cloud sync.
- Invite participants via link or QR code.
- Live multi-device updates.
- Multi-currency expenses with exchange-rate snapshots.
- Currency conversion service.
- Trip itinerary and packing checklist.
- Map and location-based features.
- OCR receipt scanning.
- Widgets and advanced analytics.

## 7. Explicitly out of scope for MVP
- User accounts and authentication.
- Backend, cloud database, and live synchronization.
- Money transfer, wallet, payment gateway, or bank connection.
- Automatic bank transaction import.
- Guaranteed participant payment.
- Real-time exchange rates.
- Booking flights/hotels.
- Social network or public trip sharing.
- AI expense interpretation.

## 8. User stories

- As an organizer, I want to create a trip so I can keep all shared costs together.
- As an organizer, I want to add participants even if they do not use the app.
- As a user, I want to record who paid so the app can calculate fair balances.
- As a user, I want to split an expense equally or customize shares.
- As a user, I want to see who owes whom without manual calculations.
- As a user, I want to record that a reimbursement happened.
- As a user, I want to share a summary with the group.
- As a user, I want my trip data to remain available offline.

## 9. Product success measures
Track only privacy-respecting, consent-compliant aggregate metrics if analytics are added:
- Trip creation completion rate.
- First expense creation rate.
- Expenses per trip.
- Percentage of trips with at least two participants.
- Settlement suggestion viewed.
- Export/share usage.
- Crash-free sessions.

Do not collect participant names, expense descriptions, exact amounts, destinations, or notes in analytics.
