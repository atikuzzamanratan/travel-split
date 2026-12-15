# Data Model and Local Persistence

## 1. Storage principles
- Use a maintained local relational database package suitable for Flutter (for example, Drift/SQLite or another justified option).
- Keep database access behind repositories.
- Use database transactions for multi-record writes.
- Use stable IDs (UUID or database-generated IDs).
- Persist money in integer minor units.
- Persist dates in a timezone-safe date-only representation when they represent calendar dates.
- Do not store derived balances as the source of truth; calculate from source records or maintain a carefully invalidated cache.

## 2. Entities

### Trip
- `id`
- `name`
- `destination` nullable
- `start_date` nullable
- `end_date` nullable
- `currency_code`
- `currency_minor_unit`
- `notes` nullable
- `status` active/archived
- `created_at`
- `updated_at`

### Participant
- `id`
- `trip_id`
- `display_name`
- `color_key` nullable
- `note` nullable
- `created_at`
- `updated_at`

### Expense
- `id`
- `trip_id`
- `title`
- `amount_minor`
- `currency_code`
- `expense_date`
- `category_id`
- `payer_participant_id`
- `split_method` equal/exact/percentage/weighted
- `note` nullable
- `created_at`
- `updated_at`

### ExpenseAllocation
- `id`
- `expense_id`
- `participant_id`
- `amount_minor`
- Optional metadata: `input_value` / `input_type` for showing how a split was entered.
- Unique constraint on (`expense_id`, `participant_id`).

### Settlement
- `id`
- `trip_id`
- `from_participant_id`
- `to_participant_id`
- `amount_minor`
- `settlement_date`
- `note` nullable
- `payment_method_label` nullable
- `created_at`
- `updated_at`

### ExpenseCategory
- `id`
- `name_key` or localized key
- `icon_key`
- `is_default`
- `sort_order`

### AppSettings
- `key`
- `value`

## 3. Relationships and integrity
- Trip has many participants, expenses, settlements.
- Expense has one payer and many allocations.
- Expense allocations must reference participants in the same trip as the expense.
- Settlement sender and receiver must belong to the same trip as the settlement.
- Deleting a participant referenced by expenses/settlements must be blocked or require a safe historical-preservation strategy. Never cascade-delete financial history silently.
- Deleting a trip may cascade-delete its data only after explicit confirmation.

## 4. Derived values
Calculate on demand:
- Total trip expenses.
- Paid amount per participant.
- Allocated share per participant.
- Settlement sent/received.
- Net balance.
- Suggested settlements.

A cache may be introduced only with tests and clear invalidation rules.

## 5. Migrations
- Maintain schema version.
- Every migration must be tested against a database created by the previous released version.
- Never drop or rewrite user data without a deliberate migration plan.
- Keep backup/export format versioned.
- Include rollback or recovery guidance where feasible.

## 6. Backup and restore
MVP can begin with CSV/text export. If a full backup is implemented:
- Use a versioned JSON archive with schema version.
- Include trips, participants, expenses, allocations, settlements, and settings required for restoration.
- Validate archive structure and sizes before import.
- Import atomically in a transaction.
- Offer merge vs replace only if both behaviors are clearly specified; otherwise use replace with explicit warning.
- Do not import arbitrary file paths or execute file content.
- Consider encryption for full backups if they contain sensitive trip data.

## 7. Deletion behavior
- Deleting an expense also deletes its allocations.
- Deleting a settlement recalculates balances.
- Participant deletion is restricted if financial history exists; prefer an archive/inactive state.
- Trip deletion removes associated data only after explicit user confirmation.
