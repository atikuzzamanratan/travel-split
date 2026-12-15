# Software Requirements Specification (SRS)

## 1. Introduction

### 1.1 Purpose
Specify the functional and non-functional requirements for TravelSplit, an offline-first group travel expense splitter for Android.

### 1.2 Scope
Users create trips, register participants, record shared expenses, allocate expense shares, review balances, record settlements, and share trip summaries.

### 1.3 Definitions
- **Trip:** A container for participants, expenses, and settlements.
- **Participant:** A person included in a trip. A participant does not need an app account.
- **Payer:** Participant who initially paid an expense.
- **Expense share:** The amount assigned to a participant for an expense.
- **Net balance:** Amount paid minus amount owed, adjusted by recorded settlements.
- **Settlement:** A recorded reimbursement between two participants.
- **Base currency:** The single currency used for calculations within a trip.

## 2. Users and assumptions

- Primary users: friends, families, couples, colleagues, and small travel groups.
- The organizer may enter expenses on behalf of the group.
- Participants may not have TravelSplit installed.
- MVP data is stored on one device.
- Users share summaries or settlement instructions externally; the app does not synchronize live group edits.

## 3. Functional requirements

### FR-01 Create and manage trips
- Create a trip with a required name and optional destination, start date, end date, notes, and base currency.
- Edit trip details.
- Archive and restore trips.
- Delete a trip only after a clear confirmation explaining that associated data will be removed.
- Show active and archived trips separately.

**Acceptance:** A user can create, edit, archive, restore, and delete a trip without network access.

### FR-02 Manage participants
- Add participants with a display name.
- Optionally assign a color/avatar or note.
- Edit participant names.
- Mark a participant inactive only if the data model supports it without corrupting historical records.
- Prevent duplicate participant names within a trip only with a user-friendly warning; do not silently merge people.

**Acceptance:** Every expense and settlement references valid participants belonging to the same trip.

### FR-03 Record expenses
- Add expense title/description, amount, date, category, payer, optional notes, and split method.
- Amount must be greater than zero.
- Date must be valid.
- Payer must be a participant in that trip.
- Allow editing and deleting expenses with confirmation when the change affects balances.
- Support optional receipt attachment only if approved for MVP; default MVP may omit images to keep scope lean.

### FR-04 Split expenses
Support these methods:
1. Equal split among selected participants.
2. Exact amount per selected participant.
3. Percentage split.
4. Shares/weights split (for example 2 shares vs 1 share).

Rules:
- User selects which participants are included in an expense.
- Allocations must add up exactly to the expense total after currency-minor-unit rounding.
- The UI must show any remainder allocation before saving.
- The app must reject invalid allocations rather than silently saving inconsistent values.

### FR-05 Expense categories
Provide editable or fixed default categories such as:
- Accommodation
- Food & drinks
- Transport
- Fuel
- Tickets & activities
- Shopping
- Groceries
- Other

Category management can be limited to predefined categories in MVP.

### FR-06 Trip dashboard
Show:
- Total recorded trip expenses.
- Expense count.
- Participant count.
- Per-person paid amount.
- Per-person share/owed amount.
- Current net balance.
- Recent expenses.
- Shortcut to add expense.

Avoid presenting the total as an actual bank/account balance.

### FR-07 Balances
- Calculate net balances from expenses and recorded settlements.
- Positive balance means the participant should receive money.
- Negative balance means the participant owes money.
- Zero means settled.
- Provide a clear explanation of how the balance is calculated.

### FR-08 Settlement suggestions
- Generate a simplified list of transfers between participants that settles all net balances.
- Each suggestion includes payer, receiver, amount, and currency.
- Suggestions are advisory records only; no money is transferred.
- The app must not create a settlement record merely because a suggestion was displayed.
- User must explicitly mark a transfer as paid/recorded.

### FR-09 Record settlements
- Record a settlement from one participant to another with amount, date, optional note, and optional payment method label.
- Validate participants, positive amount, and available outstanding balance according to the chosen product rule.
- Allow edit/delete with recalculation.
- Clearly label a settlement as user-recorded, not bank-verified.

### FR-10 Search, filter and sort
- Search expenses by title or note.
- Filter by participant/payer, category, and date range.
- Sort by date, amount, or title.

### FR-11 Export and sharing
- Share a human-readable trip summary and settlement instructions through Android share sheet.
- Export CSV for expenses and balances.
- PDF export may be Pro or a later phase.
- Include trip name, currency, participants, expense totals, balances, and generated date.
- Do not include private notes unless the user explicitly selects them.
- Show a preview/confirmation before sharing sensitive details.

### FR-12 Settings
- Language: system default, English, Bangla.
- Theme: system, light, dark.
- Default currency for new trips.
- Number/date formatting.
- Privacy policy, app version, support/contact.
- Pro status and restore purchase where billing is implemented.

### FR-13 Offline behavior
All core features must work offline. Internet may be needed for ads, billing validation, or optional future integrations, but app functionality must not depend on them.

## 4. Non-functional requirements

- NFR-01: All financial calculations use integer minor units or a decimal-safe representation.
- NFR-02: No `double` values may be used as authoritative stored money amounts or for final financial arithmetic.
- NFR-03: The app must remain usable without internet.
- NFR-04: App startup and common list operations should feel responsive on supported mid-range Android devices.
- NFR-05: Data must persist across app restarts and app upgrades.
- NFR-06: Database migrations must preserve trips, participants, expenses, allocations, and settlements.
- NFR-07: UI must support English and Bangla text without clipping.
- NFR-08: Provide accessible labels, adequate contrast, scalable text, and touch targets.
- NFR-09: No secret keys or credentials in source control.
- NFR-10: Avoid collecting personal information that is not necessary.
- NFR-11: No unexpected network transmission of trip or participant data.
- NFR-12: Errors must be understandable and must not expose stack traces to users.

## 5. MVP acceptance criteria

The MVP is acceptable when:
- A user can create a trip and add at least two participants.
- A user can add expenses using all approved split methods.
- Every saved expense allocation exactly equals its expense amount.
- Balances are correct for all test scenarios in `CALCULATIONS.md`.
- Settlement suggestions settle net balances within the currency's minor-unit precision.
- Settlements can be recorded and balances update correctly.
- Data survives app restart.
- Core flows work in airplane mode.
- English and Bangla UI are usable.
- Tests pass and release checklist is completed.
