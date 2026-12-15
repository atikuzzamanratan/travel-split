import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/features/funds/domain/fund_holder_assignment.dart';

abstract interface class FundHolderRepository {
  Future<Result<FundHolderAssignment?>> currentHolder(String tripId);

  Future<Result<List<FundHolderAssignment>>> listHistory(String tripId);

  /// Assigns or transfers the fund holder. [previousHolderParticipantId] is
  /// derived from the current holder when transferring.
  Future<Result<FundHolderAssignment>> assign({
    required String tripId,
    required String holderParticipantId,
    String? note,
  });
}
