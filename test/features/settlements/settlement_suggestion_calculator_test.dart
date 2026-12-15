import 'package:flutter_test/flutter_test.dart';
import 'package:travelsplit/features/balances/domain/balance_models.dart';
import 'package:travelsplit/features/settlements/domain/settlement_suggestion_calculator.dart';

void main() {
  const calculator = SettlementSuggestionCalculator();

  test('suggestions reconcile all positive and negative nets', () {
    const balances = [
      ParticipantBalance(
        participantId: 'A',
        paidMinor: 0,
        shareMinor: 0,
        settlementSentMinor: 0,
        settlementReceivedMinor: 0,
        netMinor: 100,
      ),
      ParticipantBalance(
        participantId: 'B',
        paidMinor: 0,
        shareMinor: 0,
        settlementSentMinor: 0,
        settlementReceivedMinor: 0,
        netMinor: 50,
      ),
      ParticipantBalance(
        participantId: 'C',
        paidMinor: 0,
        shareMinor: 0,
        settlementSentMinor: 0,
        settlementReceivedMinor: 0,
        netMinor: -150,
      ),
    ];

    final suggestions = calculator.suggest(balances).valueOrNull!;
    final paidOut = suggestions.fold<int>(0, (s, i) => s + i.amountMinor);

    expect(paidOut, 150);
    expect(suggestions.every((s) => s.amountMinor > 0), isTrue);
    expect(
      suggestions.every((s) => s.fromParticipantId != s.toParticipantId),
      isTrue,
    );
  });

  test('rejects non-zero net sum', () {
    const balances = [
      ParticipantBalance(
        participantId: 'A',
        paidMinor: 0,
        shareMinor: 0,
        settlementSentMinor: 0,
        settlementReceivedMinor: 0,
        netMinor: 10,
      ),
    ];

    expect(calculator.suggest(balances).isFailure, isTrue);
  });

  test('already settled trip yields no suggestions', () {
    const balances = [
      ParticipantBalance(
        participantId: 'A',
        paidMinor: 0,
        shareMinor: 0,
        settlementSentMinor: 0,
        settlementReceivedMinor: 0,
        netMinor: 0,
      ),
      ParticipantBalance(
        participantId: 'B',
        paidMinor: 0,
        shareMinor: 0,
        settlementSentMinor: 0,
        settlementReceivedMinor: 0,
        netMinor: 0,
      ),
    ];

    expect(calculator.suggest(balances).valueOrNull, isEmpty);
  });
}
