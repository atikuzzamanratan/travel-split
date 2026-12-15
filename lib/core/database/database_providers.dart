import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travelsplit/core/database/app_database.dart';
import 'package:travelsplit/features/expenses/data/drift_expense_photo_repository.dart';
import 'package:travelsplit/features/expenses/data/drift_expense_repository.dart';
import 'package:travelsplit/features/expenses/domain/expense_photo_repository.dart';
import 'package:travelsplit/features/expenses/domain/expense_repository.dart';
import 'package:travelsplit/features/participants/data/drift_participant_repository.dart';
import 'package:travelsplit/features/participants/domain/participant_repository.dart';
import 'package:travelsplit/features/settlements/data/drift_settlement_repository.dart';
import 'package:travelsplit/features/settlements/domain/settlement_repository.dart';
import 'package:travelsplit/features/funds/data/drift_fund_deposit_repository.dart';
import 'package:travelsplit/features/funds/data/drift_fund_holder_repository.dart';
import 'package:travelsplit/features/funds/domain/fund_deposit_repository.dart';
import 'package:travelsplit/features/funds/domain/fund_holder_repository.dart';
import 'package:travelsplit/features/trips/data/drift_trip_currency_repository.dart';
import 'package:travelsplit/features/trips/data/drift_trip_repository.dart';
import 'package:travelsplit/features/trips/domain/trip_currency_repository.dart';
import 'package:travelsplit/features/trips/domain/trip_repository.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final tripRepositoryProvider = Provider<TripRepository>((ref) {
  return DriftTripRepository(ref.watch(appDatabaseProvider));
});

final tripCurrencyRepositoryProvider = Provider<TripCurrencyRepository>((ref) {
  return DriftTripCurrencyRepository(ref.watch(appDatabaseProvider));
});

final participantRepositoryProvider = Provider<ParticipantRepository>((ref) {
  return DriftParticipantRepository(ref.watch(appDatabaseProvider));
});

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return DriftExpenseRepository(ref.watch(appDatabaseProvider));
});

final expenseCategoryRepositoryProvider = Provider<ExpenseCategoryRepository>((
  ref,
) {
  return DriftExpenseCategoryRepository(ref.watch(appDatabaseProvider));
});

final expensePhotoRepositoryProvider = Provider<ExpensePhotoRepository>((ref) {
  return DriftExpensePhotoRepository(ref.watch(appDatabaseProvider));
});

final settlementRepositoryProvider = Provider<SettlementRepository>((ref) {
  return DriftSettlementRepository(ref.watch(appDatabaseProvider));
});

final fundDepositRepositoryProvider = Provider<FundDepositRepository>((ref) {
  return DriftFundDepositRepository(ref.watch(appDatabaseProvider));
});

final fundHolderRepositoryProvider = Provider<FundHolderRepository>((ref) {
  return DriftFundHolderRepository(ref.watch(appDatabaseProvider));
});
