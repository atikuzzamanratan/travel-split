# TravelSplit — Project Documentation

**Product:** TravelSplit  
**Working tagline:** Split trip expenses. Settle up simply.  
**Recommended Android application ID:** `com.lokojtech.travelsplit`  
**Publisher:** Lokoj Tech  
**Platform:** Android first  
**Technology:** Flutter + Dart  
**Architecture:** Offline-first, local data only for MVP  
**Languages:** English and Bangla  
**Document status:** Initial product specification; validate open decisions before implementation.

## 1. Product summary

TravelSplit helps friends, families, couples, and travel groups record shared trip expenses and understand who owes whom. Users create a trip, add participants, record expenses paid by one or more people, choose how each expense is split, and view simplified settlements.

The MVP is a single-device, offline-first app. It does not require accounts, a backend, cloud synchronization, or real-time collaboration. The trip organizer can enter expenses for the group and share a readable summary or settlement instructions using the Android share sheet.

## 2. Product principles

- Make adding an expense fast and understandable.
- Make every calculation explainable and auditable.
- Never lose money precision through floating-point calculations.
- Clearly distinguish recorded expenses, balances, and actual payments.
- Work without an internet connection.
- Do not imply that the app transfers money.
- Keep private trip data on the device unless the user explicitly exports or shares it.

## 3. Documentation index

| File | Purpose |
|---|---|
| `SRS.md` | Software requirements and acceptance criteria |
| `PRODUCT_SCOPE.md` | MVP, exclusions, user stories and priorities |
| `USER_FLOWS.md` | Main journeys and interaction rules |
| `UI_UX.md` | Screens, navigation, visual and accessibility requirements |
| `CALCULATIONS.md` | Currency-safe expense, balance and settlement rules |
| `DATA_MODEL.md` | Local entities, schema, migrations and backup format |
| `ARCHITECTURE.md` | Flutter structure, layers and technical decisions |
| `OFFLINE_AND_SHARING.md` | Offline behavior, export, import and sharing constraints |
| `SECURITY_PRIVACY.md` | Data protection, permissions and privacy requirements |
| `MONETIZATION.md` | Free/Pro hypothesis, ads and billing requirements |
| `LOCALIZATION.md` | English/Bangla language and formatting |
| `TESTING_QA.md` | Unit, widget, integration and release tests |
| `RELEASE.md` | Android and Google Play release checklist |
| `IMPLEMENTATION_PLAN.md` | Phased delivery plan |
| `DECISIONS_AND_OPEN_QUESTIONS.md` | Assumptions requiring product-owner confirmation |
| `CODING_AGENT_GUIDE.md` | Agent-neutral instructions and prompts |

## 4. How to use this pack

1. Create a Git repository and Flutter project.
2. Copy this documentation folder into the repository, preferably under `/docs`.
3. Open the repository in your chosen coding agent.
4. Read `CODING_AGENT_GUIDE.md`.
5. Run the **Prompt 1 — Inspect and plan only**. Do not allow implementation until the agent reports its findings and unresolved decisions.
6. Review `DECISIONS_AND_OPEN_QUESTIONS.md` and approve or change the defaults.
7. Run the implementation prompt phase by phase.
8. Require tests and a concise completion report after every phase.

## 5. Baseline decisions

Unless explicitly changed by the product owner:

- Android-first Flutter application.
- Application ID: `com.lokojtech.travelsplit`.
- Local database; no user account or backend in MVP.
- One base currency per trip in MVP.
- Support equal, exact-amount, percentage, and share/weight splits.
- An expense can have one payer in MVP; multiple payers can be considered after validation.
- Record reimbursements/settlements separately from expenses.
- Support export/share of trip summary and settlement instructions.
- No in-app money transfer or payment processing.
- AdMob banner ads plus an optional one-time Pro purchase are a monetization hypothesis, not a final commercial decision.

## 6. Important product boundary

TravelSplit is an expense-recording and calculation tool. It does not verify that expenses occurred, guarantee that participants will pay, provide financial or tax advice, or move money between people.
