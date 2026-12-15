import 'package:flutter_test/flutter_test.dart';
import 'package:travelsplit/features/balances/domain/balance_models.dart';
import 'package:travelsplit/features/balances/domain/trip_balance_calculator.dart';

void main() {
  const calculator = TripBalanceCalculator();

  test('BDT and USD ledgers stay isolated', () {
    final bdt = calculator.calculate(
      participantIds: const ['a', 'b'],
      expenses: const [
        ExpenseInput(
          id: 'e-bdt',
          payerParticipantId: 'a',
          amountMinor: 10000,
          allocations: [
            AllocationInput(participantId: 'a', amountMinor: 5000),
            AllocationInput(participantId: 'b', amountMinor: 5000),
          ],
        ),
      ],
      settlements: const [],
    ).valueOrNull!;

    final usd = calculator.calculate(
      participantIds: const ['a', 'b'],
      expenses: const [
        ExpenseInput(
          id: 'e-usd',
          payerParticipantId: 'b',
          amountMinor: 2000,
          allocations: [
            AllocationInput(participantId: 'a', amountMinor: 1000),
            AllocationInput(participantId: 'b', amountMinor: 1000),
          ],
        ),
      ],
      settlements: const [],
    ).valueOrNull!;

    expect(bdt.totalExpensesMinor, 10000);
    expect(usd.totalExpensesMinor, 2000);

    final bdtA = bdt.balances.firstWhere((b) => b.participantId == 'a');
    final usdA = usd.balances.firstWhere((b) => b.participantId == 'a');
    expect(bdtA.netMinor, 5000);
    expect(usdA.netMinor, -1000);
  });

  test('advance-style expense uses the same paid/share math', () {
    final summary = calculator.calculate(
      participantIds: const ['a', 'b'],
      expenses: const [
        ExpenseInput(
          id: 'advance',
          payerParticipantId: 'a',
          amountMinor: 4000,
          allocations: [
            AllocationInput(participantId: 'a', amountMinor: 2000),
            AllocationInput(participantId: 'b', amountMinor: 2000),
          ],
        ),
      ],
      settlements: const [],
    ).valueOrNull!;

    final a = summary.balances.firstWhere((b) => b.participantId == 'a');
    final b = summary.balances.firstWhere((b) => b.participantId == 'b');
    expect(a.paidMinor, 4000);
    expect(a.shareMinor, 2000);
    expect(a.netMinor, 2000);
    expect(b.netMinor, -2000);
  });
}
