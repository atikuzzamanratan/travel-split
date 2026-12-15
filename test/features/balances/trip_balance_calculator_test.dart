import 'package:flutter_test/flutter_test.dart';
import 'package:travelsplit/features/balances/domain/balance_models.dart';
import 'package:travelsplit/features/balances/domain/trip_balance_calculator.dart';
import 'package:travelsplit/features/expenses/domain/expense_split_calculator.dart';
import 'package:travelsplit/features/settlements/domain/settlement_suggestion_calculator.dart';
import 'package:travelsplit/features/settlements/domain/settlement_validator.dart';
import 'package:travelsplit/features/trips/domain/funding_model.dart';

void main() {
  const balanceCalculator = TripBalanceCalculator();
  const splitCalculator = ExpenseSplitCalculator();
  const suggestionCalculator = SettlementSuggestionCalculator();
  const settlementValidator = SettlementValidator();

  ParticipantBalance balanceOf(TripBalanceSummary summary, String id) {
    return summary.balances.firstWhere((b) => b.participantId == id);
  }

  group('CALCULATIONS.md worked example', () {
    test('balances and suggestions match the documented scenario', () {
      final equal900 = splitCalculator
          .splitEqual(totalMinor: 90000, participantIds: ['A', 'B', 'C'])
          .valueOrNull!;
      final equal300 = splitCalculator
          .splitEqual(totalMinor: 30000, participantIds: ['A', 'B'])
          .valueOrNull!;

      final before = balanceCalculator
          .calculate(
            participantIds: ['A', 'B', 'C'],
            expenses: [
              ExpenseInput(
                id: 'e1',
                payerParticipantId: 'A',
                amountMinor: 90000,
                allocations: [
                  for (final a in equal900)
                    AllocationInput(
                      participantId: a.participantId,
                      amountMinor: a.amountMinor,
                    ),
                ],
              ),
              ExpenseInput(
                id: 'e2',
                payerParticipantId: 'B',
                amountMinor: 30000,
                allocations: [
                  for (final a in equal300)
                    AllocationInput(
                      participantId: a.participantId,
                      amountMinor: a.amountMinor,
                    ),
                ],
              ),
            ],
            settlements: const [],
          )
          .valueOrNull!;

      expect(balanceOf(before, 'A').netMinor, 45000);
      expect(balanceOf(before, 'B').netMinor, -15000);
      expect(balanceOf(before, 'C').netMinor, -30000);
      expect(before.netSum, 0);
      expect(before.totalExpensesMinor, 120000);

      // Deterministic by participant list order (B before C), both plans valid.
      final suggestions = suggestionCalculator
          .suggest(before.balances)
          .valueOrNull!;
      expect(suggestions.length, 2);
      expect(suggestions[0].fromParticipantId, 'B');
      expect(suggestions[0].toParticipantId, 'A');
      expect(suggestions[0].amountMinor, 15000);
      expect(suggestions[1].fromParticipantId, 'C');
      expect(suggestions[1].toParticipantId, 'A');
      expect(suggestions[1].amountMinor, 30000);

      final suggestionTotal = suggestions.fold<int>(
        0,
        (sum, item) => sum + item.amountMinor,
      );
      expect(suggestionTotal, 45000);

      final after = balanceCalculator
          .calculate(
            participantIds: ['A', 'B', 'C'],
            expenses: [
              ExpenseInput(
                id: 'e1',
                payerParticipantId: 'A',
                amountMinor: 90000,
                allocations: [
                  for (final a in equal900)
                    AllocationInput(
                      participantId: a.participantId,
                      amountMinor: a.amountMinor,
                    ),
                ],
              ),
              ExpenseInput(
                id: 'e2',
                payerParticipantId: 'B',
                amountMinor: 30000,
                allocations: [
                  for (final a in equal300)
                    AllocationInput(
                      participantId: a.participantId,
                      amountMinor: a.amountMinor,
                    ),
                ],
              ),
            ],
            settlements: const [
              SettlementInput(
                id: 's1',
                fromParticipantId: 'C',
                toParticipantId: 'A',
                amountMinor: 30000,
              ),
              SettlementInput(
                id: 's2',
                fromParticipantId: 'B',
                toParticipantId: 'A',
                amountMinor: 15000,
              ),
            ],
          )
          .valueOrNull!;

      expect(after.balances.every((b) => b.netMinor == 0), isTrue);
      expect(after.netSum, 0);
      // Settlements are not included in total expenses.
      expect(after.totalExpensesMinor, 120000);
    });
  });

  group('payer inclusion and exclusion', () {
    test('payer included in equal split', () {
      final allocations = splitCalculator
          .splitEqual(totalMinor: 1000, participantIds: ['A', 'B'])
          .valueOrNull!;

      final summary = balanceCalculator
          .calculate(
            participantIds: ['A', 'B'],
            expenses: [
              ExpenseInput(
                id: 'e1',
                payerParticipantId: 'A',
                amountMinor: 1000,
                allocations: [
                  for (final a in allocations)
                    AllocationInput(
                      participantId: a.participantId,
                      amountMinor: a.amountMinor,
                    ),
                ],
              ),
            ],
            settlements: const [],
          )
          .valueOrNull!;

      expect(balanceOf(summary, 'A').paidMinor, 1000);
      expect(balanceOf(summary, 'A').shareMinor, 500);
      expect(balanceOf(summary, 'A').netMinor, 500);
      expect(balanceOf(summary, 'B').netMinor, -500);
      expect(summary.netSum, 0);
    });

    test('expense split excludes payer', () {
      final allocations = splitCalculator
          .splitEqual(totalMinor: 1000, participantIds: ['B', 'C'])
          .valueOrNull!;

      final summary = balanceCalculator
          .calculate(
            participantIds: ['A', 'B', 'C'],
            expenses: [
              ExpenseInput(
                id: 'e1',
                payerParticipantId: 'A',
                amountMinor: 1000,
                allocations: [
                  for (final a in allocations)
                    AllocationInput(
                      participantId: a.participantId,
                      amountMinor: a.amountMinor,
                    ),
                ],
              ),
            ],
            settlements: const [],
          )
          .valueOrNull!;

      expect(balanceOf(summary, 'A').shareMinor, 0);
      expect(balanceOf(summary, 'A').netMinor, 1000);
      expect(balanceOf(summary, 'B').netMinor, -500);
      expect(balanceOf(summary, 'C').netMinor, -500);
      expect(summary.netSum, 0);
    });
  });

  group('settlements', () {
    test('partial and full settlement update nets', () {
      final allocations = splitCalculator
          .splitEqual(totalMinor: 1000, participantIds: ['A', 'B'])
          .valueOrNull!;
      final expenses = [
        ExpenseInput(
          id: 'e1',
          payerParticipantId: 'A',
          amountMinor: 1000,
          allocations: [
            for (final a in allocations)
              AllocationInput(
                participantId: a.participantId,
                amountMinor: a.amountMinor,
              ),
          ],
        ),
      ];

      final partial = balanceCalculator
          .calculate(
            participantIds: ['A', 'B'],
            expenses: expenses,
            settlements: const [
              SettlementInput(
                id: 's1',
                fromParticipantId: 'B',
                toParticipantId: 'A',
                amountMinor: 200,
              ),
            ],
          )
          .valueOrNull!;

      // Before: A +500, B -500. After B→A 200: A +300, B -300.
      expect(balanceOf(partial, 'A').netMinor, 300);
      expect(balanceOf(partial, 'B').netMinor, -300);

      final full = balanceCalculator
          .calculate(
            participantIds: ['A', 'B'],
            expenses: expenses,
            settlements: const [
              SettlementInput(
                id: 's1',
                fromParticipantId: 'B',
                toParticipantId: 'A',
                amountMinor: 500,
              ),
            ],
          )
          .valueOrNull!;

      expect(balanceOf(full, 'A').netMinor, 0);
      expect(balanceOf(full, 'B').netMinor, 0);
    });

    test('rejects over-settlement beyond sender debt', () {
      final allocations = splitCalculator
          .splitEqual(totalMinor: 1000, participantIds: ['A', 'B'])
          .valueOrNull!;
      final summary = balanceCalculator
          .calculate(
            participantIds: ['A', 'B'],
            expenses: [
              ExpenseInput(
                id: 'e1',
                payerParticipantId: 'A',
                amountMinor: 1000,
                allocations: [
                  for (final a in allocations)
                    AllocationInput(
                      participantId: a.participantId,
                      amountMinor: a.amountMinor,
                    ),
                ],
              ),
            ],
            settlements: const [],
          )
          .valueOrNull!;

      expect(
        settlementValidator
            .validate(
              balances: summary.balances,
              fromParticipantId: 'B',
              toParticipantId: 'A',
              amountMinor: 501,
            )
            .isFailure,
        isTrue,
      );
      expect(
        settlementValidator
            .validate(
              balances: summary.balances,
              fromParticipantId: 'B',
              toParticipantId: 'A',
              amountMinor: 500,
            )
            .isSuccess,
        isTrue,
      );
    });
  });

  group('edit and delete recalculation', () {
    test('removing an expense recalculates balances', () {
      final aShare = splitCalculator
          .splitEqual(totalMinor: 1000, participantIds: ['A', 'B'])
          .valueOrNull!;
      final bShare = splitCalculator
          .splitEqual(totalMinor: 400, participantIds: ['A', 'B'])
          .valueOrNull!;

      List<ExpenseInput> expenses(bool includeSecond) => [
        ExpenseInput(
          id: 'e1',
          payerParticipantId: 'A',
          amountMinor: 1000,
          allocations: [
            for (final a in aShare)
              AllocationInput(
                participantId: a.participantId,
                amountMinor: a.amountMinor,
              ),
          ],
        ),
        if (includeSecond)
          ExpenseInput(
            id: 'e2',
            payerParticipantId: 'B',
            amountMinor: 400,
            allocations: [
              for (final a in bShare)
                AllocationInput(
                  participantId: a.participantId,
                  amountMinor: a.amountMinor,
                ),
            ],
          ),
      ];

      final withBoth = balanceCalculator
          .calculate(
            participantIds: ['A', 'B'],
            expenses: expenses(true),
            settlements: const [],
          )
          .valueOrNull!;
      final withoutSecond = balanceCalculator
          .calculate(
            participantIds: ['A', 'B'],
            expenses: expenses(false),
            settlements: const [],
          )
          .valueOrNull!;

      expect(withBoth.totalExpensesMinor, 1400);
      expect(withoutSecond.totalExpensesMinor, 1000);
      expect(balanceOf(withoutSecond, 'A').netMinor, 500);
      expect(balanceOf(withoutSecond, 'B').netMinor, -500);
      expect(withoutSecond.netSum, 0);
    });

    test('removing a settlement recalculates balances', () {
      final allocations = splitCalculator
          .splitEqual(totalMinor: 1000, participantIds: ['A', 'B'])
          .valueOrNull!;
      final expenses = [
        ExpenseInput(
          id: 'e1',
          payerParticipantId: 'A',
          amountMinor: 1000,
          allocations: [
            for (final a in allocations)
              AllocationInput(
                participantId: a.participantId,
                amountMinor: a.amountMinor,
              ),
          ],
        ),
      ];

      final withSettlement = balanceCalculator
          .calculate(
            participantIds: ['A', 'B'],
            expenses: expenses,
            settlements: const [
              SettlementInput(
                id: 's1',
                fromParticipantId: 'B',
                toParticipantId: 'A',
                amountMinor: 500,
              ),
            ],
          )
          .valueOrNull!;
      final withoutSettlement = balanceCalculator
          .calculate(
            participantIds: ['A', 'B'],
            expenses: expenses,
            settlements: const [],
          )
          .valueOrNull!;

      expect(withSettlement.balances.every((b) => b.isSettled), isTrue);
      expect(balanceOf(withoutSettlement, 'A').netMinor, 500);
      expect(withoutSettlement.netSum, 0);
    });
  });

  test('rejects expense whose allocations do not sum to total', () {
    final result = balanceCalculator.calculate(
      participantIds: ['A', 'B'],
      expenses: const [
        ExpenseInput(
          id: 'e1',
          payerParticipantId: 'A',
          amountMinor: 1000,
          allocations: [
            AllocationInput(participantId: 'A', amountMinor: 400),
            AllocationInput(participantId: 'B', amountMinor: 500),
          ],
        ),
      ],
      settlements: const [],
    );

    expect(result.isFailure, isTrue);
  });

  group('common fund', () {
    test('nets equal deposits minus shares and pot remaining', () {
      final summary = balanceCalculator
          .calculate(
            participantIds: ['A', 'B'],
            fundingModel: FundingModel.commonFund,
            deposits: const [
              DepositInput(id: 'd1', participantId: 'A', amountMinor: 6000),
              DepositInput(id: 'd2', participantId: 'B', amountMinor: 4000),
            ],
            expenses: const [
              ExpenseInput(
                id: 'e1',
                amountMinor: 8000,
                allocations: [
                  AllocationInput(participantId: 'A', amountMinor: 4000),
                  AllocationInput(participantId: 'B', amountMinor: 4000),
                ],
              ),
            ],
            settlements: const [],
          )
          .valueOrNull!;

      // Gross deposits kept on paid; leftover 2000 credited in net only (A 1200, B 800).
      expect(balanceOf(summary, 'A').paidMinor, 6000);
      expect(balanceOf(summary, 'A').unusedFundCreditMinor, 1200);
      expect(balanceOf(summary, 'A').shareMinor, 4000);
      expect(balanceOf(summary, 'A').netMinor, 800);
      expect(balanceOf(summary, 'B').paidMinor, 4000);
      expect(balanceOf(summary, 'B').unusedFundCreditMinor, 800);
      expect(balanceOf(summary, 'B').netMinor, -800);
      expect(summary.netSum, 0);
      expect(summary.totalDepositedMinor, 10000);
      expect(summary.totalExpensesMinor, 8000);
      expect(summary.potRemainingMinor, 2000);
    });

    test('rejects payer on common-fund expense', () {
      final result = balanceCalculator.calculate(
        participantIds: ['A'],
        fundingModel: FundingModel.commonFund,
        deposits: const [
          DepositInput(id: 'd1', participantId: 'A', amountMinor: 1000),
        ],
        expenses: const [
          ExpenseInput(
            id: 'e1',
            payerParticipantId: 'A',
            amountMinor: 1000,
            allocations: [
              AllocationInput(participantId: 'A', amountMinor: 1000),
            ],
          ),
        ],
        settlements: const [],
      );
      expect(result.isFailure, isTrue);
    });
  });
}
