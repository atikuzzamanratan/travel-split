# Implementation Plan

Deliver in small, reviewable phases. Do not attempt to generate the entire application in one step.

## Phase 0 — Repository and technical inspection
- Inspect existing repository.
- Confirm Flutter/Dart versions and current structure.
- Review documentation and open decisions.
- Propose architecture, dependencies, and implementation sequence.
- No code changes until plan approval.

**Exit:** Product owner approves the technical plan.

## Phase 1 — Project foundation
- Initialize Flutter project if needed.
- Configure app ID, themes, localization, routing, linting.
- Add baseline tests and CI-friendly commands.
- Create core error and result patterns.

**Exit:** App launches in light/dark themes; localization works.

## Phase 2 — Domain and calculation engine
- Implement money value object/minor-unit handling.
- Implement split calculators.
- Implement balance calculator.
- Implement settlement suggestion calculator.
- Write exhaustive unit tests before UI integration.

**Exit:** All calculation invariants pass.

## Phase 3 — Database and repositories
- Implement schema and migrations.
- Implement repositories and transactions.
- Add repository tests.
- Ensure persistence across restart.

**Exit:** Data layer tests pass.

## Phase 4 — Trips and participants
- Trips list/create/edit/archive/delete.
- Participant add/edit and safe historical handling.
- Empty/loading/error states.

**Exit:** User can create a trip and participants offline.

## Phase 5 — Expenses and split editor
- Expense CRUD.
- Category and payer selection.
- Participant selection.
- All approved split methods.
- Allocation preview and validation.

**Exit:** Expense allocations always reconcile exactly.

## Phase 6 — Dashboard and balances
- Trip overview.
- Expense list/detail.
- Participant balances.
- Explanations for paid/share/net.

**Exit:** UI totals match domain calculation tests.

## Phase 7 — Settlement workflow
- Suggested settlements.
- Manual settlement.
- Record/edit/delete settlement.
- Settlement history.

**Exit:** Recording settlements updates balances correctly.

## Phase 8 — Export, settings and localization
- Text share.
- CSV export.
- Language/theme/currency defaults.
- Privacy and about screens.

**Exit:** Export files are valid; both languages work.

## Phase 9 — Monetization (only after approval)
- Add AdMob and billing.
- Keep core workflows usable if SDKs fail.
- Test purchase lifecycle.
- Update privacy policy and Data Safety review.

**Exit:** Monetization does not compromise core app reliability.

## Phase 10 — QA and release
- Full regression.
- Device testing.
- Performance and accessibility review.
- Store listing and signed bundle.
- Internal testing release.

**Exit:** All release gates in `TESTING_QA.md` and `RELEASE.md` pass.

## Agent execution rules
- Work on one phase at a time.
- Do not skip tests.
- Do not silently change product requirements.
- Do not add backend, login, cloud sync, or payment transfer.
- Do not commit/push unless explicitly requested.
- At each phase report changed files, tests run/results, known issues, and next phase.
