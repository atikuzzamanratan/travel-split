# Decisions and Open Questions

## 1. Baseline assumptions
The documentation uses these defaults until the product owner changes them:
- App name: TravelSplit (working name; verify store-name availability).
- Package ID: `com.lokojtech.travelsplit` (verify before first Play release).
- Android first.
- Flutter + Dart.
- Offline-first, local database.
- No login/backend/cloud sync in MVP.
- One currency per trip in MVP.
- One payer per expense in MVP.
- Split methods: equal, exact, percentage, weighted.
- Text share and CSV export in MVP.
- Ads + optional one-time Pro are a hypothesis.

## 2. Decisions to confirm before implementation

### D-01 Current user identity
Should the device owner be a special participant ("Me"), or should every participant be entered by name and the organizer simply records all expenses?
**Recommended MVP:** No special account/user identity. Participants are plain trip members. Avoid "your balance" language unless the user selects their own participant profile.
**Status (2026-12-15):** Approved — no special "Me" identity in MVP.

### D-02 One payer or multiple payers
**Recommended MVP:** One payer per expense. Multi-payer expenses add complexity and can be considered later.
**Status (2026-12-15):** Approved — one payer per expense.

### D-03 Currency model
**Recommended MVP:** One base currency per trip. Do not allow mixed-currency expense entry in the first version.
**Status (2026-12-15):** Approved — one base currency per trip.

### D-04 Split methods
**Recommended MVP:** Equal, exact amount, percentage, and weighted shares.
**Status (2026-12-15):** Approved.

### D-05 Settlement validation
Should the app allow a user to record a settlement larger than the sender's current debt?
**Recommended:** Prevent over-settlement by default; if partial/manual adjustments are later needed, define an explicit adjustment workflow.
**Status (2026-12-15):** Approved — reject over-settlement by default.

### D-06 Export
**Recommended MVP:** Text share and CSV. PDF can be a later/Pro feature.
**Status (2026-12-15):** Approved — text + CSV only for MVP.

### D-07 Receipt photos
**Recommended MVP:** Defer receipt photos to keep the first release focused. Add after validating demand.
**Status (2026-12-15):** Approved — deferred.

### D-08 Ads and Pro
**Recommended:** Core calculations, balance view, and settlement functionality remain free. Consider ads on non-critical screens and Pro for convenience features. Validate actual willingness to pay.
**Status (2026-12-15):** Approved — defer monetization to Phase 9 pending explicit approval.
**Update (2026-12-15):** User requested AdMob testing — Google sample test banner wired on Trips; Play Billing still deferred.

### D-09 Backup/restore
**Recommended:** Defer full backup/restore until data schema is stable; provide CSV export in MVP. A CSV is not a full restorable backup.
**Status (2026-12-15):** Approved — CSV only in MVP; full backup deferred.

### D-10 Branding
Confirm final app title, icon, colors, and store positioning before release.
**Status (2026-12-15):** Working name TravelSplit and package ID `com.lokojtech.travelsplit` approved for development; final store branding still open before release.

## 3. Technical decisions (approved with Phase 1 plan)

| Topic | Decision | Date |
|---|---|---|
| State management | Riverpod 3 (`flutter_riverpod`) | 2026-12-15 |
| Routing | `go_router` with `StatefulShellRoute` | 2026-12-15 |
| Local database | Drift/SQLite (implement in Phase 3) | 2026-12-15 |
| Money | Integer minor units + explicit scale (Phase 2) | 2026-12-15 |
| Default new-trip currency | BDT | 2026-12-15 |
| Percentage input precision | Up to 2 decimal places | 2026-12-15 |
| Documentation location | Keep at repository root | 2026-12-15 |

## 4. Documentation conflicts

### C-01 Net balance settlement signs
`CALCULATIONS.md` §2 states `net = paid - share - settlement_sent + settlement_received`, but §7 prose and §10 worked example only reach zero balances with  
`net = paid - share + settlement_sent - settlement_received`.

**Decision (2026-12-15):** Approved — use `net = paid - share + settlement_sent - settlement_received`. `CALCULATIONS.md` §2 corrected to match §7/§10.

## 5. Change log
- Initial documentation baseline created.
- 2026-12-15: Product owner approved Prompt 1 plan and D-01–D-10 recommended defaults; Phase 1 foundation implemented.
- 2026-12-15: Phase 2 calculation engine implemented; C-01 interim formula applied.
- 2026-12-15: C-01 approved; CALCULATIONS.md §2 corrected; Phase 3 Drift data layer implemented.
- 2026-12-15: Phase 4 trips and participants UI implemented.
- 2026-12-15: Phase 5 expenses + split editor; EN/BN copy simplified (Banglish BN with Bangla script).
- 2026-12-15: Phase 6–7 overview balances + settlement workflow (suggestions, record/edit/delete).
- 2026-12-15: Phase 8 text share + CSV export; default currency; About/Privacy screens.
- 2026-12-15: AdMob test banners on Trips (Google sample IDs); billing still deferred.
- 2026-12-15: TravelSplit app icon + wordmark logo added (teal suitcase/split mark); Android launcher mipmaps + adaptive icon.
- 2026-12-15: Rebrand to ocean blue/white; full Bangla UI copy; expense photos (max 2); member leave-with-date; clearer trips UI.
