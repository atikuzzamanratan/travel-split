import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/features/settlements/domain/settlement.dart';

abstract interface class SettlementRepository {
  Future<Result<Settlement>> create({
    required String tripId,
    required String fromParticipantId,
    required String toParticipantId,
    required int amountMinor,
    required String currencyCode,
    required DateOnly settlementDate,
    String? note,
    String? paymentMethodLabel,
  });

  Future<Result<Settlement>> update(Settlement settlement);

  Future<Result<void>> delete(String settlementId);

  Future<Result<List<Settlement>>> listByTrip(String tripId);
}
