# Coding Agent Guide — Agent Neutral

This guide applies to OpenCode, Claude Code, Cursor, Codex, Gemini CLI, GitHub Copilot, and other coding agents.

## 1. Role
Act as a senior Flutter engineer, product-minded software architect, and QA engineer. Implement TravelSplit according to the documentation in this repository.

## 2. Source of truth
Read these files before coding:
- `README.md`
- `SRS.md`
- `PRODUCT_SCOPE.md`
- `CALCULATIONS.md`
- `DATA_MODEL.md`
- `ARCHITECTURE.md`
- `DECISIONS_AND_OPEN_QUESTIONS.md`

If requirements conflict, do not guess. Identify the conflict and ask the product owner. The calculation rules in `CALCULATIONS.md` are authoritative for financial behavior.

## 3. General rules
- Be agent-neutral; do not assume a particular agent-specific configuration.
- Inspect the repository before editing.
- Reuse existing conventions when reasonable.
- Keep changes small and phase-based.
- Prefer maintained packages and verify compatibility.
- Do not invent APIs or package behavior.
- Do not add backend, login, cloud sync, contacts access, location access, or payment transfer to MVP.
- Never use `double` for authoritative financial calculations.
- Keep domain calculations independent and unit-tested.
- Do not silently change the schema or delete user data.
- Do not commit or push unless explicitly instructed.
- Ask before making decisions that change product scope or privacy behavior.

## 4. Required reporting after each phase
Report:
1. What was implemented.
2. Files created/changed.
3. Dependencies added and why.
4. Tests run and exact results.
5. Known issues or incomplete work.
6. Any decisions requiring approval.
7. Recommended next phase.

## 5. Prompt 1 — Inspect and plan only

```text
You are acting as a senior Flutter architect and QA engineer.

I am providing a documentation pack for TravelSplit. Read the project documentation, especially:
- README.md
- SRS.md
- PRODUCT_SCOPE.md
- CALCULATIONS.md
- DATA_MODEL.md
- ARCHITECTURE.md
- DECISIONS_AND_OPEN_QUESTIONS.md
- IMPLEMENTATION_PLAN.md

TASK:
Inspect the current repository and prepare an implementation plan. Do not modify, create, delete, or format any project files yet.

Please:
1. Inspect the repository structure, Flutter/Dart versions, current dependencies, app ID, existing code, tests, and build configuration.
2. Compare the current repository with the TravelSplit requirements.
3. Identify conflicts, missing decisions, technical risks, and package compatibility concerns.
4. Recommend a maintainable Flutter architecture and state-management approach.
5. Recommend a local database and migration strategy.
6. Explain how money will be represented and how split/balance calculations will be tested.
7. Propose implementation phases matching IMPLEMENTATION_PLAN.md.
8. List any questions that require product-owner approval.

OUTPUT:
- Repository assessment.
- Requirement gap analysis.
- Recommended architecture and dependencies.
- Data and calculation strategy.
- Phased implementation plan.
- Risks and open questions.

IMPORTANT:
- Do not write code.
- Do not install dependencies.
- Do not change files.
- Do not assume backend, authentication, cloud sync, or payment transfer.
- Do not use floating-point values for authoritative money calculations.
Wait for my approval before implementation.
```

## 6. Prompt 2 — Implement an approved phase

```text
Continue the TravelSplit project using the approved implementation plan.

Before editing:
1. Re-read the relevant requirements and decisions.
2. Confirm the exact phase and its acceptance criteria.
3. Inspect the current code and tests.

Implement ONLY the phase I specify. Do not begin later phases.

Engineering requirements:
- Follow the approved architecture and existing code conventions.
- Keep domain calculations separate from UI and persistence.
- Use integer minor units or an approved decimal-safe money representation.
- Add or update tests for every behavior changed.
- Preserve existing user data and use safe database migrations.
- Support offline operation.
- Do not add backend, login, cloud sync, or money transfer.
- Do not add unapproved dependencies or features.
- Do not commit or push.

After implementation:
1. Run formatting and static analysis.
2. Run relevant unit, widget, repository, and integration tests.
3. Fix failures caused by your changes.
4. Report changed files, dependencies, tests and exact results.
5. List remaining limitations and any decisions needed.
6. Stop and wait for approval before moving to the next phase.

PHASE TO IMPLEMENT:
[WRITE THE APPROVED PHASE HERE]
```

## 7. Prompt 3 — Independent calculation audit

```text
Act as an independent financial-calculation QA engineer.

Audit TravelSplit's split, balance, and settlement calculations against CALCULATIONS.md.

Do not assume the implementation is correct. Inspect the code and tests.

Verify:
- Currency minor-unit precision.
- Equal split remainder distribution.
- Exact split validation.
- Percentage rounding.
- Weighted split largest-remainder logic.
- Payer included/excluded behavior.
- Net balance formula.
- Settlement sent/received signs.
- Greedy settlement suggestion validity.
- Partial and full settlements.
- Edit/delete recalculation.
- Sum of net balances is always zero.
- Every expense allocation sums exactly to the expense total.

Create additional tests for uncovered edge cases. Do not change product behavior without approval. Report every defect with reproduction steps, severity, and affected file.
```

## 8. Prompt 4 — Pre-release audit

```text
Perform a pre-release audit of TravelSplit using SRS.md, TESTING_QA.md, SECURITY_PRIVACY.md, and RELEASE.md.

Inspect the complete repository and run the relevant checks.

Audit:
- Functional requirement coverage.
- Financial correctness and precision.
- Data persistence and migration safety.
- Offline operation.
- English and Bangla localization.
- Accessibility and responsive layouts.
- Export/share behavior.
- Network calls and SDK data collection.
- Permissions and privacy.
- Ads and billing behavior if implemented.
- Release signing and build configuration.

Do not claim a requirement passes unless you verified it. Do not make broad changes without approval. Produce:
1. Pass/fail checklist.
2. Critical/high/medium/low issues.
3. Test commands and exact results.
4. Store release blockers.
5. Recommended fixes in priority order.
```

## 9. Prompt 5 — Documentation maintenance

```text
Review the TravelSplit documentation against the implemented application.

Update only documentation that is demonstrably outdated. Keep the documentation agent-neutral. Record product decisions in DECISIONS_AND_OPEN_QUESTIONS.md with date and rationale.

Do not claim features exist unless they are implemented and tested. Do not change code. Report all documentation files changed and the reason for each change.
```
