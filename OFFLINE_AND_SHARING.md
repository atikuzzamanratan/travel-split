# Offline Operation, Export and Sharing

## 1. Offline-first behavior
- Trip creation, participant management, expense entry, split calculations, balances, settlement recording, search, and local history work with no network.
- Do not block core features if ads fail to load.
- Do not require remote authentication.
- Do not silently upload trip information.

## 2. Single-device MVP boundary
The MVP has one authoritative local copy on the organizer's device. Other participants do not automatically see changes. Make this limitation clear in onboarding/help and before sharing.

## 3. Sharing
- Use the Android share sheet.
- Text summary should be readable in common messaging apps.
- Include only the selected trip summary and settlement suggestions.
- Do not include private notes by default.
- Never send messages automatically.
- User chooses the destination app and recipient.

## 4. CSV export
Suggested CSV files:
- `expenses.csv`: date, title, category, payer, total, currency, split method.
- `allocations.csv`: expense ID, participant, allocated amount, currency.
- `balances.csv`: participant, paid, share, settlements sent, settlements received, net balance.
- `settlements.csv`: date, from, to, amount, currency, note (only if user opts in).

Requirements:
- Escape commas, quotes, and line breaks correctly.
- Use UTF-8.
- Include currency code.
- Avoid locale-formatted amounts in machine-readable CSV; use normalized decimal strings or integer minor units plus scale.
- Provide a clear file name and export timestamp.

## 5. Full backup future scope
A backup should preserve all records and relationships, not just visible expense rows. Use a versioned format, validate imports, and make import atomic.

## 6. No live synchronization
Do not simulate collaboration through manual exports. If collaboration is added later, design a backend, identity, conflict resolution, and access-control model as a separate product phase.
