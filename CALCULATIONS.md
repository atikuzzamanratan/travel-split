# Financial Calculations and Settlement Rules

This document is authoritative for calculation behavior. Implement tests before or alongside calculation code.

## 1. Currency representation
- Never use binary floating-point `double` as authoritative money storage or for final calculations.
- Store money as integer minor units (for example, 1234 means 12.34 for a currency with 2 decimal places), or use a vetted decimal library with explicit scale.
- Store currency code per trip (ISO 4217 where applicable).
- Store currency minor-unit scale/configuration explicitly; do not assume every currency has two decimal places.
- Format values for display using locale-aware currency formatting.
- Do not convert between currencies in MVP.

## 2. Core definitions

Each trip has an immutable **funding model** chosen at create time: `payAsYouGo` (default) or `commonFund`.

### 2.1 Pay as you go
For participant `i`:
- `paid_i` = sum of expense amounts paid by participant i.
- `share_i` = sum of expense allocations assigned to participant i.
- `settlement_sent_i` = total settlements sent by i.
- `settlement_received_i` = total settlements received by i.
- `net_i = paid_i - share_i + settlement_sent_i - settlement_received_i`.

### 2.2 Common fund
Members deposit into a shared pot; expenses are paid from the pot (no individual payer).

For participant `i`:
- `deposited_i` = sum of fund deposits by participant i.
- `share_i` = sum of expense allocations assigned to participant i (same split methods as pay-as-you-go).
- Settlements use the same sent/received rules as above.

Pot (informational, per currency):
- `pot_remaining = sum(deposits) - sum(expenses)`.
- Soft-warn in UI if an expense would make the pot negative; do not hard-block MVP.

To keep `sum(net) == 0` when the pot is not empty:
- If `pot_remaining > 0`, allocate that leftover back to depositors in proportion to deposits (largest-remainder) as `pot_return_i` (unused deposit credit).
- If `pot_remaining < 0`, allocate the deficit as extra `share_i` in proportion to existing shares (or equally if nobody has a share yet).

Then:
- `paid_i` / `deposited_i` = gross deposits (unchanged for display).
- `pot_return_i` / unused fund credit = this member’s share of money still in the pot (shown in UI as “Still in fund”).
- `net_i = deposited_i - pot_return_i - share_i + settlement_sent_i - settlement_received_i`.

Interpretation (both modes):
- `net_i > 0`: participant should receive money **from other members**.
- `net_i < 0`: participant owes money **to other members**.
- `net_i = 0`: participant is settled with others.
- Money counted in `pot_return_i` is still in the shared fund, not a person-to-person debt.

Across all participants, the sum of net balances must equal zero. This is a mandatory invariant.

## 3. Equal split
Given total `T` minor units and `N` selected participants:
- `base = floor(T / N)`.
- `remainder = T - base*N`.
- Assign `base` to each participant.
- Distribute the remaining minor units one at a time using a deterministic, documented order (recommended: selected participant order in the expense form).
- The allocation sum must equal T exactly.

Example: 1001 minor units among 3 participants → 334, 334, 333.

## 4. Exact amount split
- User enters each participant's share in minor units.
- Sum must equal expense total exactly.
- Reject negative shares.
- Zero share may be allowed only if participant is selected for visibility; preferably require positive shares for selected participants.

## 5. Percentage split
- Percentages must be non-negative and sum exactly to 100% at the chosen precision.
- Convert each percentage to minor units using a deterministic rounding strategy.
- Assign residual minor units deterministically so the final allocation sum equals the total.
- UI must show the final currency allocation before saving.
- Define percentage input precision (recommended up to 2 decimal places) and document it.

## 6. Shares/weights split
- Each selected participant has a positive integer or decimal weight (recommended positive integer for MVP).
- `raw_share_i = T * weight_i / sum(weights)`.
- Convert to minor units using deterministic largest-remainder allocation:
  1. Calculate each exact rational share.
  2. Assign floor minor units.
  3. Distribute remaining units to participants with largest fractional remainders.
  4. Use stable participant order as tie-breaker.
- Final allocations sum exactly to T.

## 7. Expense and settlement rules
- Expense payer must be a participant in the trip.
- The payer is not automatically excluded from the split.
- An expense may be split among any non-empty subset of trip participants.
- A settlement is a transfer between two different participants.
- A settlement amount must be positive.
- Settlements reduce the sender's debt and the receiver's receivable.
- Do not include settlements in the total trip expense metric.

## 8. Settlement suggestion algorithm
Input: each participant's net balance after all expenses and recorded settlements.
- Creditors have positive balances.
- Debtors have negative balances.
- Repeatedly match a debtor and creditor:
  - transfer = min(abs(debtor balance), creditor balance)
  - create suggestion from debtor to creditor for transfer amount
  - reduce both remaining balances by transfer
  - move to next participant when balance reaches zero.
- Use deterministic ordering (for example, participant creation order) so the same data produces the same suggestions.
- This greedy algorithm produces a valid settlement plan, though not necessarily the only or globally unique plan.
- Never write suggested transfers as actual settlements automatically.

## 9. Rounding and precision invariants
- Every expense allocation sum equals expense total.
- Sum of all participant net balances equals zero.
- Every settlement has a sender and receiver from the same trip.
- No settlement is between the same participant.
- A settlement suggestion total from all debtors equals total creditor balances.
- No negative expense amount or settlement amount.
- Calculations must be deterministic across runs and platforms.

## 10. Worked example

Trip currency: BDT  
Participants: A, B, C

Expenses:
- A pays 900.00, split equally by A, B, C → each share 300.00.
- B pays 300.00, split equally by A and B → each share 150.00.

Before settlement:
- A paid 900.00, share 450.00 → net +450.00.
- B paid 300.00, share 450.00 → net -150.00.
- C paid 0.00, share 300.00 → net -300.00.
- Net sum = 0.00.

Suggested transfers:
- C pays A 300.00.
- B pays A 150.00.

After both are recorded:
- All net balances = 0.00.

## 11. Required unit tests
Include:
- Equal split exact division.
- Equal split with remainder.
- Exact split under, over, and exact total.
- Percentage split rounding and remainder.
- Weighted split with tie cases.
- Participant pays and participates in own expense.
- Expense split excludes payer.
- Multiple expenses.
- Settlement sent/received.
- Partial settlement.
- Full settlement.
- Edit/delete expense recalculates.
- Edit/delete settlement recalculates.
- Net balance sum zero invariant.
- Zero-decimal and three-decimal currency configurations where supported.
