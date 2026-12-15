import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/features/funds/domain/fund_deposit.dart';

abstract interface class FundDepositRepository {
  Future<Result<FundDeposit>> create({
    required String tripId,
    required String participantId,
    required int amountMinor,
    required String currencyCode,
    required DateOnly depositDate,
    String? note,
  });

  Future<Result<FundDeposit>> update(FundDeposit deposit);

  Future<Result<void>> delete(String depositId);

  Future<Result<FundDeposit?>> getById(String depositId);

  Future<Result<List<FundDeposit>>> listByTrip(String tripId);
}
