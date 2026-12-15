# Testing and Quality Assurance

## 1. Required test layers

### Unit tests
- Money amount parsing/formatting.
- Equal split and remainder.
- Exact split validation.
- Percentage allocation.
- Weighted allocation.
- Balance calculations.
- Settlement suggestion algorithm.
- Currency minor-unit behavior.
- Date and sorting logic.
- CSV escaping and serialization.

### Repository/database tests
- Create/read/update/delete trip.
- Participant relationships.
- Expense + allocations written atomically.
- Settlement persistence.
- Database migrations.
- Foreign key/integrity rules.
- Data survives close/reopen.

### Widget tests
- Create trip validation.
- Participant add/edit.
- Expense form validation.
- Split method switching.
- Allocation preview and invalid states.
- Balance display.
- Settlement confirmation.
- English/Bangla layout.
- Light/dark themes.

### Integration tests
- Create trip → add participants → add expenses → view balances → generate suggestions → record settlement.
- Edit and delete expense; verify balance changes.
- Export CSV and verify contents.
- Airplane mode core workflow.
- App restart and data persistence.

## 2. Required edge cases
- One participant.
- Two participants.
- Many participants.
- Zero amount rejected.
- Negative amount rejected.
- Very large amount within supported limits.
- Equal split with remainder.
- Exact split mismatch.
- Percentage totals below/above 100.
- Weighted split tie remainders.
- Payer excluded from split.
- Participant has both credit and debt across different expenses.
- Partial settlement.
- Over-settlement attempt.
- Delete expense after settlement.
- Duplicate participant names.
- Currency with zero or three minor-unit digits where supported.
- Empty trip.
- Long trip and expense lists.

## 3. Financial invariants to assert
- Each expense's allocation sum equals expense total.
- Sum of participant net balances is zero.
- Settlement suggestions reconcile all positive and negative net balances.
- Recording a settlement changes balances by equal and opposite amounts.
- Editing/deleting source records recomputes balances accurately.

## 4. Manual QA
- Test on at least one small and one large Android screen.
- Test current supported Android versions based on Play Console requirements.
- Test airplane mode.
- Test app background/resume.
- Test app upgrade from previous schema.
- Test system font scaling.
- Test Bangla and English.
- Verify no ads overlap critical actions.
- Verify no trip data appears in logs.

## 5. Release gate
Do not release with:
- Failing tests.
- Incorrect money calculations.
- Data loss or migration failure.
- Broken export.
- Unexplained network transmission.
- Missing privacy disclosures.
- Critical accessibility/layout defects.
