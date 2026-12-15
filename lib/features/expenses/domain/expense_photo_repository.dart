import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/features/expenses/domain/expense_photo.dart';

abstract interface class ExpensePhotoRepository {
  Future<Result<List<ExpensePhoto>>> listByExpense(String expenseId);

  Future<Result<ExpensePhoto>> addFromPath({
    required String expenseId,
    required String sourcePath,
  });

  Future<Result<void>> delete(String photoId);
}
