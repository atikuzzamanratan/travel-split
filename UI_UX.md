# UI/UX Requirements

## 1. Design direction
- Modern, clean, friendly travel utility.
- Minimal visual clutter.
- Strong emphasis on readable totals and clear balance direction.
- Use a consistent currency display.
- Avoid making the app look like a banking or money-transfer app.

## 2. Navigation
Recommended bottom navigation:
1. Trips
2. Activity (optional global recent activity; may be omitted in MVP)
3. Settings

Within a trip use a top-level tab or segmented navigation:
- Overview
- Expenses
- People
- Settle up

Prefer a simple navigation structure over excessive tabs.

## 3. Required screens

### 3.1 Trips
- Active trip cards.
- Archived trips entry.
- Create Trip button.
- Empty state explaining the first step.
- Show trip name, destination (if supplied), date range (if supplied), and total expense.

### 3.2 Create/Edit Trip
- Trip name (required).
- Destination (optional plain text).
- Start/end dates (optional).
- Base currency selector.
- Notes (optional).
- Validation and save/cancel.

### 3.3 Trip Overview
- Total expenses.
- Number of expenses and participants.
- Your net balance (if current user identity is configured; otherwise do not assume who "you" are).
- Participant balance summary.
- Recent expenses.
- Add Expense primary action.
- Settle Up action.

### 3.4 Expenses
- Search and filter.
- Date, title, category, amount and payer.
- Add, edit, delete.
- Clear empty state.

### 3.5 Add/Edit Expense
- Title.
- Amount with currency.
- Date.
- Category.
- Paid by.
- Split among participants.
- Split method.
- Split allocation editor.
- Allocation total and remaining amount.
- Save disabled until valid.

### 3.6 Participants
- Participant list.
- Paid, share, and net balance.
- Add/edit participant.
- Participant detail with related expenses and settlements.

### 3.7 Settle Up
- Clear explanation: "Suggested payments to settle recorded balances".
- From → To → Amount.
- Mark as recorded/paid action.
- Manual settlement entry.
- Settlement history.
- Never label a suggestion as a completed payment.

### 3.8 Settings
- Language.
- Theme.
- Default currency.
- Export/backup entry if available.
- Privacy policy.
- About and support.
- Pro / restore purchase if billing exists.

## 4. Interaction requirements
- Use confirmation for destructive operations.
- Use inline validation near the relevant field.
- Show a clear allocation sum: "Allocated 80.00 of 100.00".
- Do not allow save while there is an unallocated or overallocated amount.
- Keep the most common expense flow short.
- Preserve form data if the user temporarily navigates away where practical.
- Provide clear success/error feedback.

## 5. Visual system
The agent may propose a coherent palette and typography, but must:
- Support light and dark themes.
- Maintain accessible contrast.
- Use color plus text/icon to communicate owed/receivable states.
- Avoid relying on red/green alone.
- Use consistent spacing, corner radius, and component styles.
- Use Material 3 unless there is a documented reason not to.

## 6. Accessibility
- Support Android font scaling.
- Semantic labels for controls.
- Minimum comfortable touch targets.
- Screen-reader descriptions for balance and settlement rows.
- Do not truncate critical amounts or participant names without a way to inspect them.
- Test long Bangla strings and smaller screens.
